import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { cleanup, connect, createUser } from "./helpers";
import { cohortCutoff, competitionRank, liveMark, percentile } from "@/lib/live-mock/rank";

let client: pg.Client;
let student: { id: string };
let other: { id: string };
let owner: { id: string };

type Q = (s: string, p?: unknown[]) => Promise<pg.QueryResult>;

async function tx<T>(fn: (q: Q) => Promise<T>) {
  await client.query("begin");
  try {
    return await fn((s, p) => client.query(s, p as unknown[]));
  } finally {
    await client.query("rollback");
  }
}

async function fails(q: Q, sql: string, params: unknown[], re: RegExp) {
  await q("savepoint s");
  await expect(q(sql, params)).rejects.toThrow(re);
  await q("rollback to savepoint s");
}

const asOwner = (q: Q) =>
  q("select set_config('request.jwt.claims', $1, true)", [
    JSON.stringify({ sub: owner.id, role: "authenticated" }),
  ]);

async function published(q: Q, topic: string, stem: string) {
  const { rows } = await q(
    `insert into public.questions (stem, explanation, category, content_hash, source_ref, topic_id, locale)
     values ($1, 'Explicació suficient.', 'prova', md5($1), 'p. 1', $2, 'ca') returning id`,
    [stem, topic],
  );
  const id = rows[0].id as string;
  await q(
    `insert into public.question_options (question_id, label, body, is_correct)
     values ($1,'A','u',false), ($1,'B','dos',true), ($1,'C','tres',false), ($1,'D','quatre',false)`,
    [id],
  );
  await asOwner(q);
  for (const to of ["needs_review", "approved", "published"]) {
    await q("update public.questions set status = $2::public.content_status where id = $1", [
      id,
      to,
    ]);
  }
  await q("select set_config('request.jwt.claims', '', true)");
  return id;
}

async function seed(q: Q) {
  const prefix = `lv${Math.random().toString(36).slice(2, 8)}`;
  const { rows: org } = await q(
    `insert into public.organizations (slug, name, scope) values ($1, 'Org viva', 'estatal') returning id`,
    [`org-${prefix}`],
  );
  const { rows: exam } = await q(
    `insert into public.exam_bodies (slug, organization_id, name, name_ca, category, availability, is_published)
     values ($1, $2, 'Oposición viva', 'Oposició viva', 'otros', 'available', true) returning id`,
    [prefix, org[0].id],
  );
  const topics: Record<string, string> = {};
  for (const key of ["a", "b", "c"]) {
    const { rows } = await q(
      "insert into public.topics (slug, title, title_ca) values ($1, $2, $3) returning id",
      [`${prefix}-${key}`, `Tema ${key}`, `Tema ${key}`],
    );
    topics[key] = rows[0].id;
  }
  for (const [key, n] of [
    ["a", 2],
    ["b", 1],
    ["c", 3],
  ] as const) {
    for (let i = 0; i < n; i++) await published(q, topics[key], `${prefix} ${key}${i} enuncia`);
  }
  return { examId: exam[0].id as string, prefix: `${prefix}-` };
}

function schedule(q: Q, examId: string, prefix: string, slug: string, questions = 4) {
  return q(
    `select public.live_mock_schedule(
       $1, $2, 'Simulacro en vivo', 'Simulacre en viu',
       now() - interval '1 minute', now() + interval '2 hours',
       $3, 30, 0.25, 5, 10, $4, 'ca') as id`,
    [examId, slug, questions, prefix],
  );
}

const join = (q: Q, user: string, edition: string, alias: string | null = null) =>
  q("select public.live_mock_join($1, $2, $3) as id", [user, edition, alias]);

const save = (q: Q, user: string, entry: string, position: number, choice: number | null) =>
  q("select public.live_mock_save($1, $2, $3::smallint, $4::smallint)", [
    user,
    entry,
    position,
    choice,
  ]);

async function closeEdition(q: Q, edition: string, minutesAgo = 1) {
  await q(
    `update public.live_mock_editions
        set opens_at = now() - interval '3 hours',
            closes_at = now() - make_interval(mins => $2::int)
      where id = $1`,
    [edition, minutesAgo],
  );
}

beforeAll(async () => {
  client = await connect();
  student = await createUser(client);
  other = await createUser(client);
  owner = await createUser(client, { role: "owner" });
});

afterAll(async () => {
  await cleanup(client, [student.id, other.id, owner.id]);
  await client.end();
});

