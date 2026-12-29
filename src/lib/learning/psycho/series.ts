/**
 * Psicotécnicos de series numéricas con solución verificable.
 *
 * - `generateSeries(seed, difficulty)` es puro y determinista: el servidor puede
 *   regenerar el ítem a partir de la semilla para corregir sin almacenar nada
 *   y sin enviar la respuesta al cliente.
 * - `verifySeries(item)` recalcula la solución y comprueba que el ítem no es
 *   ambiguo: ninguna otra regla del catálogo encaja con los términos mostrados
 *   prediciendo otra de las opciones.
 */
import { createRng, mixSeed, type Rng } from "../prng";

export type Difficulty = 1 | 2 | 3 | 4 | 5;

export type SeriesRule =
  | { kind: "arithmetic"; start: number; step: number }
  | { kind: "geometric"; start: number; ratio: number }
  | { kind: "alternating"; start: number; stepA: number; stepB: number }
  | { kind: "second_order"; start: number; step: number; delta: number }
  | { kind: "fibonacci"; a: number; b: number }
  | { kind: "interleaved"; startA: number; stepA: number; startB: number; stepB: number }
  | { kind: "mul_add"; start: number; ratio: number; add: number }
  | {
      kind: "mul_alt_add";
      start: number;
      ratio: number;
      add: number;
      first: "mul" | "add";
    };

export type SeriesItem = {
  type: "series";
  seed: number;
  difficulty: Difficulty;
  terms: number[]; // términos visibles
  options: number[]; // 4 opciones barajadas
  answerIndex: number; // índice de la correcta (NUNCA se envía al cliente)
  rule: SeriesRule; // explicación estructurada (i18n en la UI)
};

/** Vista pública: sin respuesta ni regla. */
export type PublicSeriesItem = Pick<
  SeriesItem,
  "type" | "seed" | "difficulty" | "terms" | "options"
>;

const MAX = 100_000;

/** Pasos aritméticos demasiado obvios para un psicotécnico de oposición. */
export const TRIVIAL_ARITHMETIC_STEPS = new Set([1, 2, 5, 10, -1, -2, -5, -10]);

const ARITH_STEPS_D1 = [-12, -11, -9, -8, -7, -6, -4, -3, 3, 4, 6, 7, 8, 9, 11, 12] as const;
const ARITH_STEPS_HIGH = [
  -16, -15, -14, -13, -12, -11, -9, -8, -7, -6, -4, -3, 3, 4, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16,
] as const;

export function termsOf(rule: SeriesRule, n: number): number[] {
  const out: number[] = [];
  switch (rule.kind) {
    case "arithmetic":
      for (let i = 0; i < n; i++) out.push(rule.start + i * rule.step);
      break;
    case "geometric":
      for (let i = 0, v = rule.start; i < n; i++, v *= rule.ratio) out.push(v);
      break;
    case "alternating":
      for (let i = 0, v = rule.start; i < n; i++) {
        out.push(v);
        v += i % 2 === 0 ? rule.stepA : rule.stepB;
      }
      break;
    case "second_order":
      for (let i = 0, v = rule.start, s = rule.step; i < n; i++) {
        out.push(v);
        v += s;
        s += rule.delta;
      }
      break;
    case "fibonacci":
      for (let i = 0, x = rule.a, y = rule.b; i < n; i++) {
        out.push(x);
        [x, y] = [y, x + y];
      }
      break;
    case "interleaved":
      for (let i = 0; i < n; i++)
        out.push(
          i % 2 === 0
            ? rule.startA + (i / 2) * rule.stepA
            : rule.startB + ((i - 1) / 2) * rule.stepB,
        );
      break;
    case "mul_add":
      for (let i = 0, v = rule.start; i < n; i++) {
        out.push(v);
        v = v * rule.ratio + rule.add;
      }
      break;
    case "mul_alt_add":
      for (let i = 0, v = rule.start; i < n; i++) {
        out.push(v);
        const mulTurn = rule.first === "mul" ? i % 2 === 0 : i % 2 === 1;
        v = mulTurn ? v * rule.ratio : v + rule.add;
      }
      break;
  }
  return out;
}

const KINDS_BY_DIFFICULTY: Record<Difficulty, SeriesRule["kind"][]> = {
  1: ["arithmetic", "alternating"],
  2: ["arithmetic", "geometric", "alternating"],
  3: ["alternating", "second_order", "geometric", "mul_add", "mul_alt_add"],
  4: ["second_order", "fibonacci", "interleaved", "alternating", "mul_add", "mul_alt_add"],
  5: ["interleaved", "fibonacci", "second_order", "mul_add", "mul_alt_add"],
};

