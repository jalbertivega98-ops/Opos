import { useSyncExternalStore } from "react";

/**
 * Navegadores dentro de apps (Instagram, TikTok, Facebook…) y vistas web genéricas.
 * Google no deja iniciar sesión desde ellos (error 403 «disallowed_useragent»), y
 * buena parte de las visitas llega desde los enlaces de Instagram y TikTok (ADR-137).
 */
const IN_APP =
  /Instagram|FBAN|FBAV|FB_IAB|FBIOS|musical_ly|Bytedance|TikTok|Snapchat|\bLine\/|; wv\)/i;
/** iPhone/iPad con WebKit pero sin «Safari»: vista web de una app (Chrome iOS sí lo lleva). */
const IOS_WEBVIEW = /(iPhone|iPad|iPod).*AppleWebKit(?!.*Safari)/i;

export function isInAppBrowser(userAgent: string | null | undefined): boolean {
  if (!userAgent) return false;
  return IN_APP.test(userAgent) || IOS_WEBVIEW.test(userAgent);
}

const subscribe = () => () => {};

/** En el servidor y en la primera pintura devuelve false (sin desajuste de hidratación). */
export function useInAppBrowser(): boolean {
  return useSyncExternalStore(
    subscribe,
    () => isInAppBrowser(navigator.userAgent),
    () => false,
  );
}
