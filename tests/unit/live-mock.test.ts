import { describe, expect, it } from "vitest";
import {
  cohortCutoff,
  competitionRank,
  formatLiveNumber,
  liveMark,
  madridWallToDate,
  percentile,
  windowError,
} from "@/lib/live-mock/rank";
import { liveCopy } from "@/lib/live-mock/copy";
import {
  parseLivePaper,
  parseLiveRanking,
  parseLiveResult,
  parseLiveReview,
} from "@/lib/live-mock/schema";

const edition = {
  id: "11111111-1111-4111-8111-111111111111",
  slug: "mossos-vivo-1",
  title: "Simulacro",
  title_ca: "Simulacre",
  exam_id: "22222222-2222-4222-8222-222222222222",
  exam_slug: "mossos",
  exam_name: "Mossos",
  exam_name_ca: "Mossos",
  opens_at: "2026-12-21T10:00:00+00:00",
  closes_at: "2026-12-21T12:00:00+00:00",
  questions: 4,
  minutes: 30,
  penalty: 0.25,
  pass_mark: 5,
  max_mark: 10,
};

const score = {
  correct: 3,
  wrong: 1,
  blank: 0,
  void: 0,
  score: 2.75,
  mark: 6.88,
  passed: true,
  place: 2,
  percentile: 25,
  participants: 4,
  cohort_cutoff: 6.88,
  passed_count: 2,
  topics: null,
};

function result(overrides: Record<string, unknown> = {}) {
  return {
    found: true,
    phase: "closed",
    premium: false,
    participated: true,
    entry_id: "33333333-3333-4333-8333-333333333333",
    alias: "Opositor ABCD",
    status: "submitted",
    playable: false,
    can_join: false,
    needs_premium: false,
    edition,
    score,
    ...overrides,
  };
}

describe("nota y ránking del simulacro en vivo", () => {
  it("calcula la nota como el simulacro oficial", () => {
    expect(liveMark(3, 1, 4, 0.25, 10)).toEqual({ score: 2.75, mark: 6.88 });
    expect(liveMark(4, 0, 4, 0.25, 10).mark).toBe(10);
    expect(liveMark(0, 4, 4, 0.25, 10).mark).toBe(0);
  });

  it("puesto, percentil y umbral del 30 %", () => {
    const marks = [10, 6.88, 6.88, 4];
    expect(competitionRank(marks, 6.88)).toBe(2);
    expect(percentile(marks, 6.88)).toBe(25);
    expect(percentile(marks, 10)).toBe(75);
    expect(cohortCutoff(marks)).toBe(6.88);
    expect(cohortCutoff([8])).toBeNull();
    expect(cohortCutoff([9, 4, 1])).toBe(9);
  });

  it("interpreta la hora de Madrid", () => {
    expect(madridWallToDate("2026-01-15T12:00")?.toISOString()).toBe("2026-01-15T11:00:00.000Z");
    expect(madridWallToDate("2026-07-15T12:00")?.toISOString()).toBe("2026-07-15T10:00:00.000Z");
    expect(madridWallToDate("2026-03-29T02:30")).toBeNull();
    const opens = madridWallToDate("2026-07-15T10:00")!;
    const closes = madridWallToDate("2026-07-15T12:00")!;
    expect(windowError(opens, closes)).toBeNull();
    expect(windowError(closes, opens)).toBe("order");
    expect(windowError(opens, new Date(opens.getTime() + 60_000))).toBe("short");
  });

  it("tiene los mismos textos en castellano y en catalán", () => {
    const es = liveCopy("es");
    const ca = liveCopy("ca");
    expect(Object.keys(es).sort()).toEqual(Object.keys(ca).sort());
    expect(es.title).not.toBe(ca.title);
    expect(formatLiveNumber("es", 6.88)).toBe("6,88");
    expect(formatLiveNumber("ca", 6.88)).toBe("6,88");
  });
});

describe("el cliente no recibe lo que es de Premium o de después del cierre", () => {
  it("rechaza la nota mientras la ventana sigue abierta", () => {
    expect(() => parseLiveResult(result({ phase: "open", playable: true, score }))).toThrow(
      /no válido/,
    );
  });

  it("rechaza el desglose por temas si no hay Premium", () => {
    expect(() =>
      parseLiveResult(
        result({
          score: {
            ...score,
            topics: [
              {
                slug: "t",
                title: "Tema",
                title_ca: null,
                correct: 1,
                wrong: 0,
                blank: 0,
                total: 1,
              },
            ],
          },
        }),
      ),
    ).toThrow(/no válido/);
  });

  it("deja la nota básica y tira los campos de más", () => {
    const parsed = parseLiveResult({
      ...result(),
      user_id: "secret",
      score: { ...score, answer: 1 },
    });
    expect(parsed.found).toBe(true);
    if (!parsed.found || !parsed.score) throw new Error("falta la nota");
    expect(parsed.score.mark).toBe(6.88);
    expect(parsed.score.topics).toBeNull();
    expect(parsed).not.toHaveProperty("user_id");
    expect(parsed.score).not.toHaveProperty("answer");
  });

  it("no devuelve la revisión ni el ránking antes de tiempo", () => {
    expect(() =>
      parseLiveReview({
        unlocked: false,
        items: [
          {
            position: 0,
            topic: null,
            topic_ca: null,
            stem: "¿?",
            options: ["a", "b"],
            chosen: 0,
            answer: 1,
            explanation: "secreto",
            ref: null,
          },
        ],
      }),
    ).toThrow(/no válido/);
    expect(parseLiveReview({ unlocked: false, items: [] })).toEqual({ unlocked: false, items: [] });
    expect(() =>
      parseLiveRanking({
        ready: false,
        participants: 0,
        pass_mark: 5,
        max_mark: 10,
        cohort_cutoff: null,
        passed_count: null,
        rows: [{ alias: "Ana", mark: 8, place: 1, percentile: 0, mine: false }],
      }),
    ).toThrow(/no válido/);
    expect(() =>
      parseLivePaper({
        ok: false,
        remaining_ms: 0,
        items: [{ position: 0, stem: "¿?", options: ["a"], chosen: null }],
      }),
    ).toThrow(/no válido/);
  });
});