function randomRule(rng: Rng, difficulty: Difficulty): SeriesRule {
  const kind = rng.pick(KINDS_BY_DIFFICULTY[difficulty]);
  const big = difficulty >= 4 ? 2 : 1;
  const nz = (min: number, max: number) => {
    let v = 0;
    while (v === 0) v = rng.int(min, max);
    return v;
  };
  switch (kind) {
    case "arithmetic":
      return {
        kind,
        start: rng.int(3, 28 * big),
        step: rng.pick(difficulty >= 4 ? ARITH_STEPS_HIGH : ARITH_STEPS_D1),
      };
    case "geometric":
      return { kind, start: rng.int(2, 6), ratio: rng.pick([2, 3, -2] as const) };
    case "alternating": {
      if (difficulty === 1) {
        const stepA = rng.pick([3, 4, 6, 7] as const);
        const stepB = rng.pick([-4, -3, -1, 3, 5, 6] as const);
        return { kind, start: rng.int(4, 36), stepA, stepB: stepB === stepA ? 5 : stepB };
      }
      return { kind, start: rng.int(1, 40), stepA: nz(2, 9 * big), stepB: nz(-8 * big, -1) };
    }
    case "second_order":
      return { kind, start: rng.int(1, 20), step: rng.int(1, 6), delta: nz(1, 3 * big) };
    case "fibonacci":
      return { kind, a: rng.int(1, 5), b: rng.int(2, 8) };
    case "interleaved":
      return {
        kind,
        startA: rng.int(1, 20),
        stepA: nz(2, 7 * big),
        startB: rng.int(30, 60),
        stepB: nz(-6 * big, -1),
      };
    case "mul_add": {
      const start = rng.int(1, difficulty >= 4 ? 6 : 4);
      const ratio = difficulty >= 4 ? rng.pick([2, 3] as const) : 2;
      let add = nz(-4, 5);
      if (start * ratio + add === start) add = add > 0 ? add + 1 : add - 1;
      return { kind, start, ratio, add };
    }
    case "mul_alt_add":
      return {
        kind,
        start: rng.int(2, 9),
        ratio: 2,
        add: rng.int(1, difficulty >= 4 ? 7 : 5),
        first: rng.pick(["mul", "add"] as const),
      };
  }
}

const intDiv = (num: number, den: number) => den !== 0 && num % den === 0;

/** Reglas candidatas que encajan con los términos dados (para detectar ambigüedad). */
export function fittingRules(terms: number[]): SeriesRule[] {
  const fits: SeriesRule[] = [];
  const eq = (rule: SeriesRule) => termsOf(rule, terms.length).every((v, i) => v === terms[i]);
  const [t0, t1, t2, t3] = terms;
  const candidates: SeriesRule[] = [
    { kind: "arithmetic", start: t0, step: t1 - t0 },
    { kind: "alternating", start: t0, stepA: t1 - t0, stepB: t2 - t1 },
    { kind: "second_order", start: t0, step: t1 - t0, delta: t2 - t1 - (t1 - t0) },
    { kind: "fibonacci", a: t0, b: t1 },
    { kind: "interleaved", startA: t0, stepA: t2 - t0, startB: t1, stepB: t3 - t1 },
  ];
  if (t0 !== 0 && Number.isInteger(t1 / t0))
    candidates.push({ kind: "geometric", start: t0, ratio: t1 / t0 });
  if (terms.length >= 3 && t1 !== t0 && intDiv(t2 - t1, t1 - t0)) {
    const ratio = (t2 - t1) / (t1 - t0);
    const add = t1 - t0 * ratio;
    if (ratio !== 0 && ratio !== 1 && add !== 0)
      candidates.push({ kind: "mul_add", start: t0, ratio, add });
  }
  if (terms.length >= 3 && t0 !== 0 && intDiv(t1, t0)) {
    const ratio = t1 / t0;
    const add = t2 - t1;
    if (ratio !== 0 && ratio !== 1 && add !== 0)
      candidates.push({ kind: "mul_alt_add", start: t0, ratio, add, first: "mul" });
  }
  if (terms.length >= 3 && t1 !== 0 && intDiv(t2, t1)) {
    const add = t1 - t0;
    const ratio = t2 / t1;
    if (ratio !== 0 && ratio !== 1 && add !== 0)
      candidates.push({ kind: "mul_alt_add", start: t0, ratio, add, first: "add" });
  }
  for (const c of candidates) if (eq(c)) fits.push(c);
  return fits;
}

export const nextTerm = (rule: SeriesRule, shown: number) => termsOf(rule, shown + 1)[shown];

