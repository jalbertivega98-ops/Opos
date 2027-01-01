/**
 * Codificación (aptitud administrativa del examen de la AGE y Correos):
 * tabla de equivalencias letra = código binario de 4 bits o código de 2 cifras.
 * Hay que decodificar (código → letras) o codificar (letras → código).
 * Los códigos de una misma tabla miden todos lo mismo, así que no hay
 * ambigüedad de prefijo. La solución se recalcula desde la tabla mostrada.
 */
import { createRng, mixSeed, type Rng } from "../prng";
import { verifyCommon, type Difficulty, type PsychoGenerator, type PsychoItem } from "./types";

const LETTERS = "abcdefghijklmnoprstuvxz".split("");
const BINARY = Array.from({ length: 15 }, (_, i) => (i + 1).toString(2).padStart(4, "0"));
const SEP = ", ";
const SIMILAR_PAIRS: [string, string][] = [
  ["47", "74"],
  ["49", "94"],
  ["48", "84"],
  ["46", "64"],
  ["45", "54"],
  ["38", "83"],
  ["36", "63"],
  ["35", "53"],
  ["27", "72"],
  ["29", "92"],
  ["18", "81"],
  ["19", "91"],
  ["16", "61"],
  ["15", "51"],
  ["58", "85"],
  ["59", "95"],
  ["68", "86"],
  ["69", "96"],
  ["78", "87"],
  ["79", "97"],
  ["28", "82"],
  ["39", "93"],
];

type CodeWidth = 2 | 4;
type Entry = readonly [string, string];

export function parseMap(map: string): Map<string, string> | null {
  const out = new Map<string, string>();
  let width: CodeWidth | null = null;
  for (const pair of map.split(SEP)) {
    const m = /^([a-zñ])=([01]{4}|\d{2})$/.exec(pair);
    if (!m) return null;
    const w = m[2].length as CodeWidth;
    if (width === null) width = w;
    if (w !== width || out.has(m[2])) return null;
    out.set(m[2], m[1]);
  }
  return out.size >= 4 ? out : null;
}

export function invertMap(map: string): Map<string, string> | null {
  const forward = parseMap(map);
  if (!forward) return null;
  const out = new Map<string, string>();
  for (const [code, letter] of forward) {
    if (out.has(letter)) return null;
    out.set(letter, code);
  }
  return out.size === forward.size ? out : null;
}

function codeWidth(map: Map<string, string>): CodeWidth | null {
  const first = map.keys().next().value;
  if (!first) return null;
  const w = first.length;
  if (w !== 2 && w !== 4) return null;
  for (const code of map.keys()) if (code.length !== w) return null;
  return w;
}

export function decode(map: string, code: string): string | null {
  const m = parseMap(map);
  if (!m) return null;
  const width = codeWidth(m);
  if (!width || code.length % width !== 0) return null;
  let out = "";
  for (let i = 0; i < code.length; i += width) {
    const l = m.get(code.slice(i, i + width));
    if (!l) return null;
    out += l;
  }
  return out;
}

export function encode(map: string, word: string): string | null {
  const m = invertMap(map);
  if (!m || word.length === 0) return null;
  let out = "";
  for (const letter of word) {
    const c = m.get(letter);
    if (!c) return null;
    out += c;
  }
  return out;
}

const bitDistance = (a: string, b: string) => [...a].filter((c, i) => c !== b[i]).length;

function nearby(a: string, b: string): boolean {
  if (a === b) return false;
  if (a.length === 4 && b.length === 4) return bitDistance(a, b) === 1;
  if (a.length === 2 && b.length === 2) {
    if (a[0] === b[1] && a[1] === b[0]) return true;
    return (a[0] === b[0] && a[1] !== b[1]) || (a[1] === b[1] && a[0] !== b[0]);
  }
  return false;
}

function tableSize(d: Difficulty): number {
  if (d >= 5) return 8;
  if (d >= 3) return 7;
  return 6;
}

function wordLen(d: Difficulty): number {
  if (d >= 4) return 6;
  if (d >= 3) return 5;
  return 4;
}

function pickCodes(rng: Rng, n: number, digits: boolean, d: Difficulty): string[] | null {
  if (digits) {
    const pairs = rng.shuffle(SIMILAR_PAIRS);
    const codes: string[] = [];
    for (const [a, b] of pairs) {
      if (codes.length >= n) break;
      codes.push(a);
      if (codes.length < n) codes.push(b);
    }
    return codes.length === n ? rng.shuffle(codes) : null;
  }
  const pool = d >= 3 ? BINARY.filter((c) => c.split("1").length - 1 <= 2) : BINARY;
  if (pool.length < n) return null;
  return rng.shuffle(pool).slice(0, n);
}

