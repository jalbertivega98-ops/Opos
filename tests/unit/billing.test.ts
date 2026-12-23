import { describe, expect, it, vi } from "vitest";
import Stripe from "stripe";
import {
  billingConfig,
  buildCheckoutParams,
  FIRST_MONTH_COUPON_ID,
  firstMonthCents,
  firstMonthEligible,
  firstMonthOfferActive,
  handleStripeEvent,
  mapSubscriptionStatus,
  type BillingDeps,
  type BillingStore,
} from "@/lib/billing/core";
import { checkoutSchema } from "@/lib/billing/schema";

const USER = "11111111-1111-4111-8111-111111111111";
const PRODUCT = "22222222-2222-4222-8222-222222222222";
const PRICE = "33333333-3333-4333-8333-333333333333";
const meta = { user_id: USER, product_id: PRODUCT, price_id: PRICE };

function memoryStore() {
  const seen = new Set<string>();
  const store = {
    eventSeen: vi.fn(async (id: string) => seen.has(id)),
    markEvent: vi.fn(async (e: { id: string }) => void seen.add(e.id)),
    recordPayment: vi.fn(async () => {}),
    refundPayment: vi.fn(async () => {}),
    syncSubscription: vi.fn(async () => {}),
    setFirstAmount: vi.fn(async () => {}),
  } satisfies BillingStore;
  return store;
}

function deps(store: BillingStore, sub?: Partial<Stripe.Subscription>): BillingDeps {
  return {
    store,
    retrieveSubscription: vi.fn(
      async (id: string) =>
        ({
          id,
          status: "active",
          livemode: false,
          cancel_at_period_end: false,
          metadata: meta,
          items: { data: [{ current_period_end: 1_900_000_000 }] },
          ...sub,
        }) as unknown as Stripe.Subscription,
    ),
  };
}

const event = (type: string, object: object, id = `evt_${Math.random()}`) =>
  ({ id, type, livemode: false, data: { object } }) as unknown as Stripe.Event;

describe("configuración de cobros", () => {
  it("sin clave, los pagos están desactivados", () => {
    expect(billingConfig({})).toEqual({ enabled: false, reason: "missing-key" });
  });
  it("una clave de pruebas activa el modo test", () => {
    const c = billingConfig({ STRIPE_SECRET_KEY: "sk_test_abc", STRIPE_WEBHOOK_SECRET: "whsec_x" });
    expect(c).toMatchObject({ enabled: true, provider: "stripe_test", webhookSecret: "whsec_x" });
  });
  it("una clave real NO cobra sin autorización expresa (STRIPE_LIVE_ENABLED)", () => {
    expect(billingConfig({ STRIPE_SECRET_KEY: "sk_live_abc" })).toEqual({
      enabled: false,
      reason: "live-blocked",
    });
    expect(
      billingConfig({ STRIPE_SECRET_KEY: "sk_live_abc", STRIPE_LIVE_ENABLED: "true" }),
    ).toMatchObject({ enabled: true, provider: "stripe" });
  });
  it("rechaza claves que no son secretas de Stripe", () => {
    expect(billingConfig({ STRIPE_SECRET_KEY: "pk_test_abc" })).toMatchObject({ enabled: false });
  });
});

describe("estados de suscripción", () => {
  it("solo active/trialing dan acceso", () => {
    expect(mapSubscriptionStatus("active")).toBe("active");
    expect(mapSubscriptionStatus("trialing")).toBe("trialing");
    expect(mapSubscriptionStatus("unpaid")).toBe("past_due");
    expect(mapSubscriptionStatus("incomplete")).toBe("past_due");
    expect(mapSubscriptionStatus("incomplete_expired")).toBe("expired");
    expect(mapSubscriptionStatus("canceled")).toBe("canceled");
  });
});

