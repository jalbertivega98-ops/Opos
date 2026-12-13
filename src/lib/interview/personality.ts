import type { PersonalityItem } from "./personality-score";

export type { Likert, PersonalityItem, PersonalityReview } from "./personality-score";
export { pairIsConsistent, reviewPersonality, sincerityIsExtreme } from "./personality-score";

/** Frases de práctica. No es el test oficial ni una evaluación psicológica. */
const ITEM = { status: "published" as const, aiGenerated: true as const };

/** Pares de coherencia y frases absolutas de deseabilidad social. Redacción propia. */
export const PERSONALITY_ITEMS: PersonalityItem[] = [
  {
    id: "c1a",
    ...ITEM,
    kind: "consistency",
    pairId: "c1",
    text: {
      es: "Cuando me equivoco, suelo reconocerlo.",
      ca: "Quan m'equivoco, acostumo a reconèixer-ho.",
    },
  },
  {
    id: "c1b",
    ...ITEM,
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
    ...ITEM,
    kind: "consistency",
    pairId: "c2",
    text: {
      es: "En un conflicto, escucho antes de responder.",
      ca: "En un conflicte, escolto abans de respondre.",
    },
  },
  {
    id: "c2b",
    ...ITEM,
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
    ...ITEM,
    kind: "consistency",
    pairId: "c3",
    text: {
      es: "Si el plan cambia, me adapto y sigo.",
      ca: "Si el pla canvia, m'adapto i continuo.",
    },
  },
  {
    id: "c3b",
    ...ITEM,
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
    ...ITEM,
    kind: "consistency",
    pairId: "c4",
    text: {
      es: "Cumplo los plazos aunque nadie me los recuerde.",
      ca: "Compleixo els terminis encara que ningú me'ls recordi.",
    },
  },
  {
    id: "c4b",
    ...ITEM,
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
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Nunca en mi vida he dicho algo que no fuera del todo cierto.",
      ca: "Mai a la vida he dit res que no fos del tot cert.",
    },
  },
  {
    id: "s2",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Nunca he sentido enfado con nadie.",
      ca: "Mai he sentit enfadament amb ningú.",
    },
  },
  {
    id: "s3",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Todas mis decisiones, sin excepción, han sido las correctas.",
      ca: "Totes les meves decisions, sense excepció, han estat les correctes.",
    },
  },
  {
    id: "s4",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Siempre trato igual de bien a todo el mundo, sin ninguna excepción.",
      ca: "Sempre tracto igual de bé tothom, sense cap excepció.",
    },
  },
];
