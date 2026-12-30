import { describe, expect, it } from "vitest";
import { generateItem } from "@/lib/learning/psycho/registry";
import { formatProblemCopy, formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Difficulty } from "@/lib/learning/psycho/types";

describe("formatRuleCopy", () => {
  it("explica mul_add y mul_alt_add en español y catalán", () => {
    expect(formatRuleCopy("es", { key: "mul_add", values: { ratio: 2, add: 1 } })).toBe(
      "Cada término se multiplica por 2 y se suma 1.",
    );
    expect(formatRuleCopy("ca", { key: "mul_add", values: { ratio: 2, add: -1 } })).toBe(
      "Cada terme es multiplica per 2 i es resta 1.",
    );
    expect(
      formatRuleCopy("es", { key: "mul_alt_add", values: { ratio: 2, add: 2, first: "mul" } }),
    ).toMatch(/multiplicar por 2/);
    expect(
      formatRuleCopy("ca", { key: "mul_alt_add", values: { ratio: 2, add: 2, first: "add" } }),
    ).toMatch(/començant/);
  });

  it("las series de niveles 3–5 con reglas nuevas se explican en ambos idiomas", () => {
    let found = 0;
    for (const d of [3, 4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 300; seed++) {
        const item = generateItem("series", seed, d);
        if (item.explanation.key !== "mul_add" && item.explanation.key !== "mul_alt_add") continue;
        found += 1;
        const es = formatRuleCopy("es", item.explanation);
        const ca = formatRuleCopy("ca", item.explanation);
        expect(es).toBeTruthy();
        expect(ca).toBeTruthy();
        expect(es).not.toEqual(ca);
        if (found >= 8) break;
      }
      if (found >= 8) break;
    }
    expect(found).toBeGreaterThan(0);
  });

  it("deja pasar las claves antiguas", () => {
    expect(formatRuleCopy("es", { key: "arithmetic", values: { step: "+3" } })).toBeNull();
    expect(formatProblemCopy("es", "numeric_percent", { p: 25, n: 80 })).toBeNull();
  });

  it("explica la vuelta cíclica y las plantillas numéricas nuevas", () => {
    expect(formatRuleCopy("es", { key: "letters_cyclic", values: { step: "+2" } })).toMatch(
      /módulo 27/,
    );
    expect(formatRuleCopy("ca", { key: "letters_cyclic_n", values: { step: "-2" } })).toMatch(/Ñ/);
    expect(
      formatProblemCopy("es", "numeric_successive_percent", { n: 200, p1: 10, p2: 10, mode: 1 }),
    ).toMatch(/sube un 10 %/);
    expect(
      formatProblemCopy("ca", "numeric_proportional_share", {
        total: 180,
        a: 2,
        b: 3,
        c: 4,
        which: 1,
      }),
    ).toMatch(/més gran/);
  });
});
