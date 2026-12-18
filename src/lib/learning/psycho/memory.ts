/**
 * Memoria visual (aptitud de memoria de Tropa y Marinería): se enseña un cuadro
 * unos segundos, se oculta y se pregunta por él.
 *  - «position»: qué había en una casilla concreta.
 *  - «absent»: cuál de las opciones no estaba en el cuadro.
 * Los niveles bajos usan figuras; los altos, códigos de cifra y letra. La
 * solución se recalcula mirando directamente el cuadro.
 */
import { createRng, mixSeed, type Rng } from "../prng";
import {
  verifyCommon,
  type Difficulty,
  type Presentation,
  type PsychoGenerator,
  type PsychoItem,
} from "./types";

export const MEMORY_SECONDS = 10;
const SHAPES = ["circle", "square", "triangle", "diamond", "arrow"];
const FILLS = ["f", "e", "h"];
const LETTERS = "ABCDEFHJKLMNPRSTUVXZ";
const LAYOUT: Record<Difficulty, { cells: number; cols: number; codes: number }> = {
  1: { cells: 4, cols: 2, codes: 0 },
  2: { cells: 6, cols: 3, codes: 0 },
  3: { cells: 6, cols: 3, codes: 2 },
  4: { cells: 9, cols: 3, codes: 2 },
  5: { cells: 12, cols: 4, codes: 3 },
};

type MemoryPresentation = Extract<Presentation, { kind: "memory" }>;

function token(rng: Rng, codes: number): string {
  if (codes === 0) return `g:${rng.pick(SHAPES)}:1:${rng.pick(FILLS)}:0`;
  const digit = String(rng.int(1, 9));
  const letters = Array.from({ length: codes - 1 }, () => rng.pick(LETTERS.split(""))).join("");
  return rng.next() < 0.5 ? digit + letters : letters + digit;
}

function distinct(rng: Rng, n: number, codes: number, avoid: Set<string> = new Set()) {
  const out = new Set<string>();
  for (let i = 0; out.size < n && i < 500; i++) {
    const t = token(rng, codes);
    if (!avoid.has(t)) out.add(t);
  }
  return [...out];
}

export function solveMemory(p: Presentation, options: string[]): string | null {
  if (p.kind !== "memory") return null;
  if (new Set(p.cells).size !== p.cells.length || p.cols < 1) return null;
  if (p.key === "memory_position") {
    const row = Number(p.values?.row);
    const col = Number(p.values?.col);
    if (!Number.isInteger(row) || !Number.isInteger(col) || col < 1 || col > p.cols) return null;
    return p.cells[(row - 1) * p.cols + (col - 1)] ?? null;
  }
  if (p.key === "memory_absent") {
    const absent = options.filter((o) => !p.cells.includes(o));
    return absent.length === 1 ? absent[0] : null;
  }
  return null;
}

function build(seed: number, d: Difficulty): PsychoItem | null {
  const { cells: n, cols, codes } = LAYOUT[d];
  for (let attempt = 0; attempt < 200; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const cells = distinct(rng, n, codes);
    if (cells.length !== n) continue;
    const absent = rng.next() < 0.4;
    let presentation: MemoryPresentation;
    let answer: string;
    let distractors: string[];
    if (absent) {
      answer = distinct(rng, 1, codes, new Set(cells))[0];
      distractors = rng.shuffle(cells).slice(0, 3);
      presentation = { kind: "memory", key: "memory_absent", seconds: MEMORY_SECONDS, cols, cells };
    } else {
      const i = rng.int(0, n - 1);
      answer = cells[i];
      distractors = rng.shuffle(cells.filter((c) => c !== answer)).slice(0, 3);
      presentation = {
        kind: "memory",
        key: "memory_position",
        values: { row: Math.floor(i / cols) + 1, col: (i % cols) + 1 },
        seconds: MEMORY_SECONDS,
        cols,
        cells,
      };
    }
    if (!answer || distractors.length < 3) continue;
    const options = rng.shuffle([answer, ...distractors]);
    const item: PsychoItem = {
      type: "memory",
      seed,
      difficulty: d,
      version: 1,
      presentation,
      options,
      answerIndex: options.indexOf(answer),
      explanation: {
        key: presentation.key,
        values: { ...(presentation.values ?? {}), answer },
      },
    };
    if (verifyMemory(item).ok) return item;
  }
  return null;
}

export function verifyMemory(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  const answer = solveMemory(item.presentation, item.options);
  if (answer === null) return { ok: false as const, reason: "presentation" };
  if (item.options[item.answerIndex] !== answer) return { ok: false as const, reason: "answer" };
  return { ok: true as const };
}

export const memory: PsychoGenerator = {
  type: "memory",
  version: 1,
  generate(seed, difficulty) {
    const item = build(seed, difficulty);
    if (!item) throw new Error(`No se pudo generar un ejercicio de memoria (seed=${seed})`);
    return item;
  },
  verify: verifyMemory,
};
