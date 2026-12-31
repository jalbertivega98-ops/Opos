import { getInterviewCorps } from "@/lib/interview/corps";
import { getInterviewCorpsSeo } from "@/lib/interview/seo";
import { stripLocale } from "@/lib/paths";
import { COMPARE_SLUGS } from "@/lib/seo/exam-compare";
import { getExamGuide } from "@/lib/seo/exam-guides";
import { getExamPsycho } from "@/lib/seo/exam-psycho";
import { getLawTest } from "@/lib/seo/law-tests";
import { getPhysicalGuide } from "@/lib/seo/physical-tests";
import { psychoGuideBySlug } from "@/lib/seo/psycho-guides";
import { getScoreCalculator } from "@/lib/seo/score-calculators";

const LEGAL_DOCS = new Set(["aviso-legal", "condiciones", "privacidad", "cookies"]);
/** Fichas con ruta estática propia: no pasan por `[slug]` y deben seguir resolviéndose. */
const STATIC_EXAM_PAGES = new Set([
  "administratiu-generalitat",
  "auxiliar-administratiu-generalitat",
  "gestion-procesal",
]);
const EXAM_SLUG = /^[a-z0-9-]{2,80}$/;
const EXAM_CHILD = new Set(["test", "psicotecnicos", "prueba-fisica", "calcular-nota"]);

export function localeFromPathname(pathname: string): "es" | "ca" {
  return pathname === "/ca" || pathname.startsWith("/ca/") ? "ca" : "es";
}

/** URL interna que no coincide con ninguna página: Next sirve `global-not-found`. */
export function unmatchedNotFoundPath(locale: "es" | "ca"): string {
  return `/${locale}/__not-found`;
}

/**
 * 404 públicas que se pueden decidir sin la base de datos: el parámetro no
 * existe en el catálogo de código, así que la página llamaría a `notFound()`.
 */
export function isUnknownClosedPublicRoute(pathname: string): boolean {
  const parts = stripLocale(pathname).split("/").filter(Boolean);

  if (parts[0] === "psicotecnicos" && parts.length === 2 && parts[1] !== "pdf") {
    return !psychoGuideBySlug(parts[1]!);
  }
  if (parts[0] === "test" && parts.length === 2) {
    return !getLawTest(parts[1]!);
  }
  if (parts[0] === "legal" && parts.length === 2) {
    return !LEGAL_DOCS.has(parts[1]!);
  }
  if (parts[0] === "comparar" && parts.length === 2) {
    return !(COMPARE_SLUGS as readonly string[]).includes(parts[1]!);
  }
  if (parts[0] === "entrevista" && parts.length === 2) {
    return !getInterviewCorps(parts[1]!) || !getInterviewCorpsSeo(parts[1]!);
  }
  if (parts[0] === "oposiciones" && parts.length === 3 && EXAM_CHILD.has(parts[2]!)) {
    const slug = parts[1]!;
    if (parts[2] === "calcular-nota") return !getScoreCalculator(slug) || !getExamGuide(slug);
    if (parts[2] === "prueba-fisica") return !getPhysicalGuide(slug);
    if (parts[2] === "psicotecnicos") return !getExamPsycho(slug);
  }
  return false;
}

/**
 * Slug de oposición de una URL pública dinámica, o `null` si no hay que
 * consultar el catálogo (índice, ficha estática u otra sección).
 */
export function examSlugFromPublicPath(pathname: string): string | null {
  const parts = stripLocale(pathname).split("/").filter(Boolean);
  if (parts[0] !== "oposiciones" || parts.length < 2 || parts.length > 3) return null;
  if (parts.length === 2 && STATIC_EXAM_PAGES.has(parts[1]!)) return null;
  if (parts.length === 3 && !EXAM_CHILD.has(parts[2]!)) return null;
  return parts[1]!;
}

/** `true`/`false` si se pudo leer el catálogo; `null` si la consulta falló. */
export async function publishedExamExists(slug: string): Promise<boolean | null> {
  if (!EXAM_SLUG.test(slug)) return false;
  const base = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!base || !anon) return null;
  try {
    const url = new URL("/rest/v1/exam_bodies", base);
    url.searchParams.set("slug", `eq.${slug}`);
    url.searchParams.set("is_published", "eq.true");
    url.searchParams.set("select", "slug");
    const res = await fetch(url, {
      headers: {
        apikey: anon,
        Authorization: `Bearer ${anon}`,
      },
      cache: "no-store",
    });
    if (!res.ok) return null;
    const rows: unknown = await res.json();
    return Array.isArray(rows) && rows.length > 0;
  } catch {
    return null;
  }
}

export async function shouldRewriteToGlobalNotFound(pathname: string): Promise<boolean> {
  if (isUnknownClosedPublicRoute(pathname)) return true;
  const slug = examSlugFromPublicPath(pathname);
  if (!slug) return false;
  const exists = await publishedExamExists(slug);
  return exists === false;
}
