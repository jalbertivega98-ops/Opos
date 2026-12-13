import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { InterviewPractice } from "@/components/interview/interview-practice";
import { PersonalityPractice } from "@/components/interview/personality-practice";
import { Card } from "@/components/ui/card";
import { interviewCopy } from "@/lib/interview/copy";
import { getInterviewCorps, INTERVIEW_CORPS } from "@/lib/interview/corps";
import { tx } from "@/lib/interview/text";
import { pageMetadata } from "@/lib/seo/site";

export function generateStaticParams() {
  return INTERVIEW_CORPS.map((corps) => ({ slug: corps.slug }));
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/entrevista/[slug]">): Promise<Metadata> {
  const { locale, slug } = await params;
  const corps = getInterviewCorps(slug);
  if (!corps) return {};
  return pageMetadata({
    path: `/entrevista/${slug}`,
    locale,
    title: tx(corps.name, locale),
    description: tx(corps.summary, locale),
    index: false,
  });
}

export default async function InterviewCorpsPage({
  params,
}: PageProps<"/[locale]/entrevista/[slug]">) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const corps = getInterviewCorps(slug);
  if (!corps) notFound();

  return (
    <div className="wrap space-y-10 py-8 sm:py-12">
      <header className="max-w-3xl space-y-3">
        <p>
          <Link href="/entrevista" className="text-accent text-sm font-semibold hover:underline">
            {tx(interviewCopy.back, locale)}
          </Link>
        </p>
        <p className="bg-warning-soft text-warning inline-flex rounded-full px-3 py-1 text-xs font-semibold">
          {tx(interviewCopy.draft, locale)}
        </p>
        <h1 className="text-3xl font-extrabold sm:text-4xl">{tx(corps.name, locale)}</h1>
        <p className="text-muted-foreground">{tx(corps.summary, locale)}</p>
        <p className="text-muted-foreground text-sm">{tx(interviewCopy.independent, locale)}</p>
      </header>

      <section className="space-y-4" aria-labelledby="how">
        <h2 id="how" className="text-2xl font-bold">
          {tx(interviewCopy.how, locale)}
        </h2>
        <div className="grid gap-4">
          {corps.points.map((point) => (
            <Card key={tx(point.title, "es")}>
              <h3 className="font-semibold">{tx(point.title, locale)}</h3>
              <p className="mt-2 text-sm">{tx(point.body, locale)}</p>
            </Card>
          ))}
        </div>
        <div>
          <h3 className="font-semibold">{tx(interviewCopy.sources, locale)}</h3>
          <ul className="mt-2 space-y-1 text-sm">
            {corps.sources.map((source) => (
              <li key={source.url}>
                <a
                  href={source.url}
                  className="text-accent hover:underline"
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  {source.title}
                </a>
              </li>
            ))}
          </ul>
        </div>
      </section>

      {corps.interview && <InterviewPractice locale={locale} slug={slug} />}
      {(corps.personality || corps.biodata) && <PersonalityPractice locale={locale} />}
    </div>
  );
}
