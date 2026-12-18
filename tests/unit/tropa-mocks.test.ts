import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { buildPsychoMock, fixedSeeds, psychoSlots } from "@/lib/learning/mock/psycho";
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

describe("exámenes tipo fijos de Tropa (ADR-098)", () => {
  const sql = readFileSync(
    join(process.cwd(), "supabase/preview/104-tropa-examenes-tipo.sql"),
    "utf8",
  );
  const types = JSON.parse(/'(\{"kind":"psycho".*?\})'/.exec(sql)![1]).item_types;
  const exam = (n: number) => buildPsychoMock(105, fixedSeeds(2027000 + n * 7919), types);

  it("son 20 y usan el formato del simulacro completo", () => {
    expect(sql).toContain("generate_series(1, 20)");
    expect(types).toEqual(full[0].item_types);
  });

  it("cada examen sale igual en cada intento y distinto de los demás", () => {
    const seen = new Set<string>();
    for (let n = 1; n <= 20; n++) {
      const a = exam(n);
      expect(a).toHaveLength(105);
      expect(JSON.stringify(exam(n))).toBe(JSON.stringify(a));
      seen.add(JSON.stringify(a.map((i) => i.seed)));
    }
    expect(seen.size).toBe(20);
  });
});

describe("pack de 20 exámenes tipo de Tropa (ADR-099)", () => {
  const sql = readFileSync(
    join(process.cwd(), "supabase/preview/105-tropa-pack-examenes.sql"),
    "utf8",
  );
  it("el Premium solo abre los exámenes 1 a 4 y el pack cuesta 35,99 € de pago único", () => {
    expect(sql).toContain("included_in_premium = (substring(slug from '(\\d+)$')::int <= 4)");
    expect(sql).toMatch(/select p\.id, 3599, null/);
    expect(sql).toContain('\'{"set":"tropa-examenes-tipo"}\'');
  });
});
