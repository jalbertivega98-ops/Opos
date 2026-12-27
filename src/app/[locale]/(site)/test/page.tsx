import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Card } from "@/components/ui/card";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { tr } from "@/lib/seo/exam-guides";
import { JsonLd, itemListLd } from "@/lib/seo/json-ld";
import { lawNamespace, lawTests } from "@/lib/seo/law-tests";
import { lawQuestions, lawTestIsReady } from "@/lib/seo/law-test-questions";
import { examTestContents, examTestText, examTestUi } from "@/lib/seo/exam-test-content";
import { examSampleQuestions, SAMPLE_MIN } from "@/lib/learning/sample/queries";
import { pageMetadata } from "@/lib/seo/site";

const PATH = "/test";

/** Como los tests por ley: la lista depende de las preguntas publicadas (ISR). */
export const revalidate = 600;

async function readyTests(locale: string) {
  const all = await Promise.all(
    lawTests().map(async (l) => ({ law: l, n: (await lawQuestions(l, locale)).length })),
  );
  return all.filter((x) => lawTestIsReady(x.n));
}

export async function generateMetadata({ params }: PageProps<"/[locale]/test">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.lawTests" });
  const ready = await readyTests(locale);
  return pageMetadata({
    path: PATH,
    locale,
    title: t("title"),
    description: t("description"),
    absoluteTitle: true,
    index: ready.length > 0,
  });
}

/**
 * Índice de tests por ley y de ofimática (ADR-078): enlazado interno hacia cada test gratis.
 * Solo lista los que tienen preguntas publicadas suficientes.
 */
export default async function LawTestsIndexPage({ params }: PageProps<"/[locale]/test">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("seo.lawTests");
  const ts = await getTranslations("seo");
  const tAll = await getTranslations();
  const ready = await readyTests(locale);
  const examTests = (
    await Promise.all(
      examTestContents().map(async (c) => ({
        content: c,
        n: (await examSampleQuestions(c.slug, locale)).length,
      })),
    )
  ).filter((x) => x.n >= SAMPLE_MIN);

  const label = (l: (typeof ready)[number]["law"]) =>
    tAll(`${lawNamespace(l)}.h1`, { law: tr(l.shortName, locale) });
  const groups = [
    ["laws", t("lawsTitle"), ready.filter((x) => x.law.kind === "law")],
    ["office", t("officeTitle"), ready.filter((x) => x.law.kind === "office")],
  ] as const;
  const examIndex = examTestText(examTestUi.indexTitle, locale);

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd
        data={itemListLd(
          t("h1"),
          [
            ...examTests.map(({ content }) => ({
              name: examTestText(content.name, locale),
              path: `/oposiciones/${content.slug}/test`,
            })),
            ...ready.map(({ law }) => ({ name: label(law), path: `/test/${law.slug}` })),
          ],
          locale,
        )}
      />
      <Breadcrumbs
        locale={locale}
        label={ts("breadcrumbs")}
        items={[
          { name: ts("home_crumb"), path: "/" },
          { name: t("crumb"), path: PATH },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{t("h1")}</h1>
      <p className="text-muted-foreground mt-3 text-lg">{t("intro")}</p>

      {examTests.length > 0 && (
        <section
          aria-labelledby="tests-oposiciones"
          className="mt-10"
          data-testid="exam-free-tests"
        >
          <h2 id="tests-oposiciones" className="text-2xl font-bold">
            {examIndex}
          </h2>
          <p className="text-muted-foreground mt-2">
            {examTestText(examTestUi.indexIntro, locale)}
          </p>
          <ul className="mt-4 grid gap-3 sm:grid-cols-2">
            {examTests.map(({ content }) => (
              <li key={content.slug}>
                <Link
                  href={`/oposiciones/${content.slug}/test`}
                  className="group block h-full"
                  data-testid={`exam-test-${content.slug}`}
                >
                  <Card className="hover:border-accent h-full p-4 transition-colors">
                    <p className="flex items-center justify-between gap-2 font-semibold">
                      {examTestText(content.name, locale)}
                      <ArrowRight
                        aria-hidden
                        className="size-4 shrink-0 transition-transform group-hover:translate-x-0.5"
                      />
                    </p>
                    <p className="text-accent mt-2 text-sm font-medium">
                      {examTestText(examTestUi.indexCta, locale)}
                    </p>
                  </Card>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      {ready.length === 0 && examTests.length === 0 && (
        <p className="text-muted-foreground mt-8" data-testid="law-tests-empty">
          {t("empty")}
        </p>
      )}

      {groups.map(([id, title, items]) =>
        items.length === 0 ? null : (
          <section key={id} aria-labelledby={`tests-${id}`} className="mt-10">
            <h2 id={`tests-${id}`} className="text-2xl font-bold">
              {title}
            </h2>
            <ul className="mt-4 grid gap-3 sm:grid-cols-2">
              {items.map(({ law, n }) => (
                <li key={law.slug}>
                  <Link
                    href={`/test/${law.slug}`}
                    className="group block h-full"
                    data-testid={`law-test-${law.slug}`}
                  >
                    <Card className="hover:border-accent h-full p-4 transition-colors">
                      <p className="flex items-center justify-between gap-2 font-semibold">
                        {label(law)}
                        <ArrowRight
                          aria-hidden
                          className="size-4 shrink-0 transition-transform group-hover:translate-x-0.5"
                        />
                      </p>
                      <p className="text-muted-foreground mt-1 text-sm">
                        {tr(law.summary, locale)}
                      </p>
                      <p className="text-accent mt-2 text-sm font-medium">{t("count", { n })}</p>
                    </Card>
                  </Link>
                </li>
              ))}
            </ul>
          </section>
        ),
      )}

      <p className="text-muted-foreground mt-10 text-sm">
        {t.rich("more", {
          exams: (chunks) => (
            <Link href="/oposiciones" className="text-accent hover:underline">
              {chunks}
            </Link>
          ),
        })}
      </p>
    </div>
  );
}
