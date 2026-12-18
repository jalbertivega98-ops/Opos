import { describe, expect, it } from "vitest";
import { createTranslator } from "next-intl";
import es from "../../messages/es.json";
import ca from "../../messages/ca.json";
import { solveMechanical } from "@/lib/learning/psycho/mechanical";
import { MEMORY_SECONDS, solveMemory } from "@/lib/learning/psycho/memory";
import { generateItem, getGenerator } from "@/lib/learning/psycho/registry";
import type { Difficulty, PsychoType } from "@/lib/learning/psycho/types";

const TYPES: PsychoType[] = ["mechanical", "memory"];
const DIFFS = [1, 2, 3, 4, 5] as Difficulty[];

describe("razonamiento mecánico", () => {
  it("resuelve engranajes, palancas, poleas y rampas ideales", () => {
    expect(solveMechanical("gears", { a: 40, r: 30, b: 20 })).toBe(60);
    expect(solveMechanical("train", { a: 60, r: 10, b: 45, c: 20 })).toBe(30);
    expect(solveMechanical("lever", { w: 30, d1: 2, d2: 3 })).toBe(20);
    expect(solveMechanical("pulley", { w: 80, n: 2 })).toBe(20);
    expect(solveMechanical("incline", { w: 100, h: 2, l: 10 })).toBe(20);
    // sin resultado entero no hay ítem
    expect(solveMechanical("lever", { w: 10, d1: 1, d2: 3 })).toBeNull();
  });
});

describe("memoria visual", () => {
  const cells = ["4K", "7B", "2M", "9T", "5P", "3R"];
  it("lee la casilla pedida y la opción ausente mirando el cuadro", () => {
    const pos = {
      kind: "memory" as const,
      key: "memory_position",
      values: { row: 2, col: 1 },
      seconds: MEMORY_SECONDS,
      cols: 3,
      cells,
    };
    expect(solveMemory(pos, [])).toBe("9T");
    const absent = { ...pos, key: "memory_absent", values: undefined };
    expect(solveMemory(absent, ["4K", "8Z", "2M", "3R"])).toBe("8Z");
    // dos opciones ausentes: ambiguo
    expect(solveMemory(absent, ["4K", "8Z", "1A", "3R"])).toBeNull();
  });
});

describe("generadores de Tropa y Marinería", () => {
  it("todos los ítems se verifican y tienen 4 opciones distintas", () => {
    for (const type of TYPES)
      for (const d of DIFFS)
        for (let i = 0; i < 150; i++) {
          const item = generateItem(type, i * 7919 + d, d);
          expect(item.options).toHaveLength(4);
          expect(new Set(item.options).size).toBe(4);
          expect(getGenerator(type)!.verify(item).ok, `${type} d=${d} seed=${item.seed}`).toBe(
            true,
          );
        }
  });

  it("son deterministas", () => {
    for (const type of TYPES)
      expect(generateItem(type, 1234, 3)).toEqual(generateItem(type, 1234, 3));
  });

  it("cubren todas las plantillas", () => {
    const keys = new Set<string>();
    for (const type of TYPES)
      for (let i = 0; i < 400; i++) {
        const p = generateItem(type, i, ((i % 5) + 1) as Difficulty).presentation;
        if (p.kind === "text" || p.kind === "memory") keys.add(p.key);
      }
    expect([...keys].sort()).toEqual(
      [
        "mechanical_gears",
        "mechanical_incline",
        "mechanical_lever",
        "mechanical_pulley",
        "mechanical_train",
        "memory_absent",
        "memory_position",
      ].sort(),
    );
  });

  it("los enunciados y explicaciones existen en castellano y catalán", () => {
    for (const [locale, messages] of [
      ["es", es],
      ["ca", ca],
    ] as const) {
      const t = createTranslator({ locale, messages, namespace: "psycho" }) as unknown as (
        key: string,
        values?: Record<string, string | number>,
      ) => string;
      for (const type of TYPES) {
        expect(t(`types.${type}.name`)).not.toMatch(/psycho\./);
        for (let i = 0; i < 100; i++) {
          const item = generateItem(type, i, ((i % 5) + 1) as Difficulty);
          const p = item.presentation;
          if (p.kind !== "text" && p.kind !== "memory") throw new Error("kind");
          expect(t(`problems.${p.key}`, p.values)).not.toMatch(/\{/);
          expect(t(`rules.${item.explanation.key}`, item.explanation.values)).not.toMatch(/\{/);
        }
      }
    }
  });
});
