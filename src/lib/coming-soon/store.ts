import "server-only";
import { createServiceClient } from "@/lib/supabase/service";
import type { ComingSoonSlug } from "./exams";
import { isMissingExamAlertStore } from "./errors";

export type AlertSave = "created" | "exists";

/**
 * Guarda el aviso. `missing` = la migración aún no está aplicada: el formulario
 * lo dice y la ficha sigue en pie.
 */
export async function saveExamAlert(
  slug: ComingSoonSlug,
  email: string,
  locale: "es" | "ca",
): Promise<{ ok: true; status: AlertSave } | { ok: false; missing: boolean }> {
  const supabase = createServiceClient();
  const { data, error } = await supabase.rpc("subscribe_exam_alert", {
    p_slug: slug,
    p_email: email,
    p_locale: locale,
  });
  if (error) return { ok: false, missing: isMissingExamAlertStore(error) };
  const row = (Array.isArray(data) ? data[0] : data) as { status?: unknown } | null;
  if (row?.status === "created" || row?.status === "exists") {
    return { ok: true, status: row.status };
  }
  return { ok: false, missing: false };
}
