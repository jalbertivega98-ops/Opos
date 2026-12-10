/**
 * Tarjetas regalo de Premium (ADR-081). Lógica pura, sin red ni BD.
 * Un regalo es un producto de pago único con config.gift.months.
 */

export function giftMonths(p: { type?: string; config?: unknown }): number | null {
  const months = (p.config as { gift?: { months?: unknown } } | null | undefined)?.gift?.months;
  return typeof months === "number" && Number.isInteger(months) && months > 0 ? months : null;
}

export const isGiftProduct = (p: { type?: string; config?: unknown }) =>
  p.type !== "subscription" && giftMonths(p) !== null;

/** «opos 7kq4 m2xh 9rtd» → «OPOS-7KQ4-M2XH-9RTD»; null si no tiene la forma. */
export function normalizeGiftCode(input: string): string | null {
  const raw = input.toUpperCase().replace(/[^A-Z0-9]/g, "");
  const body = raw.startsWith("OPOS") ? raw.slice(4) : raw;
  if (!/^[A-Z2-9]{12}$/.test(body)) return null;
  return `OPOS-${body.slice(0, 4)}-${body.slice(4, 8)}-${body.slice(8, 12)}`;
}

/** Enlace para canjear con el código ya puesto. */
export function redeemUrl(siteUrl: string, locale: string, code: string) {
  const base = siteUrl.replace(/\/$/, "") + (locale === "ca" ? "/ca" : "");
  return `${base}/app/canjear?codigo=${encodeURIComponent(code)}`;
}

/**
 * Correo que manda quien regala desde su propio correo (mailto): sin servidor
 * de correo nuestro y con su nombre como remitente.
 */
export function giftMailto(input: { subject: string; body: string; to?: string }) {
  const q = new URLSearchParams({ subject: input.subject, body: input.body })
    .toString()
    .replace(/\+/g, "%20");
  return `mailto:${encodeURIComponent(input.to ?? "")}?${q}`;
}

export type GiftSendWhen = "now" | "christmas_eve" | "kings";

/**
 * Cuándo puede llegar el correo: ahora, o programado para Nochebuena (24/12) o Reyes
 * (6/1) a las 9:00 de Madrid (8:00 UTC, horario de invierno). Resend programa como
 * mucho 30 días antes, así que solo se ofrecen las fechas futuras dentro de ese plazo.
 */
export function giftSendOptions(now: Date): { when: GiftSendWhen; at: string | null }[] {
  const max = now.getTime() + 29 * 864e5;
  const next = (month: number, day: number) => {
    let at = Date.UTC(now.getUTCFullYear(), month, day, 8);
    if (at <= now.getTime() + 15 * 60e3) at = Date.UTC(now.getUTCFullYear() + 1, month, day, 8);
    return at;
  };
  const out: { when: GiftSendWhen; at: string | null }[] = [{ when: "now", at: null }];
  for (const [when, at] of [
    ["christmas_eve", next(11, 24)],
    ["kings", next(0, 6)],
  ] as const) {
    if (at <= max) out.push({ when, at: new Date(at).toISOString() });
  }
  return out;
}
