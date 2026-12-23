import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { as, cleanup, connect, createUser } from "./helpers";

type Win = Record<string, number>;
type Overview = {
  days: number;
  current: Win;
  previous: Win;
  premium_paid_active: number;
  premium_gift_active: number;
  mrr_cents: number;
};

describe("resumen del panel con comparativa (admin_overview)", () => {
  let client: pg.Client;
  const ids: string[] = [];
  let student: string;
  let admin: string;

  const overview = (days: number) =>
    as(client, { uid: admin }, async (q) => {
      const { rows } = await q("select public.admin_overview($1) as o", [days]);
      return rows[0].o as Overview;
    });

  beforeAll(async () => {
    client = await connect();
    student = (await createUser(client)).id;
    admin = (await createUser(client, { role: "admin" })).id;
    ids.push(student, admin);
  });
  afterAll(async () => {
    await client.query("delete from public.orders where user_id = any($1::uuid[])", [ids]);
    await cleanup(client, ids);
    await client.end();
  });

  it("solo lo ve un administrador", async () => {
    await expect(
      as(client, { uid: student }, (q) => q("select public.admin_overview(7)")),
    ).rejects.toThrow(/Solo administradores/);
    await expect(as(client, "anon", (q) => q("select public.admin_overview(7)"))).rejects.toThrow();
  });

  it("separa el periodo actual del anterior y cuenta ventas y Premium", async () => {
    const before = await overview(7);
    expect(before.days).toBe(7);

    // Pack pagado hoy (actual) y otro hace 10 días (periodo anterior); uno de
    // prueba (stripe_test) y uno pendiente no cuentan.
    await client.query(
      `insert into public.orders (user_id, status, total_cents, provider, created_at, paid_at) values
         ($1, 'paid', 999, 'stripe', now(), now()),
         ($1, 'paid', 699, 'stripe', now() - interval '10 days', now() - interval '10 days'),
         ($1, 'paid', 5000, 'stripe_test', now(), now()),
         ($1, 'pending', 5000, 'stripe', now(), null)`,
      [student],
    );
    const { rows: price } = await client.query(
      `select pp.id, pp.product_id, pp.amount_cents from public.product_prices pp
         join public.products p on p.id = pp.product_id
        where p.type = 'subscription' and pp.billing_interval = 'month' limit 1`,
    );
    expect(price).toHaveLength(1);
    await client.query(
      `insert into public.subscriptions (user_id, product_id, price_id, status, provider, current_period_end)
       values ($1, $2, $3, 'active', 'stripe', now() + interval '20 days'),
              ($1, $2, null, 'active', 'none', now() + interval '20 days')`,
      [student, price[0].product_id, price[0].id],
    );

    const after = await overview(7);
    const d = (w: "current" | "previous", k: string) => after[w][k] - before[w][k];
    expect(d("current", "pack_sales")).toBe(1);
    expect(d("current", "pack_revenue_cents")).toBe(999);
    expect(d("previous", "pack_sales")).toBe(1);
    expect(d("previous", "pack_revenue_cents")).toBe(699);
    expect(d("current", "new_premium")).toBe(1);
    expect(d("current", "new_premium_cents")).toBe(price[0].amount_cents);
    expect(after.premium_paid_active - before.premium_paid_active).toBe(1);
    expect(after.premium_gift_active - before.premium_gift_active).toBe(1);
    expect(after.mrr_cents - before.mrr_cents).toBe(price[0].amount_cents);
    // Las dos cuentas de la prueba se crearon hoy
    expect(after.current.signups).toBeGreaterThanOrEqual(2);
  });

  it("limita el periodo a 1–90 días", async () => {
    expect((await overview(500)).days).toBe(90);
    expect((await overview(0)).days).toBe(1);
  });

  it("ordena a los alumnos por uso y por última vez, sin administradores", async () => {
    const busy = (await createUser(client)).id;
    const quiet = (await createUser(client)).id;
    ids.push(busy, quiet);
    await client.query(
      `insert into public.user_presence_daily (user_id, day, seconds, last_seen) values
         ($1, (now() at time zone 'Europe/Madrid')::date, 86000, now() - interval '2 hours'),
         ($2, (now() at time zone 'Europe/Madrid')::date, 60, now() - interval '1 minute'),
         ($3, (now() at time zone 'Europe/Madrid')::date, 86400, now())`,
      [busy, quiet, admin],
    );
    type U = { id: string; seconds: number; email: string };
    const r = await as(client, { uid: admin }, async (q) => {
      const { rows } = await q("select public.admin_user_ranking(7, 50) as r");
      return rows[0].r as { days: number; top: U[]; recent: U[] };
    });
    const topIds = r.top.map((u) => u.id);
    const recentIds = r.recent.map((u) => u.id);
    expect(topIds.indexOf(busy)).toBeLessThan(topIds.indexOf(quiet));
    expect(recentIds.indexOf(quiet)).toBeLessThan(recentIds.indexOf(busy));
    expect(topIds).not.toContain(admin);
    expect(recentIds).not.toContain(admin);
    expect(r.top.find((u) => u.id === busy)?.seconds).toBe(86000);
    await expect(
      as(client, { uid: student }, (q) => q("select public.admin_user_ranking(7, 10)")),
    ).rejects.toThrow(/Solo administradores/);
  });
  it("los Premium nuevos cuentan lo cobrado en el primer pago, no el precio de lista (ADR-113)", async () => {
    const { rows: price } = await client.query(
      `select pp.id, pp.product_id, pp.amount_cents from public.product_prices pp
         join public.products p on p.id = pp.product_id
        where p.type = 'subscription' and pp.billing_interval = 'month' limit 1`,
    );
    const before = await overview(7);
    const ref = `sub_half_${Date.now()}`;
    await client.query(
      `insert into public.subscriptions (user_id, product_id, price_id, status, provider, provider_ref, current_period_end)
       values ($1, $2, $3, 'active', 'stripe', $4, now() + interval '30 days')`,
      [student, price[0].product_id, price[0].id, ref],
    );
    // Solo el servidor (service_role) puede guardarlo, y solo la primera vez.
    await expect(
      as(client, { uid: student }, (q) =>
        q("select public.billing_set_first_amount($1, 1)", [ref]),
      ),
    ).rejects.toThrow();
    const stored = await as(client, "service", async (q) => {
      await q("select public.billing_set_first_amount($1, 650)", [ref]);
      await q("select public.billing_set_first_amount($1, 9999)", [ref]);
      const { rows } = await q(
        "select first_amount_cents from public.subscriptions where provider_ref = $1",
        [ref],
      );
      return rows[0].first_amount_cents as number;
    });
    expect(stored).toBe(650);
    await client.query(
      "update public.subscriptions set first_amount_cents = 650 where provider_ref = $1",
      [ref],
    );
    const after = await overview(7);
    expect(after.current.new_premium - before.current.new_premium).toBe(1);
    expect(after.current.new_premium_cents - before.current.new_premium_cents).toBe(650);
  });
});
