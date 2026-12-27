import { localePath } from "@/lib/seo/site";
import { psychoGuideByType } from "@/lib/seo/psycho-guides";

/**
 * Destino permanente de `/psicotecnicos?tipo=<tipo>` cuando el tipo tiene
 * página limpia `/psicotecnicos/<slug>`. `es` sin prefijo, `ca` con `/ca`.
 * Devuelve `null` si no hay `tipo`, si no es una cadena o si el valor es
 * desconocido: en esos casos la página índice sigue respondiendo como ahora.
 */
export function psychoTipoRedirectPath(
  locale: string,
  tipo: string | string[] | undefined,
): string | null {
  if (typeof tipo !== "string") return null;
  const guide = psychoGuideByType(tipo);
  if (!guide) return null;
  return localePath(`/psicotecnicos/${guide.slug}`, locale);
}
