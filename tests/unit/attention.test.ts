import { describe, expect, it } from "vitest";
import { generateItem } from "@/lib/learning/psycho/registry";
import {
  countPairOccurrences,
  solveAttention,
  verifyAttention,
} from "@/lib/learning/psycho/attention";
import { formatProblemCopy, formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Difficulty } from "@/lib/learning/psycho/types";

const DIFFS = [1, 2, 3, 4, 5] as Difficulty[];
const LEVEL1_OK = new Set(["C", "G", "O", "Q", "E", "F", "P", "B"]);
const FORBIDDEN_D1 = /[AXT]/;

describe("atención y concentración", () => {
  it.each(DIFFS)("cientos de semillas verifican (dificultad %i)", (d) => {
    for (let seed = 0; seed < 300; seed++) {
      const item = generateItem("attention", seed, d);
      const v = verifyAttention(item);
      expect(v, `seed ${seed}: ${v.ok ? "" : v.reason}`).toEqual({ ok: true });
      expect(item.version).toBe(2);
      expect(item.options).toHaveLength(4);
      expect(new Set(item.options).size).toBe(4);
      if (item.presentation.kind !== "grid") throw new Error("kind");
      const answer = solveAttention(item.presentation);
      expect(item.options[item.answerIndex]).toBe(String(answer));
    }
  });

  it("en dificultad 1 hay 4 filas, símbolos confundibles y nunca A/X/O/T como conjunto trivial", () => {
    for (let seed = 0; seed < 400; seed++) {
      const item = generateItem("attention", seed, 1);
      if (item.presentation.kind !== "grid") throw new Error("kind");
      expect(item.presentation.key).toBe("attention_count");
      expect(item.presentation.rows).toHaveLength(4);
      const chars = item.presentation.rows.join("");
      expect(chars, `seed ${seed}`).not.toMatch(FORBIDDEN_D1);
      expect(
        [...chars].every((c) => LEVEL1_OK.has(c)),
        `seed ${seed} ${chars}`,
      ).toBe(true);
      expect(chars).not.toMatch(/^[AXOT]+$/);
    }
  });

  it("en niveles 2–5 aparecen referencias alfanuméricas verificables", () => {
    let found = 0;
    for (const d of [2, 3, 4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 400; seed++) {
        const item = generateItem("attention", seed, d);
        if (item.presentation.kind !== "grid") throw new Error("kind");
        if (item.presentation.key !== "attention_pairs_alnum") continue;
        found += 1;
        expect(verifyAttention(item).ok).toBe(true);
        expect(item.presentation.rows.some((r) => /EXP-|[A-Z]\d{4}[A-Z]/.test(r))).toBe(true);
        const es = formatProblemCopy("es", item.presentation.key, item.presentation.values);
        const ca = formatProblemCopy("ca", item.presentation.key, item.presentation.values);
        expect(es).toMatch(/expediente|matrícula/);
        expect(ca).toMatch(/expedient|matrícula/);
        expect(formatRuleCopy("es", item.explanation)).toMatch(/parejas idénticas/);
        expect(formatRuleCopy("ca", item.explanation)).toMatch(/parelles idèntiques/);
        if (found >= 12) break;
      }
      if (found >= 12) break;
    }
    expect(found).toBeGreaterThan(0);
  });

  it("en niveles 4–5 el conteo de pareja de 2 caracteres es exacto e índice a índice", () => {
    expect(countPairOccurrences(["dpdp", "pdpd"], "dp")).toBe(3);
    expect(countPairOccurrences(["ddd"], "dd")).toBe(2);
    expect(
      solveAttention({
        kind: "grid",
        key: "attention_pair_count",
        values: { target: "69" },
        rows: ["6969", "9669"],
      }),
    ).toBe(3);

    let found = 0;
    for (const d of [4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 500; seed++) {
        const item = generateItem("attention", seed, d);
        if (item.presentation.kind !== "grid") throw new Error("kind");
        if (item.presentation.key !== "attention_pair_count") continue;
        found += 1;
        const target = String(item.presentation.values?.target ?? "");
        expect(target).toHaveLength(2);
        const counted = countPairOccurrences(item.presentation.rows, target);
        expect(counted).toBe(solveAttention(item.presentation));
        expect(item.options[item.answerIndex]).toBe(String(counted));
        const es = formatProblemCopy("es", item.presentation.key, item.presentation.values);
        const ca = formatProblemCopy("ca", item.presentation.key, item.presentation.values);
        expect(es).toContain(target);
        expect(es).toMatch(/solapan/);
        expect(ca).toContain(target);
        expect(ca).toMatch(/solapen/);
        expect(formatRuleCopy("es", item.explanation)).toMatch(/índice a índice/);
        expect(formatRuleCopy("ca", item.explanation)).toMatch(/índex a índex/);
        if (found >= 12) break;
      }
      if (found >= 12) break;
    }
    expect(found).toBeGreaterThan(0);
  });
});
