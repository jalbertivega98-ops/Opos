import { describe, expect, it } from "vitest";
import { examGuides, getExamGuide } from "@/lib/seo/exam-guides";
import {
  examHasTestSeo,
  examTestContents,
  examTestLetter,
  examTestResourceLabel,
  getExamTestContent,
} from "@/lib/seo/exam-test-content";

describe("contenido SEO de los tests gratis por oposición", () => {
  it("cubre cada guía publicada, en es y ca, con resumen, 2-3 ejemplos y 3-4 FAQ", () => {
    for (const g of examGuides()) {
      const c = getExamTestContent(g.slug);
      expect(c, g.slug).toBeDefined();
      expect(c!.summary.es.length, g.slug).toBeGreaterThan(180);
      expect(c!.summary.ca.length, g.slug).toBeGreaterThan(180);
      expect(c!.practice.es && c!.practice.ca, g.slug).toBeTruthy();
      expect(c!.examples.length, g.slug).toBeGreaterThanOrEqual(2);
      expect(c!.examples.length, g.slug).toBeLessThanOrEqual(3);
      expect(c!.faq.length, g.slug).toBeGreaterThanOrEqual(3);
      expect(c!.faq.length, g.slug).toBeLessThanOrEqual(4);
      for (const ex of c!.examples) {
        expect(ex.options.length, g.slug).toBeGreaterThanOrEqual(3);
        expect(ex.correct, g.slug).toBeGreaterThanOrEqual(0);
        expect(ex.correct, g.slug).toBeLessThan(ex.options.length);
        expect(
          ex.stem.es && ex.stem.ca && ex.explanation.es && ex.explanation.ca,
          g.slug,
        ).toBeTruthy();
        for (const o of ex.options) expect(o.es && o.ca, g.slug).toBeTruthy();
      }
      for (const f of c!.faq) expect(f.q.es && f.q.ca && f.a.es && f.a.ca, g.slug).toBeTruthy();
    }
    for (const c of examTestContents()) expect(getExamGuide(c.slug), c.slug).toBeDefined();
  });

  it("distingue Administrativo C1 de Auxiliar C2", () => {
    const adm = getExamTestContent("administrativo-estado")!;
    const aux = getExamTestContent("auxiliar-administrativo-estado")!;
    expect(adm.summary.es).toMatch(/C1/);
    expect(adm.summary.es).toMatch(/Auxiliar/);
    expect(adm.summary.es).toMatch(/sin psicotécnicos|No hay psicotécnicos/i);
    expect(aux.summary.es).toMatch(/C2/);
    expect(aux.summary.es).toMatch(/Administrativo/);
    expect(aux.summary.es).toMatch(/psicotécnic/i);
    expect(adm.related?.some((r) => r.slug === "auxiliar-administrativo-estado")).toBe(true);
    expect(aux.related?.some((r) => r.slug === "administrativo-estado")).toBe(true);
  });

  it("no inventa páginas de test para oposiciones sin guía", () => {
    expect(examHasTestSeo("correos-personal-laboral")).toBe(false);
    expect(examHasTestSeo("auxiliar-administratiu-generalitat")).toBe(false);
    expect(examTestLetter(0)).toBe("A");
    expect(examTestResourceLabel("Mossos", "es")).toBe("Test gratis Mossos");
    expect(examTestResourceLabel("Mossos", "ca")).toBe("Test gratuït Mossos");
  });
});
