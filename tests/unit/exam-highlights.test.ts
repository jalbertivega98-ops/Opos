import { describe, expect, it } from "vitest";
import { examGuides, getExamGuide } from "@/lib/seo/exam-guides";
import { EXAM_HIGHLIGHTS } from "@/lib/seo/exam-highlights";

describe("cifras de las fichas (ADR-122)", () => {
  it("cada guía publicada tiene su franja y solo hay franjas de guías que existen", () => {
    for (const g of examGuides()) expect(EXAM_HIGHLIGHTS[g.slug], g.slug).toBeDefined();
    for (const slug of Object.keys(EXAM_HIGHLIGHTS)) expect(getExamGuide(slug), slug).toBeDefined();
  });

  it("la franja tiene de 3 a 4 datos y las cifras de 3 a 4 tarjetas, en los dos idiomas", () => {
    for (const [slug, h] of Object.entries(EXAM_HIGHLIGHTS)) {
      expect(h.strip.length, slug).toBeGreaterThanOrEqual(3);
      expect(h.strip.length, slug).toBeLessThanOrEqual(4);
      expect(h.figures.length, slug).toBeGreaterThanOrEqual(3);
      expect(h.figures.length, slug).toBeLessThanOrEqual(4);
      for (const x of [...h.strip, ...h.figures]) {
        expect(x.value.es && x.value.ca, slug).toBeTruthy();
        expect(x.label.es && x.label.ca, slug).toBeTruthy();
      }
    }
  });

  it("la comparativa enlaza solo fichas con guía e incluye la propia oposición", () => {
    for (const [slug, h] of Object.entries(EXAM_HIGHLIGHTS)) {
      if (!h.compare) continue;
      expect(
        h.compare.some((r) => r.slug === slug),
        slug,
      ).toBe(true);
      for (const r of h.compare) expect(getExamGuide(r.slug), r.slug).toBeDefined();
    }
  });

  it("no pone fechas de fin de plazo calculadas en los avisos", () => {
    for (const [slug, h] of Object.entries(EXAM_HIGHLIGHTS)) {
      expect(h.notice?.es ?? "", slug).not.toMatch(/hasta el|según nuestro cálculo/i);
    }
  });
});
