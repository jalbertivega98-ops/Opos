/**
 * Atención y concentración:
 *  - «count»: contar cuántas veces aparece un símbolo entre otros parecidos.
 *  - «pairs»: contar cuántas parejas de códigos numéricos son idénticas.
 *  - «pairs_alnum»: lo mismo con referencias de expediente o matrícula.
 *  - «pair_count»: contar una pareja de 2 caracteres, índice a índice (se permiten solapes).
 * La solución se recalcula contando directamente sobre lo que se muestra.
 */
import { createRng, mixSeed, type Rng } from "../prng";
import { verifyCommon, type Difficulty, type PsychoGenerator, type PsychoItem } from "./types";

const CONFUSABLE: Record<Difficulty, string[]> = {
  1: ["C", "G", "O", "Q"],
  2: ["E", "F", "P", "B"],
  3: ["b", "d", "p", "q"],
  4: ["6", "9", "8", "0", "3"],
  5: ["b", "d", "p", "q", "g"],
};
const LEVEL1_SETS = [
  ["C", "G", "O", "Q"],
  ["E", "F", "P", "B"],
] as const;
const ROWS: Record<Difficulty, number> = { 1: 4, 2: 4, 3: 5, 4: 5, 5: 6 };
const COLS = 10;
const SEP = " · ";
const LOOKALIKE: Record<string, string> = {
  "0": "O",
  O: "0",
  "8": "B",
  B: "8",
  "5": "S",
  S: "5",
  "1": "I",
  I: "1",
  "2": "Z",
  Z: "2",
};
const EXP_TAIL = ["B", "8", "S", "5", "Z", "2", "I", "1", "O", "0", "K", "M"] as const;
const PLATE_LETTERS = ["B", "K", "M", "S", "Z", "I"] as const;

export function countPairOccurrences(rows: string[], pair: string): number {
  if (pair.length !== 2) return 0;
  let n = 0;
  for (const row of rows) {
    for (let i = 0; i < row.length - 1; i++) {
      if (row[i] === pair[0] && row[i + 1] === pair[1]) n += 1;
    }
  }
  return n;
}

function countIdenticalPairs(rows: string[]): number {
  return rows.filter((r) => {
    const [x, y] = r.split(SEP);
    return Boolean(x) && x === y;
  }).length;
}

function symbolSet(rng: Rng, d: Difficulty): string[] {
  if (d === 1) return [...rng.pick(LEVEL1_SETS)];
  return CONFUSABLE[d];
}

function countItem(rng: Rng, d: Difficulty) {
  const set = symbolSet(rng, d);
  const target = rng.pick(set);
  const rows = Array.from({ length: ROWS[d] }, () =>
    Array.from({ length: COLS }, () => rng.pick(set)).join(""),
  );
  const answer = rows
    .join("")
    .split("")
    .filter((c) => c === target).length;
  return {
    presentation: { kind: "grid" as const, key: "attention_count", values: { target }, rows },
    answer,
    explanation: { key: "attention_count", values: { target, answer } },
  };
}

function pairCountItem(rng: Rng, d: Difficulty) {
  const set = symbolSet(rng, d);
  const a = rng.pick(set);
  const b = rng.pick(set);
  const target = `${a}${b}`;
  const rows = Array.from({ length: ROWS[d] }, () => {
    const chars = Array.from({ length: COLS }, () => rng.pick(set));
    // planta algunas apariciones para que el recuento no quede vacío
    const plants = rng.int(1, 3);
    for (let k = 0; k < plants; k++) {
      const i = rng.int(0, COLS - 2);
      chars[i] = a;
      chars[i + 1] = b;
    }
    return chars.join("");
  });
  const answer = countPairOccurrences(rows, target);
  return {
    presentation: {
      kind: "grid" as const,
      key: "attention_pair_count",
      values: { target },
      rows,
    },
    answer,
    explanation: { key: "attention_pair_count", values: { target, answer } },
  };
}

function mutateDigits(rng: Rng, a: string, d: Difficulty): string {
  const arr = a.split("");
  const j = rng.int(0, a.length - 2);
  if (arr[j] !== arr[j + 1] && d >= 3) [arr[j], arr[j + 1]] = [arr[j + 1], arr[j]];
  else arr[j] = String((Number(arr[j]) + rng.int(1, 8)) % 10);
  return arr.join("");
}

function pairsItem(rng: Rng, d: Difficulty) {
  const len = d >= 4 ? 6 : 5;
  const digits = () => Array.from({ length: len }, () => rng.int(0, 9)).join("");
  const rows: string[] = [];
  for (let i = 0; i < ROWS[d] + 2; i++) {
    const a = digits();
    let b = a;
    if (rng.next() < 0.5) {
      b = mutateDigits(rng, a, d);
      if (b === a) b = mutateDigits(rng, a, d);
    }
    rows.push(`${a}${SEP}${b}`);
  }
  const answer = countIdenticalPairs(rows);
  return {
    presentation: { kind: "grid" as const, key: "attention_pairs", rows },
    answer,
    explanation: { key: "attention_pairs", values: { answer } },
  };
}

