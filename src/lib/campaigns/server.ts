import "server-only";
import { publicEnv } from "@/lib/env";
import { createServiceClient } from "@/lib/supabase/service";
import { bombers8126Email } from "@/lib/calls/bombers-81-26-email";
import {
  BOMBERS_81_26_CAMPAIGN,
  CAMPAIGN_FOOTER,
  bombersExcludedBecause,
  christmasEmail,
  excludedBecause,
  unsubscribeUrl,
  type AudienceReason,
  type BombersAudienceReason,
  type BombersCampaignCandidate,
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

export function buildBombersEmail(c: Pick<CampaignCandidate, "id">) {
  const siteUrl = publicEnv.NEXT_PUBLIC_SITE_URL;
  const unsub = unsubscribeUrl(siteUrl, c.id, campaignSecret());
  const footer = CAMPAIGN_FOOTER.ca;
  return {
    ...bombers8126Email({
      unsubscribeUrl: unsub,
      why: footer.why,
      unsubscribeLabel: footer.unsubscribe,
    }),
    unsub,
  };
}

/** Cuentas con oposición elegida y si el correo ya tiene alerta activa de Bombers. */
export async function listBombersCandidates(): Promise<BombersCampaignCandidate[]> {
  const base = await listCandidates();
  const db = createServiceClient();
  const { data: exam, error: ee } = await db
    .from("exam_bodies")
    .select("id")
    .eq("slug", BOMBERS_81_26_CAMPAIGN.examSlug)
    .maybeSingle();
  if (ee) throw new Error(`campaign bombers exam: ${ee.message}`);
  if (!exam?.id) return base.map((c) => ({ ...c, examSlugs: [], inCallAlerts: false }));
  const [{ data: targets, error: te }, { data: alerts, error: ae }] = await Promise.all([
    db.from("user_exam_targets").select("user_id, exam:exam_bodies(slug)"),
    db
      .from("call_alert_subscriptions")
      .select("email")
      .eq("exam_body_id", exam.id)
      .is("unsubscribed_at", null),
  ]);
  if (te) throw new Error(`campaign bombers targets: ${te.message}`);
  if (ae) throw new Error(`campaign bombers alerts: ${ae.message}`);
  const examsByUser = new Map<string, string[]>();
  for (const row of (targets ?? []) as unknown as {
    user_id: string;
    exam: { slug: string } | { slug: string }[] | null;
  }[]) {
    const exam = Array.isArray(row.exam) ? row.exam[0] : row.exam;
    const slug = exam?.slug;
    if (!slug) continue;
    const list = examsByUser.get(row.user_id) ?? [];
    list.push(slug);
    examsByUser.set(row.user_id, list);
  }
  const alertEmails = new Set(
    (alerts ?? [])
      .map((row) =>
        String(row.email ?? "")
          .trim()
          .toLowerCase(),
      )
      .filter(Boolean),
  );
  return base.map((c) => ({
    ...c,
    examSlugs: examsByUser.get(c.id) ?? [],
    inCallAlerts: !!c.email && alertEmails.has(c.email.trim().toLowerCase()),
  }));
}

export type BombersAudienceSummary = {
  total: number;
  bombers: number;
  recipients: Record<CampaignAudience, number>;
  excluded: Partial<Record<BombersAudienceReason, number>>;
};

export async function bombersAudienceSummary(): Promise<BombersAudienceSummary> {
  const all = await listBombersCandidates();
  const bombers = all.filter((c) => c.examSlugs.includes(BOMBERS_81_26_CAMPAIGN.examSlug));
  const excluded: BombersAudienceSummary["excluded"] = {};
  for (const c of bombers) {
    const r = bombersExcludedBecause(c, "consent");
    if (r) excluded[r] = (excluded[r] ?? 0) + 1;
  }
  return {
    total: all.length,
    bombers: bombers.length,
    recipients: {
      consent: bombers.filter((c) => !bombersExcludedBecause(c, "consent")).length,
      all: bombers.filter((c) => !bombersExcludedBecause(c, "all")).length,
    },
    excluded,
  };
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

/** Envía ahora la campaña de Bombers. Nunca se programa sola: solo al pulsar en /admin. */
export async function sendBombersCampaign(audience: CampaignAudience) {
  const recipients = (await listBombersCandidates()).filter(
    (c) => !bombersExcludedBecause(c, audience),
  );
  let sent = 0;
  let failed = 0;
  for (const c of recipients) {
    const ok = await sendCampaignEmail({
      to: c.email!,
      idempotencyKey: `${BOMBERS_81_26_CAMPAIGN.id}/${c.id}`,
      email: buildBombersEmail(c),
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
