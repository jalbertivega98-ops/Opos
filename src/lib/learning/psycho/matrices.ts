/**
 * Matrices visuales 3×3 (tipo Raven simplificado). Cada atributo de la figura
 * (forma, número, relleno, giro) sigue una regla: constante, por filas, por
 * columnas, «cuadrado latino» (cada fila y columna contiene los tres valores)
 * o giro progresivo de ±90° en formas asimétricas.
 *
 * Verificación: para cada atributo se calculan TODAS las reglas que encajan
 * con las 8 celdas visibles; si predicen valores distintos, el ítem es
 * ambiguo y se descarta. Los distractores difieren de la solución en al menos
 * un atributo visible.
 */
import { createRng, mixSeed, type Rng } from "../prng";
import { verifyCommon, type Difficulty, type PsychoGenerator, type PsychoItem } from "./types";

export type Cell = { shape: string; count: number; fill: string; rot: number };
type Attr = keyof Cell;
type RuleKind = "const" | "row" | "col" | "latin" | "prog";
type ProgSpec = { start: number; step: 90 | -90; axis: "row" | "col"; offset: number };

const SHAPES = ["circle", "square", "triangle", "diamond"] as const;
const ROTATING = ["triangle", "arrow"] as const;
const FILLS = ["f", "e", "h"] as const;
const SYMMETRIC = new Set(["circle", "square", "diamond"]);
const ANGLES = new Set([0, 90, 180, 270]);

/** Token canónico: las formas simétricas no muestran giro. */
export const cellToken = (c: Cell) =>
  `g:${c.shape}:${c.count}:${c.fill}:${SYMMETRIC.has(c.shape) ? 0 : c.rot}`;

export function parseToken(t: string): Cell {
  const [, shape, count, fill, rot] = t.split(":");
  return { shape, count: Number(count), fill, rot: Number(rot) };
}

const normRot = (n: number) => ((n % 360) + 360) % 360;

const asAngle = (v: string | number | null): number | null => {
  if (v === null) return null;
  const n = typeof v === "number" ? v : Number(v);
  if (!Number.isFinite(n)) return null;
  const a = normRot(n);
  return ANGLES.has(a) ? a : null;
};

const valueAt = (
  kind: RuleKind,
  vals: (string | number)[],
  r: number,
  c: number,
  shift: number,
) => {
  switch (kind) {
    case "const":
      return vals[0];
    case "row":
      return vals[r];
    case "col":
      return vals[c];
    case "latin":
      return vals[(c + shift * r) % 3];
    case "prog":
      return vals[0];
  }
};

const progAt = (spec: ProgSpec, r: number, c: number) => {
  const i = spec.axis === "col" ? c : r;
  const j = spec.axis === "col" ? r : c;
  return normRot(spec.start + spec.step * i + 90 * spec.offset * j);
};

function progressivePredictions(cells: (string | number | null)[]): Set<number> {
  const out = new Set<number>();
  const angles = cells.map(asAngle);
  if (cells.some((c, i) => c !== null && angles[i] === null)) return out;
  const vis = (r: number, c: number) => angles[r * 3 + c];

  for (const step of [90, -90] as const) {
    let byCol = true;
    for (let r = 0; r < 3 && byCol; r++) {
      for (let c = 0; c < 2; c++) {
        const a = vis(r, c);
        const b = vis(r, c + 1);
        if (a === null || b === null) continue;
        if (normRot(a + step) !== b) byCol = false;
      }
    }
    if (byCol) {
      const last = vis(2, 1);
      if (last !== null) out.add(normRot(last + step));
    }

    let byRow = true;
    for (let c = 0; c < 3 && byRow; c++) {
      for (let r = 0; r < 2; r++) {
        const a = vis(r, c);
        const b = vis(r + 1, c);
        if (a === null || b === null) continue;
        if (normRot(a + step) !== b) byRow = false;
      }
    }
    if (byRow) {
      const last = vis(1, 2);
      if (last !== null) out.add(normRot(last + step));
    }
  }
  return out;
}

