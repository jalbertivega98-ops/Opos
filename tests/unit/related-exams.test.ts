import { describe, expect, it } from "vitest";
import {
  comingSoonFooterExams,
  homeInterviewLink,
  pick,
  relatedExamBlocks,
} from "@/lib/seo/related-exams";

describe("oposiciones relacionadas (enlazado interno)", () => {
  it("Mossos y Guardia Urbana enlazan a prisiones de Cataluña, en es y ca", () => {
    for (const slug of ["mossos-esquadra", "guardia-urbana-barcelona"] as const) {
      const block = relatedExamBlocks(slug).find((b) => b.id === "catalunya");
      expect(block, slug).toBeDefined();
      expect(block!.title.es).toBe("Otras oposiciones en Cataluña");
      expect(block!.title.ca).toBe("Altres oposicions a Catalunya");
      const dest = block!.links.map((l) => l.slug);
      expect(dest).toContain("serveis-penitenciaris-catalunya");
      expect(dest).not.toContain(slug);
      const prisiones = block!.links.find((l) => l.slug === "serveis-penitenciaris-catalunya")!;
      expect(pick("es", prisiones.name)).toMatch(/Prisiones de Cataluña/);
      expect(pick("ca", prisiones.name)).toMatch(/Presons de Catalunya/);
    }
  });

  it("Auxiliar y Administrativo del Estado enlazan a las fichas de la Generalitat", () => {
    for (const slug of ["auxiliar-administrativo-estado", "administrativo-estado"] as const) {
      const dest = relatedExamBlocks(slug).flatMap((b) => b.links.map((l) => l.slug));
      expect(dest).toEqual(["auxiliar-administratiu-generalitat", "administratiu-generalitat"]);
    }
  });

  it("Tramitación y Auxilio enlazan a Gestión Procesal", () => {
    for (const slug of ["tramitacion-procesal", "auxilio-judicial"] as const) {
      const dest = relatedExamBlocks(slug).flatMap((b) => b.links.map((l) => l.slug));
      expect(dest).toEqual(["gestion-procesal"]);
    }
  });

  it("una ficha sin bloque extra no inventa enlaces", () => {
    expect(relatedExamBlocks("guardia-civil-cabos-guardias")).toEqual([]);
    expect(relatedExamBlocks("tropa-marineria")).toEqual([]);
  });

  it("el pie cubre las tres fichas próximamente", () => {
    expect(comingSoonFooterExams().map((e) => e.slug)).toEqual([
      "auxiliar-administratiu-generalitat",
      "administratiu-generalitat",
      "gestion-procesal",
    ]);
    for (const exam of comingSoonFooterExams()) {
      expect(exam.name.es.length).toBeGreaterThan(3);
      expect(exam.name.ca.length).toBeGreaterThan(3);
    }
  });

  it("la portada tiene textos es/ca hacia /entrevista", () => {
    expect(homeInterviewLink.href).toBe("/entrevista");
    expect(homeInterviewLink.label.es.length).toBeGreaterThan(10);
    expect(homeInterviewLink.label.ca.length).toBeGreaterThan(10);
    expect(pick("ca", homeInterviewLink.label)).toBe(homeInterviewLink.label.ca);
  });
});
