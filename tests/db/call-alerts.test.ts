import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { cleanup, connect, createUser } from "./helpers";

let client: pg.Client;
let student: { id: string };
let other: { id: string };
const ids: string[] = [];

type Q = (sql: string, params?: unknown[]) => Promise<pg.QueryResult>;

async function tx<T>(
  fn: (q: Q, asRole: (who: string | "service" | "anon" | null) => Promise<void>) => Promise<T>,
) {
  await client.query("begin");
  const q: Q = (sql, params) => client.query(sql, params as unknown[]);
  const asRole = async (who: string | "service" | "anon" | null) => {
    await client.query("reset role");
    if (who === null) return;
    if (who === "service") {
      await client.query("set local role service_role");
      return;
    }
    if (who === "anon") {
      await client.query("set local role anon");
      return;
    }
    await client.query("set local role authenticated");
    await client.query("select set_config('request.jwt.claims', $1, true)", [
      JSON.stringify({ sub: who, role: "authenticated" }),
    ]);
  };
  try {
    return await fn(q, asRole);
  } finally {
    await client.query("rollback");
  }
}

async function fails(q: Q, sql: string, params: unknown[] = []) {
  await q("savepoint f");
  await expect(q(sql, params)).rejects.toThrow(
    /permission denied|check constraint|unique|23505|23514/i,
  );
  await q("rollback to savepoint f");
}

const CONSENT =
  "Quiero recibir por correo avisos de esta oposición: bases, apertura y cierre del plazo, lista de admitidos y fecha de examen. Puedo darme de baja cuando quiera.";

beforeAll(async () => {
  client = await connect();
  student = await createUser(client);
  other = await createUser(client);
  ids.push(student.id, other.id);
});

afterAll(async () => {
  await cleanup(client, ids);
  await client.end();
});

