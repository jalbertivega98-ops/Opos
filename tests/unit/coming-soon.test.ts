import { describe, expect, it } from "vitest";
import { comingSoonSheets, isComingSoonSheet, pick } from "@/lib/coming-soon/exams";
import { isMissingExamAlertStore } from "@/lib/coming-soon/errors";
import { examAlertSchema } from "@/lib/coming-soon/schema";

describe("fichas próximamente", () => {
  it("cubre las tres oposiciones, en es y ca, con fuentes https", () => {
    const sheets = comingSoonSheets();
    expect(sheets.map((sheet) => sheet.slug)).toEqual([
      "auxiliar-administratiu-generalitat",
      "administratiu-generalitat",
      "gestion-procesal",
    ]);
    for (const sheet of sheets) {
      expect(sheet.seoTitle.es.length).toBeLessThanOrEqual(70);
      expect(sheet.seoTitle.ca.length).toBeLessThanOrEqual(70);
      expect(sheet.seoTitle.es.startsWith("Oposiciones")).toBe(true);
      expect(sheet.seoTitle.ca.startsWith("Oposicions")).toBe(true);
      expect(sheet.seoDescription.es.length).toBeGreaterThan(80);
      expect(sheet.seoDescription.ca.length).toBeGreaterThan(80);
      expect(sheet.faq.length).toBeGreaterThanOrEqual(4);
      expect(sheet.sources.length).toBeGreaterThanOrEqual(2);
      for (const source of sheet.sources) expect(source.url.startsWith("https://")).toBe(true);
      expect(pick("ca", sheet.h1)).toBe(sheet.h1.ca);
      expect(pick("es", sheet.h1)).toBe(sheet.h1.es);
    }
  });

  it("solo reconoce los slugs de esta ficha", () => {
    expect(isComingSoonSheet("gestion-procesal")).toBe(true);
    expect(isComingSoonSheet("mossos-esquadra")).toBe(false);
    expect(isComingSoonSheet("correos-personal-laboral")).toBe(false);
  });
});

describe("aviso por correo", () => {
  const valid = {
    slug: "gestion-procesal",
    email: " Ana@Example.COM ",
    locale: "ca",
    consent: "on",
    company: "",
  };

  it("normaliza el correo y exige consentimiento", () => {
    expect(examAlertSchema.parse(valid).email).toBe("ana@example.com");
    expect(examAlertSchema.safeParse({ ...valid, consent: "off" }).success).toBe(false);
    expect(examAlertSchema.safeParse({ ...valid, consent: undefined }).success).toBe(false);
    expect(examAlertSchema.safeParse({ ...valid, slug: "mossos-esquadra" }).success).toBe(false);
    expect(examAlertSchema.safeParse({ ...valid, email: "no-es-correo" }).success).toBe(false);
  });

  it("detecta que la migración del aviso no está aplicada", () => {
    expect(isMissingExamAlertStore({ code: "PGRST202", message: "not found" })).toBe(true);
    expect(
      isMissingExamAlertStore({
        message: "Could not find the function public.subscribe_exam_alert in the schema cache",
      }),
    ).toBe(true);
    expect(isMissingExamAlertStore({ code: "42501", message: "permission denied" })).toBe(false);
  });
});
