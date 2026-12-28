import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { examHasPsycho } from "@/lib/catalog/exam-format";
import { FREE_PSYCHO_PER_TYPE } from "@/lib/learning/practice/free-quota";
import { examGuides, getExamGuide, tr } from "@/lib/seo/exam-guides";
import { getExamPsycho } from "@/lib/seo/exam-psycho";
import { getScoreCalculator } from "@/lib/seo/score-calculators";
import { alternatesFor } from "@/lib/seo/site";
import {
  FREE_TOPIC_COUNT,
  HUB_EXAM_SAMPLE_SIZE,
  SIMULACROS_HUB_PATH,
  SIMULACROS_HUB_REVIEWED_LABEL,
  SIMULACROS_HUB_REVIEWED_ON,
  examScopeOf,
  simulacroHubRows,
  simulacroHubScopeSlugs,
  simulacrosHubCopy,
  simulacrosHubFaq,
  simulacrosHubFreeItems,
  simulacrosHubPremiumItems,
  simulacrosHubSeo,
} from "@/lib/seo/simulacros-hub";

const LOCALES = ["es", "ca"] as const;

describe("hub de simulacros", () => {
  it("cubre exactamente las oposiciones con guía y no inventa slugs", () => {
    const guideSlugs = examGuides()
      .map((g) => g.slug)
      .sort();
    expect(simulacroHubScopeSlugs().sort()).toEqual(guideSlugs);
    for (const slug of guideSlugs) {
      expect(examScopeOf(slug), slug).toMatch(/^(catalunya|estado)$/);
      expect(getExamGuide(slug), slug).toBeDefined();
    }
  });

  it("la tabla lee nombre, ámbito y pruebas de cada guía, en es y ca", () => {
    for (const locale of LOCALES) {
      const rows = simulacroHubRows(locale);
      expect(rows).toHaveLength(examGuides().length);
      for (const row of rows) {
        const guide = getExamGuide(row.slug)!;
        expect(row.parts).toHaveLength(guide.parts.length);
        expect(row.verifiedOn).toBe(guide.verifiedOn);
        expect(row.scopeLabel.length).toBeGreaterThan(3);
        expect(row.testPath).toBe(`/oposiciones/${row.slug}/test`);
        expect(row.examPath).toBe(`/oposiciones/${row.slug}`);
        for (const [i, part] of guide.parts.entries()) {
          expect(row.parts[i]?.name).toBe(tr(part.name, locale));
          expect(row.parts[i]?.detail).toBe(tr(part.detail, locale));
        }
        if (getExamPsycho(row.slug) || examHasPsycho(row.slug)) {
          expect(row.psychoPath).toBe(`/oposiciones/${row.slug}/psicotecnicos`);
        } else {
          expect(row.psychoPath).toBeNull();
        }
        if (getScoreCalculator(row.slug)) {
          expect(row.calculatorPath).toBe(`/oposiciones/${row.slug}/calcular-nota`);
        } else {
          expect(row.calculatorPath).toBeNull();
        }
      }
    }
  });

  it("clasifica Cataluña y Estado según las guías publicadas", () => {
    expect(examScopeOf("mossos-esquadra")).toBe("catalunya");
    expect(examScopeOf("guardia-urbana-barcelona")).toBe("catalunya");
    expect(examScopeOf("bombers-generalitat")).toBe("catalunya");
    expect(examScopeOf("serveis-penitenciaris-catalunya")).toBe("catalunya");
    expect(examScopeOf("policia-local")).toBe("catalunya");
    expect(examScopeOf("auxiliar-administrativo-estado")).toBe("estado");
    expect(examScopeOf("agentes-hacienda")).toBe("estado");
    expect(examScopeOf("administrativo-seguridad-social")).toBe("estado");
    const ca = simulacroHubRows("ca");
    expect(ca.find((r) => r.slug === "mossos-esquadra")?.scopeLabel).toBe("Catalunya");
    expect(ca.find((r) => r.slug === "auxiliar-administrativo-estado")?.scopeLabel).toBe("Estat");
  });

  it("enlaza psicotécnicos y calculadora solo cuando existen", () => {
    const rows = simulacroHubRows("es");
    expect(rows.find((r) => r.slug === "mossos-esquadra")?.psychoPath).toBe(
      "/oposiciones/mossos-esquadra/psicotecnicos",
    );
    expect(rows.find((r) => r.slug === "bombers-generalitat")?.psychoPath).toBeNull();
    expect(rows.find((r) => r.slug === "auxiliar-administrativo-estado")?.calculatorPath).toBe(
      "/oposiciones/auxiliar-administrativo-estado/calcular-nota",
    );
    expect(rows.find((r) => r.slug === "mossos-esquadra")?.calculatorPath).toBeNull();
  });

  it("metadata, h1 y fecha de revisión están en los dos idiomas y caben en el SERP", () => {
    expect(SIMULACROS_HUB_PATH).toBe("/simulacros");
    expect(SIMULACROS_HUB_REVIEWED_ON).toBe("2026-12-27");
    expect(SIMULACROS_HUB_REVIEWED_LABEL).toBe("27/12/2026");
    for (const locale of LOCALES) {
      expect(tr(simulacrosHubSeo.title, locale).length).toBeGreaterThan(20);
      expect(tr(simulacrosHubSeo.description, locale).length).toBeLessThanOrEqual(155);
      expect(tr(simulacrosHubSeo.h1, locale).length).toBeGreaterThan(10);
      expect(tr(simulacrosHubCopy.reviewed, locale)).toContain("27/12/2026");
    }
    expect(simulacrosHubSeo.h1.es).toMatch(/Simulacros de oposiciones gratis/);
    expect(simulacrosHubSeo.title.es).toMatch(/examen online cronometrado/i);
    expect(simulacrosHubSeo.description.es).toMatch(/penalización oficial/i);
    expect(simulacrosHubSeo.h1.ca).toMatch(/Simulacres d'oposicions gratis/);
    expect(simulacrosHubSeo.title.ca).toMatch(/Mossos/);
    expect(simulacrosHubSeo.description.ca).toMatch(/Simulacre examen Mossos/);
    expect(simulacrosHubSeo.description.ca).toMatch(/Guàrdia Urbana/);
    expect(simulacrosHubSeo.description.ca).toMatch(/Bombers/);
    expect(simulacrosHubSeo.description.ca).toMatch(/presons Catalunya/);
    const origin = (process.env.NEXT_PUBLIC_SITE_URL || "http://localhost:3000").replace(
      /\/+$/,
      "",
    );
    expect(alternatesFor(SIMULACROS_HUB_PATH, "es")).toEqual({
      canonical: `${origin}/simulacros`,
      languages: {
        es: `${origin}/simulacros`,
        ca: `${origin}/ca/simulacros`,
        "x-default": `${origin}/simulacros`,
      },
    });
    expect(alternatesFor(SIMULACROS_HUB_PATH, "ca").canonical).toBe(`${origin}/ca/simulacros`);
  });

  it("Gratis y Premium reflejan los límites actuales del código", () => {
    const sampleSrc = readFileSync("src/lib/learning/sample/queries.ts", "utf8");
    expect(sampleSrc).toMatch(/export const EXAM_SAMPLE_SIZE = 5;/);
    expect(HUB_EXAM_SAMPLE_SIZE).toBe(5);
    expect(FREE_PSYCHO_PER_TYPE).toBe(5);
    expect(FREE_TOPIC_COUNT).toBe(3);
    for (const locale of LOCALES) {
      const free = simulacrosHubFreeItems(locale).join(" ");
      const premium = simulacrosHubPremiumItems(locale).join(" ");
      expect(free).toContain(String(HUB_EXAM_SAMPLE_SIZE));
      expect(free).toContain(String(FREE_TOPIC_COUNT));
      expect(free).toContain(String(FREE_PSYCHO_PER_TYPE));
      expect(premium.toLowerCase()).toMatch(/ilimitad|il·limitad|ilimitat|il·limitat/);
    }
  });

  it("hay 5 o 6 FAQ verificables en es y ca, con Mossos y la penalización", () => {
    for (const locale of LOCALES) {
      const faq = simulacrosHubFaq(locale);
      expect(faq.length).toBeGreaterThanOrEqual(5);
      expect(faq.length).toBeLessThanOrEqual(6);
      for (const item of faq) {
        expect(item.q.length).toBeGreaterThan(10);
        expect(item.a.length).toBeGreaterThan(40);
      }
    }
    const es = simulacrosHubFaq("es")
      .map((f) => `${f.q} ${f.a}`)
      .join(" ");
    const ca = simulacrosHubFaq("ca")
      .map((f) => `${f.q} ${f.a}`)
      .join(" ");
    expect(es).toMatch(/1\/4/);
    expect(es).toMatch(/1\/3/);
    expect(ca).toMatch(/Mossos/);
    expect(ca).toMatch(/Guàrdia Urbana/);
    expect(ca).toMatch(/Bombers/);
  });

  it("el catalán no calca el castellano en los titulares", () => {
    expect(simulacrosHubSeo.h1.ca).not.toBe(simulacrosHubSeo.h1.es);
    expect(simulacrosHubCopy.howTitle.ca).not.toMatch(/Cómo funciona/);
    expect(simulacrosHubCopy.linkTest.ca).toBe("Test gratuït");
  });
});
