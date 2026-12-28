import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Check } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { JsonLd, faqLd, itemListLd } from "@/lib/seo/json-ld";
import { tr } from "@/lib/seo/exam-guides";
import { pageMetadata } from "@/lib/seo/site";
import {
  SIMULACROS_HUB_PATH,
  simulacroHubRows,
  simulacrosHubCopy,
  simulacrosHubFaq,
  simulacrosHubFreeItems,
  simulacrosHubPremiumItems,
  simulacrosHubSeo,
  type SimulacroHubRow,
} from "@/lib/seo/simulacros-hub";

function PracticeLinks({ row, locale }: { row: SimulacroHubRow; locale: string }) {
  const copy = simulacrosHubCopy;
  return (
    <ul className="flex flex-col gap-1">
      <li>
        <Link href={row.testPath} className="text-accent font-medium hover:underline">
          {tr(copy.linkTest, locale)}
        </Link>
      </li>
      {row.psychoPath && (
        <li>
          <Link href={row.psychoPath} className="text-accent font-medium hover:underline">
            {tr(copy.linkPsycho, locale)}
          </Link>
        </li>
      )}
      {row.calculatorPath && (
        <li>
          <Link href={row.calculatorPath} className="text-accent font-medium hover:underline">
            {tr(copy.linkCalc, locale)}
          </Link>
        </li>
      )}
      <li>
        <Link href={row.examPath} className="text-muted-foreground hover:underline">
          {tr(copy.linkExam, locale)}
        </Link>
      </li>
    </ul>
  );
}

function FormatParts({ row }: { row: SimulacroHubRow }) {
  if (row.parts.length === 0) return <span className="text-muted-foreground">—</span>;
  return (
    <ul className="space-y-2">
      {row.parts.map((part) => (
        <li key={part.name}>
          <span className="font-medium">{part.name}.</span> {part.detail}
        </li>
      ))}
    </ul>
  );
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/simulacros">): Promise<Metadata> {
  const { locale } = await params;
  return pageMetadata({
    path: SIMULACROS_HUB_PATH,
    locale,
    title: tr(simulacrosHubSeo.title, locale),
    description: tr(simulacrosHubSeo.description, locale),
    absoluteTitle: true,
  });
}

/**
 * Hub público de simulacros (Fase 3): HTML en servidor, es y ca, con el formato
 * de cada oposición leído de las guías verificadas.
 */
