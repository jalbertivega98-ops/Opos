import { describe, expect, it } from "vitest";
import { isAdminPath } from "@/lib/analytics/cloudflare";
import { shareUrl, telegramHref, whatsappHref } from "@/lib/analytics/share";
import { classifyHost, normalizeCampaign } from "@/lib/analytics/traffic";

describe("isAdminPath", () => {
  it("detecta el panel con y sin prefijo de idioma", () => {
    expect(isAdminPath("/admin")).toBe(true);
    expect(isAdminPath("/admin/trafico")).toBe(true);
    expect(isAdminPath("/ca/admin")).toBe(true);
    expect(isAdminPath("/ca/admin/alumnos/1")).toBe(true);
  });

  it("no excluye páginas públicas ni del alumno", () => {
    expect(isAdminPath(null)).toBe(false);
    expect(isAdminPath("/")).toBe(false);
    expect(isAdminPath("/app")).toBe(false);
    expect(isAdminPath("/oposiciones/administrativo-estado")).toBe(false);
    expect(isAdminPath("/administracion")).toBe(false);
  });
});

describe("enlaces para compartir", () => {
  const page = "https://www.oposaprueba.com/test/constitucion?utm_source=chatgpt.com#x";

  it("quita los parámetros previos y pone los UTM del canal", () => {
    const u = new URL(shareUrl(page, "whatsapp", "auxiliar-administrativo-estado"));
    expect(u.pathname).toBe("/test/constitucion");
    expect(u.hash).toBe("");
    expect(u.searchParams.get("utm_source")).toBe("whatsapp");
    expect(u.searchParams.get("utm_medium")).toBe("share");
    expect(u.searchParams.get("utm_campaign")).toBe("auxiliar-administrativo-estado");
    expect(normalizeCampaign(u.searchParams.get("utm_campaign"))).toBe("auxiliar");
  });

  it("copiar y menú nativo cuentan como «compartir» en Redes", () => {
    const u = new URL(shareUrl(page, "copy", "psicotecnicos"));
    expect(u.searchParams.get("utm_source")).toBe("compartir");
    expect(classifyHost("compartir.oposaprueba")).toEqual({
      source: "compartir",
      channel: "social",
    });
  });

  it("codifica el texto en WhatsApp y Telegram", () => {
    expect(whatsappHref("¿Me superas?", "https://x.es/a?b=1")).toBe(
      "https://wa.me/?text=%C2%BFMe%20superas%3F%20https%3A%2F%2Fx.es%2Fa%3Fb%3D1",
    );
    expect(telegramHref("Hola", "https://x.es/")).toBe(
      "https://t.me/share/url?url=https%3A%2F%2Fx.es%2F&text=Hola",
    );
  });
});
