/** Panel de Cloudflare → Analytics → Web analytics (abre la cuenta con sesión iniciada). */
export const CLOUDFLARE_ANALYTICS_DASHBOARD_URL =
  "https://dash.cloudflare.com/?to=/:account/web-analytics";

/** Marca en localStorage de los navegadores que no deben contar en Cloudflare. */
export const NO_ANALYTICS_STORAGE_KEY = "oa-no-analytics";

/** Rutas del panel de administración (con o sin prefijo de idioma). */
export function isAdminPath(pathname: string | null): boolean {
  if (!pathname) return false;
  return /^\/(ca\/)?admin(\/|$)/.test(pathname);
}
