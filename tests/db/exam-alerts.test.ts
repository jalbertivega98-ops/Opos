import { randomUUID } from "node:crypto";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { as, cleanup, connect, createUser } from "./helpers";

const SLUG = "gestion-procesal";

describe("aviso de oposiciones próximamente (ADR-103)", () => {
  let client: pg.Client;
  let student: { id: string };
  const ids: string[] = [];
  const emails: string[] = [];

  beforeAll(async () => {
    client = await connect();
    student = await createUser(client);
    ids.push(student.id);
  });

  afterAll(async () => {
    if (emails.length) {
      await client.query(
        "delete from public.exam_availability_alerts where email = any($1::text[])",
        [emails],
      );
    }
    await cleanup(client, ids);
    await client.end();
  });

  function email(): string {
    const value = `aviso-${randomUUID().slice(0, 8)}@example.test`;
    emails.push(value);
    return value;
  }

  it("publica las tres fichas como próximamente y guarda el aviso una sola vez", async () => {
    const { rows: bodies } = await client.query(
      `select slug, availability, is_published
         from public.exam_bodies
        where slug in (
          'auxiliar-administratiu-generalitat',
          'administratiu-generalitat',
          'gestion-procesal'
        )
        order by slug`,
    );
    expect(bodies).toEqual([
      { slug: "administratiu-generalitat", availability: "coming_soon", is_published: true },
      {
        slug: "auxiliar-administratiu-generalitat",
        availability: "coming_soon",
        is_published: true,
      },
      { slug: "gestion-procesal", availability: "coming_soon", is_published: true },
    ]);

    const address = email();
    const created = await client.query(
      "select public.subscribe_exam_alert($1, $2, 'es') as result",
      [SLUG, `  ${address.toUpperCase()}  `],
    );
    expect(created.rows[0].result).toEqual({ status: "created" });

    const again = await client.query("select public.subscribe_exam_alert($1, $2, 'ca') as result", [
      SLUG,
      address,
    ]);
    expect(again.rows[0].result).toEqual({ status: "exists" });

    const { rows } = await client.query(
      "select email, locale, consent_at is not null as consent from public.exam_availability_alerts where email = $1",
      [address],
    );
    expect(rows).toEqual([{ email: address, locale: "ca", consent: true }]);
  });

  it("rechaza oposición o correo que no tocan", async () => {
    await expect(
      client.query("select public.subscribe_exam_alert('mossos-esquadra', $1, 'es')", [email()]),
    ).rejects.toThrow(/no válida/);
    await expect(
      client.query("select public.subscribe_exam_alert($1, 'no-es-correo', 'es')", [SLUG]),
    ).rejects.toThrow(/no válido/);
    await expect(
      client.query("select public.subscribe_exam_alert($1, $2, 'fr')", [SLUG, email()]),
    ).rejects.toThrow(/no válido/);
  });

  it("anon, authenticated y service_role no leen la tabla; solo service_role ejecuta la función", async () => {
    await expect(
      as(client, "anon", (q) => q("select * from public.exam_availability_alerts")),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, { uid: student.id }, (q) => q("select * from public.exam_availability_alerts")),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, "service", (q) => q("select * from public.exam_availability_alerts")),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, "anon", (q) =>
        q("select public.subscribe_exam_alert($1, $2, 'es')", [SLUG, email()]),
      ),
    ).rejects.toThrow(/permission denied/);

    const saved = await as(client, "service", (q) =>
      q("select public.subscribe_exam_alert($1, $2, 'es') as result", [SLUG, email()]),
    );
    expect(saved.rows[0].result).toEqual({ status: "created" });
  });
});
