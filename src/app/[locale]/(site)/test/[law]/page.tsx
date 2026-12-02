import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Card } from "@/components/ui/card";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { SamplePlayer } from "@/components/questions/sample-player";
import { examShortName, getExamGuide, tr } from "@/lib/seo/exam-guides";
import { JsonLd, breadcrumbLd, faqLd, quizLd } from "@/lib/seo/json-ld";
import { getLawTest, type LawTest } from "@/lib/seo/law-tests";
import { pageMetadata } from "@/lib/seo/site";
import {
  examSampleQuestions,
  packSampleQuestions,
  SAMPLE_MIN,
  SAMPLE_SIZE,
} from "@/lib/learning/sample/queries";

/** ISR: las preguntas del día se renuevan cada 10 minutos, como el test gratis (ADR-060). */
export const revalidate = 600;

export function generateStaticParams() {
  return [];
}

/**
 * Preguntas del día: las de su pack gratis propio si lo tiene (ADR-077) o, si no, las de los
 * temas GRATIS de la oposición de origen. En ese caso se piden 20 y se muestran las 10 últimas: así no coinciden con las del test gratis de esa oposición
 * (que muestra las 10 primeras) y cada página tiene su propio contenido.
 */
async function lawQuestions(law: LawTest, locale: string) {
  if (law.packSlug) return packSampleQuestions(law.packSlug, locale);
  const all = await examSampleQuestions(law.sourceExam, locale, SAMPLE_SIZE * 2);
  return all.length >= SAMPLE_SIZE + SAMPLE_MIN
    ? all.slice(SAMPLE_SIZE)
    : all.slice(0, SAMPLE_SIZE);
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/test/[law]">): Promise<Metadata> {
  const { locale, law: slug } = await params;
  const law = getLawTest(slug);
  if (!law) return {};
  const t = await getTranslations({ locale, namespace: "seo.lawTest" });
  const items = await lawQuestions(law, locale);
  const name = tr(law.name, locale);
  return pageMetadata({
    path: `/test/${slug}`,
    locale,
    title: t("title", { law: tr(law.shortName, locale) }),
    description: t("description", { law: name }),
    absoluteTitle: true,
    index: items.length >= SAMPLE_MIN,
  });
}

/**
 * «Test <ley>» (ADR-076): responde a búsquedas como «test constitución española» con
 * preguntas que ya son gratis, la estructura oficial de la norma y enlaces a las
 * oposiciones en las que entra. Nunca muestra preguntas Premium.
 */
export default async function LawTestPage({ params }: PageProps<"/[locale]/test/[law]">) {
  const { locale, law: slug } = await params;
  setRequestLocale(locale);
  const law = getLawTest(slug);
  if (!law) notFound();
  const items = await lawQuestions(law, locale);
  if (items.length === 0) notFound();
  const t = await getTranslations();
  const tl = await getTranslations("seo.lawTest");
  const name = tr(law.name, locale);
  const path = `/test/${slug}`;
  const exams = [law.sourceExam, ...law.alsoIn]
    .map((s) => getExamGuide(s))
    .filter((g) => g !== undefined)
    .map((g) => ({ slug: g.slug, name: examShortName(g, locale) }));
  const faq = [
    { q: tl("q1", { law: name }), a: tr(law.summary, locale) },
    { q: tl("q2"), a: tl("a2") },
    { q: tl("q3", { law: name }), a: tl("a3") },
  ];
  const crumbs = [
    { name: t("seo.home_crumb"), path: "/" },
    { name: tl("crumb", { law: tr(law.shortName, locale) }), path },
  ];

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd
        data={[
          quizLd({
            name: tl("h1", { law: name }),
            description: tl("description", { law: name }),
            path,
            locale,
            teaches: name,
          }),
          breadcrumbLd(crumbs, locale),
          faqLd(faq),
        ]}
      />
      <Breadcrumbs locale={locale} label={t("seo.breadcrumbs")} items={crumbs} />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{tl("h1", { law: name })}</h1>
      <p className="text-muted-foreground mt-3 text-lg">
        {tl("intro", { law: name, n: items.length })}
      </p>
      <div className="mt-6">
        <SamplePlayer examSlug={law.sourceExam} items={items} />
      </div>

      <section aria-labelledby="law-structure" className="mt-12">
        <h2 id="law-structure" className="text-2xl font-bold">
          {tl("structureTitle", { law: name })}
        </h2>
        <p className="text-foreground/90 mt-2 leading-relaxed">{tr(law.summary, locale)}</p>
        <Card className="mt-4 overflow-x-auto p-0">
          <table className="w-full text-left text-sm">
            <thead className="border-border border-b">
              <tr>
                <th scope="col" className="px-4 py-3 font-semibold">
                  {tl("colPart")}
                </th>
                <th scope="col" className="px-4 py-3 font-semibold">
                  {tl("colArticles")}
                </th>
              </tr>
            </thead>
            <tbody>
              {law.structure.map((s) => (
                <tr key={s.articles} className="border-border border-b last:border-0">
                  <th scope="row" className="px-4 py-2 font-medium">
                    {tr(s.part, locale)}
                  </th>
                  <td className="text-muted-foreground px-4 py-2 whitespace-nowrap">
                    {s.articles}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </Card>
        <p className="text-muted-foreground mt-2 text-xs">
          <a href={law.boe.url} className="hover:underline" rel="noopener">
            {tl("source", { id: law.boe.id, date: law.verifiedOn })}
          </a>
        </p>
      </section>

      <section aria-labelledby="law-exams" className="mt-12">
        <h2 id="law-exams" className="text-2xl font-bold">
          {tl("examsTitle")}
        </h2>
        <p className="text-muted-foreground mt-1 text-sm">{tl("examsIntro", { law: name })}</p>
        <ul className="mt-4 grid gap-3 sm:grid-cols-2">
          {exams.map((e) => (
            <li key={e.slug}>
              <Link
                href={`/oposiciones/${e.slug}/test`}
                className="border-border hover:border-accent flex items-center justify-between gap-3 rounded-xl border p-4 transition-colors"
              >
                <span className="font-semibold">{t("seo.sample.cta", { exam: e.name })}</span>
                <ArrowRight className="text-accent size-5 shrink-0" aria-hidden />
              </Link>
            </li>
          ))}
        </ul>
      </section>

      <section aria-labelledby="law-faq" className="mt-12">
        <h2 id="law-faq" className="text-2xl font-bold">
          {tl("faqTitle")}
        </h2>
        <dl className="mt-4 space-y-5">
          {faq.map((f) => (
            <div key={f.q}>
              <dt className="font-semibold">{f.q}</dt>
              <dd className="text-foreground/90 mt-1">{f.a}</dd>
            </div>
          ))}
        </dl>
      </section>
    </div>
  );
}
