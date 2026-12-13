import { describe, expect, it } from "vitest";
import { INTERVIEW_CORPS } from "@/lib/interview/corps";
import { INTERVIEW_QUESTIONS, questionsFor } from "@/lib/interview/questions";
import {
  pairIsConsistent,
  PERSONALITY_ITEMS,
  reviewPersonality,
  sincerityIsExtreme,
} from "@/lib/interview/personality";

const SECURITY = [
  "guardia-civil-cabos-guardias",
  "policia-nacional-basica",
  "mossos-esquadra",
  "guardia-urbana-barcelona",
  "policia-local",
];

describe("entrevista y personalidad", () => {
  it("cubre las cinco oposiciones de seguridad y dice cuál tiene cada fase", () => {
    expect(INTERVIEW_CORPS.map((corps) => corps.slug)).toEqual(SECURITY);
    for (const corps of INTERVIEW_CORPS) {
      expect(corps.interview).toBe(true);
      expect(corps.personality).toBe(true);
      expect(corps.sources.length).toBeGreaterThan(0);
    }
    expect(INTERVIEW_CORPS.find((c) => c.slug === "policia-local")?.interviewDependsOnCall).toBe(
      true,
    );
    expect(INTERVIEW_CORPS.find((c) => c.slug === "mossos-esquadra")?.biodata).toBe(false);
    expect(INTERVIEW_CORPS.find((c) => c.slug === "guardia-civil-cabos-guardias")?.biodata).toBe(
      true,
    );
  });

  it("el banco de preguntas y de personalidad entra en borrador", () => {
    for (const question of INTERVIEW_QUESTIONS) {
      expect(question.status).toBe("draft");
      expect(question.aiGenerated).toBe(true);
    }
    for (const item of PERSONALITY_ITEMS) {
      expect(item.status).toBe("draft");
      expect(item.aiGenerated).toBe(true);
    }
    expect(questionsFor("guardia-civil-cabos-guardias").some((q) => q.id === "sacrificio")).toBe(
      true,
    );
    expect(questionsFor("mossos-esquadra").some((q) => q.id === "sacrificio")).toBe(false);
  });

  it("detecta un par coherente, uno contradictorio y una frase absoluta", () => {
    expect(pairIsConsistent(5, 1)).toBe(true);
    expect(pairIsConsistent(3, 3)).toBe(true);
    expect(pairIsConsistent(5, 5)).toBe(false);
    expect(sincerityIsExtreme(5)).toBe(true);
    expect(sincerityIsExtreme(2)).toBe(false);
    const review = reviewPersonality({ c1a: 5, c1b: 5, s1: 5 });
    expect(review.inconsistentPairs).toEqual(["c1"]);
    expect(review.extremeSincerity).toEqual(["s1"]);
    expect(review.answered).toBe(3);
  });
});