export default async function SimulacrosHubPage({ params }: PageProps<"/[locale]/simulacros">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const ts = await getTranslations("seo");
  const copy = simulacrosHubCopy;
  const rows = simulacroHubRows(locale);
  const faq = simulacrosHubFaq(locale);
  const freeItems = simulacrosHubFreeItems(locale);
  const premiumItems = simulacrosHubPremiumItems(locale);

  return (
    <div className="mx-auto max-w-5xl px-4 py-10 sm:py-14">
      <JsonLd
        data={[
          faqLd(faq),
          itemListLd(
            tr(copy.tableTitle, locale),
            rows.map((row) => ({ name: row.name, path: row.testPath })),
            locale,
          ),
        ]}
      />
      <Breadcrumbs
        locale={locale}
        label={ts("breadcrumbs")}
        items={[
          { name: ts("home_crumb"), path: "/" },
          { name: tr(simulacrosHubSeo.crumb, locale), path: SIMULACROS_HUB_PATH },
        ]}
      />

      <header className="mt-3 max-w-3xl">
        <h1 className="text-3xl font-bold sm:text-4xl">{tr(simulacrosHubSeo.h1, locale)}</h1>
        <p className="text-muted-foreground mt-3 text-lg">{tr(copy.lead, locale)}</p>
        <p className="text-muted-foreground mt-2 text-sm">{tr(copy.independent, locale)}</p>
        <div className="mt-6 flex flex-col gap-3 sm:flex-row">
          <Button asChild variant="accent" size="lg">
            <Link href="/oposiciones">{tr(copy.ctaTest, locale)}</Link>
          </Button>
          <Button asChild variant="outline" size="lg">
            <Link href="/psicotecnicos">{tr(copy.ctaCatalog, locale)}</Link>
          </Button>
        </div>
      </header>

      <section aria-labelledby="simulacros-tabla" className="mt-12">
        <h2 id="simulacros-tabla" className="text-2xl font-bold">
          {tr(copy.tableTitle, locale)}
        </h2>
        <p className="text-muted-foreground mt-2">{tr(copy.tableLead, locale)}</p>
        <Card className="mt-4 overflow-x-auto p-0" data-testid="simulacros-format-table">
          <table className="w-full min-w-[36rem] text-left text-sm">
            <caption className="sr-only">{tr(copy.tableTitle, locale)}</caption>
            <thead className="border-border border-b">
              <tr>
                <th scope="col" className="px-4 py-3 font-semibold">
                  {tr(copy.colExam, locale)}
                </th>
                <th scope="col" className="px-4 py-3 font-semibold">
                  {tr(copy.colScope, locale)}
                </th>
                <th scope="col" className="px-4 py-3 font-semibold">
                  {tr(copy.colFormat, locale)}
                </th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.slug} className="border-border border-b align-top last:border-0">
                  <th scope="row" className="px-4 py-3 font-medium">
                    <Link href={row.examPath} className="hover:underline">
                      {row.name}
                    </Link>
                    <div className="mt-2 font-normal">
                      <PracticeLinks row={row} locale={locale} />
                    </div>
                  </th>
                  <td className="text-muted-foreground px-4 py-3 whitespace-nowrap">
                    {row.scopeLabel}
                  </td>
                  <td className="px-4 py-3">
                    <FormatParts row={row} />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
      </section>

      <section aria-labelledby="simulacros-como" className="mt-12">
        <h2 id="simulacros-como" className="text-2xl font-bold">
          {tr(copy.howTitle, locale)}
        </h2>
        <p className="text-muted-foreground mt-2">{tr(copy.howLead, locale)}</p>
        <ol className="mt-6 grid gap-4 md:grid-cols-3">
          {copy.howSteps.map((step, i) => (
            <li key={tr(step.title, locale)}>
              <Card className="h-full">
                <p className="text-accent text-sm font-semibold">
                  {locale === "ca" ? `Pas ${i + 1}` : `Paso ${i + 1}`}
                </p>
                <h3 className="mt-1 text-lg font-semibold">{tr(step.title, locale)}</h3>
                <p className="text-muted-foreground mt-2 text-sm leading-relaxed">
                  {tr(step.body, locale)}
                </p>
              </Card>
            </li>
          ))}
        </ol>
      </section>

      <section
        aria-labelledby="simulacros-planes"
        className="mt-12"
        data-testid="simulacros-planes"
      >
        <h2 id="simulacros-planes" className="text-2xl font-bold">
          {tr(copy.plansTitle, locale)}
        </h2>
        <p className="text-muted-foreground mt-2">{tr(copy.plansLead, locale)}</p>
        <div className="mt-6 grid gap-4 md:grid-cols-2">
          <Card>
            <h3 className="text-lg font-semibold">{tr(copy.freeName, locale)}</h3>
            <p className="text-muted-foreground mt-1 text-sm">{tr(copy.freePrice, locale)}</p>
            <ul className="mt-4 space-y-2 text-sm">
              {freeItems.map((item) => (
                <li key={item} className="flex gap-2">
                  <Check className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                  {item}
                </li>
              ))}
            </ul>
          </Card>
          <Card className="border-accent ring-accent ring-1">
            <h3 className="text-lg font-semibold">{tr(copy.premiumName, locale)}</h3>
            <p className="text-muted-foreground mt-1 text-sm">{tr(copy.premiumPrice, locale)}</p>
            <ul className="mt-4 space-y-2 text-sm">
              {premiumItems.map((item) => (
                <li key={item} className="flex gap-2">
                  <Check className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                  {item}
                </li>
              ))}
            </ul>
          </Card>
        </div>
      </section>

      <section aria-labelledby="simulacros-faq" className="mt-12" data-testid="simulacros-faq">
        <h2 id="simulacros-faq" className="text-2xl font-bold">
          {tr(copy.faqTitle, locale)}
        </h2>
        <div className="mt-4">
          <FaqList items={faq} />
        </div>
      </section>

      <p className="text-muted-foreground mt-10 text-sm">{tr(copy.reviewed, locale)}</p>
    </div>
  );
}
