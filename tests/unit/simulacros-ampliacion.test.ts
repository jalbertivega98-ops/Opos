import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";

// Ampliación de simulacros de Hacienda, Prisiones de Cataluña y Bombers (28/12/2026)
const sql = (file: string) => readFileSync(join(process.cwd(), "supabase", file), "utf8");

const migration = sql("migrations/20261228000300_simulacros_hacienda_prisiones_bombers.sql");
const preview = sql("preview/113-simulacros-hacienda-prisiones-bombers.sql");

const NEW_SLUGS = [
  "aeat-simulacro-primer-ejercicio-2026-2",
  "aeat-simulacro-primer-ejercicio-2026-3",
  "aeat-simulacro-primer-ejercicio-2026-4",
  "pcat-simulacre-test-2026-2",
  "pcat-simulacre-test-2026-3",
  "pcat-simulacre-test-2026-4",
  "bomb-simulacre-coneixements-2026-2",
  "bomb-simulacre-coneixements-2026-3",
  "bomb-simulacre-coneixements-2026-4",
] as const;

const ORIGINAL_TEMARIO = [
  "aeat-simulacro-primer-ejercicio-2026",
  "pcat-simulacre-test-2026",
  "bomb-simulacre-coneixements-2026",
] as const;

describe("ampliación de simulacros de temario", () => {
  it("la preview 113- es la misma migración idempotente", () => {
    expect(preview).toBe(migration);
  });

  it("asigna tramos 0-3 de 4 a los simulacros de temario y no toca supuestos ni réplica", () => {
    expect(migration).toContain('{"bank_slice":{"index":0,"of":4}}');
    const sliceUpdate = migration.slice(
      migration.indexOf("-- Simulacro de temario original"),
      migration.indexOf("insert into public.products"),
    );
    for (const slug of ORIGINAL_TEMARIO) expect(sliceUpdate).toContain(`'${slug}'`);
    for (const slug of [
      "aeat-simulacro-supuestos-2026",
      "pcatsup-simulacre-suposit-2026",
      "bomb-simulacre-examen-2025",
    ]) {
      expect(sliceUpdate).not.toContain(slug);
    }
  });

  it("crea 3 simulacros nuevos por oposición, con tramos 1, 2 y 3", () => {
    for (const slug of NEW_SLUGS) expect(migration).toContain(`'${slug}'`);
    expect(migration).toContain("'index', v.idx, 'of', 4");
  });

  it("conserva el formato oficial y no reescribe los títulos originales", () => {
    expect(migration).toContain("mock_sliced_prefix_pool");
    expect(migration).toContain("is_free = false");
    expect(migration).toContain("included_in_premium = true");
    expect(migration).not.toContain(
      "Agentes de Hacienda · Simulacro del primer ejercicio (formato oficial)",
    );
    expect(migration).not.toContain(
      "Prisiones de Cataluña · Simulacro del test de conocimientos (60 preguntas)",
    );
    expect(migration).not.toContain(
      "Bombers de la Generalitat · Simulacro de la prueba de conocimientos (70 preguntas)",
    );
  });
});
