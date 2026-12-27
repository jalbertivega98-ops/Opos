import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { Card } from "@/components/ui/card";
import { CALENDAR_PATH } from "@/lib/seo/call-calendar";
import {
  COMPARE_PATH,
  compareIndexCopy,
  compareIndexFaq,
  comparePages,
} from "@/lib/seo/exam-compare";
import { tr } from "@/lib/seo/exam-guides";
import { JsonLd, faqLd, itemListLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";

export const revalidate = 600;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/comparar">): Promise<Metadata> {
  const { locale } = await params;
  return pageMetadata({
    path: COMPARE_PATH,
    locale,
    title: tr(compareIndexCopy.title, locale),
    description: tr(compareIndexCopy.description, locale),
    absoluteTitle: true,
  });
}

export default async function CompareIndexPage({ params }: PageProps<"/[locale]/comparar">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const ts = await getTranslations("seo");
  const pages = comparePages();
  const faq = compareIndexFaq.map(({ q, a }) => ({ q: tr(q, locale), a: tr(a, locale) }));

  return (
    <div className="wrap py-10 sm:py-14">
      <JsonLd
        data={[
          faqLd(faq),
          itemListLd(
            tr(compareIndexCopy.h1, locale),
            pages.map((p) => ({ name: tr(p.h1, locale), path: `${COMPARE_PATH}/${p.slug}` })),
            locale,
          ),
        ]}
      />
      <Breadcrumbs
        locale={locale}
        label={ts("breadcrumbs")}
        items={[
          { name: ts("home_crumb"), path: "/" },
          { name: tr(compareIndexCopy.crumb, locale), path: COMPARE_PATH },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{tr(compareIndexCopy.h1, locale)}</h1>
      <p className="text-muted-foreground mt-3 max-w-3xl text-lg">
        {tr(compareIndexCopy.intro, locale)}
      </p>
      <p className="text-muted-foreground mt-2 text-sm">{tr(compareIndexCopy.reviewed, locale)}</p>

      <ul className="mt-8 grid gap-4">
        {pages.map((page) => (
          <li key={page.slug}>
            <Link href={`${COMPARE_PATH}/${page.slug}`} className="group block">
              <Card className="hover:border-accent transition-colors">
                <p className="flex items-center justify-between gap-2 text-lg font-semibold">
                  {tr(page.h1, locale)}
                  <ArrowRight
                    aria-hidden
                    className="size-4 shrink-0 transition-transform group-hover:translate-x-0.5"
                  />
                </p>
                <p className="text-muted-foreground mt-2 text-sm">{tr(page.intro, locale)}</p>
                <p className="text-accent mt-3 text-sm font-medium">
                  {tr(compareIndexCopy.open, locale)}
                </p>
              </Card>
            </Link>
          </li>
        ))}
      </ul>

      <p className="mt-8">
        <Link href={CALENDAR_PATH} className="text-accent font-medium hover:underline">
          {tr(compareIndexCopy.calendarLink, locale)}
        </Link>
      </p>

      <section aria-labelledby="compare-index-faq" className="mt-10 max-w-3xl">
        <h2 id="compare-index-faq" className="text-2xl font-bold">
          {tr(compareIndexCopy.faqTitle, locale)}
        </h2>
        <div className="mt-4">
          <FaqList items={faq} />
        </div>
      </section>
    </div>
  );
}
