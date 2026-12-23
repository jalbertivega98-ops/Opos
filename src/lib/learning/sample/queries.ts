import "server-only";
import { createPublicClient } from "@/lib/supabase/public";
import type { SampleQuestion } from "./schema";

/** Preguntas en los test gratis por ley; menos de SAMPLE_MIN no merece página propia. */
export const SAMPLE_SIZE = 10;
export const SAMPLE_MIN = 5;
/**
 * Preguntas del test gratis de cada oposición (ADR-117): 5 en vez de 10. Con 10, de 60
 * que empezaban solo 7 llegaban al final, que es donde se invita a crear la cuenta.
 */
export const EXAM_SAMPLE_SIZE = 5;

type Row = {
  id: string;
  stem: string;
  options: string[] | null;
  ref: string | null;
  locale: string;
  topic_title: string | null;
  topic_title_ca: string | null;
};

/**
 * Muestra del día de los temas gratis de una oposición (cambia cada día).
 * Si la base de datos no responde, devuelve lista vacía.
 */
function toSample(data: unknown, locale: string): SampleQuestion[] {
  if (!Array.isArray(data)) return [];
  return (data as Row[])
    .filter((r) => Array.isArray(r.options) && r.options.length >= 2)
    .map((r) => ({
      id: r.id,
      stem: r.stem,
      options: r.options ?? [],
      ref: r.ref,
      locale: r.locale,
      topic: (locale === "ca" ? r.topic_title_ca : null) ?? r.topic_title,
    }));
}

export async function examSampleQuestions(
  examSlug: string,
  locale: string,
  limit: number = EXAM_SAMPLE_SIZE,
): Promise<SampleQuestion[]> {
  try {
    const { data, error } = await createPublicClient().rpc("exam_sample_questions", {
      p_exam_slug: examSlug,
      p_limit: limit,
    });
    return error ? [] : toSample(data, locale);
  } catch {
    return [];
  }
}

/**
 * Muestra del día de un pack gratis concreto (tests por ley, ADR-077). Solo devuelve
 * preguntas si el pack es gratuito y está publicado.
 */
export async function packSampleQuestions(
  productSlug: string,
  locale: string,
  limit: number = SAMPLE_SIZE,
): Promise<SampleQuestion[]> {
  try {
    const { data, error } = await createPublicClient().rpc("pack_sample_questions", {
      p_product_slug: productSlug,
      p_limit: limit,
    });
    return error ? [] : toSample(data, locale);
  } catch {
    return [];
  }
}