describe("simulacros en vivo", () => {
  it("congela el mismo examen, oculta la solución hasta el cierre y puntúa en el servidor", async () => {
    await tx(async (q) => {
      const { examId, prefix } = await seed(q);
      const edition = (await schedule(q, examId, prefix, `${prefix}uno`.replace(/^-/, "s"))).rows[0]
        .id as string;
      const again = (await schedule(q, examId, prefix, `${prefix}dos`.replace(/^-/, "t"))).rows[0]
        .id as string;
      const firstPaper = (
        await q(
          "select question_id from public.live_mock_items where edition_id = $1 order by position",
          [edition],
        )
      ).rows.map((row) => row.question_id);
      const secondPaper = (
        await q(
          "select question_id from public.live_mock_items where edition_id = $1 order by position",
          [again],
        )
      ).rows.map((row) => row.question_id);
      expect(firstPaper).toEqual(secondPaper);
      expect(firstPaper).toHaveLength(4);

      await fails(
        q,
        "select public.live_mock_join($1, $2, 'Test')",
        [student.id, edition],
        /LM_ALIAS/,
      );
      const entry = (await join(q, student.id, edition, null)).rows[0].id as string;
      const otherEntry = (await join(q, other.id, edition, "Ana")).rows[0].id as string;
      const alias = (await q("select alias from public.live_mock_entries where id = $1", [entry]))
        .rows[0].alias as string;
      expect(alias).toMatch(/^Opositor /);
      expect(alias).not.toBe("Test");

      const studentPaper = (
        await q("select public.live_mock_paper($1, $2) as p", [student.id, entry])
      ).rows[0].p;
      const otherPaper = (
        await q("select public.live_mock_paper($1, $2) as p", [other.id, otherEntry])
      ).rows[0].p;
      expect(studentPaper.items.map((item: { stem: string }) => item.stem)).toEqual(
        otherPaper.items.map((item: { stem: string }) => item.stem),
      );
      expect(JSON.stringify(studentPaper)).not.toContain("Explicació");
      expect(studentPaper.items[0]).not.toHaveProperty("answer");

      const keys = (
        await q(
          "select position, answer_index from public.live_mock_keys where edition_id = $1 order by position",
          [edition],
        )
      ).rows;
      expect(keys.every((key) => key.answer_index === 1)).toBe(true);
      for (const key of keys) {
        const choice = key.position === 3 ? 0 : 1;
        await save(q, student.id, entry, key.position, choice);
      }
      await q("select public.live_mock_submit($1, $2)", [student.id, entry]);
      for (const key of keys) await save(q, other.id, otherEntry, key.position, 1);
      await q("select public.live_mock_submit($1, $2)", [other.id, otherEntry]);

      const before = (await q("select public.live_mock_result($1, $2) as r", [student.id, edition]))
        .rows[0].r;
      expect(before.phase).toBe("open");
      expect(before.score).toBeNull();
      expect(JSON.stringify(before)).not.toContain("Explicació");
      const stored = (
        await q("select mark from public.live_mock_results where entry_id = $1", [entry])
      ).rows[0];
      expect(Number(stored.mark)).toBeCloseTo(liveMark(3, 1, 4, 0.25, 10).mark, 2);

      const rankingBefore = (
        await q("select public.live_mock_ranking($1, $2) as r", [student.id, edition])
      ).rows[0].r;
      expect(rankingBefore.ready).toBe(false);
      expect(rankingBefore.rows).toEqual([]);

      await q("select set_config('request.jwt.claims', $1, true)", [
        JSON.stringify({ sub: student.id, role: "authenticated" }),
      ]);
      const exportedBefore = (await q("select public.export_my_data() as d")).rows[0].d;
      expect(exportedBefore.live_mocks[0].mark).toBeNull();
      expect(JSON.stringify(exportedBefore.live_mocks)).not.toContain("Explicació");

      await fails(
        q,
        "select public.live_mock_save($1, $2, 0::smallint, 1::smallint)",
        [student.id, entry],
        /LM_CLOSED/,
      );

      await closeEdition(q, edition);

      const after = (await q("select public.live_mock_result($1, $2) as r", [student.id, edition]))
        .rows[0].r;
      const otherAfter = (
        await q("select public.live_mock_result($1, $2) as r", [other.id, edition])
      ).rows[0].r;
      expect(after.phase).toBe("closed");
      expect(after.premium).toBe(false);
      expect(after.score.topics).toBeNull();
      expect(after.score.correct).toBe(3);
      expect(after.score.wrong).toBe(1);
      expect(after.score.mark).toBeCloseTo(6.88, 2);
      expect(otherAfter.score.mark).toBeCloseTo(10, 2);
      const marks = [after.score.mark, otherAfter.score.mark];
      expect(after.score.place).toBe(competitionRank(marks, after.score.mark));
      expect(after.score.percentile).toBe(percentile(marks, after.score.mark));
      expect(after.score.cohort_cutoff).toBeCloseTo(cohortCutoff(marks) ?? 0, 2);

      const review = (await q("select public.live_mock_review($1, $2) as r", [student.id, edition]))
        .rows[0].r;
      expect(review).toEqual({ unlocked: false, items: [] });

      const ranking = (
        await q("select public.live_mock_ranking($1, $2) as r", [student.id, edition])
      ).rows[0].r;
      expect(ranking.ready).toBe(true);
      expect(ranking.rows.map((row: { alias: string }) => row.alias).sort()).toEqual(
        [alias, "Ana"].sort(),
      );
      expect(JSON.stringify(ranking)).not.toContain(student.id);
      expect(JSON.stringify(ranking)).not.toContain("Test");

      const closedPaper = (
        await q("select public.live_mock_paper($1, $2) as p", [student.id, entry])
      ).rows[0].p;
      expect(closedPaper).toMatchObject({ ok: false, items: [] });

      await q("select set_config('request.jwt.claims', $1, true)", [
        JSON.stringify({ sub: student.id, role: "authenticated" }),
      ]);
      const exported = (await q("select public.export_my_data() as d")).rows[0].d;
      expect(exported.live_mocks[0].mark).toBeCloseTo(6.88, 2);
      expect(JSON.stringify(exported.live_mocks)).not.toContain("Explicació");
      expect(exported.live_mocks[0]).not.toHaveProperty("topics");
    });
  });

  it("reserva el segundo simulacro, el desglose y la revisión para Premium", async () => {
    await tx(async (q) => {
      const { examId, prefix } = await seed(q);
      const slug = `p${prefix.replace(/[^a-z0-9]/g, "").slice(0, 12)}`;
      const first = (await schedule(q, examId, prefix, `${slug}-1`)).rows[0].id as string;
      const entry = (await join(q, student.id, first, "Nuria")).rows[0].id as string;
      await save(q, student.id, entry, 0, null);
      await q("select public.live_mock_submit($1, $2)", [student.id, entry]);
      await closeEdition(q, first, 40);

      const second = (await schedule(q, examId, prefix, `${slug}-2`)).rows[0].id as string;
      await fails(
        q,
        "select public.live_mock_join($1, $2, 'Nuria')",
        [student.id, second],
        /LM_PREMIUM/,
      );

      const { rows: product } = await q(
        `insert into public.products (slug, type, status, title, exam_body_id)
         values ($1, 'subscription', 'published', 'Premium viva', $2) returning id`,
        [`${slug}-premium`, examId],
      );
      await q(
        `insert into public.subscriptions (user_id, product_id, status, provider)
         values ($1, $2, 'active', 'stripe_test')`,
        [student.id, product[0].id],
      );
      const premiumEntry = (await join(q, student.id, second, "Nuria 2")).rows[0].id as string;
      await q("select public.live_mock_submit($1, $2)", [student.id, premiumEntry]);
      await closeEdition(q, second, 5);

      const detailed = (
        await q("select public.live_mock_result($1, $2) as r", [student.id, second])
      ).rows[0].r;
      expect(detailed.premium).toBe(true);
      expect(detailed.score.topics.length).toBeGreaterThan(0);
      expect(detailed.score.topics[0]).not.toHaveProperty("answer");

      const review = (await q("select public.live_mock_review($1, $2) as r", [student.id, second]))
        .rows[0].r;
      expect(review.unlocked).toBe(true);
      expect(review.items.length).toBeGreaterThan(0);
      expect(review.items[0].explanation).toContain("Explicació");
      expect(review.items[0].answer).toBe(1);

      await q("update public.subscriptions set status = 'canceled' where user_id = $1", [
        student.id,
      ]);
      const overview = (await q("select public.live_mock_overview($1) as o", [student.id])).rows[0]
        .o;
      const card = overview.exams.find((exam: { id: string }) => exam.id === examId);
      expect(card.premium).toBe(false);
      expect(card.history).toHaveLength(1);
      expect(card.history[0].id).toBe(second);
      expect(card.hidden_history).toBe(1);
      expect(JSON.stringify(card.history)).not.toContain(first);

      const oldReview = (
        await q("select public.live_mock_review($1, $2) as r", [student.id, first])
      ).rows[0].r;
      expect(oldReview).toEqual({ unlocked: false, items: [] });
      const oldResult = (
        await q("select public.live_mock_result($1, $2) as r", [student.id, first])
      ).rows[0].r;
      expect(oldResult.score.topics).toBeNull();
      expect(Number(oldResult.score.mark)).toBeGreaterThanOrEqual(0);
    });
  });

  it("niega la clave y las funciones al rol de la API", async () => {
    await tx(async (q) => {
      const { examId, prefix } = await seed(q);
      const edition = (
        await schedule(q, examId, prefix, `rls-${prefix.replace(/[^a-z0-9]/g, "").slice(0, 10)}`)
      ).rows[0].id as string;
      await join(q, student.id, edition, "Rita");

      await q("savepoint rls");
      await q("set local role authenticated");
      await q("select set_config('request.jwt.claims', $1, true)", [
        JSON.stringify({ sub: student.id, role: "authenticated" }),
      ]);
      for (const sql of [
        "select * from public.live_mock_keys",
        "select * from public.live_mock_items",
        "select * from public.live_mock_results",
      ]) {
        await q("savepoint deny");
        await expect(q(sql)).rejects.toThrow(/permission denied/);
        await q("rollback to savepoint deny");
      }
      await q("savepoint deny");
      await expect(
        q("select public.live_mock_paper($1, $2)", [student.id, student.id]),
      ).rejects.toThrow(/permission denied/);
      await q("rollback to savepoint deny");
      const own = await q("select alias from public.live_mock_entries");
      expect(own.rows).toHaveLength(1);
      const foreign = await q(
        "select count(*)::int as n from public.live_mock_entries where user_id = $1",
        [other.id],
      );
      expect(foreign.rows[0].n).toBe(0);
      await q("rollback to savepoint rls");

      await q("savepoint svc");
      await q("set local role service_role");
      await expect(q("select * from public.live_mock_keys")).rejects.toThrow(/permission denied/);
      await q("rollback to savepoint svc");
    });
  });
  it("deja ver a anon el aviso de la edición y el top 10 público, sin claves ni usuarios", async () => {
    await tx(async (q) => {
      const { examId, prefix } = await seed(q);
      const slug = prefix.replace(/-$/, "");
      const edition = (await schedule(q, examId, prefix, `pub-${slug}`)).rows[0].id as string;
      const a = (await join(q, student.id, edition, "Rita")).rows[0].id as string;
      const b = (await join(q, other.id, edition, "Pau")).rows[0].id as string;
      const keys = (
        await q("select position from public.live_mock_keys where edition_id = $1", [edition])
      ).rows;
      for (const key of keys) {
        await save(q, student.id, a, key.position, 1);
        await save(q, other.id, b, key.position, 0);
      }
      await q("select public.live_mock_submit($1, $2)", [student.id, a]);
      await q("select public.live_mock_submit($1, $2)", [other.id, b]);

      await q("savepoint anon");
      await q("set local role anon");
      const open = await q(
        "select id, title, opens_at, closes_at, questions, minutes from public.live_mock_editions where id = $1",
        [edition],
      );
      expect(open.rows).toHaveLength(1);
      await q("savepoint deny");
      await expect(
        q("select topic_prefix from public.live_mock_editions where id = $1", [edition]),
      ).rejects.toThrow(/permission denied/);
      await q("rollback to savepoint deny");
      await q("savepoint deny");
      await expect(q("select * from public.live_mock_entries")).rejects.toThrow(
        /permission denied/,
      );
      await q("rollback to savepoint deny");
      const before = (await q("select public.live_mock_public_top($1) as t", [slug])).rows[0].t;
      expect(before).toBeNull();
      await q("rollback to savepoint anon");

      await closeEdition(q, edition);
      await q("savepoint anon2");
      await q("set local role anon");
      const top = (await q("select public.live_mock_public_top($1) as t", [slug])).rows[0].t;
      expect(top.participants).toBe(2);
      expect(top.rows.map((r: { alias: string }) => r.alias)).toEqual(["Rita", "Pau"]);
      expect(top.rows[0].place).toBe(1);
      expect(JSON.stringify(top)).not.toMatch(/user_id|Explicació/);
      expect(JSON.stringify(top)).not.toContain(student.id);
      await q("rollback to savepoint anon2");
    });
  });
});
