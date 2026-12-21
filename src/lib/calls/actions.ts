"use server";

import { headers } from "next/headers";
import { getSession } from "@/lib/auth/session";
import { publicEnv } from "@/lib/env";
import { authLimiter } from "@/lib/rate-limit";
import { createServiceClient } from "@/lib/supabase/service";
import { sendCallAlertEmail } from "./email";
import { callAlertSchema, unsubscribeAlertSchema } from "./schema";
import { consentSentence } from "./texts";
import { alertUnsubscribeApiUrl, alertUnsubscribeUrl } from "./token";
import { unsubscribeCallAlert } from "./unsubscribe";

export type CallAlertFormState = {
  status: "idle" | "success" | "error";
  message?:
    "subscribed" | "subscribed_no_mail" | "already" | "invalid" | "consent" | "rate" | "error";
};

export type UnsubscribeAlertState = {
  status: "idle" | "success" | "error";
  message?: "done" | "invalid" | "rate" | "error";
};

async function clientIp() {
  const h = await headers();
  return h.get("x-forwarded-for")?.split(",")[0]?.trim() || h.get("x-real-ip") || "local";
}

async function limited(action: string) {
  const result = await authLimiter(`${action}:${await clientIp()}`);
  return result.ok;
}

function alertSecret() {
  const secret = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!secret) throw new Error("Falta SUPABASE_SERVICE_ROLE_KEY");
  return secret;
}

/** Alta de avisos de una oposición. El texto del consentimiento lo pone el servidor. */
export async function subscribeCallAlertAction(
  _: CallAlertFormState,
  formData: FormData,
): Promise<CallAlertFormState> {
  const raw = {
    examSlug: formData.get("examSlug"),
    email: formData.get("email"),
    locale: formData.get("locale"),
    consent: formData.get("consent") === "on" ? "on" : "",
  };
  const parsed = callAlertSchema.safeParse(raw);
  if (!parsed.success) {
    const onlyConsent = parsed.error.issues.every((issue) => issue.path[0] === "consent");
    return { status: "error", message: onlyConsent ? "consent" : "invalid" };
  }
  const { examSlug, email, locale } = parsed.data;
  if (!(await limited("call-alert-ip"))) return { status: "error", message: "rate" };
  if (!(await authLimiter(`call-alert-mail:${email}`))) return { status: "error", message: "rate" };

  try {
    const db = createServiceClient();
    const { data: exam } = await db
      .from("exam_bodies")
      .select("id, name, name_ca, is_published")
      .eq("slug", examSlug)
      .maybeSingle<{
        id: string;
        name: string;
        name_ca: string | null;
        is_published: boolean;
      }>();
    if (!exam?.is_published) return { status: "error", message: "invalid" };

    const { user } = await getSession();
    const userId = user?.email?.toLowerCase() === email ? user.id : null;
    const consentText = consentSentence(locale);
    const now = new Date().toISOString();

    const { data: existing } = await db
      .from("call_alert_subscriptions")
      .select("id, unsubscribed_at, user_id")
      .eq("exam_body_id", exam.id)
      .eq("email", email)
      .order("created_at", { ascending: false })
      .limit(1)
      .maybeSingle<{ id: string; unsubscribed_at: string | null; user_id: string | null }>();

    let subscriptionId = existing?.id ?? null;
    let sendConfirm = false;

    if (existing && existing.unsubscribed_at === null) {
      if (userId && existing.user_id !== userId) {
        await db
          .from("call_alert_subscriptions")
          .update({ user_id: userId, locale })
          .eq("id", existing.id);
      }
      return { status: "success", message: "already" };
    }

    if (existing) {
      const { error } = await db
        .from("call_alert_subscriptions")
        .update({
          unsubscribed_at: null,
          consent_at: now,
          consent_text: consentText,
          locale,
          user_id: userId,
        })
        .eq("id", existing.id);
      if (error) return { status: "error", message: "error" };
      sendConfirm = true;
    } else {
      const { data: inserted, error } = await db
        .from("call_alert_subscriptions")
        .insert({
          exam_body_id: exam.id,
          email,
          user_id: userId,
          locale,
          consent_at: now,
          consent_text: consentText,
        })
        .select("id")
        .maybeSingle<{ id: string }>();
      if (error?.code === "23505") return { status: "success", message: "already" };
      if (error || !inserted) return { status: "error", message: "error" };
      subscriptionId = inserted.id;
      sendConfirm = true;
    }

    if (!sendConfirm || !subscriptionId) return { status: "success", message: "already" };

    const secret = alertSecret();
    const examName = locale === "ca" && exam.name_ca ? exam.name_ca : exam.name;
    const mailed = await sendCallAlertEmail({
      to: email,
      idempotencyKey: `call-alert-confirm/${subscriptionId}/${now}`,
      locale,
      unsubscribeUrl: alertUnsubscribeUrl(
        publicEnv.NEXT_PUBLIC_SITE_URL,
        locale,
        subscriptionId,
        secret,
      ),
      unsubscribeApiUrl: alertUnsubscribeApiUrl(
        publicEnv.NEXT_PUBLIC_SITE_URL,
        subscriptionId,
        secret,
      ),
      email: { type: "confirm", examName },
    });
    return { status: "success", message: mailed ? "subscribed" : "subscribed_no_mail" };
  } catch (error) {
    console.error("[call alert subscribe]", error instanceof Error ? error.name : "error");
    return { status: "error", message: "error" };
  }
}

/** Baja en un clic. El enlace no da de baja al abrirse: hace falta este envío. */
export async function unsubscribeCallAlertAction(
  _: UnsubscribeAlertState,
  formData: FormData,
): Promise<UnsubscribeAlertState> {
  const parsed = unsubscribeAlertSchema.safeParse({
    s: formData.get("s"),
    t: formData.get("t"),
  });
  if (!parsed.success) return { status: "error", message: "invalid" };
  if (!(await limited("call-alert-unsub"))) return { status: "error", message: "rate" };
  const result = await unsubscribeCallAlert(parsed.data.s, parsed.data.t);
  if (result === "done") return { status: "success", message: "done" };
  return { status: "error", message: result };
}
