"use server";

import { getLocale } from "next-intl/server";
import { revalidatePath } from "next/cache";
import { redirect } from "@/i18n/navigation";
import { getSession, requireAdmin } from "@/lib/auth/session";
import { createServiceClient } from "@/lib/supabase/service";
import { madridWallToDate, windowError } from "./rank";
import {
  joinLiveSchema,
  saveLiveAnswerSchema,
  scheduleLiveSchema,
  submitLiveSchema,
} from "./schema";

type LiveCode =
  | "premium"
  | "alias"
  | "window"
  | "closed"
  | "pool"
  | "auth"
  | "start"
  | "invalid"
  | "format"
  | "slug"
  | "exam";

function liveCode(message: string): LiveCode {
  if (message.includes("LM_PREMIUM")) return "premium";
  if (message.includes("LM_ALIAS")) return "alias";
  if (message.includes("LM_WINDOW")) return "window";
  if (message.includes("LM_CLOSED")) return "closed";
  if (message.includes("LM_POOL")) return "pool";
  if (message.includes("LM_FORBIDDEN")) return "auth";
  if (message.includes("LM_SLUG")) return "slug";
  if (message.includes("LM_EXAM")) return "exam";
  if (message.includes("LM_FORMAT")) return "format";
  return "start";
}

export async function joinLiveMockAction(formData: FormData) {
  const locale = await getLocale();
  const { user, profile } = await getSession();
  const editionId = String(formData.get("editionId") ?? "");
  const back = `/app/en-vivo/${editionId}`;
  if (!user || !profile) {
    redirect({ href: `/entrar?next=${encodeURIComponent("/app/en-vivo")}`, locale });
    return;
  }
  if (profile.status !== "active") {
    redirect({ href: "/cuenta-suspendida", locale });
    return;
  }
  const parsed = joinLiveSchema.safeParse({
    editionId,
    alias: String(formData.get("alias") ?? ""),
  });
  if (!parsed.success) {
    redirect({ href: `${back}?error=invalid`, locale });
    return;
  }
  const alias = parsed.data.alias ? parsed.data.alias : null;
  const { error } = await createServiceClient().rpc("live_mock_join", {
    p_user: user.id,
    p_edition: parsed.data.editionId,
    p_alias: alias,
  });
  if (error) {
    redirect({ href: `${back}?error=${liveCode(error.message)}`, locale });
    return;
  }
  revalidatePath("/[locale]/app/en-vivo", "layout");
  redirect({ href: back, locale });
}

export type SaveLiveResult = { ok: true } | { ok: false; error: "invalid" | "auth" | "closed" };

export async function saveLiveAnswerAction(input: unknown): Promise<SaveLiveResult> {
  const parsed = saveLiveAnswerSchema.safeParse(input);
  if (!parsed.success) return { ok: false, error: "invalid" };
  const { user, profile } = await getSession();
  if (!user || profile?.status !== "active") return { ok: false, error: "auth" };
  const { error } = await createServiceClient().rpc("live_mock_save", {
    p_user: user.id,
    p_entry: parsed.data.entryId,
    p_position: parsed.data.position,
    p_choice: parsed.data.choice,
  });
  if (error)
    return { ok: false, error: error.message.includes("LM_CLOSED") ? "closed" : "invalid" };
  return { ok: true };
}

export async function submitLiveMockAction(input: unknown): Promise<{ ok: boolean }> {
  const parsed = submitLiveSchema.safeParse(input);
  if (!parsed.success) return { ok: false };
  const { user, profile } = await getSession();
  if (!user || profile?.status !== "active") return { ok: false };
  const { error } = await createServiceClient().rpc("live_mock_submit", {
    p_user: user.id,
    p_entry: parsed.data.entryId,
  });
  return { ok: !error };
}

export async function scheduleLiveMockAction(formData: FormData) {
  const locale = await getLocale();
  await requireAdmin(locale);
  const raw = Object.fromEntries(formData);
  if (typeof raw.slug === "string") raw.slug = raw.slug.trim().toLowerCase();
  if (typeof raw.topicPrefix === "string") raw.topicPrefix = raw.topicPrefix.trim().toLowerCase();
  const parsed = scheduleLiveSchema.safeParse(raw);
  if (!parsed.success) {
    redirect({ href: "/admin/en-vivo?error=invalid", locale });
    return;
  }
  const opens = madridWallToDate(parsed.data.opensAt);
  const closes = madridWallToDate(parsed.data.closesAt);
  if (!opens || !closes) {
    redirect({ href: "/admin/en-vivo?error=format", locale });
    return;
  }
  const span = windowError(opens, closes);
  if (span) {
    redirect({ href: `/admin/en-vivo?error=${span}`, locale });
    return;
  }
  const { error } = await createServiceClient().rpc("live_mock_schedule", {
    p_exam: parsed.data.examId,
    p_slug: parsed.data.slug,
    p_title: parsed.data.title,
    p_title_ca: parsed.data.titleCa ? parsed.data.titleCa : null,
    p_opens: opens.toISOString(),
    p_closes: closes.toISOString(),
    p_questions: parsed.data.questions,
    p_minutes: parsed.data.minutes,
    p_penalty: parsed.data.penalty,
    p_pass_mark: parsed.data.passMark,
    p_max_mark: parsed.data.maxMark,
    p_topic_prefix: parsed.data.topicPrefix,
    p_locale: parsed.data.locale || null,
  });
  if (error) {
    redirect({ href: `/admin/en-vivo?error=${liveCode(error.message)}`, locale });
    return;
  }
  revalidatePath("/[locale]/app/en-vivo", "layout");
  revalidatePath("/[locale]/admin/en-vivo", "page");
  redirect({ href: "/admin/en-vivo?ok=1", locale });
}
