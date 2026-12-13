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
  {
    id: "c5a",
    ...ITEM,
    kind: "consistency",
    pairId: "c5",
    text: {
      es: "Mantengo la calma cuando alguien me grita.",
      ca: "Mantinc la calma quan algú em crida.",
    },
  },
  {
    id: "s5",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Nunca he llegado tarde a ningún sitio.",
      ca: "Mai he arribat tard enlloc.",
    },
  },
  {
    id: "c6a",
    ...ITEM,
    kind: "consistency",
    pairId: "c6",
    text: {
      es: "Me apoyo en el equipo cuando el trabajo lo pide.",
      ca: "Em recolzo en l'equip quan la feina ho demana.",
    },
  },
  {
    id: "c7a",
    ...ITEM,
    kind: "consistency",
    pairId: "c7",
    text: {
      es: "Cumplo las normas aunque nadie me vea.",
      ca: "Compleixo les normes encara que ningú em vegi.",
    },
  },
  {
    id: "c8b",
    ...ITEM,
    kind: "consistency",
    pairId: "c8",
    reversed: true,
    text: {
      es: "Si algo me cuesta, dejo de lado lo que prometí.",
      ca: "Si alguna cosa em costa, deixo de banda el que vaig prometre.",
    },
  },
  {
    id: "s6",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Jamás he sentido envidia de nadie.",
      ca: "Mai he sentit enveja de ningú.",
    },
  },
  {
    id: "c9a",
    ...ITEM,
    kind: "consistency",
    pairId: "c9",
    text: {
      es: "Las críticas me sirven para mejorar.",
      ca: "Les crítiques em serveixen per millorar.",
    },
  },
  {
    id: "c5b",
    ...ITEM,
    kind: "consistency",
    pairId: "c5",
    reversed: true,
    text: {
      es: "Pierdo los nervios cuando alguien me grita.",
      ca: "Perdo els nervis quan algú em crida.",
    },
  },
  {
    id: "c10a",
    ...ITEM,
    kind: "consistency",
    pairId: "c10",
    text: {
      es: "Cuando algo me sale mal, me recupero pronto.",
      ca: "Quan alguna cosa em surt malament, me'n recupero aviat.",
    },
  },
  {
    id: "c6b",
    ...ITEM,
    kind: "consistency",
    pairId: "c6",
    reversed: true,
    text: {
      es: "Prefiero hacerlo todo yo aunque el equipo pueda ayudar.",
      ca: "Prefereixo fer-ho tot jo encara que l'equip pugui ajudar.",
    },
  },
  {
    id: "s7",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Nunca he dejado una tarea para más tarde.",
      ca: "Mai he deixat una tasca per a més tard.",
    },
  },
  {
    id: "c7b",
    ...ITEM,
    kind: "consistency",
    pairId: "c7",
    reversed: true,
    text: {
      es: "Me salto las normas si sé que nadie me ve.",
      ca: "Em salto les normes si sé que ningú em veu.",
    },
  },
  {
    id: "c9b",
    ...ITEM,
    kind: "consistency",
    pairId: "c9",
    reversed: true,
    text: {
      es: "Las críticas me hunden durante días.",
      ca: "Les crítiques m'enfonsen durant dies.",
    },
  },
  {
    id: "c8a",
    ...ITEM,
    kind: "consistency",
    pairId: "c8",
    text: {
      es: "Si me comprometo a algo, lo hago aunque me cueste.",
      ca: "Si em comprometo a alguna cosa, la faig encara que em costi.",
    },
  },
  {
    id: "s8",
    ...ITEM,
    kind: "sincerity",
    text: {
      es: "Nunca me he equivocado en el trabajo ni en los estudios.",
      ca: "Mai m'he equivocat a la feina ni als estudis.",
    },
  },
  {
    id: "c10b",
    ...ITEM,
    kind: "consistency",
    pairId: "c10",
    reversed: true,
    text: {
      es: "Cuando algo me sale mal, tardo semanas en recuperarme.",
      ca: "Quan alguna cosa em surt malament, trigo setmanes a recuperar-me.",
    },
  },
];