describe("sesión de Checkout", () => {
  const base = {
    userId: USER,
    customerId: "cus_1",
    siteUrl: "https://oposaprueba.test/",
    cancelPath: "/oposiciones/mossos",
  };
  it("pago único: importe de la BD, metadatos y URLs internas", () => {
    const p = buildCheckoutParams({
      ...base,
      locale: "ca",
      product: {
        id: PRODUCT,
        slug: "pack",
        type: "bundle",
        title: "Pack",
        price: { id: PRICE, amount_cents: 4900, currency: "EUR", interval: null },
      },
    });
    expect(p.mode).toBe("payment");
    expect(p.managed_payments).toEqual({ enabled: false });
    expect(p.allow_promotion_codes).toBe(true);
    expect(p.line_items?.[0].price_data).toMatchObject({ currency: "eur", unit_amount: 4900 });
    expect(p.line_items?.[0].price_data?.recurring).toBeUndefined();
    expect(p.metadata).toEqual(meta);
    expect(p.payment_intent_data?.metadata).toEqual(meta);
    expect(p.success_url).toBe(
      "https://oposaprueba.test/ca/app/perfil?compra=ok&session_id={CHECKOUT_SESSION_ID}",
    );
    expect(p.cancel_url).toBe("https://oposaprueba.test/ca/oposiciones/mossos?compra=cancelada");
  });
  it("Premium: suscripción mensual con metadatos en la suscripción", () => {
    const p = buildCheckoutParams({
      ...base,
      locale: "es",
      product: {
        id: PRODUCT,
        slug: "premium",
        type: "subscription",
        title: "Premium",
        price: { id: PRICE, amount_cents: 1499, currency: "EUR", interval: "month" },
      },
    });
    expect(p.mode).toBe("subscription");
    expect(p.line_items?.[0].price_data?.recurring).toEqual({ interval: "month" });
    expect(p.subscription_data?.metadata).toEqual(meta);
    expect(p.cancel_url).toBe("https://oposaprueba.test/oposiciones/mossos?compra=cancelada");
  });
  it("oferta del primer mes (ADR-090): cupón aplicado y sin códigos promocionales", () => {
    const p = buildCheckoutParams({
      ...base,
      locale: "es",
      couponId: FIRST_MONTH_COUPON_ID,
      product: {
        id: PRODUCT,
        slug: "premium",
        type: "subscription",
        title: "Premium",
        price: { id: PRICE, amount_cents: 1299, currency: "EUR", interval: "month" },
      },
    });
    expect(p.discounts).toEqual([{ coupon: FIRST_MONTH_COUPON_ID }]);
    expect(p.allow_promotion_codes).toBeUndefined();
    // El importe de la línea sigue siendo el de la BD: Stripe descuenta el cupón.
    expect(p.line_items?.[0].price_data?.unit_amount).toBe(1299);
  });
  it("la oferta del primer mes es solo para el Premium mensual y la primera vez", () => {
    const now = new Date("2026-12-20T10:00:00Z");
    const sub = { type: "subscription", now } as const;
    expect(firstMonthEligible({ ...sub, interval: "month", hadPremium: false })).toBe(true);
    expect(firstMonthEligible({ ...sub, interval: "month", hadPremium: true })).toBe(false);
    expect(firstMonthEligible({ ...sub, interval: "year", hadPremium: false })).toBe(false);
    expect(firstMonthEligible({ type: "bundle", interval: null, hadPremium: false, now })).toBe(
      false,
    );
    expect(firstMonthCents(1299)).toBe(650);
  });
  it("la promo de Navidad termina el 25/12/2026 a las 23:59 de Madrid", () => {
    expect(firstMonthOfferActive(new Date("2026-12-25T22:59:00Z"))).toBe(true);
    expect(firstMonthOfferActive(new Date("2026-12-25T23:00:00Z"))).toBe(false);
    expect(
      firstMonthEligible({
        type: "subscription",
        interval: "month",
        hadPremium: false,
        now: new Date("2026-12-26T09:00:00Z"),
      }),
    ).toBe(false);
  });
  it("vuelve tras pagar a la página de la zona del alumno desde la que se compró", () => {
    const product = {
      id: PRODUCT,
      slug: "pack",
      type: "bundle" as const,
      title: "Pack",
      price: { id: PRICE, amount_cents: 999, currency: "EUR", interval: null },
    };
    const p = buildCheckoutParams({
      ...base,
      locale: "es",
      product,
      successPath: "/app/simulacros",
    });
    expect(p.success_url).toBe(
      "https://oposaprueba.test/app/simulacros?compra=ok&session_id={CHECKOUT_SESSION_ID}",
    );
    // desde una página pública (la ficha de la oposición) se vuelve al perfil
    const q = buildCheckoutParams({
      ...base,
      locale: "es",
      product,
      successPath: "/oposiciones/mossos",
    });
    expect(q.success_url).toBe(
      "https://oposaprueba.test/app/perfil?compra=ok&session_id={CHECKOUT_SESSION_ID}",
    );
  });
  it("no mezcla pago único con precio recurrente", () => {
    expect(() =>
      buildCheckoutParams({
        ...base,
        locale: "es",
        product: {
          id: PRODUCT,
          slug: "pack",
          type: "bundle",
          title: "Pack",
          price: { id: PRICE, amount_cents: 100, currency: "EUR", interval: "month" },
        },
      }),
    ).toThrow();
  });
  it("valida el formulario: consentimiento obligatorio y vuelta solo interna", () => {
    expect(checkoutSchema.safeParse({ slug: "premium" }).success).toBe(false);
    const ok = checkoutSchema.parse({ slug: "premium", consent: "on", back: "//evil.com" });
    expect(ok.back).toBe("/app/perfil");
    expect(ok.interval).toBeUndefined();
  });
  it("Premium: acepta pago mensual o anual y nada más (ADR-048)", () => {
    const base = { slug: "pn-premium", consent: "on" };
    expect(checkoutSchema.parse({ ...base, interval: "year" }).interval).toBe("year");
    expect(checkoutSchema.parse({ ...base, interval: "month" }).interval).toBe("month");
    expect(checkoutSchema.safeParse({ ...base, interval: "week" }).success).toBe(false);
  });
});

