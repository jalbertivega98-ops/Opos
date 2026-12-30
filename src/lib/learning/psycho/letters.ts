/**
 * Series de letras sobre el alfabeto español de 27 letras (con Ñ).
 * Las reglas operan sobre la posición de cada letra y reutilizan el motor de
 * series numéricas (mismas reglas, misma detección de ambigüedad). En niveles
 * 4–5 el alfabeto puede dar la vuelta (Z → A / A → Z) con módulo 27.
 */
import { createRng, mixSeed, type Rng } from "../prng";
import { fittingRules, nextTerm, termsOf, type SeriesRule } from "./series";
import {
  verifyCommon,
  type Difficulty,
  type Explanation,
  type PsychoGenerator,
  type PsychoItem,
} from "./types";

export const ALPHABET = "ABCDEFGHIJKLMNÑOPQRSTUVWXYZ";
const N = ALPHABET.length; // 27
const N_INDEX = ALPHABET.indexOf("Ñ");

const sign = (n: number) => (n > 0 ? `+${n}` : String(n));

const mod = (n: number) => ((n % N) + N) % N;

/** Paso más corto en el círculo de 27 letras (−13…13). */
export function letterModDiff(from: number, to: number): number {
  let d = mod(to - from);
  if (d > N / 2) d -= N;
  return d;
}

const KINDS: Record<Difficulty, SeriesRule["kind"][]> = {
  1: ["arithmetic", "alternating"],
  2: ["arithmetic", "alternating"],
  3: ["alternating", "interleaved", "arithmetic"],
  4: ["interleaved", "second_order", "alternating", "arithmetic"],
  5: ["second_order", "interleaved", "arithmetic"],
};

const D1_ARITH_STEPS = [-4, -3, -2, 2, 3, 4] as const;
const D1_ALT: { stepA: number; stepB: number }[] = [
  { stepA: 3, stepB: -1 },
  { stepA: 4, stepB: -2 },
  { stepA: 4, stepB: -1 },
  { stepA: 3, stepB: -2 },
  { stepA: -3, stepB: 1 },
  { stepA: -4, stepB: 2 },
];

function randomRule(rng: Rng, d: Difficulty): { rule: SeriesRule; wrap: boolean } {
  const wrap = d >= 4 && rng.next() < 0.38;
  const kind = wrap ? "arithmetic" : rng.pick(KINDS[d]);
  const nz = (min: number, max: number) => {
    let v = 0;
    while (v === 0) v = rng.int(min, max);
    return v;
  };
  switch (kind) {
    case "arithmetic": {
      if (wrap) {
        const step = rng.pick([-4, -3, -2, 2, 3, 4] as const);
        const start = step > 0 ? rng.int(N - 8, N - 1) : rng.int(0, 7);
        return { rule: { kind, start, step }, wrap: true };
      }
      const step = d === 1 ? rng.pick(D1_ARITH_STEPS) : nz(-4, 4);
      const start = step > 0 ? rng.int(0, 10) : rng.int(16, 26);
      return { rule: { kind, start, step }, wrap: false };
    }
    case "alternating": {
      if (d === 1) {
        const pair = rng.pick(D1_ALT);
        return {
          rule: { kind, start: rng.int(4, 18), stepA: pair.stepA, stepB: pair.stepB },
          wrap: false,
        };
      }
      return {
        rule: { kind, start: rng.int(0, 12), stepA: rng.int(2, 5), stepB: nz(-3, -1) },
        wrap: false,
      };
    }
    case "interleaved":
      return {
        rule: {
          kind,
          startA: rng.int(0, 6),
          stepA: rng.int(1, 3),
          startB: rng.int(14, 26),
          stepB: nz(-3, -1),
        },
        wrap: false,
      };
    case "second_order": {
      const dir = rng.pick([1, -1] as const);
      const step = dir * rng.int(1, 3);
      const delta = dir * rng.int(1, 2);
      const start = dir > 0 ? rng.int(0, 6) : rng.int(20, 26);
      return { rule: { kind, start, step, delta }, wrap: false };
    }
    default:
      return { rule: { kind: "arithmetic", start: 0, step: 2 }, wrap: false };
  }
}

const toLetter = (i: number) => ALPHABET[i];

function letterTerms(rule: SeriesRule, n: number, wrap: boolean): number[] | null {
  const raw = termsOf(rule, n);
  if (!wrap) {
    if (raw.some((v) => v < 0 || v >= N)) return null;
    return raw;
  }
  return raw.map(mod);
}

