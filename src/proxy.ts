import createIntlMiddleware from "next-intl/middleware";
import { NextRequest, NextResponse, type NextFetchEvent } from "next/server";
import { routing } from "@/i18n/routing";
import { refreshSession } from "@/lib/supabase/session";
import { isProtectedPath, stripLocale } from "@/lib/paths";
import { previewGate } from "@/lib/preview";
import { hitFromRequest, recordHit } from "@/lib/analytics/track";
import { ambassadorTarget, parseAmbassadorPath } from "@/lib/ambassadors/link";
import { recordAmbassadorVisit } from "@/lib/ambassadors/track";
import {
  localeFromPathname,
  shouldRewriteToGlobalNotFound,
  unmatchedNotFoundPath,
} from "@/lib/seo/missing-public-route";

const intl = createIntlMiddleware(routing);

export async function proxy(request: NextRequest, event: NextFetchEvent) {
  // Analítica de captación (buscadores, IA, rastreadores) en segundo plano, ADR-025.
  // Va antes de la contraseña de preview para ver también a los rastreadores rechazados.
  const hit = request.method === "GET" ? hitFromRequest(request) : null;
  if (hit) event.waitUntil(recordHit(hit));

  const denied = previewGate(request);
  if (denied) return denied;

  // Enlace propio de una embajadora (ADR-054): cuenta la visita (no las vistas previas
  // de las redes) y lleva al registro con el código puesto. Sin cookies.
  const ambassador = parseAmbassadorPath(request.nextUrl.pathname);
  if (ambassador) {
    if (hit?.kind === "visit") event.waitUntil(recordAmbassadorVisit(ambassador.code));
    return NextResponse.redirect(new URL(ambassadorTarget(ambassador), request.url));
  }
  const requestHeaders = new Headers(request.headers);
  requestHeaders.set("x-pathname", request.nextUrl.pathname);
  // notFound() en una ruta dinámica deja el HTML en el shell vacío de Next 16
  // (ADR-138). Si el recurso público no existe, se reescribe a una URL que no
  // coincide con ninguna ruta para servir global-not-found.
  if (
    (request.method === "GET" || request.method === "HEAD") &&
    (await shouldRewriteToGlobalNotFound(request.nextUrl.pathname))
  ) {
    const url = request.nextUrl.clone();
    url.pathname = unmatchedNotFoundPath(localeFromPathname(request.nextUrl.pathname));
    url.search = "";
    const rewritten = NextResponse.rewrite(url, { request: { headers: requestHeaders } });
    rewritten.headers.set("X-Robots-Tag", "noindex, follow");
    return rewritten;
  }
  const response = intl(new NextRequest(request, { headers: requestHeaders }));
  if (process.env.PREVIEW_PASSWORD) response.headers.set("X-Robots-Tag", "noindex, nofollow");
  // El catálogo es estático y filtra en el navegador: sus búsquedas no se indexan (ADR-060).
  const sp = request.nextUrl.searchParams;
  if (
    /^(\/ca)?\/oposiciones$/.test(request.nextUrl.pathname) &&
    (sp.has("q") || sp.has("category"))
  ) {
    response.headers.set("X-Robots-Tag", "noindex, follow");
  }
  // Si next-intl redirige (p. ej. normalización de idioma), no hace falta más.
  if (response.headers.get("location")) return response;

  const user = await refreshSession(request, response);

  if (!user && isProtectedPath(request.nextUrl.pathname)) {
    const url = request.nextUrl.clone();
    const localePrefix = request.nextUrl.pathname.startsWith("/ca") ? "/ca" : "";
    const target = stripLocale(request.nextUrl.pathname);
    // El onboarding solo lo pide quien aún no tiene cuenta («Preparar esta oposición»):
    // lo mandamos a crearla, no a entrar. Conservamos la consulta (?exam=…) en next.
    const page = target === "/app/onboarding" ? "registro" : "entrar";
    url.pathname = `${localePrefix}/${page}`;
    url.search = `?next=${encodeURIComponent(target + request.nextUrl.search)}`;
    const redirect = NextResponse.redirect(url);
    response.cookies.getAll().forEach((c) => redirect.cookies.set(c));
    return redirect;
  }
  return response;
}

export const config = {
  // Todo excepto estáticos, API internas de Next y el callback de auth.
  matcher: ["/((?!api|auth|_next|_vercel|.*\\..*).*)"],
};
