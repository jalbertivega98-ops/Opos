import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { normalizeCampaign } from "@/lib/analytics/traffic";
import { examHasPsycho, examHasPsychoMock } from "@/lib/catalog/exam-format";
import { getExamGuide, relatedExamGuides } from "@/lib/seo/exam-guides";
import { upcomingDates } from "@/lib/seo/upcoming-dates";

// Agentes de la Hacienda Pública (ADR-121): ficha, simulacros y campañas
const sql = (file: string) => readFileSync(join(process.cwd(), "supabase/preview", file), "utf8");

type Quota = { topic_prefix: string; questions: number };
type MockConfig = {
  questions: number;
  minutes: number;
  penalty: number;
  pass_mark: number;
  max_mark: number;
  topic_prefix: string;
  quotas?: Quota[];
};

const mocks = [
  ...sql("108-agentes-hacienda-productos.sql").matchAll(/'(\{"questions".*?\})'/g),
].map((m) => JSON.parse(m[1]) as MockConfig);

describe("Agentes de la Hacienda Pública", () => {
  it("tiene guía con los datos del BOE y sin psicotécnicos", () => {
    const g = getExamGuide("agentes-hacienda");
    expect(g).toBeDefined();
    expect(g!.sources[0].url).toContain("BOE-A-2026-26950");
    expect(g!.facts.some((f) => f.value.es.includes("1.065"))).toBe(true);
    expect(g!.psychoTypes).toHaveLength(0);
    expect(examHasPsycho("agentes-hacienda")).toBe(false);
    expect(examHasPsychoMock("agentes-hacienda")).toBe(false);
    expect(relatedExamGuides("agentes-hacienda").map((r) => r.slug)).toContain(
      "administrativo-estado",
    );
  });

  it("el simulacro del primer ejercicio sigue la base 7: 80 preguntas, 90 min, −1/4, 5 de 10", () => {
    const first = mocks.find((c) => c.questions === 80)!;
    expect(first).toMatchObject({ minutes: 90, penalty: 0.25, pass_mark: 5, max_mark: 10 });
    const quotas = first.quotas!;
    expect(quotas.length).toBeLessThanOrEqual(60);
    expect(quotas.reduce((a, q) => a + q.questions, 0)).toBe(80);
    const specific = quotas.filter((q) => q.topic_prefix.startsWith("aeat-"));
    expect(specific).toHaveLength(20);
    expect(specific.reduce((a, q) => a + q.questions, 0)).toBe(55);
    // los supuestos prácticos no entran en el test
    expect(specific.every((q) => /^aeat-\d{2}-$/.test(q.topic_prefix))).toBe(true);
  });

  it("la práctica de supuestos solo saca preguntas del tema de supuestos", () => {
    const cases = mocks.find((c) => c.topic_prefix === "aeat-supuestos")!;
    expect(cases).toMatchObject({ questions: 20, penalty: 0.25 });
  });

  it("sin fin de plazo calculado: la ficha solo da el texto oficial y la portada lo enseña en enero", () => {
    // 106- lo cargaba con nuestro cálculo; 110- lo quita (solo fechas oficiales, ADR-122).
    expect(sql("110-agentes-sin-fecha-calculada.sql")).toContain("set application_end = null");
    expect(
      getExamGuide("agentes-hacienda")!
        .calendar.map((c) => c.value.es)
        .join(" "),
    ).not.toContain("25/01/2027");
    const dates = upcomingDates("es", new Date("2027-01-10T10:00:00Z"));
    expect(dates.map((d) => d.slug)).toContain("agentes-hacienda");
    expect(upcomingDates("es", new Date("2027-01-26T10:00:00Z")).map((d) => d.slug)).not.toContain(
      "agentes-hacienda",
    );
  });

  it("agrupa las campañas de Hacienda", () => {
    expect(normalizeCampaign("agentes-hacienda")).toBe("hacienda");
    expect(normalizeCampaign("Hacienda")).toBe("hacienda");
  });
});
