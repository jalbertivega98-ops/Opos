import { describe, expect, it } from "vitest";
import { newSubscriberDiscount, revenueForecast, type ForecastInput } from "@/lib/admin/forecast";

const base: ForecastInput = {
  renewCount: 4,
  renewCents: 4 * 1299,
  cancelingCount: 1,
  cancelingCents: 1299,
  packCents30d: 999,
  freeActive: 18,
  giftsExpiring: 2,
  practicedEver: 50,
  paidEver: 5,
  priceMonthCents: 1299,
};

describe("previsión de ingresos (revenueForecast)", () => {
  it("seguro = solo renovaciones a precio completo", () => {
    expect(revenueForecast(base).safeCents).toBe(5196);
  });

  it("probable = renovaciones + packs + posibles pagadores × tasa histórica", () => {
    const f = revenueForecast(base);
    expect(f.potential).toBe(20);
    expect(f.rate).toBeCloseTo(0.1);
    expect(f.expectedNew).toBeCloseTo(2);
    expect(f.likelyCents).toBe(5196 + 999 + 2 * 1299);
    expect(f.ceilingCents).toBe(5196 + 999 + 20 * 1299);
  });

  it("aplica el descuento del primer mes solo a las altas nuevas", () => {
    const f = revenueForecast(base, 50);
    expect(f.newPriceCents).toBe(650);
    expect(f.safeCents).toBe(5196);
    expect(f.likelyCents).toBe(5196 + 999 + 2 * 650);
  });

  it("sin historial no inventa altas", () => {
    const f = revenueForecast({ ...base, practicedEver: 0, paidEver: 0 });
    expect(f.rate).toBe(0);
    expect(f.likelyCents).toBe(5196 + 999);
  });
});

describe("descuento de las altas nuevas (newSubscriberDiscount)", () => {
  const endsXmas = (at: Date) => at.getTime() <= Date.parse("2026-12-25T22:59:59Z");
  it("sin descuento si la oferta acaba antes de mitad de periodo", () => {
    expect(newSubscriberDiscount(50, endsXmas, new Date("2026-12-23T20:00:00Z"))).toBe(0);
  });
  it("con descuento si sigue a mitad de periodo", () => {
    expect(newSubscriberDiscount(50, endsXmas, new Date("2026-12-01T20:00:00Z"))).toBe(50);
  });
});
