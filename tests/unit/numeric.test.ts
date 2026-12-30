import { describe, expect, it } from "vitest";
import { generateItem } from "@/lib/learning/psycho/registry";
import { solveNumeric, verifyNumeric } from "@/lib/learning/psycho/numeric";
import { formatProblemCopy, formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Difficulty } from "@/lib/learning/psycho/types";

const DIFFS = [1, 2, 3, 4, 5] as Difficulty[];
const TRIVIAL = new Set([10, 20, 50]);

describe("razonamiento numérico", () => {
  it.each(DIFFS)("cientos de semillas verifican y dan enteros (dificultad %i)", (d) => {
    for (let seed = 0; seed < 300; seed++) {
      const item = generateItem("numeric", seed, d);
      const v = verifyNumeric(item);
      expect(v, `seed ${seed}: ${v.ok ? "" : v.reason}`).toEqual({ ok: true });
      expect(item.version).toBe(2);
      if (item.presentation.kind !== "text") throw new Error("kind");
      const template = item.presentation.key.replace("numeric_", "") as Parameters<
        typeof solveNumeric
      >[0];
      const answer = solveNumeric(template, item.presentation.values as Record<string, number>);
      expect(Number.isInteger(answer)).toBe(true);
      expect(item.options[item.answerIndex]).toBe(String(answer));
      expect(new Set(item.options).size).toBe(item.options.length);
    }
  });

  it("en dificultad 1 no salen porcentajes triviales", () => {
    for (let seed = 0; seed < 400; seed++) {
      const item = generateItem("numeric", seed, 1);
      if (item.presentation.kind !== "text") throw new Error("kind");
      const key = item.presentation.key;
      const values = item.presentation.values as Record<string, number>;
      if (key === "numeric_percent") {
        expect(TRIVIAL.has(values.p), `seed ${seed} p=${values.p}`).toBe(false);
        expect(values.n).toBeGreaterThan(40);
        expect(`${values.p}% de ${values.n}`).not.toBe("50% de 40");
        expect(`${values.p}% de ${values.n}`).not.toBe("10% de 20");
      }
    }
  });

  it("el doble porcentaje sucesivo y el reparto proporcional salen en 3–5 y se explican en es/ca", () => {
    let successive = 0;
    let share = 0;
    for (const d of [3, 4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 500; seed++) {
        const item = generateItem("numeric", seed, d);
        if (item.presentation.kind !== "text") throw new Error("kind");
        if (item.presentation.key === "numeric_successive_percent") {
          successive += 1;
          expect(verifyNumeric(item).ok).toBe(true);
          const values = item.presentation.values as Record<string, number>;
          const answer = solveNumeric("successive_percent", values);
          const linear =
            values.mode === 1
              ? (values.n * (100 + values.p1 - values.p2)) / 100
              : values.mode === 2
                ? (values.n * (100 - values.p1 - values.p2)) / 100
                : (values.n * (100 - values.p1 + values.p2)) / 100;
          if (Number.isInteger(linear) && linear !== answer)
            expect(item.options).toContain(String(linear));
          const esStem = formatProblemCopy("es", item.presentation.key, values);
          const caStem = formatProblemCopy("ca", item.presentation.key, values);
          const es = formatRuleCopy("es", item.explanation);
          const ca = formatRuleCopy("ca", item.explanation);
          expect(esStem).toMatch(/después|descuento/);
          expect(caStem).toMatch(/després|descompte/);
          expect(es).toMatch(/porcentajes/);
          expect(ca).toMatch(/percentatges/);
        }
        if (item.presentation.key === "numeric_proportional_share") {
          share += 1;
          expect(verifyNumeric(item).ok).toBe(true);
          const values = item.presentation.values as Record<string, number>;
          const esStem = formatProblemCopy("es", item.presentation.key, values);
          const caStem = formatProblemCopy("ca", item.presentation.key, values);
          const es = formatRuleCopy("es", item.explanation);
          const ca = formatRuleCopy("ca", item.explanation);
          expect(esStem).toMatch(/proporcionales/);
          expect(caStem).toMatch(/proporcionals/);
          expect(es).toMatch(/parte/);
          expect(ca).toMatch(/part/);
        }
        if (successive >= 8 && share >= 8) break;
      }
      if (successive >= 8 && share >= 8) break;
    }
    expect(successive).toBeGreaterThan(0);
    expect(share).toBeGreaterThan(0);
  });
});
