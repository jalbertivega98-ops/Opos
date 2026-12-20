import { describe, expect, it } from "vitest";
import { INTERVIEW_CORPS } from "@/lib/interview/corps";
import { interviewCorpsSeo, interviewIndexSeo } from "@/lib/interview/seo";
import {
  pairIsConsistent,
  PERSONALITY_ITEMS,
  reviewPersonality,
  sincerityIsExtreme,
} from "@/lib/interview/personality";
import { hasInterviewPremium, visibleSlice } from "@/lib/interview/preview";
import { INTERVIEW_QUESTIONS, questionsFor } from "@/lib/interview/questions";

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

  it("sin Premium solo viaja la muestra; con Premium, el banco entero", () => {
    const questions = questionsFor("guardia-civil-cabos-guardias");
    const free = visibleSlice(questions, false, 2);
    const paid = visibleSlice(questions, true, 2);
    expect(free.visible).toHaveLength(2);
    expect(free.locked).toBe(questions.length - 2);
    expect(free.visible.map((q) => q.id)).toEqual(["norma", "error"]);
    expect(paid.locked).toBe(0);
    expect(paid.visible).toHaveLength(questions.length);
    const phrases = visibleSlice(PERSONALITY_ITEMS, false, 3);
    expect(phrases.visible.map((item) => item.id)).toEqual(["c1a", "c1b", "c2a"]);
    expect(phrases.locked).toBe(PERSONALITY_ITEMS.length - 3);
  });

  it("el Premium vigente de esa oposición (o el global) abre la sección", () => {
    const now = Date.parse("2026-12-13T12:00:00Z");
    const active = {
      status: "active",
      current_period_end: "2027-01-01T00:00:00Z",
      product: { exam_body_id: "exam", slug: "premium-gc" },
    };
    expect(hasInterviewPremium([active], "premium-gc", now)).toBe(true);
    expect(hasInterviewPremium([active], "premium-mossos", now)).toBe(false);
    expect(
      hasInterviewPremium(
        [{ ...active, product: { exam_body_id: null, slug: "premium" } }],
        "premium-mossos",
        now,
      ),
    ).toBe(true);
    expect(hasInterviewPremium([{ ...active, status: "past_due" }], "premium-gc", now)).toBe(false);
    expect(
      hasInterviewPremium(
        [{ ...active, current_period_end: "2026-01-01T00:00:00Z" }],
        "premium-gc",
        now,
      ),
    ).toBe(false);
    expect(hasInterviewPremium([], "premium-gc", now)).toBe(false);
  });

  it("las preguntas de práctica son redacción propia", () => {
    for (const question of INTERVIEW_QUESTIONS) {
      expect(question.status).toBe("published");
      expect(question.aiGenerated).toBe(true);
    }
    for (const item of PERSONALITY_ITEMS) {
      expect(item.status).toBe("published");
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
    const review = reviewPersonality({ c1a: 5, c1b: 5, s1: 5 }, PERSONALITY_ITEMS);
    expect(review.inconsistentPairs).toEqual(["c1"]);
    expect(review.extremeSincerity).toEqual(["s1"]);
    expect(review.answered).toBe(3);
  });

  it("cada cuerpo tiene un banco amplio, sin ids repetidos y con los pares completos", () => {
    for (const slug of SECURITY) expect(questionsFor(slug).length).toBeGreaterThanOrEqual(15);
    const ids = INTERVIEW_QUESTIONS.map((q) => q.id);
    expect(new Set(ids).size).toBe(ids.length);
    const itemIds = PERSONALITY_ITEMS.map((item) => item.id);
    expect(new Set(itemIds).size).toBe(itemIds.length);
    const pairs = new Map<string, boolean[]>();
    for (const item of PERSONALITY_ITEMS) {
      if (item.kind !== "consistency") continue;
      expect(item.pairId).toBeTruthy();
      pairs.set(item.pairId!, [...(pairs.get(item.pairId!) ?? []), Boolean(item.reversed)]);
    }
    for (const flags of pairs.values()) expect(flags.sort()).toEqual([false, true]);
    expect(questionsFor("mossos-esquadra").some((q) => q.id === "biodata")).toBe(false);
  });

  it("cada página de entrevista tiene título, descripción y FAQ en es y ca", () => {
    const pages = [interviewIndexSeo, ...SECURITY.map((slug) => interviewCorpsSeo[slug]!)];
    expect(Object.keys(interviewCorpsSeo).sort()).toEqual([...SECURITY].sort());
    for (const page of pages) {
      for (const locale of ["es", "ca"] as const) {
        expect(page.title[locale].length).toBeGreaterThan(20);
        expect(page.title[locale].length).toBeLessThanOrEqual(70);
        expect(page.description[locale].length).toBeGreaterThan(70);
        expect(page.description[locale].length).toBeLessThanOrEqual(180);
        expect(page.h1[locale].length).toBeGreaterThan(10);
        const haystack = `${page.title[locale]} ${page.description[locale]}`.toLowerCase();
        if (locale === "es") {
          expect(haystack).toMatch(/entrevista personal/);
          expect(haystack).toMatch(/test de personalidad/);
        } else {
          expect(haystack).toMatch(/entrevista personal/);
          expect(haystack).toMatch(/test de personalitat/);
        }
      }
      expect(page.faq.length).toBeGreaterThanOrEqual(3);
      for (const item of page.faq) {
        expect(item.q.es.length).toBeGreaterThan(10);
        expect(item.q.ca.length).toBeGreaterThan(10);
        expect(item.a.es.length).toBeGreaterThan(20);
        expect(item.a.ca.length).toBeGreaterThan(20);
      }
    }
    expect(interviewIndexSeo.title.es).not.toBe(interviewCorpsSeo["mossos-esquadra"]!.title.es);
  });
});
