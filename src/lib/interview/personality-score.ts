import type { L } from "./text";

/** Respuesta de práctica, de 1 (en desacuerdo) a 5 (de acuerdo). No se guarda. */
export type Likert = 1 | 2 | 3 | 4 | 5;

export type PersonalityKind = "consistency" | "sincerity";

export type PersonalityItem = {
  id: string;
  status: "published";
  aiGenerated: true;
  kind: PersonalityKind;
  /** Los dos ítems de un par describen lo mismo, uno al revés. */
  pairId?: string;
  reversed?: boolean;
  text: L;
};

export type PersonalityReview = {
  answered: number;
  total: number;
  inconsistentPairs: string[];
  extremeSincerity: string[];
};

/**
 * Un par es coherente si la frase invertida es el espejo de la directa
 * (5 con 1, 4 con 2, 3 con 3), con un punto de margen.
 */
export function pairIsConsistent(direct: Likert, reversed: Likert): boolean {
  return Math.abs(direct + reversed - 6) <= 1;
}

/** Estar de acuerdo con una frase absoluta se marca como deseabilidad social, no como rasgo. */
export function sincerityIsExtreme(value: Likert): boolean {
  return value >= 4;
}

export function reviewPersonality(
  answers: Partial<Record<string, Likert>>,
  items: PersonalityItem[],
): PersonalityReview {
  const byPair = new Map<string, PersonalityItem[]>();
  const extremeSincerity: string[] = [];
  let answered = 0;
  for (const item of items) {
    const value = answers[item.id];
    if (value === undefined) continue;
    answered += 1;
    if (item.kind === "sincerity" && sincerityIsExtreme(value)) extremeSincerity.push(item.id);
    if (item.pairId) {
      const list = byPair.get(item.pairId) ?? [];
      list.push(item);
      byPair.set(item.pairId, list);
    }
  }
  const inconsistentPairs: string[] = [];
  for (const [pairId, pair] of byPair) {
    const direct = pair.find((item) => !item.reversed);
    const reversed = pair.find((item) => item.reversed);
    if (!direct || !reversed) continue;
    const a = answers[direct.id];
    const b = answers[reversed.id];
    if (a === undefined || b === undefined) continue;
    if (!pairIsConsistent(a, b)) inconsistentPairs.push(pairId);
  }
  return { answered, total: items.length, inconsistentPairs, extremeSincerity };
}
