import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type pg from "pg";
import { as, cleanup, connect, createUser } from "./helpers";

type Forecast = Record<string, number>;

describe("previsión de ingresos del panel (admin_revenue_forecast)", () => {
  let client: pg.Client;
  const ids: string[] = [];
  let admin: string;

  const forecast = () =>
    as(client, { uid: admin }, async (q) => {
      const { rows } = await q("select public.admin_revenue_forecast() as f");
      return rows[0].f as Forecast;
    });

  beforeAll(async () => {
    client = await connect();
    admin = (await createUser(client, { role: "admin" })).id;
    ids.push(admin);
  });
  afterAll(async () => {
    await client.query("delete from public.orders where user_id = any($1::uuid[])", [ids]);
    await cleanup(client, ids);
    await client.end();
  });

  it("solo lo ve un administrador", async () => {
    const student = (await createUser(client)).id;
    ids.push(student);
    await expect(
      as(client, { uid: student }, (q) => q("select public.admin_revenue_forecast()")),
    ).rejects.toThrow(/Solo administradores/);
    await expect(
      as(client, "anon", (q) => q("select public.admin_revenue_forecast()")),
    ).rejects.toThrow();
  });

  it("cuenta renovaciones a precio de lista, bajas, packs y posibles pagadores", async () => {
    const before = await forecast();
    expect(before.price_month_cents).toBeGreaterThan(0);

    const users: string[] = [];
    for (let i = 0; i < 4; i++) users.push((await createUser(client)).id);
    const [payer, leaving, free, gifted] = users;
    ids.push(payer, leaving, free, gifted);
    const { rows: price } = await client.query(
      `select pp.id, pp.product_id, pp.amount_cents from public.product_prices pp
         join public.products p on p.id = pp.product_id
        where p.type = 'subscription' and pp.billing_interval = 'month' and pp.active limit 1`,
    );
    const [{ id: priceId, product_id: productId, amount_cents: amount }] = price;
    await client.query(
      `insert into public.subscriptions
         (user_id, product_id, price_id, status, provider, current_period_end, cancel_at_period_end)
       values ($1, $4, $5, 'active', 'stripe', now() + interval '10 days', false),
              ($2, $4, $5, 'active', 'stripe', now() + interval '5 days', true),
              ($3, $4, null, 'active', 'none', now() + interval '7 days', false)`,
      [payer, leaving, gifted, productId, priceId],
    );
    // Todos practican: el de pago cuenta en la tasa histórica, el libre es posible pagador.
    for (const u of [payer, leaving, free, gifted]) {
      await client.query(
        `insert into public.practice_sessions (user_id, mode, item_type, item_count)
         values ($1, 'psycho', 'series', 1)`,
        [u],
      );
    }
    await client.query(
      `insert into public.orders (user_id, status, total_cents, provider, paid_at) values
         ($1, 'paid', 999, 'stripe', now()), ($1, 'paid', 5000, 'stripe_test', now())`,
      [free],
    );
    // Las cuentas de administración no cuentan.
    await client.query(
      `insert into public.practice_sessions (user_id, mode, item_type, item_count)
       values ($1, 'psycho', 'series', 1)`,
      [admin],
    );

    const after = await forecast();
    const d = (k: string) => after[k] - before[k];
    expect(d("renew_count")).toBe(1);
    expect(d("renew_cents")).toBe(amount);
    expect(d("canceling_count")).toBe(1);
    expect(d("canceling_cents")).toBe(amount);
    expect(d("pack_cents_30d")).toBe(999);
    expect(d("free_active")).toBe(1);
    expect(d("gifts_expiring")).toBe(1);
    expect(d("practiced_ever")).toBe(4);
    expect(d("paid_ever")).toBe(2);
  });
});
