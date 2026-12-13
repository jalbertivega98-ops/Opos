"use server";

import { revalidatePath } from "next/cache";
import { getFormatter, getLocale, getTranslations } from "next-intl/server";
import { publicEnv } from "@/lib/env";
import { createClient } from "@/lib/supabase/server";
import { createRateLimiter } from "@/lib/rate-limit";
import { giftSendOptions, normalizeGiftCode, redeemUrl } from "./core";
import { giftEmailEnabled, giftEmailHtml, sendGiftEmail } from "./email";
import { personalizeSchema, redeemSchema, sendEmailSchema } from "./schema";

export type GiftState = {
  status: "idle" | "error" | "success";
  /** Clave de traducción en «gifts.redeem.errors» o «gifts.mine» */
  message?: string;
  endsAt?: string;
};

// Códigos de 60 bits: imposibles de adivinar, pero limitamos igualmente los intentos.
// Si el contador compartido falla, se rechaza el canje (ADR-091).
const redeemLimiter = createRateLimiter({
  limit: 10,
  windowMs: 60 * 60 * 1000,
  onError: "closed",
});

const KNOWN = [
  "gift_not_found",
  "gift_used",
  "gift_expired",
  "gift_product",
  "gift_already_premium",
];

/** Canjea un código regalo: Premium de la oposición elegida durante los meses del regalo. */
export async function redeemGiftAction(_: GiftState, formData: FormData): Promise<GiftState> {
  const parsed = redeemSchema.safeParse({
    code: formData.get("code") ?? "",
    product: formData.get("product") ?? "",
  });
  if (!parsed.success) {
    const field = String(parsed.error.issues[0]?.path[0] ?? "code");
    return { status: "error", message: field === "product" ? "gift_product" : "gift_not_found" };
  }
  const code = normalizeGiftCode(parsed.data.code);
  if (!code) return { status: "error", message: "gift_not_found" };

  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) return { status: "error", message: "session" };
  if (!(await redeemLimiter(user.id)).ok) return { status: "error", message: "too_many" };

  const { data, error } = await supabase.rpc("redeem_gift_code", {
    p_code: code,
    p_product: parsed.data.product,
  });
  if (error) {
    const known = KNOWN.find((k) => error.message.includes(k));
    if (!known) console.error("[gift redeem]", error.message);
    return { status: "error", message: known ?? "generic" };
  }
  revalidatePath("/", "layout");
  return { status: "success", endsAt: String(data) };
}

/** «Para», «De» y mensaje de la tarjeta (solo quien la compró y mientras no se haya canjeado). */
export async function personalizeGiftAction(_: GiftState, formData: FormData): Promise<GiftState> {
  const parsed = personalizeSchema.safeParse({
    id: formData.get("id") ?? "",
    to: formData.get("to") ?? "",
    from: formData.get("from") ?? "",
    message: formData.get("message") ?? "",
  });
  if (!parsed.success) return { status: "error", message: "invalid" };
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) return { status: "error", message: "session" };
  const { error } = await supabase.rpc("gift_personalize", {
    p_id: parsed.data.id,
    p_to: parsed.data.to,
    p_from: parsed.data.from,
    p_message: parsed.data.message,
  });
  if (error) return { status: "error", message: "generic" };
  revalidatePath("/app/regalos");
  return { status: "success", message: "saved" };
}

// Si el contador compartido falla, no se manda el correo (ADR-091).
const emailLimiter = createRateLimiter({
  limit: 10,
  windowMs: 60 * 60 * 1000,
  onError: "closed",
});

/**
 * Manda el correo del regalo desde la web (Resend), ahora o programado para
 * Nochebuena/Reyes. Como mucho 3 envíos por código; no se guarda la dirección.
 */
export async function sendGiftEmailAction(_: GiftState, formData: FormData): Promise<GiftState> {
  const parsed = sendEmailSchema.safeParse({
    id: formData.get("id") ?? "",
    to: formData.get("to") ?? "",
    when: formData.get("when") || undefined,
  });
  if (!parsed.success) {
    const bad = String(parsed.error.issues[0]?.path[0] ?? "");
    return { status: "error", message: bad === "to" ? "emailInvalid" : "error" };
  }
  if (!giftEmailEnabled()) return { status: "error", message: "emailOff" };
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) return { status: "error", message: "error" };
  if (!(await emailLimiter(user.id)).ok) return { status: "error", message: "emailLimit" };

  const option = giftSendOptions(new Date()).find((o) => o.when === parsed.data.when);
  if (!option) return { status: "error", message: "error" };

  const { data, error } = await supabase.rpc("gift_reserve_email", { p_id: parsed.data.id });
  const gift = (Array.isArray(data) ? data[0] : data) as
    | {
        code: string;
        months: number;
        recipient_name: string | null;
        sender_name: string | null;
        message: string | null;
        expires_at: string;
      }
    | undefined;
  if (error || !gift) {
    return {
      status: "error",
      message: error?.message.includes("gift_email_limit") ? "emailLimit" : "error",
    };
  }

  const locale = await getLocale();
  const t = await getTranslations("gifts.email");
  const tm = await getTranslations("gifts.mine");
  const format = await getFormatter();
  const date = format.dateTime(new Date(gift.expires_at), { dateStyle: "long" });
  const url = redeemUrl(publicEnv.NEXT_PUBLIC_SITE_URL, locale, gift.code);
  const from = gift.sender_name ?? "";
  const texts = {
    subject: from
      ? t("subjectFrom", { from, months: gift.months })
      : tm("emailSubject", { months: gift.months }),
    title: gift.recipient_name ? t("titleTo", { to: gift.recipient_name }) : t("title"),
    subtitle: t("subtitle", { months: gift.months }),
    codeLabel: t("codeLabel"),
    button: t("button"),
    howTitle: t("howTitle"),
    steps: [t("step1"), t("step2"), t("step3", { months: gift.months })] as [
      string,
      string,
      string,
    ],
    includes: t("includes"),
    footer: t("footer", { date }),
    text: tm("emailBody", {
      months: gift.months,
      code: gift.code,
      url,
      date,
      to: gift.recipient_name ? ` ${gift.recipient_name}` : "",
      message: gift.message ? `${gift.message}\n\n` : "",
      from,
    }),
  };
  const ok = await sendGiftEmail({
    to: parsed.data.to,
    texts,
    html: giftEmailHtml(texts, { code: gift.code, url, message: gift.message }),
    scheduledAt: option.at ?? undefined,
  });
  if (!ok) {
    await supabase.rpc("gift_release_email", { p_id: parsed.data.id });
    return { status: "error", message: "emailFailed" };
  }
  revalidatePath("/app/regalos");
  return { status: "success", message: option.at ? "emailScheduled" : "emailSent" };
}