function distractors(rng: Rng, correct: number, terms: number[], rule: SeriesRule): number[] {
  const last = terms[terms.length - 1];
  const prev = terms[terms.length - 2];
  const diff = last - prev;
  const pool = new Set<number>();
  const add = (n: number) => {
    if (Number.isSafeInteger(n) && n !== correct && Math.abs(n) <= MAX) pool.add(n);
  };

  switch (rule.kind) {
    case "arithmetic":
      add(last + rule.step + 1);
      add(last + rule.step - 1);
      add(last + rule.step + 2);
      add(last - rule.step);
      add(correct + rule.step);
      add(last + diff + 1);
      break;
    case "geometric":
      add(last * rule.ratio + 1);
      add(last * rule.ratio - 1);
      add(last + diff);
      add(last * (rule.ratio + 1));
      add(correct + Math.abs(rule.ratio));
      break;
    case "alternating": {
      const nextIsA = terms.length % 2 === 0;
      const used = nextIsA ? rule.stepA : rule.stepB;
      const other = nextIsA ? rule.stepB : rule.stepA;
      add(last + other);
      add(last + used + 1);
      add(last + used - 1);
      add(last + rule.stepA + rule.stepB);
      add(correct + other);
      break;
    }
    case "second_order":
      add(last + diff);
      add(last + diff + rule.delta + 1);
      add(last + diff + rule.delta - 1);
      add(correct + rule.delta);
      add(last + rule.step);
      break;
    case "fibonacci":
      add(last + prev);
      add(last + prev + 1);
      add(last + prev - 1);
      add(last + last);
      add(prev + prev);
      break;
    case "interleaved": {
      const nextFromA = terms.length % 2 === 0;
      add(nextFromA ? last + rule.stepB : last + rule.stepA);
      add(correct + (nextFromA ? rule.stepA : rule.stepB));
      add(correct + 1);
      add(correct - 1);
      add(last + diff);
      break;
    }
    case "mul_add":
      add(last * rule.ratio);
      add(last * rule.ratio + rule.add + 1);
      add(last * rule.ratio + rule.add - 1);
      add(last + rule.add);
      add((last + rule.add) * rule.ratio);
      add(last * rule.ratio - rule.add);
      break;
    case "mul_alt_add": {
      const nextIsMul = rule.first === "mul" ? terms.length % 2 === 0 : terms.length % 2 === 1;
      if (nextIsMul) {
        add(last + rule.add);
        add(last * rule.ratio + 1);
        add(last * rule.ratio - 1);
        add(last * rule.ratio + rule.add);
      } else {
        add(last * rule.ratio);
        add(last + rule.add + 1);
        add(last + rule.add - 1);
        add(last * rule.ratio + rule.add);
      }
      break;
    }
  }

  add(correct + 3);
  add(correct - 3);
  add(correct + 4);
  add(last + diff);
  add(correct + Math.abs(diff) || correct + 6);

  const unique = [...pool].filter((n) => n !== correct);
  return rng.shuffle(unique).slice(0, 3);
}

/** Comprueba corrección y no ambigüedad del ítem. */
export function verifySeries(item: SeriesItem): { ok: boolean; reason?: string } {
  const shown = item.terms.length;
  const expected = nextTerm(item.rule, shown);
  if (!termsOf(item.rule, shown).every((v, i) => v === item.terms[i]))
    return { ok: false, reason: "terms" };
  if (item.options[item.answerIndex] !== expected) return { ok: false, reason: "answer" };
  if (new Set(item.options).size !== item.options.length)
    return { ok: false, reason: "duplicate_options" };
  if (item.options.some((o) => !Number.isSafeInteger(o) || Math.abs(o) > MAX))
    return { ok: false, reason: "range" };
  for (const alt of fittingRules(item.terms)) {
    const other = nextTerm(alt, shown);
    if (other !== expected && item.options.includes(other))
      return { ok: false, reason: "ambiguous" };
  }
  return { ok: true };
}

export function generateSeries(seed: number, difficulty: Difficulty): SeriesItem {
  for (let attempt = 0; attempt < 400; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const rule = randomRule(rng, difficulty);
    if (rule.kind === "arithmetic" && TRIVIAL_ARITHMETIC_STEPS.has(rule.step)) continue;
    if (rule.kind === "alternating" && rule.stepA === rule.stepB) continue;
    const shown = difficulty >= 4 ? 7 : 6;
    const terms = termsOf(rule, shown);
    const correct = nextTerm(rule, shown);
    if ([...terms, correct].some((v) => !Number.isSafeInteger(v) || Math.abs(v) > MAX)) continue;
    if (new Set(terms).size < 3) continue;
    if (terms.every((v, i) => i === 0 || v === terms[i - 1])) continue;
    const picked = distractors(rng, correct, terms, rule);
    if (picked.length < 3) continue;
    const options = rng.shuffle([correct, ...picked]);
    const item: SeriesItem = {
      type: "series",
      seed,
      difficulty,
      terms,
      options,
      answerIndex: options.indexOf(correct),
      rule,
    };
    if (verifySeries(item).ok) return item;
  }
  throw new Error(`No se pudo generar una serie válida (seed=${seed}, difficulty=${difficulty})`);
}

export const toPublic = ({
  type,
  seed,
  difficulty,
  terms,
  options,
}: SeriesItem): PublicSeriesItem => ({
  type,
  seed,
  difficulty,
  terms,
  options,
});
