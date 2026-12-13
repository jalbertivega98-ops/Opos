import type { L } from "./text";

/** Pregunta típica de ensayo. Entra siempre en borrador hasta revisión humana. */
export type InterviewQuestion = {
  id: string;
  status: "draft";
  aiGenerated: true;
  /** Vacío = sirve para todas las oposiciones de esta sección. */
  slugs: string[];
  competency: L;
  prompt: L;
  looksFor: L;
  structure: L;
};

const DRAFT = { status: "draft" as const, aiGenerated: true as const };

export const INTERVIEW_QUESTIONS: InterviewQuestion[] = [
  {
    id: "norma",
    ...DRAFT,
    slugs: [],
    competency: {
      es: "Normas y conducta",
      ca: "Normes i conducta",
    },
    prompt: {
      es: "Cuéntame una vez en la que una norma te resultó incómoda y qué hiciste.",
      ca: "Explica'm una vegada en què una norma et va resultar incòmoda i què vas fer.",
    },
    looksFor: {
      es: "Si distingues la molestia de saltarte la norma. Buscan un hecho concreto, no la frase «yo siempre cumplo».",
      ca: "Si distingues la molèstia de saltar-te la norma. Busquen un fet concret, no la frase «jo sempre compleixo».",
    },
    structure: {
      es: "Qué norma era, qué te pedía el momento, qué decidiste y qué consecuencia tuvo.",
      ca: "Quina norma era, què et demanava el moment, què vas decidir i quina conseqüència va tenir.",
    },
  },
  {
    id: "error",
    ...DRAFT,
    slugs: [],
    competency: { es: "Responsabilidad", ca: "Responsabilitat" },
    prompt: {
      es: "Habla de un error tuyo que afectó a otras personas. ¿Qué hiciste después?",
      ca: "Parla d'un error teu que va afectar altres persones. Què vas fer després?",
    },
    looksFor: {
      es: "Si el error es tuyo de verdad y si cuentas la reparación, no solo la disculpa.",
      ca: "Si l'error és teu de veritat i si expliques la reparació, no només la disculpa.",
    },
    structure: {
      es: "El error en una frase, a quién afectó, qué hiciste en las horas siguientes y qué cambiaste después.",
      ca: "L'error en una frase, a qui va afectar, què vas fer les hores següents i què vas canviar després.",
    },
  },
  {
    id: "enfado",
    ...DRAFT,
    slugs: [],
    competency: { es: "Autocontrol", ca: "Autocontrol" },
    prompt: {
      es: "Describe una situación en la que te enfadaste. ¿Qué hiciste en los minutos siguientes?",
      ca: "Descriu una situació en què et vas enfadar. Què vas fer els minuts següents?",
    },
    looksFor: {
      es: "Si reconoces la emoción y una conducta observable. Un «nunca me enfado» no se puede comprobar.",
      ca: "Si reconeixes l'emoció i una conducta observable. Un «mai m'enfado» no es pot comprovar.",
    },
    structure: {
      es: "Qué pasó, qué sentiste, qué hiciste (o qué evitaste hacer) y cómo acabó.",
      ca: "Què va passar, què vas sentir, què vas fer (o què vas evitar fer) i com va acabar.",
    },
  },
  {
    id: "cambio",
    ...DRAFT,
    slugs: [],
    competency: { es: "Adaptación", ca: "Adaptació" },
    prompt: {
      es: "Cuéntame un plan importante que se torció y cómo lo rehiciste.",
      ca: "Explica'm un pla important que es va tòrcer i com el vas refer.",
    },
    looksFor: {
      es: "Si el cambio es real y si cuentas qué soltaste, no solo que «te adaptas bien».",
      ca: "Si el canvi és real i si expliques què vas deixar anar, no només que «t'adaptes bé».",
    },
    structure: {
      es: "El plan inicial, qué cambió, qué decidiste y el resultado.",
      ca: "El pla inicial, què va canviar, què vas decidir i el resultat.",
    },
  },
  {
    id: "equipo",
    ...DRAFT,
    slugs: [],
    competency: { es: "Trabajo con otras personas", ca: "Treball amb altres persones" },
    prompt: {
      es: "Habla de un desacuerdo en un equipo. ¿Qué hiciste tú, no el grupo?",
      ca: "Parla d'un desacord en un equip. Què vas fer tu, no el grup?",
    },
    looksFor: {
      es: "Tu parte. Si solo cuentas lo que hicieron los demás, no hay conducta que valorar.",
      ca: "La teva part. Si només expliques el que van fer els altres, no hi ha conducta per valorar.",
    },
    structure: {
      es: "El desacuerdo en una frase, qué dijiste o qué propusiste, y cómo quedó.",
      ca: "El desacord en una frase, què vas dir o què vas proposar, i com va quedar.",
    },
  },
  {
    id: "motivo",
    ...DRAFT,
    slugs: ["guardia-civil-cabos-guardias", "policia-nacional-basica", "mossos-esquadra"],
    competency: { es: "Motivo de la elección", ca: "Motiu de l'elecció" },
    prompt: {
      es: "¿Por qué este cuerpo y no otro trabajo de seguridad o de atención al público?",
      ca: "Per què aquest cos i no una altra feina de seguretat o d'atenció al públic?",
    },
    looksFor: {
      es: "Un motivo concreto y comprobable. No hace falta un discurso sobre la vocación.",
      ca: "Un motiu concret i comprovable. No cal un discurs sobre la vocació.",
    },
    structure: {
      es: "Qué conoces de la función, qué experiencia tuya se le parece y qué estás dispuesto a aceptar del puesto.",
      ca: "Què coneixes de la funció, quina experiència teva s'hi assembla i què estàs disposat a acceptar del lloc.",
    },
  },
  {
    id: "sacrificio",
    ...DRAFT,
    slugs: ["guardia-civil-cabos-guardias"],
    competency: {
      es: "Espíritu de sacrificio y abnegación",
      ca: "Esperit de sacrifici i abnegació",
    },
    prompt: {
      es: "Cuéntame algo que mantuviste durante meses aunque te costara, y qué dejaste de hacer para sostenerlo.",
      ca: "Explica'm una cosa que vas mantenir durant mesos encara que et costés, i què vas deixar de fer per sostenir-la.",
    },
    looksFor: {
      es: "Una renuncia real, con tiempo y coste. No un adjetivo.",
      ca: "Una renúncia real, amb temps i cost. No un adjectiu.",
    },
    structure: {
      es: "Qué sostuviste, durante cuánto tiempo, qué sacrificaste y cómo acabó.",
      ca: "Què vas sostenir, durant quant de temps, què vas sacrificar i com va acabar.",
    },
  },
  {
    id: "meta",
    ...DRAFT,
    slugs: ["policia-nacional-basica"],
    competency: { es: "Orientación hacia las metas", ca: "Orientació cap a les metes" },
    prompt: {
      es: "Elige una meta de más de un año. ¿Cómo supiste si ibas bien y qué cambiaste cuando no ibas bien?",
      ca: "Tria una meta de més d'un any. Com vas saber si anaves bé i què vas canviar quan no hi anaves?",
    },
    looksFor: {
      es: "Una meta con un criterio de avance, no solo el deseo de «ser policía».",
      ca: "Una meta amb un criteri d'avenç, no només el desig de «ser policia».",
    },
    structure: {
      es: "La meta, el indicador que mirabas, un momento en que no cuadraba y el ajuste.",
      ca: "La meta, l'indicador que miraves, un moment en què no quadrava i l'ajust.",
    },
  },
];

