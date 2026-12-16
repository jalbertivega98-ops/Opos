import { describe, expect, it } from "vitest";
import {
  christmasEmail,
  excludedBecause,
  isInternalEmail,
  unsubscribeToken,
  unsubscribeUrl,
  verifyUnsubscribeToken,
  type CampaignCandidate,
} from "@/lib/campaigns/core";

const base: CampaignCandidate = {
  id: "11111111-1111-4111-8111-111111111111",
  email: "alumna@ejemplo.es",
  confirmed: true,
  role: "student",
  status: "active",
  marketingConsent: false,
  optedOut: false,
  hadPremium: false,
  locale: "es",
};

describe("correos de campaña", () => {
  it("reconoce las cuentas internas", () => {
    expect(isInternalEmail("oposaprueba@gmail.com")).toBe(true);
    expect(isInternalEmail("OposAprueba+alumna@gmail.com")).toBe(true);
    expect(isInternalEmail("opos.aprueba@gmail.com")).toBe(true);
    expect(isInternalEmail("hola@oposaprueba.com")).toBe(true);
    expect(isInternalEmail("x@aprobia.test")).toBe(true);
    expect(isInternalEmail("oposapruebafan@gmail.com")).toBe(false);
    expect(isInternalEmail("alumna@ejemplo.es")).toBe(false);
  });

  it("decide quién recibe la campaña", () => {
    expect(excludedBecause(base, "all")).toBeNull();
    expect(excludedBecause(base, "consent")).toBe("noConsent");
    expect(excludedBecause({ ...base, marketingConsent: true }, "consent")).toBeNull();
    expect(excludedBecause({ ...base, email: "oposaprueba@gmail.com" }, "all")).toBe("internal");
    expect(excludedBecause({ ...base, confirmed: false }, "all")).toBe("unconfirmed");
    expect(excludedBecause({ ...base, status: "suspended" }, "all")).toBe("inactive");
    expect(excludedBecause({ ...base, role: "admin" }, "all")).toBe("staff");
    expect(excludedBecause({ ...base, optedOut: true }, "all")).toBe("optedOut");
    expect(excludedBecause({ ...base, hadPremium: true }, "all")).toBe("hadPremium");
    // Se dio de baja y luego volvió a pedir novedades en su perfil.
    expect(excludedBecause({ ...base, optedOut: true, marketingConsent: true }, "all")).toBeNull();
  });

  it("firma y comprueba el enlace de baja", () => {
    const t = unsubscribeToken(base.id, "secreto");
    expect(verifyUnsubscribeToken(base.id, t, "secreto")).toBe(true);
    expect(verifyUnsubscribeToken(base.id, t, "otro")).toBe(false);
    expect(verifyUnsubscribeToken("22222222-2222-4222-8222-222222222222", t, "secreto")).toBe(
      false,
    );
    expect(verifyUnsubscribeToken(base.id, "corto", "secreto")).toBe(false);
    expect(unsubscribeUrl("https://www.oposaprueba.com/", base.id, "secreto")).toBe(
      `https://www.oposaprueba.com/baja?u=${base.id}&t=${t}`,
    );
  });

  it("monta el correo en los dos idiomas con baja y enlaces", () => {
    const es = christmasEmail({
      locale: "es",
      siteUrl: "https://www.oposaprueba.com",
      unsubscribeUrl: "https://www.oposaprueba.com/baja?u=a&t=b",
    });
    expect(es.subject).toContain("mitad de precio");
    expect(es.html).toContain("https://www.oposaprueba.com/app");
    expect(es.html).toContain("https://www.oposaprueba.com/regalo");
    expect(es.html).toContain("baja?u=a&amp;t=b");
    expect(es.text).toContain("6,50 €");
    const ca = christmasEmail({
      locale: "ca",
      siteUrl: "https://www.oposaprueba.com",
      unsubscribeUrl: "https://www.oposaprueba.com/baja?u=a&t=b",
    });
    expect(ca.html).toContain('lang="ca"');
    expect(ca.html).toContain("https://www.oposaprueba.com/ca/regalo");
  });
});

describe("hora del envío", () => {
  it("si ya pasó la hora prevista, se envía al momento", async () => {
    const { christmasSendIsLate } = await import("@/lib/campaigns/core");
    expect(christmasSendIsLate(new Date("2026-12-15T23:00:00Z"))).toBe(false);
    expect(christmasSendIsLate(new Date("2026-12-16T08:56:00Z"))).toBe(true);
    expect(christmasSendIsLate(new Date("2026-12-16T13:53:00Z"))).toBe(true);
  });
});
