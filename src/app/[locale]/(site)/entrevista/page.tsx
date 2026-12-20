import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { Badge, Card } from "@/components/ui/card";
import { interviewCopy } from "@/lib/interview/copy";
import { INTERVIEW_CORPS } from "@/lib/interview/corps";
import { interviewIndexSeo, localizeInterviewFaq } from "@/lib/interview/seo";
import { tx } from "@/lib/interview/text";
import { JsonLd, faqLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";

const PATH = "/entrevista";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/entrevista">): Promise<Metadata> {
  const { locale } = await params;
  return pageMetadata({
    path: PATH,
    locale,
    title: tx(interviewIndexSeo.title, locale),
    description: tx(interviewIndexSeo.description, locale),
    absoluteTitle: true,
  });
}

export default async function InterviewIndexPage({ params }: PageProps<"/[locale]/entrevista">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const tSeo = await getTranslations("seo");
  const faq = localizeInterviewFaq(interviewIndexSeo.faq, locale);
  return (
    <div className="wrap space-y-8 py-8 sm:py-12">
      <JsonLd data={faqLd(faq)} />
      <Breadcrumbs
        locale={locale}
        label={tSeo("breadcrumbs")}
        items={[
          { name: tSeo("home_crumb"), path: "/" },
          { name: tx(interviewCopy.crumb, locale), path: PATH },
        ]}
      />
      <header className="max-w-3xl space-y-3">
        <h1 className="text-3xl font-extrabold sm:text-4xl">{tx(interviewIndexSeo.h1, locale)}</h1>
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
      <section aria-labelledby="entrevista-faq" className="space-y-4" data-testid="entrevista-faq">
        <h2 id="entrevista-faq" className="text-2xl font-bold">
          {tx(interviewCopy.faqTitle, locale)}
        </h2>
        <FaqList items={faq} />
      </section>
    </div>
  );
}
