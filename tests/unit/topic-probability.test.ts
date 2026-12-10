import { describe, expect, it } from "vitest";
import { isValidDraw, probabilityAtLeast, topicsNeeded } from "@/lib/seo/topic-probability";

describe("calculadora de probabilidad de temas (ADR-082)", () => {
  it("coincide con la hipergeométrica en casos conocidos", () => {
    // 1 tema de 10 estudiado, sale 1: 10 %.
    expect(probabilityAtLeast({ total: 10, studied: 1, drawn: 1, need: 1 })).toBeCloseTo(0.1, 10);
    // 90 temas, 45 estudiados, salen 2: 1 − C(45,2)/C(90,2) = 1 − 990/4005.
    expect(probabilityAtLeast({ total: 90, studied: 45, drawn: 2, need: 1 })).toBeCloseTo(
      1 - 990 / 4005,
      10,
    );
    // Los dos tienen que ser de los estudiados: C(45,2)/C(90,2).
    expect(probabilityAtLeast({ total: 90, studied: 45, drawn: 2, need: 2 })).toBeCloseTo(
      990 / 4005,
      10,
    );
  });

  it("extremos: sin estudiar es 0 y con todo estudiado es 1", () => {
    expect(probabilityAtLeast({ total: 60, studied: 0, drawn: 3, need: 1 })).toBe(0);
    expect(probabilityAtLeast({ total: 60, studied: 60, drawn: 3, need: 3 })).toBeCloseTo(1, 10);
    // Si quedan menos temas sin estudiar que bolas, sale seguro alguno estudiado.
    expect(probabilityAtLeast({ total: 10, studied: 8, drawn: 3, need: 1 })).toBeCloseTo(1, 10);
  });

  it("temas necesarios para una probabilidad objetivo", () => {
    const k = topicsNeeded({ total: 90, drawn: 2, need: 1 }, 0.9);
    expect(probabilityAtLeast({ total: 90, studied: k, drawn: 2, need: 1 })).toBeGreaterThanOrEqual(
      0.9,
    );
    expect(probabilityAtLeast({ total: 90, studied: k - 1, drawn: 2, need: 1 })).toBeLessThan(0.9);
  });

  it("rechaza entradas imposibles", () => {
    expect(isValidDraw({ total: 10, studied: 11, drawn: 1, need: 1 })).toBe(false);
    expect(isValidDraw({ total: 10, studied: 5, drawn: 2, need: 3 })).toBe(false);
    expect(isValidDraw({ total: 0, studied: 0, drawn: 1, need: 1 })).toBe(false);
    expect(isValidDraw({ total: 10.5, studied: 1, drawn: 1, need: 1 })).toBe(false);
    expect(Number.isNaN(probabilityAtLeast({ total: 5, studied: 1, drawn: 6, need: 1 }))).toBe(
      true,
    );
  });
});