/** Predicciones de todas las reglas que encajan con las celdas visibles (índice 8 = oculta). */
export function predictions(cells: (string | number | null)[]): Set<string | number> {
  const vis = (r: number, c: number) => cells[r * 3 + c];
  const out = new Set<string | number>();
  const visible = cells.filter((x) => x !== null);
  // constante
  if (new Set(visible).size === 1) out.add(visible[0]!);
  // por filas: cada fila constante
  const rowsConst = [0, 1, 2].every((r) => {
    const v = [0, 1, 2].map((c) => vis(r, c)).filter((x) => x !== null);
    return new Set(v).size === 1;
  });
  if (rowsConst) out.add(vis(2, 0)!);
  // por columnas
  const colsConst = [0, 1, 2].every((c) => {
    const v = [0, 1, 2].map((r) => vis(r, c)).filter((x) => x !== null);
    return new Set(v).size === 1;
  });
  if (colsConst) out.add(vis(0, 2)!);
  // cuadrado latino: 3 valores; cada fila y columna sin repetir
  const values = [...new Set(visible)];
  if (values.length === 3) {
    const okLines = [0, 1, 2].every((i) => {
      const row = [0, 1, 2].map((c) => vis(i, c)).filter((x) => x !== null);
      const col = [0, 1, 2].map((r) => vis(r, i)).filter((x) => x !== null);
      return new Set(row).size === row.length && new Set(col).size === col.length;
    });
    if (okLines) {
      const row2 = [vis(2, 0), vis(2, 1)];
      const missing = values.filter((v) => !row2.includes(v));
      if (missing.length === 1) out.add(missing[0]);
    }
  }
  for (const p of progressivePredictions(cells)) out.add(p);
  return out;
}

const ATTRS: Attr[] = ["shape", "count", "fill", "rot"];

function pickVals(rng: Rng, attr: Attr, n: number, shape?: string): (string | number)[] {
  switch (attr) {
    case "shape":
      return rng.shuffle(SHAPES).slice(0, n);
    case "count":
      return rng.shuffle([1, 2, 3]).slice(0, n);
    case "fill":
      return rng.shuffle(FILLS).slice(0, n);
    case "rot":
      void shape;
      return rng.shuffle([0, 90, 180, 270]).slice(0, n);
  }
}

const VARYING: Record<Difficulty, number> = { 1: 2, 2: 2, 3: 2, 4: 3, 5: 3 };

function rowsLookIdentical(tokens: (string | null)[]): boolean {
  const row = (r: number) => [0, 1, 2].map((c) => tokens[r * 3 + c]);
  const r0 = row(0);
  const r1 = row(1);
  const r2 = row(2);
  const same = (a: (string | null)[], b: (string | null)[]) =>
    a.every((v, i) => v !== null && b[i] !== null && v === b[i]);
  return same(r0, r1) && r2[0] === r0[0] && r2[1] === r0[1];
}

