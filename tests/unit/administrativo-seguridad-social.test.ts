import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { normalizeCampaign } from "@/lib/analytics/traffic";
import { examHasPsycho, examHasPsychoMock } from "@/lib/catalog/exam-format";
import { getExamGuide, relatedExamGuides } from "@/lib/seo/exam-guides";
import { getExamHighlights } from "@/lib/seo/exam-highlights";
import { upcomingDates } from "@/lib/seo/upcoming-dates";

// Administrativo de la Seguridad Social (ADR-131): ficha, simulacros y campañas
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
  bank_slice?: { index: number; of: number };
};

const mocks = [
  ...sql("116-administrativo-seguridad-social-productos.sql").matchAll(/'(\{"questions".*?\})'/g),
].map((m) => JSON.parse(m[1]) as MockConfig);

describe("Administrativo de la Seguridad Social", () => {
  it("tiene guía con los datos del BOE y sin psicotécnicos", () => {
    const g = getExamGuide("administrativo-seguridad-social");
    expect(g).toBeDefined();
    expect(g!.sources[0].url).toContain("BOE-A-2026-27055");
    expect(g!.facts.some((f) => f.value.es.includes("1.100"))).toBe(true);
    expect(g!.psychoTypes).toHaveLength(0);
    expect(examHasPsycho("administrativo-seguridad-social")).toBe(false);
    expect(examHasPsychoMock("administrativo-seguridad-social")).toBe(false);
    expect(relatedExamGuides("administrativo-seguridad-social").map((r) => r.slug)).toContain(
      "administrativo-estado",
    );
    expect(getExamHighlights("administrativo-seguridad-social")?.strip[0].value.es).toBe("1.100");
  });

  it("4 simulacros de la primera parte (70 preguntas, −1/4, 25 de 50) sin repetir banco", () => {
    const first = mocks.filter((c) => c.questions === 70);
    expect(first).toHaveLength(4);
    expect(first.map((c) => c.bank_slice?.index).sort()).toEqual([0, 1, 2, 3]);
    for (const c of first) {
      expect(c).toMatchObject({ minutes: 93, penalty: 0.25, pass_mark: 25, max_mark: 50 });
      const quotas = c.quotas!;
      expect(quotas.reduce((a, q) => a + q.questions, 0)).toBe(70);
      const specific = quotas.filter((q) => /^segsoc-s\d{2}-$/.test(q.topic_prefix));
      expect(specific).toHaveLength(13);
      expect(specific.reduce((a, q) => a + q.questions, 0)).toBe(40);
      // con 20 preguntas por tema y 4 tramos, ningún cupo de un tema propio pasa de 5
      for (const q of quotas.filter((x) => x.topic_prefix.startsWith("segsoc-")))
        expect(q.questions).toBeLessThanOrEqual(5);
      // el supuesto práctico no entra en la primera parte
      expect(quotas.some((q) => q.topic_prefix.startsWith("segsoc-supuestos"))).toBe(false);
    }
  });

  it("el simulacro del supuesto solo saca preguntas del tema de supuestos", () => {
    const cases = mocks.find((c) => c.topic_prefix === "segsoc-supuestos")!;
    expect(cases).toMatchObject({ questions: 20, minutes: 27, penalty: 0.25, max_mark: 50 });
  });

  it("solo texto oficial del plazo: sin fecha calculada en la ficha ni en la convocatoria", () => {
    const ficha = sql("114-administrativo-seguridad-social.sql");
    expect(ficha).toMatch(/'2026-12-25', null, null/);
    expect(
      getExamGuide("administrativo-seguridad-social")!
        .calendar.map((c) => c.value.es)
        .join(" "),
    ).not.toMatch(/26\/01\/2027/);
    expect(upcomingDates("es", new Date("2027-01-10T10:00:00Z")).map((d) => d.slug)).toContain(
      "administrativo-seguridad-social",
    );
  });

  it("agrupa las campañas de Seguridad Social", () => {
    expect(normalizeCampaign("administrativo-seguridad-social")).toBe("seguridad-social");
    expect(normalizeCampaign("Seguridad-Social")).toBe("seguridad-social");
  });
});
