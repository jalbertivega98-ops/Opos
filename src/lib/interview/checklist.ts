import type { L } from "./text";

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