function build(seed: number, d: Difficulty): PsychoItem | null {
  for (let attempt = 0; attempt < 400; attempt++) {
    const rng = createRng(mixSeed(seed, attempt));
    const useRot = d === 5 || (d >= 3 && rng.next() < 0.45);
    const useProg = useRot && d >= 3 && rng.next() < 0.55;
    // atributos que varían (el giro solo con forma constante y asimétrica)
    const candidates: Attr[] = useRot ? ["rot", "count", "fill"] : ["shape", "count", "fill"];
    const varying = rng.shuffle(candidates).slice(0, VARYING[d]);
    if (useProg && !varying.includes("rot")) varying[0] = "rot";
    const kinds: Partial<Record<Attr, RuleKind>> = {};
    const vals: Partial<Record<Attr, (string | number)[]>> = {};
    const shifts: Partial<Record<Attr, number>> = {};
    let prog: ProgSpec | null = null;
    for (const attr of ATTRS) {
      if (varying.includes(attr)) {
        if (attr === "rot" && useProg) {
          kinds[attr] = "prog";
          prog = {
            start: rng.pick([0, 90, 180, 270]),
            step: rng.pick([90, -90] as const),
            axis: rng.pick(["row", "col"] as const),
            offset: 1,
          };
          vals[attr] = [prog.start];
          shifts[attr] = prog.offset;
        } else {
          const allowed: RuleKind[] =
            d === 1 ? ["row", "col", "latin"] : d === 2 ? ["row", "col"] : ["row", "col", "latin"];
          kinds[attr] = rng.pick(allowed);
          vals[attr] = pickVals(rng, attr, 3);
          shifts[attr] = rng.pick([1, 2]);
        }
      } else {
        kinds[attr] = "const";
        if (attr === "shape") vals[attr] = [useRot ? rng.pick(ROTATING) : rng.pick(SHAPES)];
        else if (attr === "rot") vals[attr] = [0];
        else vals[attr] = pickVals(rng, attr, 1);
      }
    }
    // nivel 1: las tres filas tienen que verse distintas (nada de regla «col» en todos los atributos)
    if (d === 1) {
      const varied = varying.map((a) => kinds[a]!);
      const hasLatin = varied.includes("latin");
      const hasRow = varied.includes("row");
      const hasCol = varied.includes("col");
      if (!hasLatin && !(hasRow && hasCol)) continue;
    }
    // al menos una regla latina o un giro progresivo en dificultad 3+
    if (d >= 3 && !varying.some((a) => kinds[a] === "latin" || kinds[a] === "prog")) continue;

    const grid: Cell[] = [];
    for (let r = 0; r < 3; r++)
      for (let c = 0; c < 3; c++) {
        const cell = {} as Record<Attr, string | number>;
        for (const attr of ATTRS) {
          if (attr === "rot" && kinds.rot === "prog" && prog) cell.rot = progAt(prog, r, c);
          else cell[attr] = valueAt(kinds[attr]!, vals[attr]!, r, c, shifts[attr]!)!;
        }
        grid.push(cell as Cell);
      }
    const visibleTokens = [...grid.slice(0, 8).map(cellToken), null];
    if (rowsLookIdentical(visibleTokens)) continue;

    const answer = grid[8];
    const answerToken = cellToken(answer);

    // distractores: cambiar un atributo (o dos) de la solución
    const pool = new Set<string>();
    for (const attr of rng.shuffle(ATTRS)) {
      const alts: (string | number)[] =
        attr === "shape"
          ? useRot
            ? []
            : [...SHAPES]
          : attr === "count"
            ? [1, 2, 3]
            : attr === "fill"
              ? [...FILLS]
              : useRot
                ? [0, 90, 180, 270]
                : [];
      for (const v of rng.shuffle(alts)) {
        const t = cellToken({ ...answer, [attr]: v });
        if (t !== answerToken) pool.add(t);
      }
    }
    const nOptions = d >= 4 ? 6 : 4;
    const distractors = rng.shuffle([...pool]).slice(0, nOptions - 1);
    if (distractors.length < nOptions - 1) continue;
    const options = rng.shuffle([answerToken, ...distractors]);
    const explanation: PsychoItem["explanation"] =
      kinds.rot === "prog" && prog
        ? {
            key: "matrix_prog_rot",
            values: {
              shape: kinds.shape!,
              count: kinds.count!,
              fill: kinds.fill!,
              dir: prog.step,
              axis: prog.axis,
            },
          }
        : {
            key: "matrix",
            values: {
              shape: kinds.shape!,
              count: kinds.count!,
              fill: kinds.fill!,
              rot: kinds.rot!,
            },
          };
    const item: PsychoItem = {
      type: "matrices",
      seed,
      difficulty: d,
      version: 2,
      presentation: { kind: "matrix", size: 3, cells: visibleTokens },
      options,
      answerIndex: options.indexOf(answerToken),
      explanation,
    };
    if (verifyMatrix(item).ok) return item;
  }
  return null;
}

export function verifyMatrix(item: PsychoItem) {
  const common = verifyCommon(item);
  if (!common.ok) return common;
  const p = item.presentation;
  if (p.kind !== "matrix" || p.size !== 3 || p.cells.length !== 9 || p.cells[8] !== null)
    return { ok: false as const, reason: "presentation" };
  if (p.cells.slice(0, 8).some((c) => c === null)) return { ok: false as const, reason: "cells" };
  const parsed = p.cells.map((c) => (c ? parseToken(c) : null));
  // el giro solo se juzga en formas asimétricas
  const expected: Partial<Cell> = {};
  for (const attr of ATTRS) {
    const column = parsed.map((c) =>
      c === null ? null : attr === "rot" && SYMMETRIC.has(c.shape) ? 0 : c[attr],
    );
    const preds = predictions(column);
    if (preds.size !== 1) return { ok: false as const, reason: `ambiguous_${attr}` };
    (expected as Record<string, unknown>)[attr] = [...preds][0];
  }
  const expectedToken = cellToken(expected as Cell);
  if (item.options[item.answerIndex] !== expectedToken)
    return { ok: false as const, reason: "answer" };
  if (item.options.filter((o) => o === expectedToken).length !== 1)
    return { ok: false as const, reason: "duplicate_options" };
  return { ok: true as const };
}

export const matrices: PsychoGenerator = {
  type: "matrices",
  version: 2,
  generate(seed, difficulty) {
    const item = build(seed, difficulty);
    if (!item) throw new Error(`No se pudo generar una matriz (seed=${seed})`);
    return item;
  },
  verify: verifyMatrix,
};
