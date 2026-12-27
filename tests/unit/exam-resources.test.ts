import { describe, expect, it } from "vitest";
import { examResources } from "@/lib/seo/exam-resources";

describe("examResources (ADR-119)", () => {
  it("Mossos enlaza ficha, psicotécnicos, pruebas físicas y entrevista", () => {
    const kinds = examResources("mossos-esquadra").map((r) => r.kind);
    expect(kinds).toEqual(
      expect.arrayContaining(["guide", "test", "psycho", "physical", "interview"]),
    );
    expect(examResources("mossos-esquadra").find((r) => r.kind === "test")?.href).toBe(
      "/oposiciones/mossos-esquadra/test",
    );
    expect(examResources("mossos-esquadra").find((r) => r.kind === "interview")?.href).toBe(
      "/entrevista/mossos-esquadra",
    );
  });

  it("Auxiliar del Estado enlaza su calculadora y los tests por ley", () => {
    const res = examResources("auxiliar-administrativo-estado");
    expect(res.some((r) => r.kind === "calc")).toBe(true);
    expect(res.some((r) => r.kind === "test")).toBe(true);
    expect(res.some((r) => r.href === "/test/constitucion-espanola")).toBe(true);
  });

  it("no repite enlaces y empieza por la ficha", () => {
    for (const slug of [
      "mossos-esquadra",
      "auxiliar-administrativo-estado",
      "bombers-generalitat",
    ]) {
      const hrefs = examResources(slug).map((r) => r.href);
      expect(new Set(hrefs).size).toBe(hrefs.length);
      expect(hrefs[0]).toBe(`/oposiciones/${slug}`);
    }
  });
});
