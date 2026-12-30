import { describe, expect, it } from "vitest";
import { generateItem } from "@/lib/learning/psycho/registry";
import { ALPHABET, letterModDiff, verifyLetters } from "@/lib/learning/psycho/letters";
import { formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Difficulty, PsychoItem } from "@/lib/learning/psycho/types";

const DIFFS = [1, 2, 3, 4, 5] as Difficulty[];

function stepsOf(terms: string[]): number[] {
  const idx = terms.map((l) => ALPHABET.indexOf(l));
  return idx.slice(1).map((v, i) => v - idx[i]);
}

describe("series de letras", () => {
  it.each(DIFFS)("cientos de semillas verifican sin ambigüedad (dificultad %i)", (d) => {
    for (let seed = 0; seed < 300; seed++) {
      const item = generateItem("letters", seed, d);
      const v = verifyLetters(item);
      expect(v, `seed ${seed}: ${v.ok ? "" : v.reason}`).toEqual({ ok: true });
      expect(item.version).toBe(2);
    }
  });

  it("en dificultad 1 nunca hay paso aritmético ±1", () => {
    for (let seed = 0; seed < 400; seed++) {
      const item = generateItem("letters", seed, 1);
      if (item.presentation.kind !== "sequence") throw new Error("kind");
      const terms = item.presentation.terms;
      expect(terms.join(""), `seed ${seed}`).not.toMatch(/^ABCDEF/);
      const diffs = stepsOf(terms);
      const constant = diffs.every((s) => s === diffs[0]);
      if (constant) expect(Math.abs(diffs[0]), `seed ${seed}`).toBeGreaterThan(1);
    }
  });

  it("la vuelta cíclica genera ítems válidos y se explica en español y catalán", () => {
    let found = 0;
    for (const d of [4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 500; seed++) {
        const item = generateItem("letters", seed, d);
        if (!item.explanation.key.startsWith("letters_cyclic")) continue;
        found += 1;
        expect(verifyLetters(item).ok).toBe(true);
        if (item.presentation.kind !== "sequence") throw new Error("kind");
        const idx = item.presentation.terms.map((l) => ALPHABET.indexOf(l));
        const raw = idx.slice(1).map((v, i) => v - idx[i]);
        expect(
          raw.some((s) => Math.abs(s) > 10),
          `seed ${seed}`,
        ).toBe(true);
        const es = formatRuleCopy("es", item.explanation);
        const ca = formatRuleCopy("ca", item.explanation);
        expect(es).toMatch(/módulo 27|otro extremo|pasar de la Z|pasar de la A/);
        expect(ca).toMatch(/mòdul 27|altre extrem|passar de la Z|passar de la A/);
        expect(es).not.toEqual(ca);
        if (found >= 12) break;
      }
      if (found >= 12) break;
    }
    expect(found).toBeGreaterThan(0);
  });

  it("acepta W, Y, A, C, E → G con paso +2 y módulo 27", () => {
    const item: PsychoItem = {
      type: "letters",
      seed: 0,
      difficulty: 4,
      version: 2,
      presentation: { kind: "sequence", terms: ["W", "Y", "A", "C", "E"] },
      options: ["G", "F", "H", "Z"],
      answerIndex: 0,
      explanation: { key: "letters_cyclic", values: { step: "+2" } },
    };
    expect(letterModDiff(ALPHABET.indexOf("Y"), ALPHABET.indexOf("A"))).toBe(2);
    expect(verifyLetters(item)).toEqual({ ok: true });
    expect(verifyLetters({ ...item, answerIndex: 1 }).ok).toBe(false);
  });

  it("el segundo orden de niveles 4–5 no queda fijado a step 1 delta 1", () => {
    const seen = new Set<string>();
    for (const d of [4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 400; seed++) {
        const item = generateItem("letters", seed, d);
        if (!item.explanation.key.startsWith("letters_second_order")) continue;
        const step = Number(item.explanation.values?.step);
        const delta = Number(item.explanation.values?.delta);
        seen.add(`${step}:${delta}`);
        expect(Math.abs(step)).toBeGreaterThanOrEqual(1);
        expect(Math.abs(step)).toBeLessThanOrEqual(3);
        expect(Math.abs(delta)).toBeGreaterThanOrEqual(1);
        expect(Math.abs(delta)).toBeLessThanOrEqual(2);
      }
    }
    expect(seen.size).toBeGreaterThan(1);
    expect([...seen].some((k) => k !== "1:1")).toBe(true);
  });
});
