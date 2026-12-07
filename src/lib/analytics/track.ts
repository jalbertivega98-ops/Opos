import "server-only";
import type { NextRequest } from "next/server";
import { classifyRequest, type TrafficHit } from "./traffic";

/**
 * Registra una visita o un rastreo en traffic_daily (ADR-025) con la clave de
 * servicio, que solo vive en el servidor. Nunca bloquea ni rompe la respuesta:
 * si falta la clave o falla la red, no se cuenta y ya está.
 */
export function hitFromRequest(request: NextRequest): TrafficHit | null {
  const h = request.headers;
  return classifyRequest({
    pathname: request.nextUrl.pathname,
    host: request.nextUrl.host,
    userAgent: h.get("user-agent"),
    referer: h.get("referer"),
    utmSource: request.nextUrl.searchParams.get("utm_source"),
    utmCampaign: request.nextUrl.searchParams.get("utm_campaign"),
    secFetchDest: h.get("sec-fetch-dest"),
    accept: h.get("accept"),
    isPrefetch:
      h.has("next-router-prefetch") ||
      h.has("rsc") ||
      h.get("purpose") === "prefetch" ||
      h.get("sec-purpose")?.includes("prefetch") === true,
  });
}

export async function recordHit(hit: TrafficHit): Promise<void> {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key || process.env.TRAFFIC_ANALYTICS === "off") return;
  const headers = {
    apikey: key,
    authorization: `Bearer ${key}`,
    "content-type": "application/json",
  };
  const post = (fn: string, body: Record<string, string>) =>
    fetch(`${url}/rest/v1/rpc/${fn}`, {
      method: "POST",
      headers,
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(2000),
      cache: "no-store",
    });
  try {
    await Promise.all([
      post("track_traffic", {
        p_kind: hit.kind,
        p_channel: hit.channel,
        p_source: hit.source,
        p_path: hit.path,
      }),
      // Visitas de campaña por oposición (utm_campaign, ADR-080).
      hit.kind === "visit" && hit.campaign
        ? post("track_campaign", { p_campaign: hit.campaign, p_source: hit.source })
        : null,
    ]);
  } catch {
    // La analítica nunca debe afectar a la navegación.
  }
}

export type FunnelStep =
  "sample_start" | "sample_finish" | "sample_signup" | "psycho_start" | "psycho_signup";

/**
 * Suma un paso del embudo en funnel_daily (ADR-047, ADR-070): test gratis y
 * psicotécnicos de prueba. `exam` es la oposición o el tipo de psicotécnico. Mismas
 * garantías que recordHit: sin datos personales, nunca lanza ni bloquea.
 */
export async function recordFunnelStep(step: FunnelStep, exam: string): Promise<void> {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key || process.env.TRAFFIC_ANALYTICS === "off") return;
  try {
    await fetch(`${url}/rest/v1/rpc/track_funnel`, {
      method: "POST",
      headers: { apikey: key, authorization: `Bearer ${key}`, "content-type": "application/json" },
      body: JSON.stringify({ p_step: step, p_exam: exam }),
      signal: AbortSignal.timeout(2000),
      cache: "no-store",
    });
  } catch {
    // La analítica nunca debe afectar al test.
  }
}
