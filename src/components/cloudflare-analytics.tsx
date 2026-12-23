import Script from "next/script";

/**
 * Cloudflare Web Analytics (ADR-111): el dominio está en «solo DNS», así que
 * las visitas no pasan por Cloudflare y hay que medirlas con su baliza.
 * No usa cookies ni guarda la IP. El token es público por diseño (va en el
 * HTML de cualquier web que use la baliza), no es un secreto.
 */
export const CLOUDFLARE_ANALYTICS_TOKEN = "81b5786c0d2945efa799d5f575bb8856";

export function CloudflareAnalytics() {
  return (
    <Script
      src="https://static.cloudflareinsights.com/beacon.min.js"
      strategy="afterInteractive"
      data-cf-beacon={JSON.stringify({ token: CLOUDFLARE_ANALYTICS_TOKEN, spa: true })}
    />
  );
}
