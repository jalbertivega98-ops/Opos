import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { cleanup, connect, createUser } from "./helpers";

// ADR-081: tarjetas regalo de Premium (pago → código → canje).
let client: pg.Client;
let buyer: { id: string }, friend: { id: string }, other: { id: string };

type Q = (s: string, p?: unknown[]) => Promise<pg.QueryResult>;

/** Todo dentro de una transacción que se deshace; `as` cambia de rol dentro. */
async function tx<T>(
  fn: (q: Q, as: (who: string | "service" | null) => Promise<void>) => Promise<T>,
) {
  await client.query("begin");
  const q: Q = (s, p) => client.query(s, p as unknown[]);
  const as = async (who: string | "service" | null) => {
    await client.query("reset role");
    if (who === null) return;
    if (who === "service") {
      await client.query("set local role service_role");
      await client.query(
        `select set_config('request.jwt.claims', '{"role":"service_role"}', true)`,
      );
      return;
    }
    await client.query("set local role authenticated");
    await client.query("select set_config('request.jwt.claims', $1, true)", [
      JSON.stringify({ sub: who, role: "authenticated" }),
    ]);
  };
  try {
    return await fn(q, as);
  } finally {
    await client.query("rollback");
  }
}

async function setup(q: Q) {
  const { rows: org } = await q(
    `insert into public.organizations (slug, name, scope) values ('org-gift-test', 'Org', 'estatal') returning id`,
  );
  const { rows: ex } = await q(
    `insert into public.exam_bodies (slug, organization_id, name, category, availability, is_published)
     values ('gift-test-opo', $1, 'Oposición regalo', 'otros', 'available', true) returning id`,
    [org[0].id],
  );
  const { rows: prem } = await q(
    `insert into public.products (slug, type, status, title, exam_body_id, included_in_premium)
     values ('gift-test-premium', 'subscription', 'published', 'Premium prueba', $1, false) returning id`,
    [ex[0].id],
  );
  const { rows: pack } = await q(
    `insert into public.products (slug, type, status, title, exam_body_id, included_in_premium)
     values ('gift-test-pack', 'question_pack', 'published', 'Pack de temas', $1, true) returning id`,
    [ex[0].id],
  );
  const { rows: gift } = await q(
    `insert into public.products (slug, type, status, title, included_in_premium, config)
     values ('gift-test-3m', 'bundle', 'published', 'Regalo 3 meses', false, '{"gift":{"months":3}}')
     returning id`,
  );
  return { premium: prem[0].id as string, pack: pack[0].id as string, gift: gift[0].id as string };
}

/** La consulta debe fallar sin abortar la transacción (savepoint). */
async function fails(q: Q, sql: string, params: unknown[], re: RegExp) {
  await q("savepoint f");
  await expect(q(sql, params)).rejects.toThrow(re);
  await q("rollback to savepoint f");
}

const pay = (q: Q, user: string, product: string, ref: string) =>
  q(`select public.billing_record_payment($1, $2, null, $3, 2499, 'eur', 'stripe_test') as id`, [
    user,
    product,
    ref,
  ]);

beforeAll(async () => {
  client = await connect();
  buyer = await createUser(client);
  friend = await createUser(client);
  other = await createUser(client);
});
afterAll(async () => {
  await cleanup(client, [buyer.id, friend.id, other.id]);
  await client.end();
});

