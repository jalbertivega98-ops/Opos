import "server-only";
import {
  examSampleQuestions,
  packSampleQuestions,
  SAMPLE_MIN,
  SAMPLE_SIZE,
} from "@/lib/learning/sample/queries";
import type { LawTest } from "./law-tests";

/**
 * Preguntas del día de un test por ley: las de su pack gratis propio si lo tiene (ADR-077) o,
 * si no, las de los temas GRATIS de la oposición de origen. En ese caso se piden 20 y se
 * muestran las 10 últimas: así no coinciden con las del test gratis de esa oposición (que
 * muestra las 10 primeras) y cada página tiene su propio contenido.
 */
export async function lawQuestions(law: LawTest, locale: string) {
  if (law.packSlug) return packSampleQuestions(law.packSlug, locale);
  const all = await examSampleQuestions(law.sourceExam, locale, SAMPLE_SIZE * 2);
  return all.length >= SAMPLE_SIZE + SAMPLE_MIN
    ? all.slice(SAMPLE_SIZE)
    : all.slice(0, SAMPLE_SIZE);
}

/** El test se publica (índice, sitemap, enlaces) solo con preguntas suficientes. */
export const lawTestIsReady = (n: number) => n >= SAMPLE_MIN;