function crossesN(indices: number[], wrap: boolean): boolean {
  for (let i = 1; i < indices.length; i++) {
    const a = indices[i - 1];
    const b = indices[i];
    if (!wrap) {
      if (a < N_INDEX && b >= N_INDEX) return true;
      if (a >= N_INDEX && b < N_INDEX) return true;
      continue;
    }
    const step = letterModDiff(a, b);
    const dir = Math.sign(step) || 1;
    let p = a;
    for (let s = 0; s < Math.abs(step); s++) {
      const next = mod(p + dir);
      const wrapsAround = (p === N - 1 && next === 0) || (p === 0 && next === N - 1);
      if (!wrapsAround) {
        if (p < N_INDEX && next >= N_INDEX) return true;
        if (p >= N_INDEX && next < N_INDEX) return true;
      }
      p = next;
    }
  }
  return false;
}

function explanation(rule: SeriesRule, crosses: boolean, wrap: boolean): Explanation {
  const base = ((): Explanation => {
    if (wrap && rule.kind === "arithmetic") {
      return { key: "letters_cyclic", values: { step: sign(rule.step) } };
    }
    switch (rule.kind) {
      case "arithmetic":
        return { key: "letters_arithmetic", values: { step: sign(rule.step) } };
      case "alternating":
        return {
          key: "letters_alternating",
          values: { stepA: sign(rule.stepA), stepB: sign(rule.stepB) },
        };
      case "interleaved":
        return {
          key: "letters_interleaved",
          values: {
            startA: toLetter(rule.startA),
            stepA: sign(rule.stepA),
            startB: toLetter(rule.startB),
            stepB: sign(rule.stepB),
          },
        };
      case "second_order":
        return { key: "letters_second_order", values: { step: rule.step, delta: rule.delta } };
      default:
        return { key: "letters_arithmetic", values: { step: "+2" } };
    }
  })();
  return crosses ? { key: `${base.key}_n`, values: base.values } : base;
}

function distractorPool(answer: number, wrap: boolean, rng: Rng): string[] {
  const pool = new Set<string>();
  const deltas = rng.shuffle([1, -1, 2, -2, 3, -3]);
  for (const delta of deltas) {
    const j = wrap ? mod(answer + delta) : answer + delta;
    if (j >= 0 && j < N) pool.add(toLetter(j));
  }
  pool.delete(toLetter(answer));
  // el error típico de olvidar la Ñ queda cubierto por ±1
  const near = [mod(answer + 1), mod(answer - 1)]
    .filter((j) => wrap || (j >= 0 && j < N))
    .map(toLetter)
    .filter((l) => l !== toLetter(answer));
  const ordered = [...near, ...[...pool].filter((l) => !near.includes(l))];
  return ordered;
}

function build(seed: number, d: Difficulty): { item: PsychoItem } | null {
  for (let attempt = 0; attempt < 400; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const { rule, wrap } = randomRule(rng, d);
    const shown = rule.kind === "second_order" ? 5 : d >= 4 ? 7 : 6;
    const visible = letterTerms(rule, shown, wrap);
    const answerSeq = letterTerms(rule, shown + 1, wrap);
    if (!visible || !answerSeq) continue;
    if (wrap) {
      const raw = termsOf(rule, shown + 1);
      if (!raw.some((v) => v < 0 || v >= N)) continue; // la vuelta tiene que verse
    }
    if (d === 1 && rule.kind === "arithmetic" && Math.abs(rule.step) === 1) continue;
    if (visible.some((v, i) => i > 0 && v === visible[i - 1])) continue;
    if (new Set(visible).size < 4) continue;
    const answer = answerSeq[shown];
    const correct = toLetter(answer);
    const crosses = crossesN(answerSeq, wrap);
    const distractors = distractorPool(answer, wrap, rng).slice(0, 3);
    if (distractors.length < 3) continue;
    const options = rng.shuffle([correct, ...distractors]);
    const item: PsychoItem = {
      type: "letters",
      seed,
      difficulty: d,
      version: 2,
      presentation: { kind: "sequence", terms: visible.map(toLetter) },
      options,
      answerIndex: options.indexOf(correct),
      explanation: explanation(rule, crosses, wrap),
    };
    if (verifyLetters(item).ok) return { item };
  }
  return null;
}

