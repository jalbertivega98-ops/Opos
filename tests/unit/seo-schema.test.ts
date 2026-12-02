import { describe, expect, it } from "vitest";
import es from "../../messages/es.json";
import ca from "../../messages/ca.json";
import { aboutPageLd, courseLd, itemListLd, organizationLd } from "@/lib/seo/json-ld";
import { buildLlmsTxt, formatPremium } from "@/lib/seo/llms";
import { examShortName } from "@/lib/seo/exam-guides";
import { examPsychoSlugs, getExamPsycho } from "@/lib/seo/exam-psycho";

describe("datos estructurados nuevos (ADR-075)", () => {
  it("Course con oferta gratis y Premium mensual y anual reales", () => {
    const ld = courseLd({
      name: "Auxiliar",
      description: "d",
      path: "/oposiciones/x",
      locale: "es",
      free: true,
      prices: [
        { amountCents: 1299, currency: "eur", interval: "month" },
        { amountCents: 7999, currency: "eur", interval: "year" },
      ],
    });
    const offers = ld.offers as Record<string, unknown>[];
    expect(offers).toHaveLength(3);
    expect(offers[0]).toMatchObject({ category: "Free", price: 0 });
    expect(offers[1]).toMatchObject({ price: "12.99", priceCurrency: "EUR" });
    expect(offers[1].priceSpecification).toMatchObject({ unitCode: "MON" });
    expect(offers[2].priceSpecification).toMatchObject({ unitCode: "ANN", price: "79.99" });
    // Nada inventado: ni valoraciones ni reseñas.
    expect(JSON.stringify(ld)).not.toMatch(/aggregateRating|review/i);
  });

  it("Course sin precios ni plan gratis no lleva ofertas", () => {
    const ld = courseLd({
      name: "n",
      description: "d",
      path: "/p",
      locale: "ca",
      free: false,
      prices: [],
    });
    expect(ld.offers).toBeUndefined();
    expect(ld.inLanguage).toBe("ca-ES");
  });

  it("ItemList numera desde 1 con URL absoluta por idioma", () => {
    const ld = itemListLd(
      "x",
      [
        { name: "a", path: "/oposiciones/a" },
        { name: "b", path: "/b" },
      ],
      "ca",
    );
    const items = ld.itemListElement as { position: number; url: string }[];
    expect(items.map((i) => i.position)).toEqual([1, 2]);
    expect(items[0].url).toMatch(/\/ca\/oposiciones\/a$/);
    expect(ld.numberOfItems).toBe(2);
  });

  it("Organization enlaza perfiles propios y correo; AboutPage apunta a ella", () => {
    const org = organizationLd("d");
    expect(org.sameAs).toEqual(
      expect.arrayContaining([expect.stringMatching(/instagram\.com\/oposaprueba/)]),
    );
    expect(org.email).toMatch(/@/);
    const about = aboutPageLd({
      name: "n",
      description: "d",
      path: "/como-trabajamos",
      locale: "es",
      dateModified: "2026-12-02",
    });
    expect(about["@type"]).toBe("AboutPage");
    expect(about.about).toEqual({ "@id": org["@id"] });
  });
});

describe("llms.txt con precios y metodología (ADR-075)", () => {
  it("formatea Premium en euros con mes y año", () => {
    expect(formatPremium({ amount_cents: 1299 }, { amount_cents: 7999 })).toBe(
      "12,99 €/mes · 79,99 €/año",
    );
    expect(formatPremium({ amount_cents: 1299 })).toBe("12,99 €/mes");
    expect(formatPremium(null)).toBeNull();
  });
  it("incluye el precio de cada oposición, la página de metodología y el contacto", () => {
    const txt = buildLlmsTxt(
      [
        {
          slug: "mossos-esquadra",
          name: "Mossos",
          name_ca: null,
          short_description: null,
          availability: "available",
          updated_at: null,
        },
      ],
      { "mossos-esquadra": "12,99 €/mes" },
    );
    expect(txt).toContain("Premium: 12,99 €/mes");
    expect(txt).toContain("/como-trabajamos");
    expect(txt).toContain("## Planes y precios");
    expect(txt).toMatch(/Contacto: \S+@\S+/);
  });
});

describe("títulos de «Psicotécnicos de <oposición>» (ADR-075)", () => {
  it("caben en 70 caracteres en los dos idiomas", () => {
    expect(examPsychoSlugs().length).toBeGreaterThan(0);
    for (const slug of examPsychoSlugs()) {
      const g = getExamPsycho(slug)!.guide;
      for (const [locale, m] of [
        ["es", es],
        ["ca", ca],
      ] as const) {
        const exam = examShortName(g, locale).replace(/\s*\([^)]*\)$/, "");
        const title = m.seo.examPsycho.title.replace("{exam}", exam);
        expect(title.length, title).toBeLessThanOrEqual(70);
      }
    }
  });
});

describe("calculadoras de nota y tests por ley (ADR-076)", async () => {
  const { scoreCalculators, scorePart } = await import("@/lib/seo/score-calculators");
  const { lawTests } = await import("@/lib/seo/law-tests");
  const { getExamGuide } = await import("@/lib/seo/exam-guides");

  it("netas = aciertos − errores/3, con blancos y validación", () => {
    const part = { questions: 60, cutoff: 29 };
    expect(scorePart(part, 1 / 3, 40, 12)).toMatchObject({
      net: 36,
      blank: 8,
      diff: -7,
      passes: true,
    });
    expect(scorePart(part, 1 / 3, 20, 7)).toMatchObject({ net: 17.67, passes: false });
    expect(scorePart(part, 1 / 3, 50, 20).valid).toBe(false);
    expect(scorePart(part, 1 / 3, -3, Number.NaN)).toMatchObject({ net: 0, blank: 60 });
  });

  it("cada calculadora tiene guía y sus cortes coinciden con los de la guía", () => {
    for (const c of scoreCalculators()) {
      const g = getExamGuide(c.examSlug)!;
      expect(g).toBeDefined();
      const text = JSON.stringify(g.calendar);
      for (const p of c.parts) expect(text).toContain(p.cutoff.toFixed(2).replace(".", ","));
    }
  });

  it("los tests por ley citan el BOE y enlazan oposiciones con guía", () => {
    for (const l of lawTests()) {
      for (const [locale, m] of [
        ["es", es],
        ["ca", ca],
      ] as const) {
        const ns = l.kind === "office" ? m.seo.officeTest : m.seo.lawTest;
        const title = ns.title.replace("{law}", l.shortName[locale]);
        expect(title.length, title).toBeLessThanOrEqual(70);
      }
      expect(l.slug).toMatch(/^[a-z0-9-]+$/);
      if (l.packSlug) expect(l.packSlug).toMatch(/-gratis$/);
      expect(l.boe.url).toMatch(/^https:\/\/www\.boe\.es\//);
      for (const s of [l.sourceExam, ...l.alsoIn]) expect(getExamGuide(s)).toBeDefined();
    }
  });
});
