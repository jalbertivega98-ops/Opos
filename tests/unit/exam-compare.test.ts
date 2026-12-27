import { describe, expect, it } from "vitest";
import {
  COMPARE_SLUGS,
  compareIndexCopy,
  compareIndexFaq,
  comparePageCopy,
  comparePages,
  compareSourceCorpus,
  examFactsForCompare,
  getComparePage,
} from "@/lib/seo/exam-compare";
import { getExamGuide } from "@/lib/seo/exam-guides";

function textsOf(value: unknown, out: string[] = []): string[] {
  if (typeof value === "string") out.push(value);
  else if (Array.isArray(value)) value.forEach((v) => textsOf(v, out));
  else if (value && typeof value === "object") Object.values(value).forEach((v) => textsOf(v, out));
  return out;
}

function bilingual(value: unknown, path = ""): void {
  if (!value || typeof value !== "object") return;
  if ("es" in value && "ca" in value) {
    const pair = value as { es: unknown; ca: unknown };
    expect(typeof pair.es, path).toBe("string");
    expect(typeof pair.ca, path).toBe("string");
    expect(String(pair.es).trim().length, `${path}.es`).toBeGreaterThan(0);
    expect(String(pair.ca).trim().length, `${path}.ca`).toBeGreaterThan(0);
    return;
  }
  for (const [k, v] of Object.entries(value)) bilingual(v, `${path}.${k}`);
}

describe("comparativas de oposiciones", () => {
  it("tiene exactamente los 5 slugs pedidos y todos existen en las guías", () => {
    expect([...COMPARE_SLUGS]).toEqual([
      "administrativo-vs-auxiliar-estado",
      "mossos-vs-guardia-urbana-vs-policia-local",
      "policia-nacional-vs-guardia-civil",
      "prisiones-catalunya-vs-instituciones-penitenciarias",
      "auxilio-judicial-vs-tramitacion-procesal",
    ]);
    expect(new Set(COMPARE_SLUGS).size).toBe(5);
    for (const page of comparePages()) {
      expect(getComparePage(page.slug)?.slug).toBe(page.slug);
      expect(page.examSlugs.length).toBeGreaterThanOrEqual(2);
      for (const slug of page.examSlugs) expect(getExamGuide(slug), slug).toBeDefined();
    }
    expect(getComparePage("no-existe")).toBeUndefined();
  });

  it("está completo en español y catalán, con metadescripciones ≤155", () => {
    bilingual(compareIndexCopy);
    bilingual(compareIndexFaq);
    bilingual(comparePageCopy);
    expect(compareIndexCopy.description.es.length).toBeLessThanOrEqual(155);
    expect(compareIndexCopy.description.ca.length).toBeLessThanOrEqual(155);
    for (const page of comparePages()) {
      bilingual(page, page.slug);
      expect(page.description.es.length, page.slug).toBeLessThanOrEqual(155);
      expect(page.description.ca.length, page.slug).toBeLessThanOrEqual(155);
      expect(page.faq.length).toBeGreaterThanOrEqual(3);
      for (const locale of ["es", "ca"] as const) {
        for (const slug of page.examSlugs) {
          const facts = examFactsForCompare(slug, locale);
          expect(facts?.name, slug).toBeTruthy();
          expect(facts?.exam, slug).toBeTruthy();
        }
      }
    }
  });

  it("el catalán de Mossos usa formas catalanas, no un calco", () => {
    const page = getComparePage("mossos-vs-guardia-urbana-vs-policia-local");
    expect(page?.h1.ca).toMatch(/Guàrdia Urbana/);
    expect(page?.h1.ca).toMatch(/policia local/);
    expect(page?.intro.ca).toMatch(/Ajuntament|oposicions/);
    expect(page?.answer.ca).not.toMatch(/Guardia Urbana/);
  });

  it("no inventa fechas: las que aparecen ya están en las guías o son la revisión", () => {
    const corpus = compareSourceCorpus();
    const dateLike =
      /\b\d{1,2}\/\d{1,2}\/\d{4}\b|\b\d{1,2} de [a-záéíóúñ]+ de \d{4}\b|\b\d{1,2} d'[a-záéíóúñ]+ de \d{4}\b/gi;
    const texts = [
      ...textsOf(compareIndexCopy),
      ...textsOf(compareIndexFaq),
      ...comparePages().flatMap((p) => textsOf(p)),
    ];
    for (const text of texts) {
      for (const match of text.match(dateLike) ?? []) {
        expect(corpus.includes(match) || match === "27/12/2026", `${match} ⊂ ${text}`).toBe(true);
      }
    }
  });
});
