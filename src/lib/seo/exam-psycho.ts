import { examHasPsycho } from "@/lib/catalog/exam-format";
import type { PsychoType } from "@/lib/learning/psycho/types";
import { examGuides, getExamGuide, type ExamGuide, type ExamPart } from "./exam-guides";

/**
 * Páginas «Psicotécnicos de <oposición> gratis» (ADR-063). Solo para oposiciones cuya
 * convocatoria incluye psicotécnico (`examHasPsycho`) y cuya guía ya enlaza tipos de
 * OPOSAPRUEBA. El formato oficial sale de la parte de la guía indicada aquí (datos de
 * las bases ya verificados en exam-guides.ts); no se añade ninguna cifra nueva.
 */
const PSYCHO_PART: Record<string, number> = {
  "mossos-esquadra": 1,
  "auxiliar-administrativo-estado": 0,
  "guardia-urbana-barcelona": 1,
  "policia-local": 1,
  "tropa-marineria": 0,
  // ADR-107: parte «Aptitudes intelectuales» (GC) y «El mismo día» (PN) de sus guías.
  "guardia-civil-cabos-guardias": 3,
  "policia-nacional-basica": 1,
};

/**
 * Título propio de la página de psicotécnicos cuando la búsqueda principal pide el formato
 * (ADR-083). Solo cifras que ya están en la parte de la guía (Mossos: 80 preguntas en 35
 * minutos, bases ISP/1763/2026). Máximo 70 caracteres.
 */
const PSYCHO_TITLE: Record<string, { es: string; ca: string }> = {
  "mossos-esquadra": {
    es: "Psicotécnico Mossos gratis: 80 preguntas en 35 minutos, con solución",
    ca: "Psicotècnic Mossos gratis: 80 preguntes en 35 minuts, amb solució",
  },
  // ADR-107: formato de la base 7.6 de la convocatoria (BOE-A-2026-9982).
  "guardia-civil-cabos-guardias": {
    es: "Psicotécnico Guardia Civil gratis: 80 preguntas en 55 minutos",
    ca: "Psicotècnic Guàrdia Civil gratis: 80 preguntes en 55 minuts",
  },
  // ADR-101: ya está en el top 3 de Google; título y descripción pensados para el clic.
  "guardia-urbana-barcelona": {
    es: "Psicotécnicos Guardia Urbana Barcelona: test aptitudinal gratis",
    ca: "Psicotècnics Guàrdia Urbana Barcelona: test aptitudinal gratis",
  },
};

/**
 * Descripción propia cuando la genérica no basta para el clic (ADR-101). Solo datos de la
 * parte de la guía (GUB: 2.ª prueba, nota de 0 a 21 y mínimo 10,50, convocatoria 29/2025).
 */
const PSYCHO_DESCRIPTION: Record<string, { es: string; ca: string }> = {
  "guardia-urbana-barcelona": {
    es: "Practica gratis y sin registro la 2.ª prueba de la Guardia Urbana: tests de razonamiento abstracto, numérico, verbal y espacial con la solución explicada. Nota de 0 a 21, mínimo 10,50.",
    ca: "Practica gratis i sense registre la 2a prova de la Guàrdia Urbana: tests de raonament abstracte, numèric, verbal i espacial amb la solució explicada. Nota de 0 a 21, mínim 10,50.",
  },
};

export const examPsychoDescription = (slug: string, locale: string): string | undefined => {
  const d = PSYCHO_DESCRIPTION[slug];
  return d ? (locale === "ca" ? d.ca : d.es) : undefined;
};

export const examPsychoTitle = (slug: string, locale: string): string | undefined => {
  const t = PSYCHO_TITLE[slug];
  return t ? (locale === "ca" ? t.ca : t.es) : undefined;
};

export type ExamPsycho = { guide: ExamGuide; part: ExamPart | undefined };