function makeAlnum(rng: Rng): string {
  if (rng.next() < 0.5) {
    const digits = Array.from({ length: 4 }, () => rng.int(0, 9)).join("");
    return `EXP-${digits}${rng.pick(EXP_TAIL)}`;
  }
  const left = rng.pick(PLATE_LETTERS);
  const digits = Array.from({ length: 4 }, () => rng.int(0, 9)).join("");
  const right = rng.pick(PLATE_LETTERS);
  return `${left}${digits}${right}`;
}

function mutateAlnum(rng: Rng, a: string): string {
  const start = a.startsWith("EXP-") ? 4 : 0;
  const arr = a.split("");
  const span = arr.length - start;
  if (span < 2) return a;
  if (rng.next() < 0.5) {
    const j = start + rng.int(0, span - 2);
    if (arr[j] !== arr[j + 1]) {
      [arr[j], arr[j + 1]] = [arr[j + 1], arr[j]];
      return arr.join("");
    }
  }
  const j = start + rng.int(0, span - 1);
  const look = LOOKALIKE[arr[j]];
  if (look) arr[j] = look;
  else if (/\d/.test(arr[j])) arr[j] = String((Number(arr[j]) + rng.int(1, 8)) % 10);
  else arr[j] = rng.pick(PLATE_LETTERS);
  const out = arr.join("");
  if (out !== a) return out;
  arr[start] = arr[start] === "9" ? "8" : "9";
  return arr.join("");
}

function pairsAlnumItem(rng: Rng, d: Difficulty) {
  const rows: string[] = [];
  for (let i = 0; i < ROWS[d] + 2; i++) {
    const a = makeAlnum(rng);
    const b = rng.next() < 0.5 ? a : mutateAlnum(rng, a);
    rows.push(`${a}${SEP}${b}`);
  }
  const answer = countIdenticalPairs(rows);
  return {
    presentation: { kind: "grid" as const, key: "attention_pairs_alnum", rows },
    answer,
    explanation: { key: "attention_pairs_alnum", values: { answer } },
  };
}

export function solveAttention(p: PsychoItem["presentation"]): number | null {
  if (p.kind !== "grid") return null;
  if (p.key === "attention_count") {
    const target = String(p.values?.target ?? "");
    if (target.length !== 1) return null;
    return p.rows
      .join("")
      .split("")
      .filter((c) => c === target).length;
  }
  if (p.key === "attention_pairs" || p.key === "attention_pairs_alnum")
    return countIdenticalPairs(p.rows);
  if (p.key === "attention_pair_count") {
    const target = String(p.values?.target ?? "");
    if (target.length !== 2) return null;
    return countPairOccurrences(p.rows, target);
  }
  return null;
}

type Mode = "count" | "pairs" | "alnum" | "pair_count";

function pickMode(rng: Rng, d: Difficulty): Mode {
  if (d === 1) return "count";
  if (d >= 4) return rng.pick(["count", "pairs", "alnum", "pair_count"] as const);
  return rng.pick(["count", "pairs", "alnum"] as const);
}

function build(seed: number, d: Difficulty): PsychoItem | null {
  for (let attempt = 0; attempt < 200; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const mode = pickMode(rng, d);
    const kind =
      mode === "count"
        ? countItem(rng, d)
        : mode === "pairs"
          ? pairsItem(rng, d)
          : mode === "alnum"
            ? pairsAlnumItem(rng, d)
            : pairCountItem(rng, d);
    if (kind.answer < 1) continue;
    const pool = [
      kind.answer + 1,
      kind.answer - 1,
      kind.answer + 2,
      kind.answer - 2,
      kind.answer + 3,
    ].filter((x) => x >= 0);
    const unique = [...new Set(pool.filter((x) => x !== kind.answer))];
    if (unique.length < 3) continue;
    const options = rng.shuffle([kind.answer, ...rng.shuffle(unique).slice(0, 3)]).map(String);
    const item: PsychoItem = {
      type: "attention",
      seed,
      difficulty: d,
      version: 2,
      presentation: kind.presentation,
      options,
      answerIndex: options.indexOf(String(kind.answer)),
      explanation: kind.explanation,
    };
    if (verifyAttention(item).ok) return item;
  }
  return null;
}

export function verifyAttention(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  if (item.options.length !== 4) return { ok: false as const, reason: "options" };
  const answer = solveAttention(item.presentation);
  if (answer === null) return { ok: false as const, reason: "presentation" };
  if (item.options[item.answerIndex] !== String(answer))
    return { ok: false as const, reason: "answer" };
  if (item.options.filter((o) => o === String(answer)).length !== 1)
    return { ok: false as const, reason: "ambiguous" };
  return { ok: true as const };
}

export const attention: PsychoGenerator = {
  type: "attention",
  version: 2,
  generate(seed, difficulty) {
    const item = build(seed, difficulty);
    if (!item) throw new Error(`No se pudo generar un ejercicio de atención (seed=${seed})`);
    return item;
  },
  verify: verifyAttention,
};
