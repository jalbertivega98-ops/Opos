import "server-only";
import type { SupabaseClient } from "@supabase/supabase-js";
import { getExamGuide } from "@/lib/seo/exam-guides";
import { madridToday, pickAnchorDate, type CatalogCallDate, type PlanAnchor } from "./dates";

/** Fecha de examen conocida de una oposición: convocatoria publicada o guía. */
export async function anchorForSlug(
  supabase: SupabaseClient,
  slug: string,
): Promise<PlanAnchor | null> {
  const { data: exam } = await supabase
    .from("exam_bodies")
    .select("id")
    .eq("slug", slug)
    .maybeSingle<{ id: string }>();
  if (!exam) return null;
  const { data: calls } = await supabase
    .from("calls")
    .select("exam_date, status, title, year")
    .eq("exam_body_id", exam.id)
    .eq("is_published", true)
    .returns<CatalogCallDate[]>();
  return pickAnchorDate({
    today: madridToday(),
    calls: calls ?? [],
    calendar: getExamGuide(slug)?.calendar,
  });
}
