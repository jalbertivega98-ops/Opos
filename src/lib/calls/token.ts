import { createHmac, timingSafeEqual } from "node:crypto";

/** Firma del enlace de baja de una alerta. No caduca: el aviso sigue siendo el mismo. */
export function alertUnsubscribeToken(subscriptionId: string, secret: string) {
  return createHmac("sha256", `call-alert-unsub:${secret}`)
    .update(subscriptionId)
    .digest("base64url")
    .slice(0, 32);
}

export function verifyAlertUnsubscribeToken(subscriptionId: string, token: string, secret: string) {
  const expected = Buffer.from(alertUnsubscribeToken(subscriptionId, secret));
  const given = Buffer.from(token);
  return expected.length === given.length && timingSafeEqual(expected, given);
}

export function alertUnsubscribeUrl(
  siteUrl: string,
  locale: "es" | "ca",
  subscriptionId: string,
  secret: string,
) {
  const base = siteUrl.replace(/\/$/, "");
  const prefix = locale === "ca" ? "/ca" : "";
  const token = alertUnsubscribeToken(subscriptionId, secret);
  return `${base}${prefix}/alertas/baja?s=${subscriptionId}&t=${token}`;
}

/** Baja en un clic del gestor de correo (RFC 8058). Sin idioma: no muestra página. */
export function alertUnsubscribeApiUrl(siteUrl: string, subscriptionId: string, secret: string) {
  const base = siteUrl.replace(/\/$/, "");
  const token = alertUnsubscribeToken(subscriptionId, secret);
  return `${base}/api/alertas/baja?s=${subscriptionId}&t=${token}`;
}
