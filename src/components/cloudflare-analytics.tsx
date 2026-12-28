"use client";

import { useEffect, useSyncExternalStore } from "react";
import Script from "next/script";
import { usePathname } from "next/navigation";
import { NO_ANALYTICS_STORAGE_KEY, isAdminPath } from "@/lib/analytics/cloudflare";

/**
 * Cloudflare Web Analytics (ADR-111): el dominio está en «solo DNS», así que
 * las visitas no pasan por Cloudflare y hay que medirlas con su baliza.
 * No usa cookies ni guarda la IP. El token es público por diseño (va en el
 * HTML de cualquier web que use la baliza), no es un secreto.
 *
 * ADR-132: el navegador que entra en /admin queda marcado y deja de cargar la
 * baliza, para que las visitas del administrador no inflen las cifras.
 */
export const CLOUDFLARE_ANALYTICS_TOKEN = "81b5786c0d2945efa799d5f575bb8856";

function readOptOut(): boolean {
  try {
    return window.localStorage.getItem(NO_ANALYTICS_STORAGE_KEY) === "1";
  } catch {
    return false;
  }
}

const noopSubscribe = () => () => {};

export function CloudflareAnalytics() {
  const pathname = usePathname();
  const admin = isAdminPath(pathname);
  // En el servidor no se carga; en el navegador, solo si no está marcado.
  const optedOut = useSyncExternalStore(noopSubscribe, readOptOut, () => true);

  useEffect(() => {
    if (!admin) return;
    try {
      window.localStorage.setItem(NO_ANALYTICS_STORAGE_KEY, "1");
    } catch {
      // Sin localStorage (modo privado estricto): solo se excluye esta página.
    }
  }, [admin]);

  const allowed = !admin && !optedOut;
  if (!allowed) return null;
  return (
    <Script
      src="https://static.cloudflareinsights.com/beacon.min.js"
      strategy="afterInteractive"
      data-cf-beacon={JSON.stringify({ token: CLOUDFLARE_ANALYTICS_TOKEN, spa: true })}
    />
  );
}
