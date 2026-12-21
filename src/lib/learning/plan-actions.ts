"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { anchorForSlug } from "@/lib/calls/anchor";
import { madridToday } from "@/lib/calls/dates";
import { getSession } from "@/lib/auth/session";
import { createClient } from "@/lib/supabase/server";

export type PlanFormState = { status: "idle" | "success" | "error"; message?: string };

const schema = z.object({
  weeklyHours: z.coerce.number().int().min(1).max(80),
  level: z.enum(["beginner", "intermediate", "advanced"]),
  targetDate: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .or(z.literal(""))
    .transform((v) => v || null),
});

/** Ajustes del plan: horas por semana, nivel y fecha objetivo (opcional). */
export async function savePlanSettingsAction(
  _: PlanFormState,
  formData: FormData,
): Promise<PlanFormState> {
  const { user, profile } = await getSession();
  if (!user || profile?.status !== "active") return { status: "error", message: "auth" };
  const parsed = schema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { status: "error", message: "invalid" };
  const { weeklyHours, level, targetDate } = parsed.data;
  if (targetDate && targetDate < madridToday()) return { status: "error", message: "past" };
  const supabase = await createClient();
  const { data: current } = await supabase
    .from("user_exam_targets")
    .select("exam:exam_bodies(slug)")
    .eq("user_id", user.id)
    .eq("is_primary", true)
    .maybeSingle<{ exam: { slug: string } | null }>();
  const anchor = current?.exam ? await anchorForSlug(supabase, current.exam.slug) : null;
  const targetDateSource =
    targetDate === null ? null : anchor && targetDate === anchor.date ? anchor.kind : "manual";
  const { error } = await supabase
    .from("user_exam_targets")
    .update({
      weekly_hours: weeklyHours,
      level,
      target_date: targetDate,
      target_date_source: targetDateSource,
    })
    .eq("user_id", user.id)
    .eq("is_primary", true);
  if (error) return { status: "error", message: "invalid" };
  revalidatePath("/[locale]/app", "layout");
  return { status: "success", message: "saved" };
}

export type AnchorFormState = {
  status: "idle" | "success" | "error";
  message?: "saved" | "missing" | "past" | "auth" | "error";
};

/** Pone la fecha del plan en la de la convocatoria. No cambia horas ni nivel. */
export async function anchorPlanAction(
  _: AnchorFormState,
  formData: FormData,
): Promise<AnchorFormState> {
  // La fecha la vuelve a calcular el servidor: el formulario no puede imponerla.
  formData.delete("targetDate");
  const { user, profile } = await getSession();
  if (!user || profile?.status !== "active") return { status: "error", message: "auth" };
  const supabase = await createClient();
  const { data: current } = await supabase
    .from("user_exam_targets")
    .select("exam:exam_bodies(slug)")
    .eq("user_id", user.id)
    .eq("is_primary", true)
    .maybeSingle<{ exam: { slug: string } | null }>();
  if (!current?.exam) return { status: "error", message: "missing" };
  const anchor = await anchorForSlug(supabase, current.exam.slug);
  if (!anchor) return { status: "error", message: "missing" };
  if (anchor.date < madridToday()) return { status: "error", message: "past" };
  const { error } = await supabase
    .from("user_exam_targets")
    .update({ target_date: anchor.date, target_date_source: anchor.kind })
    .eq("user_id", user.id)
    .eq("is_primary", true);
  if (error) return { status: "error", message: "error" };
  revalidatePath("/[locale]/app", "layout");
  return { status: "success", message: "saved" };
}
