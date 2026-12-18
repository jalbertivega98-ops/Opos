import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { psychoSlots } from "@/lib/learning/mock/psycho";
import { PSYCHO_TYPES } from "@/lib/learning/psycho/types";

// Simulacros de Tropa y Marinería definidos en los SQL de la preview (ADR-096 y ADR-097)
function configs(file: string) {
  const sql = readFileSync(join(process.cwd(), "supabase/preview", file), "utf8");
  return [...sql.matchAll(/'(\{"kind":"psycho".*?\})'/g)].map(
    (m) =>
      JSON.parse(m[1]) as {
        questions: number;
        minutes: number;
        pass_mark: number;
        item_types: Record<string, number>;
      },
  );
}

const full = configs("102-tropa-marineria.sql");
const extra = configs("103-tropa-simulacros-aptitud.sql");

describe("simulacros de Tropa y Marinería", () => {
  it("hay un completo, un exprés y 7 por aptitud", () => {
    expect(full).toHaveLength(1);
    expect(extra).toHaveLength(8);
    expect(extra.filter((c) => c.questions === 15)).toHaveLength(7);
    expect(extra.filter((c) => c.questions === 35)).toHaveLength(1);
  });

  it("las cantidades por tipo suman las preguntas y usan tipos que existen", () => {
    for (const c of [...full, ...extra]) {
      const sum = Object.values(c.item_types).reduce((a, b) => a + b, 0);
      expect(sum).toBe(c.questions);
      for (const t of Object.keys(c.item_types)) expect(PSYCHO_TYPES).toContain(t);
      expect(psychoSlots(c.questions, c.item_types)).toHaveLength(c.questions);
      expect(c.pass_mark).toBe(0);
      // 7 minutos por cada 15 ejercicios, redondeando hacia arriba
      expect(c.minutes).toBe(Math.ceil((c.questions * 7) / 15));
    }
  });

  it("los 7 simulacros por aptitud juntos son el simulacro completo", () => {
    const minis = extra.filter((c) => c.questions === 15);
    const merged: Record<string, number> = {};
    for (const c of minis)
      for (const [t, n] of Object.entries(c.item_types)) merged[t] = (merged[t] ?? 0) + n;
    expect(merged).toEqual(full[0].item_types);
  });
});
