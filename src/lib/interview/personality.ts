import type { L } from "./text";

/** Respuesta de práctica, de 1 (en desacuerdo) a 5 (de acuerdo). No se guarda. */
export type Likert = 1 | 2 | 3 | 4 | 5;

export type PersonalityKind = "consistency" | "sincerity";

/**
 * Ítem de práctica. Todo el banco entra en borrador (`status: "draft"`):
 * no es un test oficial ni una evaluación psicológica.
 */
export type PersonalityItem = {
  id: string;
  status: "draft";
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

const DRAFT = { status: "draft" as const, aiGenerated: true as const };

/** Pares de coherencia y frases absolutas de deseabilidad social. Redacción propia. */
export const PERSONALITY_ITEMS: PersonalityItem[] = [
  {
    id: "c1a",
    ...DRAFT,
    kind: "consistency",
    pairId: "c1",
    text: {
      es: "Cuando me equivoco, suelo reconocerlo.",
      ca: "Quan m'equivoco, acostumo a reconèixer-ho.",
    },
  },
  {
    id: "c1b",
    ...DRAFT,
    kind: "consistency",
    pairId: "c1",
    reversed: true,
    text: {
      es: "Cuando me equivoco, casi nunca lo reconozco.",
      ca: "Quan m'equivoco, gairebé mai ho reconec.",
    },
  },
  {
    id: "c2a",
    ...DRAFT,
    kind: "consistency",
    pairId: "c2",
    text: {
      es: "En un conflicto, escucho antes de responder.",
      ca: "En un conflicte, escolto abans de respondre.",
    },
  },
  {
    id: "c2b",
    ...DRAFT,
    kind: "consistency",
    pairId: "c2",
    reversed: true,
    text: {
      es: "En un conflicto, respondo antes de escuchar.",
      ca: "En un conflicte, responc abans d'escoltar.",
    },
  },
  {
    id: "c3a",
    ...DRAFT,
    kind: "consistency",
    pairId: "c3",
    text: {
      es: "Si el plan cambia, me adapto y sigo.",
      ca: "Si el pla canvia, m'adapto i continuo.",
    },
  },
  {
    id: "c3b",
    ...DRAFT,
    kind: "consistency",
    pairId: "c3",
    reversed: true,
    text: {
      es: "Si el plan cambia, me bloqueo y lo dejo.",
      ca: "Si el pla canvia, em bloquejo i ho deixo.",
    },
  },
  {
    id: "c4a",
    ...DRAFT,
    kind: "consistency",
    pairId: "c4",
    text: {
      es: "Cumplo los plazos aunque nadie me los recuerde.",
      ca: "Compleixo els terminis encara que ningú me'ls recordi.",
    },
  },
  {
    id: "c4b",
    ...DRAFT,
    kind: "consistency",
    pairId: "c4",
    reversed: true,
    text: {
      es: "Solo cumplo los plazos si alguien me los recuerda.",
      ca: "Només compleixo els terminis si algú me'ls recorda.",
    },
  },
  {
    id: "s1",
    ...DRAFT,
    kind: "sincerity",
    text: {
      es: "Nunca en mi vida he dicho algo que no fuera del todo cierto.",
      ca: "Mai a la vida he dit res que no fos del tot cert.",
    },
  },
  {
    id: "s2",
    ...DRAFT,
    kind: "sincerity",
    text: {
      es: "Nunca he sentido enfado con nadie.",
      ca: "Mai he sentit enfadament amb ningú.",
    },
  },
  {
    id: "s3",
    ...DRAFT,
    kind: "sincerity",
    text: {
      es: "Todas mis decisiones, sin excepción, han sido las correctas.",
      ca: "Totes les meves decisions, sense excepció, han estat les correctes.",
    },
  },
  {
    id: "s4",
    ...DRAFT,
    kind: "sincerity",
    text: {
      es: "Siempre trato igual de bien a todo el mundo, sin ninguna excepción.",
      ca: "Sempre tracto igual de bé tothom, sense cap excepció.",
    },
  },
];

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
  items: PersonalityItem[] = PERSONALITY_ITEMS,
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
