import { getInterviewCorps } from "@/lib/interview/corps";
import { examHasTestSeo } from "./exam-test-content";
import { getExamPsycho } from "./exam-psycho";
import { lawTests } from "./law-tests";
import { getPhysicalGuide } from "./physical-tests";
import { getScoreCalculator } from "./score-calculators";

export type ExamResourceKind =
  "guide" | "test" | "psycho" | "physical" | "calc" | "interview" | "law";

export type ExamResource = {
  kind: ExamResourceKind;
  href: string;
  /** Solo para «law»: slug del test de la norma (su nombre sale de law-tests.ts). */
  lawSlug?: string;
};

/**
 * Páginas públicas gratuitas de una oposición (ADR-119). Sirve para enlazarlas entre sí:
 * cada página de la oposición enlaza a las demás, así ninguna queda casi huérfana
 * (las entrevistas y las pruebas físicas solo tenían 1-2 enlaces internos).
 */
export function examResources(slug: string): ExamResource[] {
  const list: ExamResource[] = [{ kind: "guide", href: `/oposiciones/${slug}` }];
  if (examHasTestSeo(slug)) list.push({ kind: "test", href: `/oposiciones/${slug}/test` });
  if (getExamPsycho(slug))
    list.push({ kind: "psycho", href: `/oposiciones/${slug}/psicotecnicos` });
  if (getPhysicalGuide(slug)) {
    list.push({ kind: "physical", href: `/oposiciones/${slug}/prueba-fisica` });
  }
  if (getScoreCalculator(slug))
    list.push({ kind: "calc", href: `/oposiciones/${slug}/calcular-nota` });
  if (getInterviewCorps(slug)) list.push({ kind: "interview", href: `/entrevista/${slug}` });
  for (const law of lawTests()) {
    if (law.sourceExam === slug || law.alsoIn.includes(slug)) {
      list.push({ kind: "law", href: `/test/${law.slug}`, lawSlug: law.slug });
    }
  }
  return list;
}
