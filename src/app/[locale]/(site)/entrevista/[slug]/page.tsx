import type { Metadata } from "next";
import { ExamResourceLinks } from "@/components/seo/exam-resources";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { InterviewPractice } from "@/components/interview/interview-practice";
import { PersonalityPractice } from "@/components/interview/personality-practice";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { Card } from "@/components/ui/card";
import { interviewUnlocked } from "@/lib/interview/access";
import { interviewCopy } from "@/lib/interview/copy";
import { getInterviewCorps } from "@/lib/interview/corps";
import { PERSONALITY_ITEMS } from "@/lib/interview/personality";
import { PREVIEW_PERSONALITY, PREVIEW_QUESTIONS, visibleSlice } from "@/lib/interview/preview";
import { questionsFor } from "@/lib/interview/questions";
import { getInterviewCorpsSeo, localizeInterviewFaq } from "@/lib/interview/seo";
import { tx } from "@/lib/interview/text";
import { examShortName, getExamGuide } from "@/lib/seo/exam-guides";
import { JsonLd, faqLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";

export const dynamic = "force-dynamic";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/entrevista/[slug]">): Promise<Metadata> {
  const { locale, slug } = await params;
  const seo = getInterviewCorpsSeo(slug);
  if (!seo) return {};
  return pageMetadata({
    path: `/entrevista/${slug}`,
    locale,
    title: tx(seo.title, locale),
    description: tx(seo.description, locale),
    absoluteTitle: true,
  });
}

export default async function InterviewCorpsPage({
  params,
}: PageProps<"/[locale]/entrevista/[slug]">) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const corps = getInterviewCorps(slug);
  const seo = getInterviewCorpsSeo(slug);
  if (!corps || !seo) notFound();
  const tSeo = await getTranslations("seo");
  const unlocked = await interviewUnlocked(slug);
  const questions = visibleSlice(questionsFor(slug), unlocked, PREVIEW_QUESTIONS);
  const personality = visibleSlice(PERSONALITY_ITEMS, unlocked, PREVIEW_PERSONALITY);
  const plansHref = `/oposiciones/${slug}`;
  const faq = localizeInterviewFaq(seo.faq, locale);
  const path = `/entrevista/${slug}`;
  const examGuide = getExamGuide(slug);

  return (
    <div className="wrap space-y-10 py-8 sm:py-12">
      <JsonLd data={faqLd(faq)} />
      <Breadcrumbs
        locale={locale}
        label={tSeo("breadcrumbs")}
        items={[
          { name: tSeo("home_crumb"), path: "/" },
          { name: tx(interviewCopy.crumb, locale), path: "/entrevista" },
          { name: tx(corps.name, locale), path },
        ]}
      />
      <header className="max-w-3xl space-y-3">
        <p>
          <Link href="/entrevista" className="text-accent text-sm font-semibold hover:underline">
            {tx(interviewCopy.back, locale)}
          </Link>
        </p>
        <h1 className="text-3xl font-extrabold sm:text-4xl">{tx(seo.h1, locale)}</h1>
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

      {corps.interview && (
        <InterviewPractice
          locale={locale}
          questions={questions.visible}
          locked={questions.locked}
          plansHref={plansHref}
        />
      )}
      {(corps.personality || corps.biodata) && (
        <PersonalityPractice
          locale={locale}
          items={personality.visible}
          locked={personality.locked}
          plansHref={plansHref}
        />
      )}

      <section aria-labelledby="entrevista-faq" className="space-y-4" data-testid="entrevista-faq">
        <h2 id="entrevista-faq" className="text-2xl font-bold">
          {tx(interviewCopy.faqTitle, locale)}
        </h2>
        <FaqList items={faq} />
      </section>

      <ExamResourceLinks
        slug={slug}
        exam={examGuide ? examShortName(examGuide, locale) : tx(corps.name, locale)}
        locale={locale}
        exclude={["interview"]}
      />
    </div>
  );
}
