import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { cleanup, connect, createUser } from "./helpers";

let client: pg.Client;
let student: { id: string }, owner: { id: string };

type Q = (s: string, p?: unknown[]) => Promise<pg.QueryResult>;

async function tx<T>(fn: (q: Q) => Promise<T>) {
  await client.query("begin");
  try {
    return await fn((s, p) => client.query(s, p as unknown[]));
  } finally {
    await client.query("rollback");
  }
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
  for (const to of ["needs_review", "approved", "published"])
    await q("update public.questions set status = $2::public.content_status where id = $1", [
      id,
      to,
    ]);
  await q("select set_config('request.jwt.claims', '', true)");
  return id;
}

beforeAll(async () => {
  client = await connect();
  student = await createUser(client);
  owner = await createUser(client, { role: "owner" });
});
afterAll(async () => {
  await cleanup(client, [student.id, owner.id]);
  await client.end();
});

describe("tramos disjuntos de simulacro (bank_slice)", () => {
  it("con cupos, cada tramo saca preguntas distintas del mismo tema", async () => {
    await tx(async (q) => {
      const prefix = `test-slice-${Math.random().toString(36).slice(2, 8)}`;
      const { rows: topics } = await q(
        "insert into public.topics (slug, title) values ($1, 'Tema') returning id",
        [`${prefix}-t`],
      );
      for (let i = 0; i < 8; i++) await published(q, topics[0].id, `${prefix} ${i}`);

      const ids: string[] = [];
      for (const index of [0, 1]) {
        const { rows } = await q(
          `insert into public.products (slug, type, status, title, included_in_premium, config)
           values ($1, 'mock_exam', 'published', 'Simulacre', false,
                   jsonb_build_object(
                     'questions', 3, 'minutes', 20, 'penalty', 0.25,
                     'pass_mark', 4, 'max_mark', 10, 'topic_prefix', $2::text,
                     'locale', 'ca',
                     'quotas', jsonb_build_array(jsonb_build_object('topic_prefix', $2::text, 'questions', 3)),
                     'bank_slice', jsonb_build_object('index', $3::int, 'of', 2)))
           returning id`,
          [`${prefix}-sim-${index}`, `${prefix}-`, index],
        );
        ids.push(rows[0].id);
        await q(
          "insert into public.access_grants (user_id, product_id, source) values ($1, $2, 'admin')",
          [student.id, rows[0].id],
        );
      }

      const pools: Set<string>[] = [];
      for (const pid of ids) {
        expect((await q("select public.mock_quotas_ready($1) as ok", [pid])).rows[0].ok).toBe(true);
        const aid = (await q("select public.mock_start($1, $2) as id", [student.id, pid])).rows[0]
          .id;
        const items = (
          await q("select question_id from public.mock_attempt_items where attempt_id = $1", [aid])
        ).rows.map((r) => r.question_id as string);
        expect(items).toHaveLength(3);
        pools.push(new Set(items));
      }
      const overlap = [...pools[0]].filter((id) => pools[1].has(id));
      expect(overlap).toEqual([]);
    });
  });
});
