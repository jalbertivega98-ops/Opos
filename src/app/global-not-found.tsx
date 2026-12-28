import type { Metadata } from "next";
import Link from "next/link";
import { headers } from "next/headers";
import "./globals.css";

export const metadata: Metadata = {
  title: "Página no encontrada · OPOSAPRUEBA",
  robots: { index: false, follow: true },
};

function localeFromPath(pathname: string): "es" | "ca" {
  const path = pathname.startsWith("http") ? new URL(pathname).pathname : pathname;
  return path === "/ca" || path.startsWith("/ca/") ? "ca" : "es";
}

function pathFromHeaders(h: Headers): string {
  const candidates = [
    h.get("x-pathname"),
    h.get("next-url"),
    h.get("x-invoke-path"),
    h.get("x-matched-path"),
    h.get("x-url"),
    h.get("x-forwarded-uri"),
  ];
  for (const value of candidates) {
    if (value) return value;
  }
  return "/";
}

const COPY = {
  es: {
    title: "Página no encontrada",
    body: "La página que buscas no existe o se ha movido.",
    home: "Ir al inicio",
    catalog: "Ver oposiciones",
    homeHref: "/",
    catalogHref: "/oposiciones",
  },
  ca: {
    title: "Pàgina no trobada",
    body: "La pàgina que cerques no existeix o s'ha mogut.",
    home: "Vés a l'inici",
    catalog: "Veure oposicions",
    homeHref: "/ca",
    catalogHref: "/ca/oposiciones",
  },
} as const;

/** 404 global: el layout raíz es [locale], así que esta página aporta html, lang y h1. */
export default async function GlobalNotFound() {
  const h = await headers();
  const fromPath = localeFromPath(pathFromHeaders(h));
  const cookie = h.get("cookie") ?? "";
  const locale = fromPath === "ca" || /(?:^|;\s*)NEXT_LOCALE=ca(?:;|$)/.test(cookie) ? "ca" : "es";
  const t = COPY[locale];

  return (
    <html lang={locale}>
      <body className="flex min-h-dvh flex-col antialiased">
        <main
          id="main"
          className="mx-auto flex min-h-[70dvh] max-w-md flex-col items-center justify-center gap-4 px-4 text-center"
        >
          <p className="font-display text-accent text-6xl font-extrabold">404</p>
          <h1 className="text-2xl font-bold">{t.title}</h1>
          <p className="text-muted-foreground">{t.body}</p>
          <p className="flex flex-wrap items-center justify-center gap-3">
            <Link
              href={t.homeHref}
              className="bg-primary text-primary-foreground inline-flex h-11 items-center rounded-lg px-4 font-medium"
            >
              {t.home}
            </Link>
            <Link
              href={t.catalogHref}
              className="border-border inline-flex h-11 items-center rounded-lg border px-4 font-medium"
            >
              {t.catalog}
            </Link>
          </p>
        </main>
      </body>
    </html>
  );
}
