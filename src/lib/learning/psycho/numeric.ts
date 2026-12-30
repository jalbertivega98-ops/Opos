/**
 * Razonamiento numérico: problemas breves con plantillas parametrizadas.
 * Todas las respuestas son enteras y se recalculan a partir de los parámetros.
 * Los distractores modelan errores típicos (proporción directa en vez de
 * inversa, sumar el descuento, olvidar un paso…).
 */
import { createRng, mixSeed, type Rng } from "../prng";
import { verifyCommon, type Difficulty, type PsychoGenerator, type PsychoItem } from "./types";

export type NumericTemplate =
  | "percent"
  | "discount"
  | "rule3"
  | "inverse"
  | "speed"
  | "average"
  | "mixture"
  | "successive_percent"
  | "proportional_share";

const BY_DIFFICULTY: Record<Difficulty, NumericTemplate[]> = {
  1: ["percent", "discount", "rule3"],
  2: ["percent", "discount", "rule3"],
  3: [
    "discount",
    "speed",
    "inverse",
    "average",
    "successive_percent",
    "successive_percent",
    "proportional_share",
    "proportional_share",
  ],
  4: [
    "inverse",
    "average",
    "speed",
    "mixture",
    "successive_percent",
    "successive_percent",
    "proportional_share",
    "proportional_share",
  ],
  5: [
    "mixture",
    "inverse",
    "average",
    "successive_percent",
    "successive_percent",
    "proportional_share",
    "proportional_share",
  ],
};

type Problem = {
  template: NumericTemplate;
  values: Record<string, number>;
  answer: number;
  traps: number[];
};

const D1_PERCENTS = [15, 25, 30, 35, 40, 60, 75] as const;
const TRIVIAL_D1_PERCENTS = new Set([10, 20, 50]);

function applyPercent(n: number, p: number, up: boolean): number {
  return up ? (n * (100 + p)) / 100 : (n * (100 - p)) / 100;
}

/** Fuente de verdad: calcula la respuesta a partir de los parámetros. */
export function solveNumeric(template: NumericTemplate, v: Record<string, number>): number {
  switch (template) {
    case "percent":
      return (v.p * v.n) / 100;
    case "discount":
      return v.price - (v.price * v.d) / 100;
    case "rule3":
      return (v.b * v.c) / v.a;
    case "inverse":
      return (v.w * v.t) / v.w2;
    case "speed":
      return (v.km / v.h) * v.h2;
    case "average":
      return (v.k * v.m + v.x) / (v.k + 1);
    case "mixture":
      return (v.q1 * v.p1 + v.q2 * v.p2) / (v.q1 + v.q2);
    case "successive_percent": {
      const firstUp = v.mode === 1;
      const secondUp = v.mode === 3;
      const mid = applyPercent(v.n, v.p1, firstUp);
      return applyPercent(mid, v.p2, secondUp);
    }
    case "proportional_share": {
      const sum = v.a + v.b + v.c;
      const parts = [v.a, v.b, v.c];
      const target = v.which === 1 ? Math.max(...parts) : Math.min(...parts);
      return (v.total * target) / sum;
    }
  }
}

function pickDivisible(rng: Rng, p: number, min: number, max: number): number | null {
  const opts: number[] = [];
  for (let n = min; n <= max; n++) if ((p * n) % 100 === 0) opts.push(n);
  return opts.length ? rng.pick(opts) : null;
}

