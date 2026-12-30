import { createHmac, timingSafeEqual } from "node:crypto";

/**
 * Correos de campaña (ADR-094): a quién se mandan, enlace de baja firmado y
 * contenido. Puro (sin red ni BD) para poder probarlo.
 */

export type CampaignAudience = "consent" | "all";

export type CampaignCandidate = {
  id: string;
  email: string | null;
  confirmed: boolean;
  role: string;
  status: string;
  marketingConsent: boolean;
  optedOut: boolean;
  hadPremium: boolean;
  locale: "es" | "ca";
};

/** Cuentas de la casa: nunca reciben campañas (oposaprueba@gmail.com y sus alias +). */
export function isInternalEmail(email: string) {
  const e = email.trim().toLowerCase();
  const [local, domain] = e.split("@");
  if (!local || !domain) return true;
  const gmail = domain === "gmail.com" || domain === "googlemail.com";
  if (gmail && local.split("+")[0]!.replace(/\./g, "") === "oposaprueba") return true;
  return domain === "oposaprueba.com" || domain.endsWith(".test") || domain === "example.com";
}

export type AudienceReason =
  "internal" | "unconfirmed" | "inactive" | "staff" | "optedOut" | "noConsent" | "hadPremium";

export type BombersAudienceReason = AudienceReason | "otherExam" | "inCallAlerts";

/** Candidato de la campaña de Bombers 81/26: oposición elegida y alertas activas. */
export type BombersCampaignCandidate = CampaignCandidate & {
  examSlugs: string[];
  inCallAlerts: boolean;
};

/**
 * Audiencia de Bombers 81/26: alumnos de esa oposición, gratis y Premium.
 * Por defecto (`consent`) exige marketing_consent y que no se hayan dado de baja.
 * Quien ya tiene alerta activa de Bombers queda fuera para no duplicar el aviso.
 */
export function bombersExcludedBecause(
  c: BombersCampaignCandidate,
  audience: CampaignAudience,
): BombersAudienceReason | null {
  if (!c.examSlugs.includes("bombers-generalitat")) return "otherExam";
  if (!c.email || isInternalEmail(c.email)) return "internal";
  if (!c.confirmed) return "unconfirmed";
  if (c.status !== "active") return "inactive";
  if (c.role !== "student") return "staff";
  if (c.optedOut) return "optedOut";
  if (audience === "consent" && !c.marketingConsent) return "noConsent";
  if (c.inCallAlerts) return "inCallAlerts";
  return null;
}

/** Pie de las campañas a cuentas registradas (mismo texto que Navidad). */
export const CAMPAIGN_FOOTER = {
  es: {
    why: "Te llega este correo porque tienes cuenta en OPOSAPRUEBA.",
    unsubscribe: "No quiero recibir más correos como este",
  },
  ca: {
    why: "Et arriba aquest correu perquè tens compte a OPOSAPRUEBA.",
    unsubscribe: "No vull rebre més correus com aquest",
  },
} as const;

/** ¿Por qué no recibe esta cuenta la campaña? null = sí la recibe. */
export function excludedBecause(
  c: CampaignCandidate,
  audience: CampaignAudience,
): AudienceReason | null {
  if (!c.email || isInternalEmail(c.email)) return "internal";
  if (!c.confirmed) return "unconfirmed";
  if (c.status !== "active") return "inactive";
  if (c.role !== "student") return "staff";
  // Quien se dio de baja y luego vuelve a marcar «novedades» en su perfil, las quiere.
  if (c.optedOut && !c.marketingConsent) return "optedOut";
  if (audience === "consent" && !c.marketingConsent) return "noConsent";
  // La oferta es el 50 % del primer mes (ADR-090): solo vale si nunca tuvo Premium.
  if (c.hadPremium) return "hadPremium";
  return null;
}

/** Firma del enlace de baja: HMAC del id de usuario, sin caducidad. */
export function unsubscribeToken(userId: string, secret: string) {
  return createHmac("sha256", `campaign-unsubscribe:${secret}`)
    .update(userId)
    .digest("base64url")
    .slice(0, 32);
}

export function verifyUnsubscribeToken(userId: string, token: string, secret: string) {
  const expected = Buffer.from(unsubscribeToken(userId, secret));
  const given = Buffer.from(token);
  return expected.length === given.length && timingSafeEqual(expected, given);
}

export function unsubscribeUrl(siteUrl: string, userId: string, secret: string) {
  const base = siteUrl.replace(/\/$/, "");
  return `${base}/baja?u=${encodeURIComponent(userId)}&t=${unsubscribeToken(userId, secret)}`;
}

/** Campaña de Navidad 2026: 50 % del primer mes (sin código) y pack regalo. */
export const CHRISTMAS_2026 = {
  id: "navidad-2026-primer-mes",
  /** Miércoles 16/12/2026 a las 10:00 en Madrid (UTC+1). */
  scheduledAt: "2026-12-16T09:00:00.000Z",
} as const;

/** Aviso de la fecha oficial de la 1.ª prueba de Bombers 81/26. Solo envío manual. */
export const BOMBERS_81_26_CAMPAIGN = {
  id: "bombers-81-26-primera-prova",
  examSlug: "bombers-generalitat",
} as const;

/** ¿Ya pasó (o está a menos de 5 min) la hora prevista? Entonces se envía al momento. */
export const christmasSendIsLate = (now: Date = new Date()) =>
  Date.parse(CHRISTMAS_2026.scheduledAt) < now.getTime() + 5 * 60_000;