const LETTER_RULE_KINDS = new Set(["arithmetic", "alternating", "interleaved", "second_order"]);

function simulateWrap(rule: SeriesRule, n: number): number[] {
  return termsOf(rule, n).map(mod);
}

function fitsWrap(rule: SeriesRule, idx: number[]): boolean {
  const got = simulateWrap(rule, idx.length);
  return got.every((v, i) => v === idx[i]);
}

/** Predicciones (índice 0–26) de todas las reglas de letras que encajan, con o sin vuelta. */
export function letterPredictions(idx: number[]): Set<number> {
  const preds = new Set<number>();
  const linear = fittingRules(idx).filter((r) => LETTER_RULE_KINDS.has(r.kind));
  for (const r of linear) {
    const p = nextTerm(r, idx.length);
    if (p >= 0 && p < N) preds.add(p);
  }

  if (idx.length >= 3) {
    const step = letterModDiff(idx[0], idx[1]);
    if (step !== 0) {
      const arith: SeriesRule = { kind: "arithmetic", start: idx[0], step };
      if (fitsWrap(arith, idx)) preds.add(mod(idx[idx.length - 1] + step));
    }

    const stepA = letterModDiff(idx[0], idx[1]);
    const stepB = letterModDiff(idx[1], idx[2]);
    if (stepA !== 0 || stepB !== 0) {
      const alt: SeriesRule = { kind: "alternating", start: idx[0], stepA, stepB };
      if (fitsWrap(alt, idx)) {
        const nextIsA = idx.length % 2 === 0;
        preds.add(mod(idx[idx.length - 1] + (nextIsA ? stepA : stepB)));
      }
    }

    const s0 = letterModDiff(idx[0], idx[1]);
    const s1 = letterModDiff(idx[1], idx[2]);
    const delta = s1 - s0;
    if (s0 !== 0 || delta !== 0) {
      const so: SeriesRule = { kind: "second_order", start: idx[0], step: s0, delta };
      if (fitsWrap(so, idx)) {
        const raw = termsOf(so, idx.length + 1);
        preds.add(mod(raw[idx.length]));
      }
    }

    // La intercalada lineal ya entra por fittingRules. En módulo, el salto
    // corto entre las dos series se confundiría con un paso pequeño, así que
    // solo se acepta si los pasos recuperados coinciden con la serie lineal
    // o si alguna posición intermedia se sale del alfabeto sin módulo.
    if (idx.length >= 4) {
      const linearStepA = idx[2] - idx[0];
      const linearStepB = idx[3] - idx[1];
      const wrapStepA = letterModDiff(idx[0], idx[2]);
      const wrapStepB = letterModDiff(idx[1], idx[3]);
      if (wrapStepA === linearStepA && wrapStepB === linearStepB) {
        const inter: SeriesRule = {
          kind: "interleaved",
          startA: idx[0],
          stepA: wrapStepA,
          startB: idx[1],
          stepB: wrapStepB,
        };
        if (fitsWrap(inter, idx)) {
          const raw = termsOf(inter, idx.length + 1);
          const next = raw[idx.length];
          if (next >= 0 && next < N) preds.add(next);
        }
      }
    }
  }

  return preds;
}

export function verifyLetters(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  if (item.presentation.kind !== "sequence") return { ok: false as const, reason: "presentation" };
  const idx = item.presentation.terms.map((l) => ALPHABET.indexOf(l));
  if (idx.some((i) => i < 0) || item.options.some((o) => !ALPHABET.includes(o) || o.length !== 1))
    return { ok: false as const, reason: "alphabet" };
  const predictions = letterPredictions(idx);
  if (predictions.size === 0) return { ok: false as const, reason: "no_rule" };
  const expected = ALPHABET.indexOf(item.options[item.answerIndex]);
  if (!predictions.has(expected)) return { ok: false as const, reason: "answer" };
  // ninguna otra regla razonable puede apuntar a otra opción
  for (const p of predictions) {
    if (p !== expected && item.options.includes(toLetter(p)))
      return { ok: false as const, reason: "ambiguous" };
  }
  return { ok: true as const };
}

export const letters: PsychoGenerator = {
  type: "letters",
  version: 2,
  generate(seed, difficulty) {
    const b = build(seed, difficulty);
    if (!b) throw new Error(`No se pudo generar una serie de letras (seed=${seed})`);
    return b.item;
  },
  verify: verifyLetters,
};
