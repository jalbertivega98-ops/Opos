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
  "correos-personal-laboral": 0,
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
  "mossos-esquadra": {
    es: "Psicotécnicos de Mossos gratis: 7 tipos que entrenan la prueba de aptitudes, con solución y formato oficial.",
    ca: "Psicotècnics de Mossos gratis: 7 tipus que entrenen la prova d'aptituds, amb solució i format oficial.",
  },
  "guardia-urbana-barcelona": {
    es: "Guardia Urbana: practica gratis la 2.ª prueba. Razonamiento abstracto, numérico, verbal y espacial. Nota de 0 a 21, mínimo 10,50.",
    ca: "Guàrdia Urbana: practica gratis la 2a prova. Raonament abstracte, numèric, verbal i espacial. Nota de 0 a 21, mínim 10,50.",
  },
};

export const examPsychoDescription = (slug: string, locale: string): string | undefined => {
  const d = PSYCHO_DESCRIPTION[slug];
  if (d) return locale === "ca" ? d.ca : d.es;
  const guide = getExamGuide(slug);
  if (!guide || !getExamPsycho(slug)) return undefined;
  const exam = (locale === "ca" ? guide.seoTitle.ca : guide.seoTitle.es)
    .replace(/^Oposici(?:ones|ons)\s+/i, "")
    .split(":")[0]
    ?.trim();
  const n = guide.psychoTypes.length;
  return locale === "ca"
    ? `Psicotècnics de ${exam} gratis: ${n} tipus amb solució i el format oficial de la prova d'aptituds.`
    : `Psicotécnicos de ${exam} gratis: ${n} tipos con solución y el formato oficial de la prueba de aptitudes.`;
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
  // ADR-125: los siete factores que nombran las bases de Tropa y Marinería.
  "tropa-marineria": [
    {
      aptitude: { es: "Verbal", ca: "Verbal" },
      types: ["analogies", "synonyms", "antonyms", "spelling"],
    },
    { aptitude: { es: "Numérico", ca: "Numèric" }, types: ["numeric", "percentages", "equations"] },
    { aptitude: { es: "Espacial", ca: "Espacial" }, types: ["spatial"] },
    { aptitude: { es: "Mecánico", ca: "Mecànic" }, types: ["mechanical"] },
    { aptitude: { es: "Perceptivo", ca: "Perceptiu" }, types: ["attention"] },
    { aptitude: { es: "Memoria", ca: "Memòria" }, types: ["memory"] },
    {
      aptitude: { es: "Razonamiento abstracto", ca: "Raonament abstracte" },
      types: ["series", "letters", "matrices"],
    },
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
  "guardia-civil-cabos-guardias": [
    {
      q: {
        es: "¿Cuánto tiempo hay por pregunta en el psicotécnico de la Guardia Civil?",
        ca: "Quant de temps hi ha per pregunta al psicotècnic de la Guàrdia Civil?",
      },
      a: {
        es: "La prueba de aptitudes intelectuales tiene 80 preguntas en 55 minutos: unos 41 segundos por pregunta. Se hace el mismo día que el resto de pruebas, por separado.",
        ca: "La prova d'aptituds intel·lectuals té 80 preguntes en 55 minuts: uns 41 segons per pregunta. Es fa el mateix dia que la resta de proves, per separat.",
      },
    },
    {
      q: {
        es: "¿Qué nota hace falta en el psicotécnico de la Guardia Civil?",
        ca: "Quina nota cal al psicotècnic de la Guàrdia Civil?",
      },
      a: {
        es: "Según las bases (BOE-A-2026-9982), la prueba de aptitudes intelectuales se puntúa de 0 a 30 y hay que sacar al menos un 12.",
        ca: "Segons les bases (BOE-A-2026-9982), la prova d'aptituds intel·lectuals es puntua de 0 a 30 i cal treure com a mínim un 12.",
      },
    },
  ],
  "guardia-urbana-barcelona": [
    {
      q: {
        es: "¿Qué nota hace falta en los tests aptitudinales de la Guardia Urbana?",
        ca: "Quina nota cal als tests aptitudinals de la Guàrdia Urbana?",
      },
      a: {
        es: "En la convocatoria 29/2025, la 2.ª prueba (tests aptitudinales) se puntúa de 0 a 21 y hay que sacar al menos un 10,50.",
        ca: "A la convocatòria 29/2025, la 2a prova (tests aptitudinals) es puntua de 0 a 21 i cal treure com a mínim un 10,50.",
      },
    },
  ],
  "tropa-marineria": [
    {
      q: {
        es: "¿Tiene nota mínima el psicotécnico de Tropa y Marinería?",
        ca: "Té nota mínima el psicotècnic de Tropa i Marineria?",
      },
      a: {
        es: "No. Según las bases, los aciertos se pasan a una nota de 0 a 10 que cuenta un 70 % de la puntuación final y no tiene mínimo. El otro 30 % es el concurso de méritos.",
        ca: "No. Segons les bases, els encerts es passen a una nota de 0 a 10 que compta un 70 % de la puntuació final i no té mínim. L'altre 30 % és el concurs de mèrits.",
      },
    },
    {
      q: {
        es: "¿Se puede usar calculadora en el psicotécnico de Tropa y Marinería?",
        ca: "Es pot fer servir calculadora al psicotècnic de Tropa i Marineria?",
      },
      a: {
        es: "No. Se hace preferentemente en ordenador, sin lápiz, papel, calculadora ni móvil, así que conviene practicar el cálculo mental.",
        ca: "No. Es fa preferentment a l'ordinador, sense llapis, paper, calculadora ni mòbil, així que convé practicar el càlcul mental.",
      },
    },
  ],
};

export const examPsychoExtraFaq = (slug: string, locale: string) =>
  (PSYCHO_EXTRA_FAQ[slug] ?? []).map((f) => ({ q: pick(f.q, locale), a: pick(f.a, locale) }));