type Copy = {
  subject: string;
  preheader: string;
  hello: string;
  intro: string;
  priceLine: string;
  how: string;
  button: string;
  giftTitle: string;
  gift: string;
  giftButton: string;
  bye: string;
  team: string;
  why: string;
  unsubscribe: string;
};

const COPY: Record<"es" | "ca", Copy> = {
  es: {
    subject: "Navidad: tu primer mes de Premium a mitad de precio",
    preheader: "Hasta el 25 de diciembre: 6,50 € en vez de 12,99 €, sin código.",
    hello: "Hola:",
    intro: "Esta Navidad, prepara tu oposición con todo. Hasta el 25 de diciembre,",
    priceLine: "tu primer mes de Premium cuesta 6,50 € en vez de 12,99 €.",
    how: "Entra en tu oposición, pulsa «Hazte Premium» y elige el plan mensual. El 50 % se aplica solo al pagar, sin código.",
    button: "Ir a mi oposición",
    giftTitle: "¿Conoces a alguien que oposita?",
    gift: "Puedes regalarle 1 mes (9,99 €) o 3 meses (24,99 €) de Premium. Le llega un código y elige su oposición.",
    giftButton: "Regalar Premium",
    bye: "¡Mucho ánimo con el estudio!",
    team: "El equipo de OPOSAPRUEBA",
    why: "Te llega este correo porque tienes cuenta en OPOSAPRUEBA.",
    unsubscribe: "No quiero recibir más correos como este",
  },
  ca: {
    subject: "Nadal: el teu primer mes de Premium a meitat de preu",
    preheader: "Fins al 25 de desembre: 6,50 € en lloc de 12,99 €, sense codi.",
    hello: "Hola:",
    intro: "Aquest Nadal, prepara la teva oposició amb tot. Fins al 25 de desembre,",
    priceLine: "el teu primer mes de Premium costa 6,50 € en lloc de 12,99 €.",
    how: "Entra a la teva oposició, prem «Fes-te Premium» i tria el pla mensual. El 50 % s'aplica sol en pagar, sense codi.",
    button: "Anar a la meva oposició",
    giftTitle: "Coneixes algú que oposita?",
    gift: "Li pots regalar 1 mes (9,99 €) o 3 mesos (24,99 €) de Premium. Li arriba un codi i tria la seva oposició.",
    giftButton: "Regalar Premium",
    bye: "Molts ànims amb l'estudi!",
    team: "L'equip d'OPOSAPRUEBA",
    why: "Et arriba aquest correu perquè tens compte a OPOSAPRUEBA.",
    unsubscribe: "No vull rebre més correus com aquest",
  },
};

const esc = (s: string) =>
  s.replace(
    /[&<>"']/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!,
  );

export function christmasEmail(input: {
  locale: "es" | "ca";
  siteUrl: string;
  unsubscribeUrl: string;
}) {
  const t = COPY[input.locale];
  const base = input.siteUrl.replace(/\/$/, "") + (input.locale === "ca" ? "/ca" : "");
  const appUrl = `${base}/app`;
  const giftUrl = `${base}/regalo`;
  const btn = (href: string, label: string, bg: string) =>
    `<a href="${esc(href)}" style="display:inline-block;background:${bg};color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 26px;border-radius:10px">${esc(label)}</a>`;
  const html = `<!doctype html><html lang="${input.locale}"><body style="margin:0;background:#e3eaf4;font-family:Arial,Helvetica,sans-serif;color:#0b1b33">
<div style="display:none;max-height:0;overflow:hidden">${esc(t.preheader)}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#e3eaf4;padding:24px 0"><tr><td align="center">
<table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#ffffff">
<tr><td style="background:#0b2545;color:#ffffff;padding:28px 32px">
<div style="font-weight:800;font-size:18px">OPOS<span style="color:#2dd4bf">APRUEBA</span></div>
<h1 style="font-family:Georgia,serif;font-size:26px;margin:18px 0 0">${esc(t.subject)}</h1></td></tr>
<tr><td style="padding:24px 32px 8px;font-size:15px;line-height:1.55">
<p style="margin:0 0 12px">${esc(t.hello)}</p>
<p style="margin:0 0 12px">${esc(t.intro)} <b>${esc(t.priceLine)}</b></p>
<p style="margin:0 0 20px">${esc(t.how)}</p>
<p style="text-align:center;margin:0 0 24px">${btn(appUrl, t.button, "#086e65")}</p>
<div style="background:#f2f5fa;border-radius:12px;padding:16px 20px;margin:0 0 20px">
<p style="margin:0 0 6px"><b>${esc(t.giftTitle)}</b></p>
<p style="margin:0 0 14px">${esc(t.gift)}</p>
<p style="margin:0">${btn(giftUrl, t.giftButton, "#0b2545")}</p></div>
<p style="margin:0 0 4px">${esc(t.bye)}</p>
<p style="margin:0 0 16px">${esc(t.team)}</p></td></tr>
<tr><td style="padding:16px 32px 24px;font-size:12px;color:#45556d;border-top:1px solid #c9d4e4">${esc(t.why)}<br>
<a href="${esc(input.unsubscribeUrl)}" style="color:#45556d">${esc(t.unsubscribe)}</a></td></tr>
</table></td></tr></table></body></html>`;
  const text = [
    t.hello,
    "",
    `${t.intro} ${t.priceLine}`,
    "",
    t.how,
    appUrl,
    "",
    t.giftTitle,
    t.gift,
    giftUrl,
    "",
    t.bye,
    t.team,
    "",
    "--",
    t.why,
    `${t.unsubscribe}: ${input.unsubscribeUrl}`,
  ].join("\n");
  return { subject: t.subject, html, text };
}