function swapAdjacent(text: string, width: number): string[] {
  const parts = [];
  for (let i = 0; i < text.length; i += width) parts.push(text.slice(i, i + width));
  const out: string[] = [];
  for (let i = 0; i < parts.length - 1; i++) {
    if (parts[i] === parts[i + 1]) continue;
    const next = [...parts];
    [next[i], next[i + 1]] = [next[i + 1], next[i]];
    out.push(next.join(""));
  }
  return out;
}

function make(rng: Rng, d: Difficulty) {
  const n = tableSize(d);
  const letters = rng.shuffle(LETTERS).slice(0, n);
  const digits = d >= 2 && rng.next() < 0.5;
  const codes = pickCodes(rng, n, digits, d);
  if (!codes) return null;
  const entries: Entry[] = letters.map((l, i) => [l, codes[i]]);
  const len = wordLen(d);
  const wordPairs = Array.from({ length: len }, () => rng.pick(entries));
  const word = wordPairs.map(([l]) => l).join("");
  const code = wordPairs.map(([, c]) => c).join("");
  const map = entries.map(([l, c]) => `${l}=${c}`).join(SEP);
  const encodeMode = d >= 2 && rng.next() < 0.5;
  const width = digits ? 2 : 4;
  const answer = encodeMode ? code : word;

  const swaps = encodeMode ? swapAdjacent(code, width) : swapAdjacent(word, 1);
  const near: string[] = [];
  for (let i = 0; i < len; i++) {
    const [letter, c] = wordPairs[i];
    for (const [l2, c2] of entries) {
      if (encodeMode) {
        if (c2 !== c && nearby(c, c2))
          near.push(code.slice(0, i * width) + c2 + code.slice((i + 1) * width));
      } else if (l2 !== letter && nearby(c, c2)) {
        near.push(word.slice(0, i) + l2 + word.slice(i + 1));
      }
    }
  }
  const random = Array.from({ length: 6 }, () => {
    const sample = Array.from({ length: len }, () => rng.pick(entries));
    return encodeMode ? sample.map(([, c]) => c).join("") : sample.map(([l]) => l).join("");
  });
  return {
    map,
    code,
    word,
    answer,
    encodeMode,
    digits,
    traps: [...rng.shuffle(near), ...rng.shuffle(swaps), ...random],
  };
}

function explanationKey(encodeMode: boolean, digits: boolean): string {
  if (encodeMode) return digits ? "codes_encode_digits" : "codes_encode";
  return digits ? "codes_digits" : "codes";
}

function build(seed: number, d: Difficulty): PsychoItem | null {
  for (let attempt = 0; attempt < 200; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const made = make(rng, d);
    if (!made) continue;
    const { map, code, word, answer, encodeMode, digits, traps } = made;
    const distractors = [...new Set(traps)].filter((t) => t !== answer);
    if (distractors.length < 3) continue;
    const options = rng.shuffle([answer, ...distractors.slice(0, 3)]);
    const item: PsychoItem = {
      type: "codes",
      seed,
      difficulty: d,
      version: 2,
      presentation: encodeMode
        ? { kind: "text", key: "codes_encode", values: { map, word } }
        : { kind: "text", key: "codes", values: { map, code } },
      options,
      answerIndex: options.indexOf(answer),
      explanation: { key: explanationKey(encodeMode, digits), values: { answer } },
    };
    if (verifyCodes(item).ok) return item;
  }
  return null;
}

export function solveCodes(p: PsychoItem["presentation"]): string | null {
  if (p.kind !== "text") return null;
  const map = String(p.values?.map ?? "");
  if (p.key === "codes") return decode(map, String(p.values?.code ?? ""));
  if (p.key === "codes_encode") return encode(map, String(p.values?.word ?? ""));
  return null;
}

export function verifyCodes(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  if (item.options.length !== 4) return { ok: false as const, reason: "options" };
  const p = item.presentation;
  if (p.kind !== "text" || (p.key !== "codes" && p.key !== "codes_encode"))
    return { ok: false as const, reason: "presentation" };
  const map = String(p.values?.map ?? "");
  if (!parseMap(map) || !invertMap(map)) return { ok: false as const, reason: "map" };
  const answer = solveCodes(p);
  if (answer === null || item.options[item.answerIndex] !== answer)
    return { ok: false as const, reason: "answer" };
  if (item.options.filter((o) => o === answer).length !== 1)
    return { ok: false as const, reason: "ambiguous" };
  return { ok: true as const };
}

export const codes: PsychoGenerator = {
  type: "codes",
  version: 2,
  generate(seed, difficulty) {
    const item = build(seed, difficulty);
    if (!item) throw new Error(`No se pudo generar un ejercicio de códigos (seed=${seed})`);
    return item;
  },
  verify: verifyCodes,
};
