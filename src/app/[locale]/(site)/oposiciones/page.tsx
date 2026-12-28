import type { Metadata } from "next";
import { Suspense } from "react";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ExamCard } from "@/components/exam-card";
import {
  CatalogBrowser,
  CatalogView,
  type CatalogItem,
} from "@/components/catalog/catalog-browser";
import { pageMetadata } from "@/lib/seo/site";
import { calendarCopy } from "@/lib/seo/call-calendar";
import { tr } from "@/lib/seo/exam-guides";
import { Link } from "@/i18n/navigation";
import { isExamIndexable } from "@/lib/seo/catalog";
import { JsonLd, breadcrumbLd, itemListLd } from "@/lib/seo/json-ld";
import { CATEGORIES, listExamBodies, localized } from "@/lib/catalog/queries";

/** Catálogo estático; las búsquedas (`?q=`, `?category=`) se filtran en el navegador (ADR-060). */
export const revalidate = 600;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/oposiciones">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.catalog" });
  // Las búsquedas apuntan al catálogo completo (canonical) y el proxy les pone noindex.
  return pageMetadata({
    path: "/oposiciones",
    locale,
    title: t("title"),
    description: t("description"),
  });
}

export default async function CatalogPage({ params }: PageProps<"/[locale]/oposiciones">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations();
  const exams = await listExamBodies();
  const items: CatalogItem[] = exams.map((e) => ({
    id: e.id,
    category: e.category,
    text: [e.name, e.name_ca, e.short_description].filter(Boolean).join(" ").toLocaleLowerCase(),
    card: <ExamCard exam={e} />,
  }));

  return (
    <div className="wrap py-10 sm:py-14">
      {/* Catálogo para buscadores e IA (ADR-072): migas y lista de fichas indexables. */}
      <JsonLd
        data={[
          breadcrumbLd(
            [
              { name: t("seo.home_crumb"), path: "/" },
              { name: t("nav.catalog"), path: "/oposiciones" },
            ],
            locale,
          ),
          itemListLd(
            t("catalog.title"),
            exams.filter(isExamIndexable).map((e) => ({
              name: localized(locale, e.name, e.name_ca),
              path: `/oposiciones/${e.slug}`,
            })),
            locale,
          ),
        ]}
      />
      <h1 className="text-3xl font-bold sm:text-4xl">{t("catalog.title")}</h1>
      <p className="text-muted-foreground mt-2 max-w-2xl">{t("catalog.subtitle")}</p>
      <p className="mt-3 max-w-2xl text-sm">
        {tr(calendarCopy.catalogPromo, locale)}{" "}
        <Link href="/calendario-convocatorias" className="text-accent font-medium hover:underline">
          {tr(calendarCopy.footerCalendar, locale)}
        </Link>
        {" · "}
        <Link href="/comparar" className="text-accent font-medium hover:underline">
          {tr(calendarCopy.footerCompare, locale)}
        </Link>
      </p>
      <Suspense fallback={<CatalogView items={items} all={items} categories={CATEGORIES} />}>
        <CatalogBrowser items={items} categories={CATEGORIES} />
      </Suspense>
    </div>
  );
}
