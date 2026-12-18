/**
 * Razonamiento mecánico (aptitud mecánica de Tropa y Marinería): engranajes,
 * trenes de engranajes, palancas, poleas móviles y planos inclinados, siempre
 * con máquinas ideales (sin rozamiento ni peso propio). La solución se recalcula
 * a partir de los parámetros del enunciado.
 */
import { createRng, mixSeed, type Rng } from "../prng";
import { verifyCommon, type Difficulty, type PsychoGenerator, type PsychoItem } from "./types";

export const MECHANICAL_TEMPLATES = ["gears", "train", "lever", "pulley", "incline"] as const;
type Template = (typeof MECHANICAL_TEMPLATES)[number];

const BY_DIFFICULTY: Record<Difficulty, Template[]> = {
  1: ["gears", "lever"],
  2: ["gears", "lever", "pulley"],
  3: ["train", "lever", "pulley", "incline"],
  4: ["train", "pulley", "incline", "lever"],
  5: ["train", "incline", "pulley"],
};

/** Fuente de verdad: respuesta a partir de los parámetros (null si no es entera). */
export function solveMechanical(template: Template, v: Record<string, number>): number | null {
  let x: number;
  switch (template) {
    case "gears":
      x = (v.a * v.r) / v.b;
      break;
    case "train":
      // el engranaje intermedio no cambia la relación final: solo A y C
      x = (v.a * v.r) / v.c;
      break;
    case "lever":
      x = (v.w * v.d1) / v.d2;
      break;
    case "pulley":
      x = v.w / 2 ** v.n;
      break;
    case "incline":
      x = (v.w * v.h) / v.l;
      break;
  }
  return Number.isInteger(x) && x > 0 ? x : null;
}

function make(rng: Rng, template: Template, d: Difficulty) {
  switch (template) {
    case "gears": {
      const b = rng.pick(d === 1 ? [10, 20, 30] : [8, 12, 15, 16, 24, 36]);
      const a =
        b * rng.pick([2, 3]) + (d === 1 ? 0 : rng.pick([0, b / 2].filter(Number.isInteger)));
      const r = rng.pick([10, 20, 30, 40, 60]);
      const values = { a, r, b };
      return { values, traps: [(b * r) / a, r, a * r, (a * r) / b + r / 2, (a + b) * 2] };
    }
    case "train": {
      const c = rng.pick([10, 12, 15, 20, 24, 30]);
      const a = c * rng.pick([2, 3, 4]);
      const b = rng.pick([8, 16, 18, 25, 40, 45].filter((x) => x !== a && x !== c));
      const r = rng.pick([10, 15, 20, 30]);
      const values = { a, r, b, c };
      return {
        values,
        traps: [(a * r) / b, (c * r) / a, r, (b * r) / c, (a * r) / c + r],
      };
    }
    case "lever": {
      const d2 = rng.pick(d <= 2 ? [1, 2, 4] : [2, 3, 4, 5, 6]);
      const d1 = rng.pick([1, 2, 3, 4, 5, 6, 8].filter((x) => x !== d2));
      const w = d2 * rng.int(d <= 2 ? 5 : 8, d <= 2 ? 15 : 30);
      const values = { w, d1, d2 };
      return { values, traps: [(w * d2) / d1, w, w + d1 - d2, (w * d1) / d2 + d2, w * d1] };
    }
    case "pulley": {
      const n = d <= 2 ? rng.int(1, 2) : rng.int(2, 3);
      const w = 2 ** n * rng.int(d <= 2 ? 10 : 15, d <= 2 ? 40 : 60);
      const values = { w, n };
      return {
        values,
        traps: [w / (2 * n), w / 2 ** (n - 1), w / 2 ** (n + 1), w, w * 2],
      };
    }
    case "incline": {
      const l = rng.pick([4, 5, 6, 8, 10, 12]);
      const h = rng.int(1, Math.floor(l / 2));
      const w = l * rng.int(5, 20);
      const values = { w, h, l };
      return { values, traps: [(w * l) / h, w * h, w - h * 10, (w * h) / l + h, w / 2] };
    }
  }
}

function build(seed: number, d: Difficulty): PsychoItem | null {
  for (let attempt = 0; attempt < 200; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const template = rng.pick(BY_DIFFICULTY[d]);
    const { values, traps } = make(rng, template, d);
    const answer = solveMechanical(template, values);
    if (answer === null) continue;
    const distractors = [
      ...new Set(traps.filter((t) => Number.isInteger(t) && t > 0 && t !== answer)),
    ].map(String);
    if (distractors.length < 3) continue;
    const options = rng.shuffle([String(answer), ...rng.shuffle(distractors).slice(0, 3)]);
    const item: PsychoItem = {
      type: "mechanical",
      seed,
      difficulty: d,
      version: 1,
      presentation: { kind: "text", key: `mechanical_${template}`, values },
      options,
      answerIndex: options.indexOf(String(answer)),
      explanation: { key: `mechanical_${template}`, values: { ...values, answer } },
    };
    if (verifyMechanical(item).ok) return item;
  }
  return null;
}

export function verifyMechanical(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  if (item.presentation.kind !== "text") return { ok: false as const, reason: "presentation" };
  const template = item.presentation.key.replace(/^mechanical_/, "") as Template;
  if (!(MECHANICAL_TEMPLATES as readonly string[]).includes(template))
    return { ok: false as const, reason: "template" };
  const answer = solveMechanical(template, item.presentation.values as Record<string, number>);
  if (answer === null || item.options[item.answerIndex] !== String(answer))
    return { ok: false as const, reason: "answer" };
  return { ok: true as const };
}

export const mechanical: PsychoGenerator = {
  type: "mechanical",
  version: 1,
  generate(seed, difficulty) {
    const item = build(seed, difficulty);
    if (!item) throw new Error(`No se pudo generar un problema de mecánica (seed=${seed})`);
    return item;
  },
  verify: verifyMechanical,
};