export function questionsFor(slug: string): InterviewQuestion[] {
  return INTERVIEW_QUESTIONS.filter(
    (question) => question.slugs.length === 0 || question.slugs.includes(slug),
  );
}

export const INTERVIEW_CHECKLIST: { id: string; label: L }[] = [
  {
    id: "hecho",
    label: {
      es: "He contado un hecho concreto, con lugar o momento.",
      ca: "He explicat un fet concret, amb lloc o moment.",
    },
  },
  {
    id: "yo",
    label: {
      es: "He dicho qué hice yo, no solo qué hizo el grupo.",
      ca: "He dit què vaig fer jo, no només què va fer el grup.",
    },
  },
  {
    id: "resultado",
    label: {
      es: "He dicho cómo acabó, aunque el final no fuera perfecto.",
      ca: "He dit com va acabar, encara que el final no fos perfecte.",
    },
  },
  {
    id: "invento",
    label: {
      es: "No he inventado un mérito ni he adornado el resultado.",
      ca: "No he inventat un mèrit ni he adornat el resultat.",
    },
  },
  {
    id: "competencia",
    label: {
      es: "La respuesta se puede relacionar con la competencia de la pregunta.",
      ca: "La resposta es pot relacionar amb la competència de la pregunta.",
    },
  },
];
