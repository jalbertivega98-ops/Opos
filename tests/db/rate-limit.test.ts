import { createHash, randomUUID } from "node:crypto";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { as, cleanup, connect, createUser } from "./helpers";

function bucket(): string {
  return createHash("sha256").update(randomUUID()).digest("hex");
}

type Verdict = { ok: boolean; remaining: number; retry_after_seconds: number };

describe("límite de intentos compartido (rate_limit_buckets, ADR-091)", () => {
  let client: pg.Client;
  let student: { id: string };
  const ids: string[] = [];
  const buckets: string[] = [];

  beforeAll(async () => {
    client = await connect();
    student = await createUser(client);
    ids.push(student.id);
  });

  afterAll(async () => {
    if (buckets.length) {
      await client.query("delete from public.rate_limit_buckets where bucket = any($1::text[])", [
        buckets,
      ]);
    }
    await cleanup(client, ids);
    await client.end();
  });

  function track(): string {
    const id = bucket();
    buckets.push(id);
    return id;
  }

  async function consume(id: string, limit: number, windowMs = 60_000): Promise<Verdict> {
    const { rows } = await client.query("select public.consume_rate_limit($1, $2, $3) as result", [
      id,
      limit,
      windowMs,
    ]);
    return rows[0].result as Verdict;
  }

  it("cuenta la ventana, no apunta el intento rechazado y separa cubos", async () => {
    const a = track();
    const b = track();
    expect(await consume(a, 2)).toEqual({ ok: true, remaining: 1, retry_after_seconds: 0 });
    expect(await consume(a, 2)).toEqual({ ok: true, remaining: 0, retry_after_seconds: 0 });
    const blocked = await consume(a, 2);
    expect(blocked.ok).toBe(false);
    expect(blocked.remaining).toBe(0);
    expect(blocked.retry_after_seconds).toBeGreaterThan(0);
    expect(blocked.retry_after_seconds).toBeLessThanOrEqual(60);
    expect(await consume(b, 2)).toMatchObject({ ok: true, remaining: 1 });

    const { rows } = await client.query(
      "select bucket, cardinality(hits)::int as n from public.rate_limit_buckets where bucket = any($1::text[])",
      [[a, b]],
    );
    const byBucket = new Map(rows.map((row) => [row.bucket, row.n]));
    expect(byBucket.get(a)).toBe(2);
    expect(byBucket.get(b)).toBe(1);
  });

  it("no cuenta golpes anteriores a la ventana", async () => {
    const id = track();
    await client.query(
      `insert into public.rate_limit_buckets (bucket, hits, window_ms, updated_at)
       values ($1, array[now() - interval '2 hours'], 60000, now())`,
      [id],
    );
    expect(await consume(id, 10)).toEqual({ ok: true, remaining: 9, retry_after_seconds: 0 });
    const { rows } = await client.query(
      "select cardinality(hits)::int as n from public.rate_limit_buckets where bucket = $1",
      [id],
    );
    expect(rows[0].n).toBe(1);
  });

  it("varios clientes a la vez no superan el tope", async () => {
    const id = track();
    const limit = 5;
    const callers = await Promise.all(Array.from({ length: 12 }, () => connect()));
    try {
      const results = await Promise.all(
        callers.map((caller) =>
          caller.query("select public.consume_rate_limit($1, $2, $3) as result", [
            id,
            limit,
            60_000,
          ]),
        ),
      );
      const allowed = results.filter((result) => (result.rows[0].result as Verdict).ok);
      expect(allowed).toHaveLength(limit);
      const { rows } = await client.query(
        "select cardinality(hits)::int as n from public.rate_limit_buckets where bucket = $1",
        [id],
      );
      expect(rows[0].n).toBe(limit);
    } finally {
      await Promise.all(callers.map((caller) => caller.end()));
    }
  });

  it("borra cubos caducados y no admite una IP en claro", async () => {
    const stale = track();
    const fresh = track();
    await client.query(
      `insert into public.rate_limit_buckets (bucket, hits, window_ms, updated_at)
       values ($1, '{}', 60000, now() - interval '1 day')`,
      [stale],
    );
    expect((await consume(fresh, 4)).ok).toBe(true);
    const { rows } = await client.query(
      "select bucket from public.rate_limit_buckets where bucket = any($1::text[])",
      [[stale, fresh]],
    );
    expect(rows.map((row) => row.bucket)).toEqual([fresh]);
    await expect(
      client.query(
        "insert into public.rate_limit_buckets (bucket, hits, window_ms) values ('203.0.113.4', '{}', 60000)",
      ),
    ).rejects.toThrow(/check constraint|no válido/i);
    await expect(
      client.query("select public.consume_rate_limit('203.0.113.4', 10, 60000)"),
    ).rejects.toThrow(/no válido/);
    await expect(
      client.query("select public.consume_rate_limit($1, 0, 60000)", [fresh]),
    ).rejects.toThrow(/no válido/);
    await expect(
      client.query("select public.consume_rate_limit($1, 10, 500)", [fresh]),
    ).rejects.toThrow(/no válid/);
  });

  it("anon, authenticated y service_role no leen la tabla; solo service_role ejecuta la función", async () => {
    const id = track();
    await consume(id, 3);

    await expect(
      as(client, "anon", (q) => q("select * from public.rate_limit_buckets")),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, { uid: student.id }, (q) => q("select * from public.rate_limit_buckets")),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, "service", (q) => q("select * from public.rate_limit_buckets")),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, "anon", (q) => q("select public.consume_rate_limit($1, 3, 60000)", [id])),
    ).rejects.toThrow(/permission denied/);
    await expect(
      as(client, { uid: student.id }, (q) =>
        q("select public.consume_rate_limit($1, 3, 60000)", [id]),
      ),
    ).rejects.toThrow(/permission denied/);

    // La llamada anterior ya dejó un golpe: service_role ve el mismo cubo.
    const verdict = await as(client, "service", async (q) => {
      const { rows } = await q("select public.consume_rate_limit($1, 3, 60000) as result", [id]);
      return rows[0].result as Verdict;
    });
    expect(verdict).toEqual({ ok: true, remaining: 1, retry_after_seconds: 0 });
  });

  it("aunque se conceda SELECT, RLS no devuelve filas al cliente", async () => {
    const id = track();
    await consume(id, 2);
    await client.query("begin");
    try {
      await client.query("grant select on public.rate_limit_buckets to anon, authenticated");
      await client.query("set local role anon");
      expect((await client.query("select * from public.rate_limit_buckets")).rows).toEqual([]);
      await client.query("set local role authenticated");
      await client.query("select set_config('request.jwt.claims', $1, true)", [
        JSON.stringify({ sub: student.id, role: "authenticated" }),
      ]);
      expect((await client.query("select * from public.rate_limit_buckets")).rows).toEqual([]);
    } finally {
      await client.query("rollback");
    }
  });
});
