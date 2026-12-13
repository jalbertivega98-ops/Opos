import type { L } from "./text";

/** Pregunta típica de ensayo. Redacción propia, no es un guion oficial. */
export type InterviewQuestion = {
  id: string;
  status: "published";
  aiGenerated: true;
  /** Vacío = sirve para todas las oposiciones de esta sección. */
  slugs: string[];
  competency: L;
  prompt: L;
  looksFor: L;
  structure: L;
};
