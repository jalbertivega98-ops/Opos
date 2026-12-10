import { describe, expect, it, vi } from "vitest";
import {
  giftMailto,
  giftSendOptions,
  giftMonths,
  isGiftProduct,
  normalizeGiftCode,
  redeemUrl,
} from "@/lib/gifts/core";

vi.mock("server-only", () => ({}));

describe("tarjetas regalo (ADR-081)", () => {
  it("reconoce los productos regalo por config.gift.months", () => {
    expect(giftMonths({ type: "bundle", config: { gift: { months: 3 } } })).toBe(3);
    expect(isGiftProduct({ type: "bundle", config: { gift: { months: 1 } } })).toBe(true);
    expect(isGiftProduct({ type: "bundle", config: { attempts: 10 } })).toBe(false);
    expect(isGiftProduct({ type: "subscription", config: { gift: { months: 1 } } })).toBe(false);
    expect(giftMonths({ type: "bundle", config: { gift: { months: "3" } } })).toBeNull();
  });

  it("normaliza el código como lo escriba la persona", () => {
    expect(normalizeGiftCode("opos 7kq4 m2xh 9rtd")).toBe("OPOS-7KQ4-M2XH-9RTD");
    expect(normalizeGiftCode("7KQ4M2XH9RTD")).toBe("OPOS-7KQ4-M2XH-9RTD");
    expect(normalizeGiftCode("OPOS-7KQ4-M2XH")).toBeNull();
    expect(normalizeGiftCode("OPOS-0000-1111-OOOO")).toBeNull();
  });

  it("arma el enlace de canje y el correo listo para enviar", () => {
    expect(redeemUrl("https://www.oposaprueba.com/", "ca", "OPOS-7KQ4-M2XH-9RTD")).toBe(
      "https://www.oposaprueba.com/ca/app/canjear?codigo=OPOS-7KQ4-M2XH-9RTD",
    );
    const href = giftMailto({ subject: "Te regalo", body: "Hola Laura\nCódigo" });
    expect(href.startsWith("mailto:?")).toBe(true);
    expect(href).toContain("subject=Te%20regalo");
    expect(decodeURIComponent(href.split("body=")[1])).toBe("Hola Laura\nCódigo");
  });
});

describe("cuándo enviar el correo del regalo", () => {
  it("ofrece Nochebuena y Reyes solo si son futuras y caben en 30 días", () => {
    const dec10 = giftSendOptions(new Date("2026-12-10T20:00:00Z"));
    expect(dec10).toEqual([
      { when: "now", at: null },
      { when: "christmas_eve", at: "2026-12-24T08:00:00.000Z" },
      { when: "kings", at: "2027-01-06T08:00:00.000Z" },
    ]);
    const dec26 = giftSendOptions(new Date("2026-12-26T10:00:00Z")).map((o) => o.when);
    expect(dec26).toEqual(["now", "kings"]);
    const nov1 = giftSendOptions(new Date("2026-11-01T10:00:00Z")).map((o) => o.when);
    expect(nov1).toEqual(["now"]);
  });
});

describe("plantilla del correo", () => {
  it("escapa lo que escribe quien regala", async () => {
    const { giftEmailHtml } = await import("@/lib/gifts/email");
    const t = {
      subject: "s",
      title: "t",
      subtitle: "st",
      codeLabel: "c",
      button: "b",
      howTitle: "h",
      steps: ["1", "2", "3"] as [string, string, string],
      includes: "i",
      footer: "f",
      text: "x",
    };
    const html = giftEmailHtml(t, {
      code: "OPOS-AAAA-BBBB-CCCC",
      url: "https://www.oposaprueba.com/app/canjear?codigo=OPOS-AAAA-BBBB-CCCC",
      message: '<script>alert("x")</script>',
    });
    expect(html).not.toContain("<script>");
    expect(html).toContain("&lt;script&gt;");
    expect(html).toContain("OPOS-AAAA-BBBB-CCCC");
  });
});