export function getExamPsycho(slug: string): ExamPsycho | undefined {
  const guide = getExamGuide(slug);
  if (!guide || !examHasPsycho(slug) || guide.psychoTypes.length === 0) return undefined;
  const i = PSYCHO_PART[slug];
  return { guide, part: i === undefined ? undefined : guide.parts[i] };
}

export const examPsychoSlugs = (): string[] =>
  examGuides()
    .map((g) => g.slug)
    .filter((slug) => !!getExamPsycho(slug));

type L = { es: string; ca: string };
const pick = (l: L, locale: string) => (locale === "ca" ? l.ca : l.es);

/**
 * Aptitudes que nombran las bases y tipos de OPOSAPRUEBA que las entrenan (ADR-124). Las
 * aptitudes salen de la guía verificada (Mossos: Resolució ISP/1763/2026); el reparto en
 * tipos es nuestro y no implica que el examen tenga esos ejercicios exactos.
 */
const PSYCHO_APTITUDES: Record<string, { aptitude: L; types: PsychoType[] }[]> = {
  "mossos-esquadra": [
    {
      aptitude: { es: "Razonamiento abstracto", ca: "Raonament abstracte" },
      types: ["series", "matrices"],
    },
    { aptitude: { es: "Razonamiento espacial", ca: "Raonament espacial" }, types: ["spatial"] },
    { aptitude: { es: "Aptitud verbal", ca: "Aptitud verbal" }, types: ["analogies", "letters"] },
    { aptitude: { es: "Aptitud numérica", ca: "Aptitud numèrica" }, types: ["numeric"] },
    { aptitude: { es: "Aptitud perceptiva", ca: "Aptitud perceptiva" }, types: ["attention"] },
  ],
};

export const examPsychoAptitudes = (slug: string, locale: string) =>
  (PSYCHO_APTITUDES[slug] ?? []).map((a) => ({
    aptitude: pick(a.aptitude, locale),
    types: a.types,
  }));

/**
 * Preguntas frecuentes propias de una oposición (ADR-124), solo con datos de su guía
 * (Mossos: 80 preguntas en 35 minutos, sin penalización, mínimo 5 sobre 10). El tiempo por
 * pregunta es la división de esas cifras.
 */
const PSYCHO_EXTRA_FAQ: Record<string, { q: L; a: L }[]> = {
  "mossos-esquadra": [
    {
      q: {
        es: "¿Resta fallar en el psicotécnico de Mossos?",
        ca: "Resta fallar al psicotècnic de Mossos?",
      },
      a: {
        es: "No. Según las bases de la convocatoria 46/26, la subprueba de aptitudes no tiene penalización, así que conviene no dejar ninguna pregunta en blanco.",
        ca: "No. Segons les bases de la convocatòria 46/26, la subprova d'aptituds no té penalització, així que convé no deixar cap pregunta en blanc.",
      },
    },
    {
      q: {
        es: "¿Cuánto tiempo hay por pregunta en el psicotécnico de Mossos?",
        ca: "Quant de temps hi ha per pregunta al psicotècnic de Mossos?",
      },
      a: {
        es: "Son 80 preguntas en 35 minutos: unos 26 segundos por pregunta. Por eso conviene practicar con tiempo y no atascarse en ninguna.",
        ca: "Són 80 preguntes en 35 minuts: uns 26 segons per pregunta. Per això convé practicar amb temps i no encallar-se en cap.",
      },
    },
    {
      q: {
        es: "¿Qué nota hace falta para aprobar el psicotécnico de Mossos?",
        ca: "Quina nota cal per aprovar el psicotècnic de Mossos?",
      },
      a: {
        es: "La subprueba de aptitudes se puntúa de 0 a 10 y hay que sacar al menos un 5.",
        ca: "La subprova d'aptituds es puntua de 0 a 10 i cal treure com a mínim un 5.",
      },
    },
  ],
};

export const examPsychoExtraFaq = (slug: string, locale: string) =>
  (PSYCHO_EXTRA_FAQ[slug] ?? []).map((f) => ({ q: pick(f.q, locale), a: pick(f.a, locale) }));
