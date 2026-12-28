import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { Card } from "@/components/ui/card";
import { CALENDAR_PATH } from "@/lib/seo/call-calendar";
import {
  COMPARE_PATH,
  COMPARE_SLUGS,
  comparePageCopy,
  comparePages,
  examFactsForCompare,
  getComparePage,
} from "@/lib/seo/exam-compare";
import { tr } from "@/lib/seo/exam-guides";
import { JsonLd, faqLd, itemListLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";

export const revalidate = 600;

export function generateStaticParams() {
  return COMPARE_SLUGS.map((slug) => ({ slug }));
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/comparar/[slug]">): Promise<Metadata> {
  const { locale, slug } = await params;
  const page = getComparePage(slug);
  if (!page) return {};
  return pageMetadata({
    path: `${COMPARE_PATH}/${slug}`,
    locale,
    title: tr(page.title, locale),
    description: tr(page.description, locale),
    absoluteTitle: true,
  });
}

export default async function CompareDetailPage({
  params,
}: PageProps<"/[locale]/comparar/[slug]">) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const page = getComparePage(slug);
  if (!page) notFound();
  const ts = await getTranslations("seo");
  const faq = page.faq.map(({ q, a }) => ({ q: tr(q, locale), a: tr(a, locale) }));
  const columns = page.exams.map((exam) => {
    const facts = examFactsForCompare(exam.slug, locale);
    return { exam, facts };
  });
  if (columns.some((c) => !c.facts)) notFound();

  const others = comparePages().filter((p) => p.slug !== page.slug);

  return (
    <div className="wrap py-10 sm:py-14">
      <JsonLd
        data={[
          faqLd(faq),
          itemListLd(
            tr(page.h1, locale),
            page.examSlugs.map((examSlug) => ({
              name: examFactsForCompare(examSlug, locale)?.name ?? examSlug,
              path: `/oposiciones/${examSlug}`,
            })),
            locale,
          ),
        ]}
      />
      <Breadcrumbs
        locale={locale}
        label={ts("breadcrumbs")}
        items={[
          { name: ts("home_crumb"), path: "/" },
          {
            name: locale === "ca" ? "Comparar oposicions" : "Comparar oposiciones",
            path: COMPARE_PATH,
          },
          { name: tr(page.h1, locale), path: `${COMPARE_PATH}/${slug}` },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{tr(page.h1, locale)}</h1>
      <p className="text-muted-foreground mt-3 max-w-3xl text-lg">{tr(page.intro, locale)}</p>
      <p className="text-muted-foreground mt-2 text-sm">
        {locale === "ca" ? "Revisat el 27/12/2026" : "Revisado el 27/12/2026"}
      </p>

      <section aria-labelledby="compare-answer" className="mt-8 max-w-3xl">
        <h2 id="compare-answer" className="text-2xl font-bold">
          {tr(comparePageCopy.answerTitle, locale)}
        </h2>
        <p className="mt-2 leading-relaxed">{tr(page.answer, locale)}</p>
      </section>

      <section aria-labelledby="compare-table" className="mt-10">
        <h2 id="compare-table" className="text-2xl font-bold">
          {tr(comparePageCopy.tableTitle, locale)}
        </h2>
        <Card className="mt-4 overflow-x-auto p-0">
          <table className="w-full text-left text-sm max-sm:block">
            <thead className="border-border border-b max-sm:hidden">
              <tr>
                <th scope="col" className="px-4 py-3 font-semibold">
                  {tr(comparePageCopy.colItem, locale)}
                </th>
                {columns.map(({ facts }) => (
                  <th key={facts!.slug} scope="col" className="px-4 py-3 font-semibold">
                    <Link href={`/oposiciones/${facts!.slug}`} className="hover:underline">
                      {facts!.name}
                    </Link>
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="max-sm:block">
              {(
                [
                  [
                    tr(comparePageCopy.rowGroup, locale),
                    columns.map(({ exam }) =>
                      exam.group ? tr(exam.group, locale) : tr(comparePageCopy.missing, locale),
                    ),
                  ],
                  [
                    tr(comparePageCopy.rowDegree, locale),
                    columns.map(({ exam }) => tr(exam.degree, locale)),
                  ],
                  [tr(comparePageCopy.rowSeats, locale), columns.map(({ facts }) => facts!.seats)],
                  [tr(comparePageCopy.rowExam, locale), columns.map(({ facts }) => facts!.exam)],
                  [
                    tr(comparePageCopy.rowPsycho, locale),
                    columns.map(({ facts }) => facts!.psycho),
                  ],
                  [
                    tr(comparePageCopy.rowPhysical, locale),
                    columns.map(({ exam }) => tr(exam.physical, locale)),
                  ],
                  [
                    tr(comparePageCopy.rowSyllabus, locale),
                    columns.map(({ facts }) => facts!.syllabus),
                  ],
                ] as const
              ).map(([label, values]) => (
                <tr
                  key={label}
                  className="border-border border-b align-top last:border-0 max-sm:block max-sm:px-4 max-sm:py-4"
                >
                  <th
                    scope="row"
                    className="px-4 py-3 font-medium max-sm:block max-sm:px-0 max-sm:pb-2"
                  >
                    {label}
                  </th>
                  {values.map((value, i) => (
                    <td
                      key={`${label}-${columns[i].facts!.slug}`}
                      className="px-4 py-3 max-sm:block max-sm:px-0 max-sm:py-2"
                    >
                      <p className="mb-1 font-semibold sm:hidden">
                        <Link
                          href={`/oposiciones/${columns[i].facts!.slug}`}
                          className="hover:underline"
                        >
                          {columns[i].facts!.name}
                        </Link>
                      </p>
                      {value}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      </section>

      <section aria-labelledby="compare-first-test" className="mt-10 max-w-3xl">
        <h2 id="compare-first-test" className="text-2xl font-bold">
          {tr(comparePageCopy.firstTestTitle, locale)}
        </h2>
        <p className="mt-2 leading-relaxed">{tr(page.firstTest, locale)}</p>
      </section>

      <section aria-labelledby="compare-links" className="mt-10">
        <h2 id="compare-links" className="text-2xl font-bold">
          {tr(comparePageCopy.linksTitle, locale)}
        </h2>
        <ul className="mt-4 grid gap-3 sm:grid-cols-2">
          {columns.map(({ facts }) => (
            <li key={facts!.slug}>
              <Card>
                <p className="font-semibold">{facts!.name}</p>
                <ul className="mt-2 space-y-1 text-sm">
                  <li>
                    <Link
                      href={`/oposiciones/${facts!.slug}`}
                      className="text-accent hover:underline"
                    >
                      {tr(comparePageCopy.linkGuide, locale)}
                    </Link>
                  </li>
                  <li>
                    <Link
                      href={`/oposiciones/${facts!.slug}/test`}
                      className="text-accent hover:underline"
                    >
                      {tr(comparePageCopy.linkTest, locale)}
                    </Link>
                  </li>
                  {facts!.hasCalc && (
                    <li>
                      <Link
                        href={`/oposiciones/${facts!.slug}/calcular-nota`}
                        className="text-accent hover:underline"
                      >
                        {tr(comparePageCopy.linkCalc, locale)}
                      </Link>
                    </li>
                  )}
                  {facts!.hasPhysical && (
                    <li>
                      <Link
                        href={`/oposiciones/${facts!.slug}/prueba-fisica`}
                        className="text-accent hover:underline"
                      >
                        {tr(comparePageCopy.linkPhysical, locale)}
                      </Link>
                    </li>
                  )}
                </ul>
              </Card>
            </li>
          ))}
        </ul>
      </section>

      <section aria-labelledby="compare-faq" className="mt-10 max-w-3xl">
        <h2 id="compare-faq" className="text-2xl font-bold">
          {tr(comparePageCopy.faqTitle, locale)}
        </h2>
        <div className="mt-4">
          <FaqList items={faq} />
        </div>
      </section>

      <section aria-labelledby="compare-other" className="mt-10">
        <h2 id="compare-other" className="text-2xl font-bold">
          {tr(comparePageCopy.otherTitle, locale)}
        </h2>
        <ul className="mt-3 space-y-2">
          {others.map((p) => (
            <li key={p.slug}>
              <Link href={`${COMPARE_PATH}/${p.slug}`} className="text-accent hover:underline">
                {tr(p.h1, locale)}
              </Link>
            </li>
          ))}
        </ul>
        <p className="mt-4">
          <Link href={CALENDAR_PATH} className="text-accent font-medium hover:underline">
            {tr(comparePageCopy.calendarLink, locale)}
          </Link>
        </p>
      </section>
    </div>
  );
}