function make(rng: Rng, template: NumericTemplate, d: Difficulty): Problem {
  const big = d >= 4 ? 2 : 1;
  switch (template) {
    case "percent": {
      const p = rng.pick(d === 1 ? D1_PERCENTS : [5, 15, 25, 30, 35, 40, 60, 75]);
      const n =
        d === 1
          ? (pickDivisible(rng, p, 36, 180) ?? 80)
          : rng.int(2, 20 * big) * (p % 2 === 0 ? 10 : 20);
      const values = { p, n };
      const answer = solveNumeric(template, values);
      return { template, values, answer, traps: [n - answer, answer * 2, answer + 10] };
    }
    case "discount": {
      const d2 = rng.pick(d === 1 ? [15, 25, 30, 35, 40] : [10, 15, 20, 25, 30, 40]);
      const price = d === 1 ? (pickDivisible(rng, d2, 48, 240) ?? 80) : rng.int(2, 30 * big) * 20;
      const values = { price, d: d2 };
      const answer = solveNumeric(template, values);
      return {
        template,
        values,
        answer,
        traps: [price + (price * d2) / 100, (price * d2) / 100, answer - 10],
      };
    }
    case "rule3": {
      const a = d === 1 ? rng.int(3, 8) : rng.int(2, 6);
      const unit = d === 1 ? rng.int(3, 11) : rng.int(2, 9 * big);
      const c = rng.int(a + 2, a + 9);
      const values = { a, b: a * unit, c };
      const answer = solveNumeric(template, values);
      return { template, values, answer, traps: [answer + unit, a * unit + c, answer - unit] };
    }
    case "inverse": {
      const w2 = rng.pick([2, 3, 4, 5, 6]);
      const w = w2 * rng.int(2, 4);
      const t = rng.int(2, 10) * (d >= 4 ? 2 : 1);
      const values = { w, t, w2 };
      const answer = solveNumeric(template, values);
      return { template, values, answer, traps: [(t * w2) / w, t + (w - w2), answer / 2] };
    }
    case "speed": {
      const h = rng.int(2, 5);
      const v = rng.int(4, 12) * 10;
      const h2 = rng.int(1, 9);
      const values = { km: v * h, h, h2 };
      const answer = solveNumeric(template, values);
      return { template, values, answer, traps: [v * h + h2, answer + v, v * (h + h2)] };
    }
    case "average": {
      const k = rng.int(3, 7);
      const m = rng.int(4, 20);
      const x = m + rng.int(1, 4) * (k + 1);
      const values = { k, m, x };
      const answer = solveNumeric(template, values);
      return { template, values, answer, traps: [(m + x) / 2, answer + 1, m + 1] };
    }
    case "mixture": {
      const p1 = rng.int(2, 6) * 2;
      const p2 = p1 + rng.int(1, 4) * 4;
      const q = rng.int(1, 4);
      const values = { q1: q, p1, q2: q * 3, p2 };
      const answer = solveNumeric(template, values);
      return { template, values, answer, traps: [(p1 + p2) / 2, answer + 1, p2 - 1] };
    }
    case "successive_percent": {
      const mode = rng.pick([1, 2, 3] as const); // 1 sube-baja, 2 dos bajadas, 3 baja-sube
      const p1 = rng.pick([10, 15, 20, 25, 30] as const);
      const p2 = rng.pick([10, 15, 20, 25] as const);
      const n = rng.pick([80, 120, 160, 200, 240, 250, 300, 400] as const);
      const values = { n, p1, p2, mode };
      const answer = solveNumeric(template, values);
      const firstUp = mode === 1;
      const mid = applyPercent(n, p1, firstUp);
      const linear =
        mode === 1
          ? (n * (100 + p1 - p2)) / 100
          : mode === 2
            ? (n * (100 - p1 - p2)) / 100
            : (n * (100 - p1 + p2)) / 100;
      return {
        template,
        values,
        answer,
        traps: [linear, mid, n, applyPercent(n, p1, firstUp)],
      };
    }
    case "proportional_share": {
      const a = rng.int(1, 5);
      let b = rng.int(1, 6);
      let c = rng.int(2, 7);
      if (a === b) b += 1;
      if (b === c) c += 1;
      if (a === c) c += 2;
      const parts = [a, b, c];
      const sum = a + b + c;
      const k = rng.int(d >= 4 ? 8 : 5, d >= 4 ? 24 : 16);
      const total = sum * k;
      const which = rng.pick([0, 1] as const);
      const values = { total, a, b, c, which };
      const answer = solveNumeric(template, values);
      const other = which === 1 ? Math.min(...parts) : Math.max(...parts);
      return {
        template,
        values,
        answer,
        traps: [total / 3, (total * other) / sum, total / Math.max(...parts), answer + k],
      };
    }
  }
}

export const NUMERIC_TEMPLATES = [
  "percent",
  "discount",
  "rule3",
  "inverse",
  "speed",
  "average",
  "mixture",
  "successive_percent",
  "proportional_share",
] as const;

function build(seed: number, d: Difficulty): PsychoItem | null {
  for (let attempt = 0; attempt < 300; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const template = rng.pick(BY_DIFFICULTY[d]);
    const pr = make(rng, template, d);
    if (!Number.isInteger(pr.answer) || pr.answer <= 0) continue;
    if (pr.template === "successive_percent") {
      const firstUp = pr.values.mode === 1;
      if (!Number.isInteger(applyPercent(pr.values.n, pr.values.p1, firstUp))) continue;
    }
    if (pr.template === "proportional_share") {
      const { a, b, c } = pr.values;
      if (a === b || b === c || a === c) continue;
    }
    if (d === 1 && pr.template === "percent" && TRIVIAL_D1_PERCENTS.has(pr.values.p)) continue;
    if (d === 1 && pr.template === "percent" && pr.values.n <= 40) continue;
    const pool = new Set<number>(
      [...pr.traps, pr.answer + 2, pr.answer - 2, pr.answer + 5].filter(
        (x) => Number.isInteger(x) && x > 0 && x !== pr.answer,
      ),
    );
    const distractors = [...pool].slice(0, 3);
    if (distractors.length < 3) continue;
    const options = rng.shuffle([pr.answer, ...distractors]).map(String);
    const item: PsychoItem = {
      type: "numeric",
      seed,
      difficulty: d,
      version: 2,
      presentation: { kind: "text", key: `numeric_${pr.template}`, values: pr.values },
      options,
      answerIndex: options.indexOf(String(pr.answer)),
      explanation: { key: `numeric_${pr.template}`, values: { ...pr.values, answer: pr.answer } },
    };
    if (verifyNumeric(item).ok) return item;
  }
  return null;
}

export function verifyNumeric(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  if (item.presentation.kind !== "text") return { ok: false as const, reason: "presentation" };
  const template = item.presentation.key.replace(/^numeric_/, "") as NumericTemplate;
  if (!(NUMERIC_TEMPLATES as readonly string[]).includes(template))
    return { ok: false as const, reason: "template" };
  const values = item.presentation.values as Record<string, number>;
  const answer = solveNumeric(template, values);
  if (!Number.isInteger(answer)) return { ok: false as const, reason: "not_integer" };
  if (item.options[item.answerIndex] !== String(answer))
    return { ok: false as const, reason: "answer" };
  if (item.options.filter((o) => o === String(answer)).length !== 1)
    return { ok: false as const, reason: "ambiguous" };
  return { ok: true as const };
}

export const numeric: PsychoGenerator = {
  type: "numeric",
  version: 2,
  generate(seed, difficulty) {
    const item = build(seed, difficulty);
    if (!item) throw new Error(`No se pudo generar un problema numérico (seed=${seed})`);
    return item;
  },
  verify: verifyNumeric,
};
