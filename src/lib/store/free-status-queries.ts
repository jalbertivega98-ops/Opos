import "server-only";
import { createClient } from "@/lib/supabase/server";
import { examHasPsycho } from "@/lib/catalog/exam-format";
import { myOpenTopics } from "@/lib/learning/plan-queries";
import { myPsychoQuota } from "@/lib/learning/practice/queries";
import { FREE_PSYCHO_TOTAL, hasUnlimitedPsycho } from "@/lib/learning/practice/free-quota";
import { examOffer, freeTopicSlugs, myLibrary, type ExamOffer } from "./queries";
import { summarizeFree, type FreeStatus, type FreeTopicProgress } from "./free-status";

type Library = Awaited<ReturnType<typeof myLibrary>>;

/** Oposición de un producto (p. ej. el simulacro de un intento), o null. */
export async function examSlugOfProduct(productId: string | null) {
  if (!productId) return null;
  const supabase = await createClient();
  const { data } = await supabase
    .from("products")
    .select("exam:exam_bodies(slug)")
    .eq("id", productId)
    .maybeSingle<{ exam: { slug: string } | null }>();
  return data?.exam?.slug ?? null;
}

/**
 * Lo gratis que ha gastado el alumno en una oposición, con su oferta Premium.
 * Si algo falla devuelve null: el aviso es un extra y nunca debe tumbar la página.
 */
export async function getFreeStatus(
  examSlug: string,
  lib?: Library,
): Promise<{ status: FreeStatus; offer: ExamOffer } | null> {
  try {
    const supabase = await createClient();
    const library = lib ?? (await myLibrary());
    const [offer, freeTopics, openTopics, progressRes, quota] = await Promise.all([
      examOffer(examSlug),
      freeTopicSlugs(examSlug),
      myOpenTopics(examSlug),
      supabase.rpc("my_topic_progress", { p_exam_slug: examSlug }),
      examHasPsycho(examSlug) ? myPsychoQuota(library) : Promise.resolve(null),
    ]);
    if (!offer?.premium || progressRes.error) return null;
    const progress: FreeTopicProgress[] = (
      (progressRes.data ?? []) as { slug: string; published: number; answered: number }[]
    ).map((r) => ({ slug: r.slug, published: Number(r.published), answered: Number(r.answered) }));
    const hasMocks = offer.products.some((p) => p.type === "mock_exam");
    const trialLeft = library.some((i) => i.type === "mock_exam" && i.source === "trial");
    const status = summarizeFree({
      freeTopics,
      openTopics,
      progress,
      hasMocks,
      trialLeft,
      unlimited: hasUnlimitedPsycho(library),
      psycho:
        quota && !quota.unlimited ? { left: quota.totalLeft, total: FREE_PSYCHO_TOTAL } : null,
    });
    return { status, offer };
  } catch (e) {
    console.error(`getFreeStatus(${examSlug}):`, e);
    return null;
  }
}