describe("alertas de convocatoria (ADR-105)", () => {
  it("niega la tabla a anon y al resto de alumnos, y no deja dos altas activas", async () => {
    await tx(async (q, asRole) => {
      const exam = await examWithCall(q, "2027-06-15");
      await q(
        `insert into public.call_alert_subscriptions (exam_body_id, email, user_id, locale, consent_text)
         values ($1, 'alumno@example.test', $2, 'es', $3)`,
        [exam, student.id, CONSENT],
      );
      await asRole("anon");
      await fails(q, "select email from public.call_alert_subscriptions");
      await asRole(other.id);
      const hidden = await q("select email from public.call_alert_subscriptions");
      expect(hidden.rows).toEqual([]);
      await fails(
        q,
        `insert into public.call_alert_subscriptions (exam_body_id, email, locale, consent_text)
         values ($1, 'otro@example.test', 'es', $2)`,
        [exam, CONSENT],
      );
      await asRole(student.id);
      const own = await q("select email from public.call_alert_subscriptions");
      expect(own.rows).toEqual([{ email: "alumno@example.test" }]);
      await asRole(null);
      await fails(
        q,
        `insert into public.call_alert_subscriptions (exam_body_id, email, locale, consent_text)
         values ($1, 'alumno@example.test', 'es', $2)`,
        [exam, CONSENT],
      );
      await q(
        `update public.call_alert_subscriptions set unsubscribed_at = now()
          where email = 'alumno@example.test'`,
      );
      await q(
        `insert into public.call_alert_subscriptions (exam_body_id, email, locale, consent_text)
         values ($1, 'alumno@example.test', 'ca', $2)`,
        [exam, CONSENT],
      );
      const active = await q(
        `select count(*)::int as n from public.call_alert_subscriptions
          where email = 'alumno@example.test' and unsubscribed_at is null`,
      );
      expect(active.rows[0].n).toBe(1);
    });
  });

  it("sincroniza solo fechas de hoy o futuras y sustituye la anterior si cambia", async () => {
    await tx(async (q, asRole) => {
      const exam = await examWithCall(q, "2027-06-15");
      await asRole("anon");
      await fails(q, "select public.sync_call_alert_events()");
      await fails(q, "select * from public.pending_call_alert_deliveries(10)");
      await asRole("service");
      await q("select public.sync_call_alert_events()");
      await asRole(null);
      const first = await q(
        `select count(*)::int as n from public.call_alert_events
          where exam_body_id = $1 and superseded_at is null`,
        [exam],
      );
      expect(first.rows[0].n).toBe(1);
      await asRole("service");
      await q("select public.sync_call_alert_events()");
      await asRole(null);
      const again = await q(
        `select count(*)::int as n from public.call_alert_events where exam_body_id = $1`,
        [exam],
      );
      expect(again.rows[0].n).toBe(1);
      await asRole(null);
      await q("update public.calls set exam_date = '2027-07-01' where exam_body_id = $1", [exam]);
      await asRole("service");
      const moved = await q("select public.sync_call_alert_events() as n");
      expect(moved.rows[0].n).toBe(1);
      await asRole(null);
      const rows = await q(
        `select occurs_on::text as day, superseded_at is null as current
           from public.call_alert_events where exam_body_id = $1 and kind = 'exam_date'
           order by occurs_on`,
        [exam],
      );
      expect(rows.rows).toEqual([
        { day: "2027-06-15", current: false },
        { day: "2027-07-01", current: true },
      ]);
    });
  });

  it("no avisa de una convocatoria sin publicar ni de un examen ya pasado", async () => {
    await tx(async (q, asRole) => {
      const { rows: org } = await q(
        `insert into public.organizations (slug, name, scope)
         values ('org-alertas-pasada', 'Org', 'estatal') returning id`,
      );
      await q(
        `insert into public.exam_bodies (slug, organization_id, name, category, availability, is_published)
         values ('opo-alertas-pasada', $1, 'Pasada', 'otros', 'available', true)`,
        [org[0].id],
      );
      await q(
        `insert into public.calls (exam_body_id, year, title, status, exam_date, is_published)
         select id, 2026, 'Ya hecha', 'finished', '2026-01-10', true
           from public.exam_bodies where slug = 'opo-alertas-pasada'`,
      );
      await q(
        `insert into public.calls (exam_body_id, year, title, status, exam_date, is_published)
         select id, 2027, 'Borrador', 'announced', '2027-09-01', false
           from public.exam_bodies where slug = 'opo-alertas-pasada'`,
      );
      await asRole("service");
      await q("select public.sync_call_alert_events()");
      await asRole(null);
      const { rows } = await q(
        `select count(*)::int as n from public.call_alert_events e
           join public.exam_bodies b on b.id = e.exam_body_id
          where b.slug = 'opo-alertas-pasada'`,
      );
      expect(rows[0].n).toBe(0);
    });
  });

  it("solo entrega a quien ya estaba suscrito y una sola vez", async () => {
    await tx(async (q, asRole) => {
      const exam = await examWithCall(q, null);
      const { rows: event } = await q(
        `insert into public.call_alert_events (
           exam_body_id, kind, title, detail, occurs_on, dedupe_key, published_at
         ) values ($1, 'bases', 'Bases', 'Publicadas en el DOGC.', '2027-03-01', 'manual:bases-prueba-opos', now() - interval '1 day')
         returning id`,
        [exam],
      );
      const { rows: early } = await q(
        `insert into public.call_alert_subscriptions (
           exam_body_id, email, locale, consent_text, created_at
         ) values ($1, 'antes@example.test', 'es', $2, now() - interval '2 days')
         returning id`,
        [exam, CONSENT],
      );
      await q(
        `insert into public.call_alert_subscriptions (
           exam_body_id, email, locale, consent_text, created_at
         ) values ($1, 'despues@example.test', 'ca', $2, now())`,
        [exam, CONSENT],
      );
      await asRole(student.id);
      await fails(q, "select * from public.pending_call_alert_deliveries(10)");
      await asRole("service");
      const pending = await q(
        "select email from public.pending_call_alert_deliveries(50) where email = 'antes@example.test'",
      );
      expect(pending.rows.map((row) => row.email)).toEqual(["antes@example.test"]);
      await q("select public.record_call_alert_delivery($1, $2)", [early[0].id, event[0].id]);
      await q("select public.record_call_alert_delivery($1, $2)", [early[0].id, event[0].id]);
      const after = await q(
        "select email from public.pending_call_alert_deliveries(50) where email = 'antes@example.test'",
      );
      expect(after.rows).toEqual([]);
    });
  });

  it("la exportación incluye las alertas de la cuenta y la fecha del plan tiene origen", async () => {
    await tx(async (q, asRole) => {
      const exam = await examWithCall(q, "2027-06-15");
      await q(
        `insert into public.call_alert_subscriptions (exam_body_id, email, user_id, locale, consent_text)
         values ($1, 'alumno@example.test', $2, 'es', $3)`,
        [exam, student.id, CONSENT],
      );
      await q(
        `insert into public.user_exam_targets (user_id, exam_body_id, is_primary, target_date, target_date_source)
         values ($1, $2, true, '2027-06-15', 'official')`,
        [student.id, exam],
      );
      await fails(
        q,
        `insert into public.user_exam_targets (user_id, exam_body_id, target_date_source)
         values ($1, $2, 'manual')`,
        [other.id, exam],
      );
      await asRole(student.id);
      const data = (await q("select public.export_my_data() as d")).rows[0].d;
      expect(data.call_alerts).toEqual([
        expect.objectContaining({
          exam: expect.stringMatching(/^opo-alertas-/),
          email: "alumno@example.test",
          locale: "es",
        }),
      ]);
      expect(data.exam_targets[0].target_date_source).toBe("official");
      await asRole(other.id);
      const foreign = (await q("select public.export_my_data() as d")).rows[0].d;
      expect(foreign.call_alerts).toEqual([]);
    });
  });
});

async function examWithCall(q: Q, examDate: string | null) {
  const slug = `opo-alertas-${Math.random().toString(36).slice(2, 8)}`;
  const { rows: org } = await q(
    `insert into public.organizations (slug, name, scope) values ($1, 'Org', 'estatal') returning id`,
    [`org-${slug}`],
  );
  const { rows: exam } = await q(
    `insert into public.exam_bodies (slug, organization_id, name, category, availability, is_published)
     values ($1, $2, 'Oposición alertas', 'otros', 'available', true) returning id`,
    [slug, org[0].id],
  );
  if (examDate) {
    await q(
      `insert into public.calls (exam_body_id, year, title, status, exam_date, is_published)
       values ($1, 2027, 'Convocatoria de prueba', 'announced', $2, true)`,
      [exam[0].id, examDate],
    );
  }
  return exam[0].id as string;
}
