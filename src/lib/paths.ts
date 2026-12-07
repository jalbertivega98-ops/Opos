import { locales } from "@/i18n/routing";
import { PSYCHO_TYPES, type PsychoType } from "@/lib/learning/psycho/types";

/** Rutas que exigen sesión (sin prefijo de idioma). */
export const PROTECTED_PREFIXES = ["/app", "/admin"] as const;

/** Quita el prefijo de idioma (/ca/app -> /app). */
export function stripLocale(pathname: string): string {
  for (const l of locales) {
    if (pathname === `/${l}`) return "/";
    if (pathname.startsWith(`/${l}/`)) return pathname.slice(l.length + 1);
  }
  return pathname;
}

export function isProtectedPath(pathname: string): boolean {
  const p = stripLocale(pathname);
  return PROTECTED_PREFIXES.some((prefix) => p === prefix || p.startsWith(`${prefix}/`));
}

/**
 * Valida un destino de redirección: solo rutas internas absolutas.
 * Evita open redirects (//evil.com, /\evil.com, http://...).
 */
export function safeNextPath(next: string | null | undefined, fallback = "/app"): string {
  if (!next || typeof next !== "string") return fallback;
  if (!next.startsWith("/") || next.startsWith("//") || next.startsWith("/\\")) return fallback;
  if (/[\r\n\t]/.test(next) || next.length > 512) return fallback;
  try {
    const url = new URL(next, "http://localhost");
    if (url.host !== "localhost") return fallback;
    return url.pathname + url.search;
  } catch {
    return fallback;
  }
}

/** Slug de oposición válido en una URL (minúsculas, números y guiones). */
const EXAM_SLUG = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;

/** Tipo de psicotécnico válido en una URL (`?psico=matrices`), si lo es. */
export function psychoParam(value?: string | null): PsychoType | undefined {
  return value && (PSYCHO_TYPES as readonly string[]).includes(value)
    ? (value as PsychoType)
    : undefined;
}

function validExam(exam?: string | null): string | undefined {
  return exam && EXAM_SLUG.test(exam) && exam.length <= 80 ? exam : undefined;
}

function withQuery(path: string, exam?: string | null, psycho?: string | null): string {
  const q = new URLSearchParams();
  const e = validExam(exam);
  const p = psychoParam(psycho);
  if (e) q.set("exam", e);
  if (p) q.set("psico", p);
  const qs = q.toString();
  return qs ? `${path}?${qs}` : path;
}

/**
 * Destino tras crear la cuenta: el onboarding con la oposición ya elegida y, si
 * venía de un psicotécnico de prueba, ese tipo para seguir con él (ADR-079).
 */
export function onboardingPath(exam?: string | null, psycho?: string | null): string {
  return withQuery("/app/onboarding", exam, psycho);
}

/** Enlace a «Crear cuenta» que conserva la oposición o el psicotécnico que el visitante miraba. */
export function signUpPath(exam?: string | null, psycho?: string | null): string {
  return withQuery("/registro", exam, psycho);
}

/** Oposición que pide un destino interno (`/app/onboarding?exam=…`), si la hay. */
export function examFromNext(next?: string | null): string | undefined {
  if (!next) return undefined;
  const url = new URL(safeNextPath(next, "/"), "http://localhost");
  const exam = url.searchParams.get("exam");
  return exam && EXAM_SLUG.test(exam) ? exam : undefined;
}

/** Psicotécnico que pide un destino interno (`/app/onboarding?psico=…`), si lo hay. */
export function psychoFromNext(next?: string | null): PsychoType | undefined {
  if (!next) return undefined;
  const url = new URL(safeNextPath(next, "/"), "http://localhost");
  return psychoParam(url.searchParams.get("psico"));
}