describe("avisos de Stripe (webhook)", () => {
  it("pago completado → pedido con su payment_intent; repetido no hace nada", async () => {
    const store = memoryStore();
    const e = event(
      "checkout.session.completed",
      {
        id: "cs_test_1",
        mode: "payment",
        payment_status: "paid",
        payment_intent: "pi_1",
        amount_total: 4900,
        currency: "eur",
        livemode: false,
        metadata: meta,
      },
      "evt_1",
    );
    expect(await handleStripeEvent(e, deps(store))).toBe("paid");
    expect(store.recordPayment).toHaveBeenCalledWith({
      userId: USER,
      productId: PRODUCT,
      priceId: PRICE,
      ref: "pi_1",
      amount: 4900,
      currency: "eur",
      provider: "stripe_test",
    });
    expect(await handleStripeEvent(e, deps(store))).toBe("duplicate");
    expect(store.recordPayment).toHaveBeenCalledTimes(1);
  });
  it("pago a 0 € con un código del 100 % también da acceso", async () => {
    const store = memoryStore();
    const e = event("checkout.session.completed", {
      id: "cs_test_free",
      mode: "payment",
      payment_status: "no_payment_required",
      payment_intent: null,
      amount_total: 0,
      currency: "eur",
      livemode: false,
      metadata: meta,
    });
    expect(await handleStripeEvent(e, deps(store))).toBe("paid");
    expect(store.recordPayment).toHaveBeenCalledWith(
      expect.objectContaining({ ref: "cs_test_free", amount: 0 }),
    );
  });
  it("pago aún no confirmado (p. ej. transferencia) no da acceso", async () => {
    const store = memoryStore();
    const e = event("checkout.session.completed", {
      mode: "payment",
      payment_status: "unpaid",
      metadata: meta,
      livemode: false,
    });
    expect(await handleStripeEvent(e, deps(store))).toBe("pending");
    expect(store.recordPayment).not.toHaveBeenCalled();
  });
  it("metadatos manipulados o ausentes se ignoran", async () => {
    const store = memoryStore();
    const e = event("checkout.session.completed", {
      mode: "payment",
      payment_status: "paid",
      metadata: { user_id: "x' or 1=1", product_id: PRODUCT },
      livemode: false,
    });
    expect(await handleStripeEvent(e, deps(store))).toBe("ignored");
    expect(store.recordPayment).not.toHaveBeenCalled();
  });
  it("suscripción: se lee su estado actual en Stripe (los avisos llegan desordenados)", async () => {
    const store = memoryStore();
    const d = deps(store, { status: "canceled", cancel_at_period_end: true });
    // el aviso dice «active», pero Stripe ya la tiene cancelada
    const e = event("customer.subscription.updated", { id: "sub_1", status: "active" });
    expect(await handleStripeEvent(e, d)).toBe("synced");
    expect(d.retrieveSubscription).toHaveBeenCalledWith("sub_1");
    expect(store.syncSubscription).toHaveBeenCalledWith({
      userId: USER,
      productId: PRODUCT,
      priceId: PRICE,
      ref: "sub_1",
      status: "canceled",
      periodEnd: new Date(1_900_000_000 * 1000).toISOString(),
      cancelAtPeriodEnd: true,
      provider: "stripe_test",
    });
  });
  it("Checkout de suscripción sincroniza la suscripción creada", async () => {
    const store = memoryStore();
    const e = event("checkout.session.completed", { mode: "subscription", subscription: "sub_9" });
    expect(await handleStripeEvent(e, deps(store))).toBe("synced");
    expect(store.syncSubscription).toHaveBeenCalledWith(expect.objectContaining({ ref: "sub_9" }));
    expect(store.setFirstAmount).not.toHaveBeenCalled();
  });
  it("guarda lo cobrado en el primer pago de la suscripción (con descuento)", async () => {
    const store = memoryStore();
    const e = event("checkout.session.completed", {
      mode: "subscription",
      subscription: "sub_9",
      amount_total: 650,
    });
    expect(await handleStripeEvent(e, deps(store))).toBe("synced");
    expect(store.setFirstAmount).toHaveBeenCalledWith("sub_9", 650);
  });
  it("reembolso total retira el acceso; el parcial no", async () => {
    const store = memoryStore();
    await handleStripeEvent(
      event("charge.refunded", { refunded: false, payment_intent: "pi_1" }),
      deps(store),
    );
    expect(store.refundPayment).not.toHaveBeenCalled();
    await handleStripeEvent(
      event("charge.refunded", { refunded: true, payment_intent: "pi_1" }),
      deps(store),
    );
    expect(store.refundPayment).toHaveBeenCalledWith("pi_1");
  });
  it("tipos no gestionados no se registran", async () => {
    const store = memoryStore();
    expect(await handleStripeEvent(event("invoice.created", {}), deps(store))).toBe("ignored");
    expect(store.markEvent).not.toHaveBeenCalled();
  });
  it("la firma se verifica con el secreto del webhook", () => {
    const stripe = new Stripe("sk_test_dummy");
    const payload = JSON.stringify({ id: "evt_sig", object: "event" });
    const header = stripe.webhooks.generateTestHeaderString({ payload, secret: "whsec_a" });
    expect(stripe.webhooks.constructEvent(payload, header, "whsec_a").id).toBe("evt_sig");
    expect(() => stripe.webhooks.constructEvent(payload, header, "whsec_b")).toThrow();
  });
});
