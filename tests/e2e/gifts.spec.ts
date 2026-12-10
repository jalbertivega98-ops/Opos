import { expect, test } from "@playwright/test";
import pg from "pg";
import Stripe from "stripe";
import { confirmEmail, newEmail, signOut, signUp } from "./helpers";

/**
 * Tarjetas regalo (ADR-081): pago firmado como Stripe → código en «Mis regalos»
 * → tarjeta imprimible y correo → otra persona lo canjea y tiene Premium.
 */
const SECRET = process.env.STRIPE_WEBHOOK_SECRET ?? "whsec_e2e_local";
const DB_URL = process.env.LOCAL_DB_URL ?? "postgres://postgres@127.0.0.1:54322/academia";
const stripe = new Stripe("sk_test_e2e_dummy");

async function db<T>(fn: (c: pg.Client) => Promise<T>) {
  const c = new pg.Client({ connectionString: DB_URL });
  await c.connect();
  try {
    return await fn(c);
  } finally {
    await c.end();
  }
}

test.describe("Tarjetas regalo", () => {
  test("se compra, se personaliza, se imprime y otra persona la canjea", async ({
    page,
    request,
  }) => {
    test.slow();
    const stamp = Date.now();
    const giftSlug = `test-e2e-regalo-${stamp}`;
    const premiumSlug = `test-e2e-premium-regalo-${stamp}`;

    // Página pública
    await page.goto("/regalo");
    await expect(page.getByRole("heading", { level: 1 })).toContainText("Regala Premium");

    const buyer = newEmail("regala");
    await signUp(page, buyer);
    await confirmEmail(page, buyer);

    const { userId, productId, priceId, premiumId } = await db(async (c) => {
      const u = await c.query("select id from auth.users where email = $1", [buyer]);
      const exam = await c.query(
        "select id from public.exam_bodies where slug = 'mossos-esquadra'",
      );
      const g = await c.query(
        `insert into public.products (slug, type, status, title, config, included_in_premium)
         values ($1, 'bundle', 'published', 'Regalo E2E', '{"gift":{"months":3}}', false) returning id`,
        [giftSlug],
      );
      const pr = await c.query(
        `insert into public.product_prices (product_id, amount_cents) values ($1, 2499) returning id`,
        [g.rows[0].id],
      );
      const prem = await c.query(
        `insert into public.products (slug, type, status, title, exam_body_id, included_in_premium)
         values ($1, 'subscription', 'published', 'Premium · Mossos (E2E regalo)', $2, false) returning id`,
        [premiumSlug, exam.rows[0].id],
      );
      return {
        userId: u.rows[0].id,
        productId: g.rows[0].id,
        priceId: pr.rows[0].id,
        premiumId: prem.rows[0].id as string,
      };
    });

    try {
      const payload = JSON.stringify({
        id: `evt_e2e_gift_${stamp}`,
        object: "event",
        type: "checkout.session.completed",
        livemode: false,
        data: {
          object: {
            id: "cs_test_e2e_gift",
            object: "checkout.session",
            mode: "payment",
            payment_status: "paid",
            payment_intent: `pi_e2e_gift_${stamp}`,
            amount_total: 2499,
            currency: "eur",
            livemode: false,
            metadata: { user_id: userId, product_id: productId, price_id: priceId },
          },
        },
      });
      const res = await request.post("/api/stripe/webhook", {
        data: payload,
        headers: {
          "content-type": "application/json",
          "stripe-signature": stripe.webhooks.generateTestHeaderString({ payload, secret: SECRET }),
        },
      });
      expect((await res.json()).result).toBe("paid");

      // Mis regalos: código, personalización, correo y tarjeta
      await page.goto("/app/regalos");
      const code = (await page.getByTestId("gift-code").first().innerText()).trim();
      expect(code).toMatch(/^OPOS-[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$/);
      const form = page.getByTestId("gift-personalize");
      await form.getByLabel("Para").fill("Laura");
      await form.getByLabel("De", { exact: true }).fill("Marta");
      await form.getByRole("button", { name: "Guardar" }).click();
      await expect(form.getByRole("status")).toHaveText("Guardado.");
      await page.reload();
      const mail = await page.getByTestId("gift-email").getAttribute("href");
      expect(decodeURIComponent(mail ?? "")).toContain(code);
      expect(decodeURIComponent(mail ?? "")).toContain("Hola Laura");

      await page.getByTestId("gift-print").click();
      const card = page.getByTestId("gift-printable");
      await expect(card).toContainText(code);
      await expect(card).toContainText("Laura");

      // Quien paga no recibe acceso
      const grants = await db((c) =>
        c.query("select count(*)::int as n from public.access_grants where user_id = $1", [userId]),
      );
      expect(grants.rows[0].n).toBe(0);

      // Otra persona lo canjea desde el enlace corto
      await signOut(page);
      const friend = newEmail("recibe");
      await signUp(page, friend);
      await confirmEmail(page, friend);
      await page.goto(`/canjear?codigo=${code.toLowerCase()}`);
      await expect(page.getByLabel("Código regalo")).toHaveValue(code);
      await page.getByLabel("Tu oposición").selectOption(premiumId);
      await page.getByRole("button", { name: "Activar Premium" }).click();
      await expect(page.getByTestId("gift-redeemed")).toContainText("Tienes Premium hasta");

      // Segundo intento con el mismo código: ya usado
      await page.goto(`/app/canjear?codigo=${code}`);
      await page.getByLabel("Tu oposición").selectOption(premiumId);
      await page.getByRole("button", { name: "Activar Premium" }).click();
      await expect(page.getByTestId("gift-redeem-error")).toContainText("ya se ha usado");
    } finally {
      await db(async (c) => {
        await c.query(
          "delete from public.subscriptions where product_id in (select id from public.products where slug = $1)",
          [premiumSlug],
        );
        await c.query("delete from public.gift_codes where gift_product_id = $1", [productId]);
        await c.query("delete from public.orders where user_id = $1", [userId]);
        await c.query("delete from public.products where slug in ($1, $2)", [
          giftSlug,
          premiumSlug,
        ]);
      });
    }
  });
});
