/**
 * Enlaces para compartir resultados (ADR-129). Cada canal lleva su utm_source y
 * la oposición en utm_campaign, para ver en /admin/trafico cuántas visitas trae.
 */
export type ShareChannel = "whatsapp" | "telegram" | "copy" | "native";

const CHANNEL_SOURCE: Record<ShareChannel, string> = {
  whatsapp: "whatsapp",
  telegram: "telegram",
  copy: "compartir",
  native: "compartir",
};

/** URL de la página actual, sin parámetros previos, con los UTM del canal. */
export function shareUrl(pageUrl: string, channel: ShareChannel, campaign: string): string {
  const url = new URL(pageUrl);
  url.search = "";
  url.hash = "";
  url.searchParams.set("utm_source", CHANNEL_SOURCE[channel]);
  url.searchParams.set("utm_medium", "share");
  url.searchParams.set("utm_campaign", campaign);
  return url.toString();
}

export function whatsappHref(text: string, url: string): string {
  return `https://wa.me/?text=${encodeURIComponent(`${text} ${url}`)}`;
}

export function telegramHref(text: string, url: string): string {
  return `https://t.me/share/url?url=${encodeURIComponent(url)}&text=${encodeURIComponent(text)}`;
}
