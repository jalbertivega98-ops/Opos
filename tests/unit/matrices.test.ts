import { describe, expect, it } from "vitest";
import { generateItem } from "@/lib/learning/psycho/registry";
import { parseToken, verifyMatrix } from "@/lib/learning/psycho/matrices";
import { formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Difficulty } from "@/lib/learning/psycho/types";

const DIFFS = [1, 2, 3, 4, 5] as Difficulty[];

function visibleRows(cells: (string | null)[]) {
  return [0, 1, 2].map((r) => [0, 1, 2].map((c) => cells[r * 3 + c]));
}

describe("matrices", () => {
  it.each(DIFFS)("cientos de semillas verifican sin ambigüedad (dificultad %i)", (d) => {
    for (let seed = 0; seed < 300; seed++) {
      const item = generateItem("matrices", seed, d);
      const v = verifyMatrix(item);
      expect(v, `seed ${seed}: ${v.ok ? "" : v.reason}`).toEqual({ ok: true });
    }
  });

  it("en dificultad 1 nunca salen 3 filas idénticas", () => {
    for (let seed = 0; seed < 400; seed++) {
      const item = generateItem("matrices", seed, 1);
      if (item.presentation.kind !== "matrix") throw new Error("kind");
      const rows = visibleRows(item.presentation.cells);
      const same01 = rows[0].every((c, i) => c === rows[1][i]);
      const same02 = rows[0][0] === rows[2][0] && rows[0][1] === rows[2][1];
      expect(same01 && same02, `seed ${seed}`).toBe(false);
    }
  });

  it("el giro progresivo genera ítems válidos y se explica en español y catalán", () => {
    let found = 0;
    for (const d of [3, 4, 5] as Difficulty[]) {
      for (let seed = 0; seed < 400; seed++) {
        const item = generateItem("matrices", seed, d);
        if (item.explanation.key !== "matrix_prog_rot") continue;
        found += 1;
        expect(verifyMatrix(item).ok).toBe(true);
        if (item.presentation.kind !== "matrix") throw new Error("kind");
        const shapes = item.presentation.cells
          .filter((c): c is string => c !== null)
          .map((c) => parseToken(c).shape);
        expect(shapes.every((s) => s === "triangle" || s === "arrow")).toBe(true);
        const es = formatRuleCopy("es", item.explanation);
        const ca = formatRuleCopy("ca", item.explanation);
        expect(es).toMatch(/90°/);
        expect(ca).toMatch(/90°/);
        expect(es).toMatch(/horario/);
        expect(ca).toMatch(/horari/);
        if (found >= 12) break;
      }
      if (found >= 12) break;
    }
    expect(found).toBeGreaterThan(0);
  });
});