describe("tarjetas regalo (ADR-081)", () => {
  it("pagar un regalo crea un código (sin acceso para quien paga) y es idempotente", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      const first = (await pay(q, buyer.id, p.gift, "pi_gift_1")).rows[0].id;
      expect((await pay(q, buyer.id, p.gift, "pi_gift_1")).rows[0].id).toBe(first);
      const { rows } = await q(
        "select code, months, status from public.gift_codes where order_id = $1",
        [first],
      );
      expect(rows).toHaveLength(1);
      expect(rows[0].code).toMatch(/^OPOS-[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$/);
      expect(rows[0]).toMatchObject({ months: 3, status: "active" });
      const { rows: grants } = await q(
        "select count(*)::int as n from public.access_grants where order_id = $1",
        [first],
      );
      expect(grants[0].n).toBe(0);
    });
  });

  it("solo el comprador ve su código; nadie lo escribe a mano", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      await pay(q, buyer.id, p.gift, "pi_gift_2");
      await as(buyer.id);
      expect((await q("select count(*)::int as n from public.gift_codes")).rows[0].n).toBe(1);
      await fails(q, "update public.gift_codes set months = 24", [], /permission denied/);
      await as(other.id);
      expect((await q("select count(*)::int as n from public.gift_codes")).rows[0].n).toBe(0);
    });
  });

  it("canjear da Premium N meses de la oposición elegida y el código no vale dos veces", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      const order = (await pay(q, buyer.id, p.gift, "pi_gift_3")).rows[0].id;
      const code = (await q("select code from public.gift_codes where order_id = $1", [order]))
        .rows[0].code as string;

      await as(buyer.id);
      await q(
        "select public.gift_personalize(id, 'Laura', 'Marta', '¡Ánimo!') from public.gift_codes",
      );

      await as(friend.id);
      // en minúsculas y sin guiones también vale
      const loose = code.toLowerCase().replace(/-/g, " ");
      const { rows } = await q("select public.redeem_gift_code($1, $2) as ends", [
        loose,
        p.premium,
      ]);
      const ends = new Date(rows[0].ends).getTime();
      expect(ends).toBeGreaterThan(Date.now() + 85 * 864e5);
      expect(ends).toBeLessThan(Date.now() + 95 * 864e5);
      // quien lo canjea lo ve
      expect((await q("select status from public.gift_codes")).rows[0].status).toBe("redeemed");

      await as(null);
      const ok = await q("select public.has_product_access($1, $2) as ok", [p.pack, friend.id]);
      expect(ok.rows[0].ok).toBe(true);

      await as(other.id);
      await fails(q, "select public.redeem_gift_code($1, $2)", [code, p.premium], /gift_used/);
    });
  });

  it("códigos inventados, caducados o para un producto que no es Premium se rechazan", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      const order = (await pay(q, buyer.id, p.gift, "pi_gift_4")).rows[0].id;
      await as(null);
      const code = (await q("select code from public.gift_codes where order_id = $1", [order]))
        .rows[0].code as string;

      await as(friend.id);
      await fails(
        q,
        "select public.redeem_gift_code('OPOS-AAAA-BBBB-CCCC', $1)",
        [p.premium],
        /gift_not_found/,
      );
      await fails(q, "select public.redeem_gift_code($1, $2)", [code, p.pack], /gift_product/);
      await as(null);
      await q(
        "update public.gift_codes set expires_at = now() - interval '1 day' where order_id = $1",
        [order],
      );
      await as(friend.id);
      await fails(q, "select public.redeem_gift_code($1, $2)", [code, p.premium], /gift_expired/);
    });
  });

  it("el reembolso anula el código y termina el Premium ya canjeado", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      const order = (await pay(q, buyer.id, p.gift, "pi_gift_5")).rows[0].id;
      await as(null);
      const code = (await q("select code from public.gift_codes where order_id = $1", [order]))
        .rows[0].code as string;
      await as(friend.id);
      await q("select public.redeem_gift_code($1, $2)", [code, p.premium]);
      await as("service");
      expect((await q("select public.billing_refund_payment('pi_gift_5') as r")).rows[0].r).toBe(
        true,
      );
      await as(null);
      expect(
        (await q("select status from public.gift_codes where order_id = $1", [order])).rows[0]
          .status,
      ).toBe("void");
      const ok = await q("select public.has_product_access($1, $2) as ok", [p.pack, friend.id]);
      expect(ok.rows[0].ok).toBe(false);
    });
  });

  it("si ya tiene un Premium regalado de esa oposición, el regalo lo alarga", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      const o1 = (await pay(q, buyer.id, p.gift, "pi_gift_6")).rows[0].id;
      const o2 = (await pay(q, buyer.id, p.gift, "pi_gift_7")).rows[0].id;
      await as(null);
      const c = async (o: string) =>
        (await q("select code from public.gift_codes where order_id = $1", [o])).rows[0]
          .code as string;
      const [c1, c2] = [await c(o1), await c(o2)];
      await as(friend.id);
      await q("select public.redeem_gift_code($1, $2)", [c1, p.premium]);
      const ends = new Date(
        (await q("select public.redeem_gift_code($1, $2) as e", [c2, p.premium])).rows[0].e,
      ).getTime();
      expect(ends).toBeGreaterThan(Date.now() + 175 * 864e5);
      await as(null);
      const { rows } = await q(
        "select count(*)::int as n from public.subscriptions where user_id = $1 and product_id = $2",
        [friend.id, p.premium],
      );
      expect(rows[0].n).toBe(1);
    });
  });

  it("anónimos no canjean ni personalizan", async () => {
    await tx(async (q) => {
      await q("set local role anon");
      await fails(
        q,
        "select public.redeem_gift_code('OPOS-AAAA-BBBB-CCCC', gen_random_uuid())",
        [],
        /permission denied/,
      );
    });
  });
});

describe("correo del regalo (ADR-081)", () => {
  it("solo quien lo compra lo reserva, y como mucho 3 veces", async () => {
    await tx(async (q, as) => {
      const p = await setup(q);
      await as("service");
      const order = (await pay(q, buyer.id, p.gift, "pi_gift_mail")).rows[0].id;
      await as(null);
      const id = (await q("select id from public.gift_codes where order_id = $1", [order])).rows[0]
        .id as string;
      await as(other.id);
      await fails(q, "select * from public.gift_reserve_email($1)", [id], /gift_email_limit/);
      await as(buyer.id);
      for (let i = 0; i < 3; i++) {
        const { rows } = await q("select * from public.gift_reserve_email($1)", [id]);
        expect(rows[0].months).toBe(3);
      }
      await fails(q, "select * from public.gift_reserve_email($1)", [id], /gift_email_limit/);
    });
  });
});
