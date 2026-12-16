import "server-only";
import { publicEnv } from "@/lib/env";
import { createServiceClient } from "@/lib/supabase/service";
import {
  christmasEmail,
  excludedBecause,
  unsubscribeUrl,
  type AudienceReason,
  type CampaignAudience,
  type CampaignCandidate,
} from "./core";

const FROM = process.env.GIFT_EMAIL_FROM?.trim() || "OPOSAPRUEBA <no-responder@oposaprueba.com>";

export const campaignSecret = () => {
  const s = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!s) throw new Error("Falta SUPABASE_SERVICE_ROLE_KEY");
  return s;
};

export const campaignEmailEnabled = () => !!process.env.RESEND_API_KEY?.trim();

/** Todas las cuentas con lo necesario para decidir si reciben la campaña. */
export async function listCandidates(): Promise<CampaignCandidate[]> {
  const db = createServiceClient();
  const users: {
    id: string;
    email?: string;
    email_confirmed_at?: string | null;
    app_metadata: Record<string, unknown>;
  }[] = [];
  for (let page = 1; page < 100; page++) {
    const { data, error } = await db.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) throw new Error(`campaign listUsers: ${error.message}`);
    users.push(...data.users);
    if (data.users.length < 1000) break;
  }
  const [{ data: profiles, error: pe }, { data: subs, error: se }] = await Promise.all([
    db.from("profiles").select("id, role, status, locale, marketing_consent"),
    db.from("subscriptions").select("user_id"),
  ]);
  if (pe) throw new Error(`campaign profiles: ${pe.message}`);
  if (se) throw new Error(`campaign subscriptions: ${se.message}`);
  const byId = new Map((profiles ?? []).map((p) => [p.id as string, p]));
  const hadPremium = new Set((subs ?? []).map((s) => s.user_id as string));
  return users.map((u) => {
    const p = byId.get(u.id);
    return {
      id: u.id,
      email: u.email ?? null,
      confirmed: !!u.email_confirmed_at,
      role: (p?.role as string) ?? "student",
      status: p ? (p.status as string) : "missing",
      marketingConsent: !!p?.marketing_consent,
      optedOut: u.app_metadata?.promo_opt_out === true,
      hadPremium: hadPremium.has(u.id),
      locale: p?.locale === "ca" ? "ca" : "es",
    };
  });
}

export type AudienceSummary = {
  total: number;
  recipients: Record<CampaignAudience, number>;
  excluded: Partial<Record<AudienceReason, number>>;
};

export async function audienceSummary(): Promise<AudienceSummary> {
  const all = await listCandidates();
  const excluded: AudienceSummary["excluded"] = {};
  for (const c of all) {
    const r = excludedBecause(c, "all");
    if (r) excluded[r] = (excluded[r] ?? 0) + 1;
  }
  return {
    total: all.length,
    recipients: {
      consent: all.filter((c) => !excludedBecause(c, "consent")).length,
      all: all.filter((c) => !excludedBecause(c, "all")).length,
    },
    excluded,
  };
}

export function buildEmail(c: Pick<CampaignCandidate, "id" | "locale">) {
  const siteUrl = publicEnv.NEXT_PUBLIC_SITE_URL;
  const unsub = unsubscribeUrl(siteUrl, c.id, campaignSecret());
  return { ...christmasEmail({ locale: c.locale, siteUrl, unsubscribeUrl: unsub }), unsub };
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/**
 * Envía (o programa con scheduledAt) un correo con Resend. La clave de
 * idempotencia evita duplicados si se pulsa dos veces en 24 h.
 */
export async function sendCampaignEmail(input: {
  to: string;
  idempotencyKey: string;
  email: { subject: string; html: string; text: string; unsub: string };
  scheduledAt?: string;
}): Promise<boolean> {
  const key = process.env.RESEND_API_KEY?.trim();
  if (!key) return false;
  const unsubPost = input.email.unsub.replace("/baja?", "/api/baja?");
  for (let attempt = 0; attempt < 4; attempt++) {
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        authorization: `Bearer ${key}`,
        "content-type": "application/json",
        "idempotency-key": input.idempotencyKey,
      },
      body: JSON.stringify({
        from: FROM,
        to: [input.to],
        subject: input.email.subject,
        html: input.email.html,
        text: input.email.text,
        headers: {
          "List-Unsubscribe": `<${unsubPost}>`,
          "List-Unsubscribe-Post": "List-Unsubscribe=One-Click",
        },
        ...(input.scheduledAt ? { scheduled_at: input.scheduledAt } : {}),
      }),
    });
    if (res.ok) return true;
    if (res.status === 429) {
      await sleep(1000 * (attempt + 1));
      continue;
    }
    console.error("[campaign email]", res.status, await res.text());
    return false;
  }
  return false;
}

/** Programa la campaña para toda la audiencia elegida, de una en una (límite de Resend). */
export async function scheduleCampaign(input: {
  campaignId: string;
  audience: CampaignAudience;
  /** Sin fecha, se envía al momento. */
  scheduledAt?: string;
}) {
  const recipients = (await listCandidates()).filter((c) => !excludedBecause(c, input.audience));
  let sent = 0;
  let failed = 0;
  for (const c of recipients) {
    const ok = await sendCampaignEmail({
      to: c.email!,
      idempotencyKey: `${input.campaignId}/${c.id}`,
      email: buildEmail(c),
      scheduledAt: input.scheduledAt,
    });
    if (ok) sent++;
    else failed++;
    await sleep(550);
  }
  return { sent, failed, total: recipients.length };
}

/** Baja de correos de campaña: marca en Auth y quita el consentimiento del perfil. */
export async function optOut(userId: string) {
  const db = createServiceClient();
  const { data, error } = await db.auth.admin.getUserById(userId);
  if (error || !data.user) return false;
  const { error: ue } = await db.auth.admin.updateUserById(userId, {
    app_metadata: { ...data.user.app_metadata, promo_opt_out: true },
  });
  if (ue) return false;
  await db.from("profiles").update({ marketing_consent: false }).eq("id", userId);
  return true;
}
