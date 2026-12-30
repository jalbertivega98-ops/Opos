"use server";

import { z } from "zod";
import { getSession, isAdminRole } from "@/lib/auth/session";
import { firstMonthOfferActive } from "@/lib/billing/core";
import {
  BOMBERS_81_26_CAMPAIGN,
  CHRISTMAS_2026,
  christmasSendIsLate,
  verifyUnsubscribeToken,
} from "./core";
import {
  buildBombersEmail,
  buildEmail,
  campaignEmailEnabled,
  campaignSecret,
  optOut,
  scheduleCampaign,
  sendBombersCampaign,
  sendCampaignEmail,
} from "./server";

export type CampaignActionState = {
  status: "idle" | "error" | "success";
  message?: string; // clave i18n
  values?: Record<string, number>;
};

async function adminEmail() {
  const { user, profile } = await getSession();
  if (!user || profile?.status !== "active" || !isAdminRole(profile.role)) return null;
  return user.email ?? null;
}

/** Manda ahora una copia de prueba al correo del administrador. */
export async function sendCampaignTestAction(
  _: CampaignActionState,
  formData: FormData,
): Promise<CampaignActionState> {
  const { user } = await getSession();
  const to = await adminEmail();
  if (!to || !user) return { status: "error", message: "adminCampaigns.notAllowed" };
  if (!campaignEmailEnabled()) return { status: "error", message: "adminCampaigns.noResend" };
  const locale = formData.get("locale") === "ca" ? "ca" : "es";
  const ok = await sendCampaignEmail({
    to,
    idempotencyKey: `${CHRISTMAS_2026.id}/test/${user.id}/${Date.now()}`,
    email: buildEmail({ id: user.id, locale }),
  });
  return ok
    ? { status: "success", message: "adminCampaigns.testSent" }
    : { status: "error", message: "adminCampaigns.sendError" };
}

const scheduleSchema = z.object({
  audience: z.enum(["consent", "all"]),
  confirm: z.literal("on"),
});

/** Programa la campaña de Navidad para el miércoles 16/12/2026 a las 10:00 (Madrid). */
export async function scheduleCampaignAction(
  _: CampaignActionState,
  formData: FormData,
): Promise<CampaignActionState> {
  if (!(await adminEmail())) return { status: "error", message: "adminCampaigns.notAllowed" };
  if (!campaignEmailEnabled()) return { status: "error", message: "adminCampaigns.noResend" };
  const parsed = scheduleSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { status: "error", message: "adminCampaigns.confirmRequired" };
  // Si ya pasó la hora prevista, se envía al momento (mientras dure la promo).
  if (!firstMonthOfferActive()) return { status: "error", message: "adminCampaigns.tooLate" };
  const late = christmasSendIsLate();
  const r = await scheduleCampaign({
    campaignId: CHRISTMAS_2026.id,
    audience: parsed.data.audience,
    scheduledAt: late ? undefined : CHRISTMAS_2026.scheduledAt,
  });
  console.info("[campaign] programada", CHRISTMAS_2026.id, parsed.data.audience, r);
  return {
    status: r.failed ? "error" : "success",
    message: r.failed
      ? "adminCampaigns.scheduledWithErrors"
      : late
        ? "adminCampaigns.sentNow"
        : "adminCampaigns.scheduled",
    values: r,
  };
}

/** Copia de prueba del aviso de Bombers 81/26 al correo del administrador. */
export async function sendBombersCampaignTestAction(
  _: CampaignActionState,
  formData: FormData,
): Promise<CampaignActionState> {
  if (formData.get("campaign") !== BOMBERS_81_26_CAMPAIGN.id) {
    return { status: "error", message: "Campaña no reconocida." };
  }
  const { user } = await getSession();
  const to = await adminEmail();
  if (!to || !user) return { status: "error", message: "No tienes permiso para enviar campañas." };
  if (!campaignEmailEnabled()) {
    return { status: "error", message: "Falta RESEND_API_KEY: no se puede enviar el correo." };
  }
  const ok = await sendCampaignEmail({
    to,
    idempotencyKey: `${BOMBERS_81_26_CAMPAIGN.id}/test/${user.id}/${Date.now()}`,
    email: buildBombersEmail({ id: user.id }),
  });
  return ok
    ? { status: "success", message: "Copia de prueba enviada a tu correo." }
    : { status: "error", message: "No se ha podido enviar la copia de prueba." };
}

const bombersSendSchema = z.object({
  audience: z.enum(["consent", "all"]),
  confirm: z.literal("on"),
});

/** Envía ahora el aviso de Bombers. Solo al pulsar el botón; nunca de forma automática. */
export async function sendBombersCampaignAction(
  _: CampaignActionState,
  formData: FormData,
): Promise<CampaignActionState> {
  if (!(await adminEmail()))
    return { status: "error", message: "No tienes permiso para enviar campañas." };
  if (!campaignEmailEnabled()) {
    return { status: "error", message: "Falta RESEND_API_KEY: no se puede enviar el correo." };
  }
  const parsed = bombersSendSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) {
    return { status: "error", message: "Marca la casilla para confirmar el envío." };
  }
  const r = await sendBombersCampaign(parsed.data.audience);
  console.info("[campaign] bombers 81/26", parsed.data.audience, r);
  return {
    status: r.failed ? "error" : "success",
    message: r.failed
      ? `Enviados ${r.sent} de ${r.total}. ${r.failed} han fallado.`
      : `Enviados ${r.sent} correos de ${r.total} destinatarios.`,
    values: r,
  };
}

const unsubscribeSchema = z.object({ u: z.uuid(), t: z.string().min(10).max(64) });

/** Baja desde el enlace del correo (sin sesión: vale la firma). */
export async function unsubscribeAction(
  _: CampaignActionState,
  formData: FormData,
): Promise<CampaignActionState> {
  const parsed = unsubscribeSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success || !verifyUnsubscribeToken(parsed.data.u, parsed.data.t, campaignSecret())) {
    return { status: "error", message: "unsubscribe.invalid" };
  }
  const ok = await optOut(parsed.data.u);
  return ok
    ? { status: "success", message: "unsubscribe.done" }
    : { status: "error", message: "unsubscribe.error" };
}
