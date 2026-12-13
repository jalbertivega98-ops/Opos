import type { Metadata } from "next";
import { setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Badge, Card } from "@/components/ui/card";
import { interviewCopy } from "@/lib/interview/copy";
import { INTERVIEW_CORPS } from "@/lib/interview/corps";
import { tx } from "@/lib/interview/text";
import { pageMetadata } from "@/lib/seo/site";

const PATH = "/entrevista";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/entrevista">): Promise<Metadata> {
  const { locale } = await params;
  return pageMetadata({
    path: PATH,
    locale,
    title: tx(interviewCopy.indexTitle, locale),
    description: tx(interviewCopy.indexLead, locale),
    index: false,
  });
}

export default async function InterviewIndexPage({ params }: PageProps<"/[locale]/entrevista">) {
  const { locale } = await params;
  setRequestLocale(locale);
  return (
    <div className="wrap space-y-8 py-8 sm:py-12">
      <header className="max-w-3xl space-y-3">
        <p className="bg-warning-soft text-warning inline-flex rounded-full px-3 py-1 text-xs font-semibold">
          {tx(interviewCopy.draft, locale)}
        </p>
        <h1 className="text-3xl font-extrabold sm:text-4xl">
          {tx(interviewCopy.indexTitle, locale)}
        </h1>
        <p className="text-muted-foreground">{tx(interviewCopy.indexLead, locale)}</p>
        <p className="text-muted-foreground text-sm">{tx(interviewCopy.independent, locale)}</p>
      </header>
      <ul className="grid gap-4">
        {INTERVIEW_CORPS.map((corps) => (
          <li key={corps.slug}>
            <Card className="space-y-3">
              <h2 className="text-xl font-bold">{tx(corps.name, locale)}</h2>
              <div className="flex flex-wrap gap-2">
                {corps.interview && (
                  <Badge tone="accent">{tx(interviewCopy.hasInterview, locale)}</Badge>
                )}
                {corps.personality && (
                  <Badge tone="accent">{tx(interviewCopy.hasPersonality, locale)}</Badge>
                )}
                {corps.biodata && <Badge>{tx(interviewCopy.hasBiodata, locale)}</Badge>}
                {corps.interviewDependsOnCall && (
                  <Badge tone="warning">{tx(interviewCopy.depends, locale)}</Badge>
                )}
              </div>
              <p className="text-sm">{tx(corps.summary, locale)}</p>
              <Link
                href={`/entrevista/${corps.slug}`}
                className="text-accent inline-flex min-h-11 items-center font-semibold hover:underline"
              >
                {tx(interviewCopy.open, locale)}
              </Link>
            </Card>
          </li>
        ))}
      </ul>
    </div>
  );
}
