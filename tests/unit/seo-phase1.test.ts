import { describe, expect, it } from "vitest";
import { examPsychoDescription, examPsychoSlugs } from "@/lib/seo/exam-psycho";
import { examSampleCopy } from "@/lib/seo/exam-test-content";
import { getExamGuide } from "@/lib/seo/exam-guides";
import { ABOUT_REVIEWED_ON, STATIC_REVIEWED_ON } from "@/lib/seo/dates";
import { interviewCorpsSeo, interviewIndexSeo } from "@/lib/interview/seo";
import { readFileSync } from "node:fs";

describe("Fase 1 SEO", () => {
  it("el test gratis de oposición sigue en 5 preguntas", () => {
    const src = readFileSync("src/lib/learning/sample/queries.ts", "utf8");
    expect(src).toMatch(/export const EXAM_SAMPLE_SIZE = 5;/);
  });

  it("las metadescripciones de psicotécnicos por oposición caben en 155 caracteres", () => {
    for (const slug of examPsychoSlugs()) {
      for (const locale of ["es", "ca"] as const) {
        const d = examPsychoDescription(slug, locale);
        expect(d, `${slug} ${locale}`).toBeTruthy();
        expect(d!.length, `${slug} ${locale}: ${d}`).toBeLessThanOrEqual(155);
      }
    }
  });

  it("Mossos en catalán usa «gratuït» y habla de ámbitos o temas", () => {
    const copy = examSampleCopy("mossos-esquadra", "ca");
    expect(copy?.lead.toLowerCase()).toMatch(/gratu[iï]t/);
    expect(`${copy?.lead} ${copy?.intro}`.toLowerCase()).toMatch(/àmbit|tema/);
  });

  it("el contenido SEO de los tests cubre las 14 oposiciones y Mossos en catalán", async () => {
    const { examTestContents, getExamTestContent } = await import("@/lib/seo/exam-test-content");
    expect(examTestContents()).toHaveLength(14);
    const mossos = getExamTestContent("mossos-esquadra")!;
    expect(mossos.summary.ca.toLowerCase()).toMatch(/gratu[iï]t/);
    expect(mossos.practice.ca.toLowerCase()).toMatch(/gratu[iï]t/);
    expect(mossos.practice.ca.toLowerCase()).toMatch(/àmbit|tema/);
  });

  it("el sitemap declara lastModified en cada grupo de URL", () => {
    const src = readFileSync("src/app/sitemap.ts", "utf8");
    const body = src.slice(src.indexOf("export default"));
    const calls = body.match(/entries\(/g) ?? [];
    const dated = body.match(/lastModified:/g) ?? [];
    expect(calls.length).toBeGreaterThan(10);
    expect(dated.length).toBe(calls.length);
  });

  it("la ficha de Mossos cubre 2026-2027 y no inventa la convocatoria siguiente", () => {
    const g = getExamGuide("mossos-esquadra")!;
    expect(g.seoTitle.es).toMatch(/2026-2027/);
    expect(g.seoTitle.ca).toMatch(/2026-2027/);
    expect(g.intro.es).toMatch(/46\/26/);
    expect(g.intro.es).toMatch(/DOGC/);
    expect(g.calendar.some((c) => /2027/.test(c.label.es))).toBe(true);
    expect(g.verifiedOn).toBe("2026-12-27");
  });

  it("hay fechas de revisión para sitemap", () => {
    expect(ABOUT_REVIEWED_ON).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(STATIC_REVIEWED_ON).toBe("2026-12-27");
  });

  it("las descripciones de entrevista no pasan de 155 caracteres", () => {
    const pages = [interviewIndexSeo, ...Object.values(interviewCorpsSeo)];
    for (const page of pages) {
      expect(page.description.es.length).toBeLessThanOrEqual(155);
      expect(page.description.ca.length).toBeLessThanOrEqual(155);
    }
  });
});
