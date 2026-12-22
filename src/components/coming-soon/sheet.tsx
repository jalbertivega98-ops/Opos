import type { Metadata } from "next";
import { getFormatter, getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight, ExternalLink } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Badge } from "@/components/ui/card";
import { Alert } from "@/components/ui/form";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { NotifyForm } from "@/components/coming-soon/notify-form";
import { CallAlertForm } from "@/components/calls/alert-form";
import { sheetCopy } from "@/lib/coming-soon/copy";
import { getComingSoonSheet, pick, type ComingSoonSlug } from "@/lib/coming-soon/exams";
import { JsonLd, examGuideLd, faqLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";

export async function comingSoonMetadata(slug: ComingSoonSlug, locale: string): Promise<Metadata> {
  const sheet = getComingSoonSheet(slug);
  if (!sheet) return {};
  return pageMetadata({
    path: `/oposiciones/${slug}`,
    locale,
    title: pick(locale, sheet.seoTitle),
    description: pick(locale, sheet.seoDescription),
    absoluteTitle: true,
  });
}

export async function ComingSoonExamPage({
  slug,
  locale,
}: {
  slug: ComingSoonSlug;
  locale: string;
}) {
  setRequestLocale(locale);
  const sheet = getComingSoonSheet(slug);
  if (!sheet) return null;
  const t = await getTranslations();
  const guide = await getTranslations("seo.guide");
  const format = await getFormatter();
  const verified = format.dateTime(new Date(`${sheet.verifiedOn}T12:00:00Z`), {
    day: "numeric",
    month: "long",
    year: "numeric",
  });
  const name = pick(locale, sheet.h1);
  const faq = sheet.faq.map(({ q, a }) => ({ q: pick(locale, q), a: pick(locale, a) }));
  const path = `/oposiciones/${slug}`;

  return (
    <div className="mx-auto max-w-4xl px-4 py-10 sm:py-14">
      <Breadcrumbs
        locale={locale}
        label={t("seo.breadcrumbs")}
        items={[
          { name: t("seo.home_crumb"), path: "/" },
          { name: t("nav.catalog"), path: "/oposiciones" },
          { name: pick(locale, sheet.seoTitle), path },
        ]}
      />
      <JsonLd
        data={examGuideLd({
          name: pick(locale, sheet.seoTitle),
          description: pick(locale, sheet.seoDescription),
          path,
          locale,
          about: name,
          dateModified: sheet.verifiedOn,
          citations: sheet.sources.map((source) => ({ name: source.title, url: source.url })),
        })}
      />
      <JsonLd data={faqLd(faq)} />
      <div className="mt-4 flex flex-wrap gap-2">
        <Badge tone="warning">{t("availability.coming_soon")}</Badge>
        <Badge>{t(`category.${sheet.category}`)}</Badge>
      </div>
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{name}</h1>
      <p className="text-muted-foreground mt-3 text-lg">{pick(locale, sheet.intro)}</p>
      <Alert className="mt-6">{pick(locale, sheet.notice)}</Alert>

      <div className="mt-6">
        <NotifyForm slug={slug} locale={locale} copy={sheetCopy} />
      </div>

      <div className="mt-10 grid gap-8">
        <section aria-labelledby="soon-facts">
          <h2 id="soon-facts" className="text-2xl font-bold">
            {guide("facts")}
          </h2>
          <dl className="border-border mt-4 divide-y rounded-2xl border">
            {sheet.facts.map((fact) => (
              <div key={fact.label.es} className="grid gap-1 px-5 py-3 sm:grid-cols-[14rem_1fr]">
                <dt className="text-muted-foreground text-sm font-medium">
                  {pick(locale, fact.label)}
                </dt>
                <dd>{pick(locale, fact.value)}</dd>
              </div>
            ))}
          </dl>
        </section>

        <section aria-labelledby="soon-requirements">
          <h2 id="soon-requirements" className="text-2xl font-bold">
            {pick(locale, sheetCopy.requirements)}
          </h2>
          <ul className="mt-4 grid list-disc gap-2 pl-5">
            {sheet.requirements.map((item) => (
              <li key={item.es}>{pick(locale, item)}</li>
            ))}
          </ul>
        </section>

        <section aria-labelledby="soon-parts">
          <h2 id="soon-parts" className="text-2xl font-bold">
            {guide("parts")}
          </h2>
          <div className="mt-4 grid gap-4 md:grid-cols-3">
            {sheet.parts.map((part) => (
              <article key={part.name.es} className="border-border rounded-2xl border p-5">
                <h3 className="font-semibold">{pick(locale, part.name)}</h3>
                <p className="text-muted-foreground mt-2 text-sm">{pick(locale, part.detail)}</p>
              </article>
            ))}
          </div>
        </section>

        <section aria-labelledby="soon-calendar">
          <h2 id="soon-calendar" className="text-2xl font-bold">
            {guide("calendar")}
          </h2>
          <dl className="border-border mt-4 divide-y rounded-2xl border">
            {sheet.calendar.map((fact) => (
              <div key={fact.label.es} className="grid gap-1 px-5 py-3 sm:grid-cols-[14rem_1fr]">
                <dt className="text-muted-foreground text-sm font-medium">
                  {pick(locale, fact.label)}
                </dt>
                <dd>{pick(locale, fact.value)}</dd>
              </div>
            ))}
          </dl>
          <p className="text-muted-foreground mt-2 text-sm">{pick(locale, sheet.calendarNote)}</p>
          <CallAlertForm examSlug={slug} locale={locale === "ca" ? "ca" : "es"} heading="h3" />
        </section>

        <section aria-labelledby="soon-related">
          <h2 id="soon-related" className="text-2xl font-bold">
            {pick(locale, sheetCopy.meanwhile)}
          </h2>
          <p className="text-muted-foreground mt-1 max-w-3xl text-sm">
            {pick(locale, sheetCopy.meanwhileLead)}
          </p>
          <ul className="mt-4 grid gap-3 sm:grid-cols-3">
            {sheet.related.map((item) => (
              <li key={item.slug}>
                <Link
                  href={`/oposiciones/${item.slug}`}
                  className="group border-border hover:border-accent flex h-full flex-col gap-2 rounded-2xl border p-4"
                >
                  <span className="group-hover:text-accent inline-flex items-center justify-between gap-2 font-semibold">
                    {pick(locale, item.name)}
                    <ArrowRight className="size-4 shrink-0" aria-hidden />
                  </span>
                  <span className="text-muted-foreground text-sm">{pick(locale, item.hint)}</span>
                </Link>
              </li>
            ))}
          </ul>
        </section>

        <section aria-labelledby="soon-faq">
          <h2 id="soon-faq" className="text-2xl font-bold">
            {guide("faq")}
          </h2>
          <div className="mt-4">
            <FaqList items={faq} />
          </div>
        </section>

        <section aria-labelledby="soon-sources">
          <h2 id="soon-sources" className="text-2xl font-bold">
            {guide("sources")}
          </h2>
          <ul className="mt-3 space-y-1 text-sm">
            {sheet.sources.map((source) => (
              <li key={source.url}>
                <a
                  href={source.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-accent inline-flex items-center gap-1 hover:underline"
                >
                  {source.title} <ExternalLink className="size-3" aria-hidden />
                </a>
              </li>
            ))}
          </ul>
          <p className="text-muted-foreground mt-4 text-xs">
            {guide("verified", { date: verified })}
          </p>
        </section>
      </div>
    </div>
  );
}
