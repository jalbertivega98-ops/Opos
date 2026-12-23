import type { Metadata, Viewport } from "next";
import type { ReactNode } from "react";
import { Inter, Source_Serif_4 } from "next/font/google";
import { notFound } from "next/navigation";
import { hasLocale, NextIntlClientProvider } from "next-intl";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { routing } from "@/i18n/routing";
import { ThemeProvider } from "@/components/theme-provider";
import { WebAnalytics } from "@/components/web-analytics";
import { CloudflareAnalytics } from "@/components/cloudflare-analytics";
import { publicEnv } from "@/lib/env";
import { BRAND, OG_IMAGE, isIndexable, ogLocale, searchVerification } from "@/lib/seo/site";
import "../globals.css";

const sans = Inter({ subsets: ["latin"], variable: "--font-sans", display: "swap" });
const display = Source_Serif_4({
  subsets: ["latin"],
  variable: "--font-display",
  weight: ["600", "700", "800"],
  display: "swap",
});

export function generateStaticParams() {
  return routing.locales.map((locale) => ({ locale }));
}

export async function generateMetadata({ params }: LayoutProps<"/[locale]">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "meta" });
  const verification = searchVerification();
  return {
    metadataBase: new URL(publicEnv.NEXT_PUBLIC_SITE_URL),
    title: { default: t("title"), template: `%s · ${BRAND}` },
    description: t("description"),
    applicationName: BRAND,
    manifest: "/manifest.webmanifest",
    openGraph: { type: "website", siteName: BRAND, locale: ogLocale(locale), images: [OG_IMAGE] },
    twitter: { card: "summary_large_image", images: [OG_IMAGE.url] },
    // Sin contraseña de preview y en producción: indexable; si no, noindex (ADR-025).
    robots: isIndexable() ? { index: true, follow: true } : { index: false, follow: false },
    ...(verification ? { verification } : {}),
  };
}

export const viewport: Viewport = {
  // Tema oscuro por defecto (ADR-064): la barra del navegador, en azul marino.
  themeColor: "#07111f",
};

export default async function LocaleLayout({ children, params }: LayoutProps<"/[locale]">) {
  const { locale } = await params;
  if (!hasLocale(routing.locales, locale)) notFound();
  setRequestLocale(locale);
  const t = await getTranslations("nav");

  return (
    <html lang={locale} suppressHydrationWarning className={`${sans.variable} ${display.variable}`}>
      <body className="flex min-h-dvh flex-col antialiased">
        <a
          href="#main"
          className="focus:bg-background sr-only focus:not-sr-only focus:fixed focus:top-4 focus:left-4 focus:z-50 focus:rounded-md focus:px-4 focus:py-2"
        >
          {t("skip")}
        </a>
        <ThemeProvider>
          <NextIntlClientProvider>{children as ReactNode}</NextIntlClientProvider>
        </ThemeProvider>
        {/* Solo en Vercel: en local y en las pruebas no se carga el script (ADR-037). */}
        {process.env.VERCEL ? <WebAnalytics /> : null}
        {/* Solo en producción: las previews no deben sumar visitas (ADR-111). */}
        {process.env.VERCEL_ENV === "production" ? <CloudflareAnalytics /> : null}
      </body>
    </html>
  );
}
