import type { Metadata } from "next";
import { ExamResourceLinks } from "@/components/seo/exam-resources";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { ScoreCalculator } from "@/components/seo/score-calculator";
import { examShortName, getExamGuide, tr } from "@/lib/seo/exam-guides";
import { JsonLd, breadcrumbLd, calculatorLd, faqLd } from "@/lib/seo/json-ld";
import { getScoreCalculator } from "@/lib/seo/score-calculators";
import { pageMetadata } from "@/lib/seo/site";

export const revalidate = 86400;

export function generateStaticParams() {
  return [];
}

function load(slug: string) {
  const calc = getScoreCalculator(slug);
  const guide = getExamGuide(slug);
  return calc && guide ? { calc, guide } : null;
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/oposiciones/[slug]/calcular-nota">): Promise<Metadata> {
  const { locale, slug } = await params;
  const d = load(slug);
  if (!d) return {};
  const t = await getTranslations({ locale, namespace: "seo.calc" });
  const exam = examShortName(d.guide, locale);
  return pageMetadata({
    path: `/oposiciones/${slug}/calcular-nota`,
    locale,
    title: t("title", {
      exam,
      year: slug === "correos-personal-laboral" ? d.calc.cutoffYear : "2026",
    }),
    description: t("description", {
      exam,
      penalty: d.calc.penalty === 0 ? "0" : "1/3",
    }),
    absoluteTitle: true,
  });
}

/**
 * Calculadora de nota (ADR-076): aciertos netos por parte frente a la última nota de corte
 * publicada. Responde a «calcular nota <oposición>». Sin datos nuevos: todo sale de la guía.
 */
export default async function ScoreCalculatorPage({
  params,
}: PageProps<"/[locale]/oposiciones/[slug]/calcular-nota">) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const d = load(slug);
  if (!d) notFound();
  const { calc, guide } = d;
  const t = await getTranslations();
  const tc = await getTranslations("seo.calc");
  const exam = examShortName(guide, locale);
  const path = `/oposiciones/${slug}/calcular-nota`;
  const nf = new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    maximumFractionDigits: 2,
  });
  const cutoffs = calc.parts
    .map((p) => tc("cutoffItem", { part: tr(p.name, locale), cutoff: nf.format(p.cutoff) }))
    .join("; ");
  const faq =
    calc.penalty === 0
      ? [
          {
            q: tc("q1", { exam }),
            a:
              locale === "ca"
                ? "A l'última convocatòria de Correus els errors no restaven. En blanc tampoc suma ni resta."
                : "En la última convocatoria de Correos los errores no restaban. En blanco tampoco suma ni resta.",
          },
          { q: tc("q2", { exam, year: calc.cutoffYear }), a: tc("a2", { cutoffs }) },
          {
            q: tc("q3"),
            a:
              locale === "ca"
                ? "Com que l'error no restava, deixar una pregunta en blanc no millora la nota respecte de contestar a l'atzar: de mitjana, una de cada quatre respostes a l'atzar és correcta."
                : "Como el error no restaba, dejar una pregunta en blanco no mejora la nota frente a contestar al azar: de media, una de cada cuatro respuestas al azar es correcta.",
          },
        ]
      : [
          { q: tc("q1", { exam }), a: tc("a1") },
          { q: tc("q2", { exam, year: calc.cutoffYear }), a: tc("a2", { cutoffs }) },
          { q: tc("q3"), a: tc("a3") },
        ];
  const crumbs = [
    { name: t("seo.home_crumb"), path: "/" },
    { name: t("nav.catalog"), path: "/oposiciones" },
    { name: exam, path: `/oposiciones/${slug}` },
    { name: tc("crumb"), path },
  ];

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd
        data={[
          calculatorLd({
            name: tc("h1", { exam }),
            description: tc("description", { exam, penalty: calc.penalty === 0 ? "0" : "1/3" }),
            path,
            locale,
          }),
          breadcrumbLd(crumbs, locale),
          faqLd(faq),
        ]}
      />
      <Breadcrumbs locale={locale} label={t("seo.breadcrumbs")} items={crumbs} />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{tc("h1", { exam })}</h1>
      <p className="text-muted-foreground mt-3 text-lg">{tc("intro")}</p>

      <div className="mt-6">
        <ScoreCalculator
          locale={locale}
          penalty={calc.penalty}
          cutoffYear={calc.cutoffYear}
          parts={calc.parts.map((p) => ({ ...p, name: tr(p.name, locale) }))}
        />
      </div>

      <section aria-labelledby="calc-how" className="mt-10">
        <h2 id="calc-how" className="text-2xl font-bold">
          {tc("howTitle")}
        </h2>
        <p className="text-foreground/90 mt-2 leading-relaxed">
          {calc.penalty === 0
            ? locale === "ca"
              ? `Encerts nets = encerts. Els errors no resten. Es compara amb el mínim d'encerts de l'última convocatòria publicada (${tr(calc.cutoffSource, locale)}).`
              : `Aciertos netos = aciertos. Los errores no restan. Se compara con el mínimo de aciertos de la última convocatoria publicada (${tr(calc.cutoffSource, locale)}).`
            : tc("how", { source: tr(calc.cutoffSource, locale) })}
        </p>
        <p className="text-muted-foreground mt-2 text-sm">{tc("warning")}</p>
      </section>

      <section aria-labelledby="calc-faq" className="mt-10">
        <h2 id="calc-faq" className="text-2xl font-bold">
          {tc("faqTitle")}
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

      <section aria-labelledby="calc-practice" className="mt-10">
        <h2 id="calc-practice" className="text-xl font-bold">
          {tc("practice")}
        </h2>
        <ul className="mt-3 space-y-2">
          <li>
            <Link
              href={`/oposiciones/${slug}/test`}
              className="text-accent inline-flex items-center gap-1 font-medium hover:underline"
            >
              {tc("testLink", { exam })} <ArrowRight className="size-4" aria-hidden />
            </Link>
          </li>
          <li>
            <Link
              href={`/oposiciones/${slug}`}
              className="text-accent inline-flex items-center gap-1 font-medium hover:underline"
            >
              {tc("guideLink")} <ArrowRight className="size-4" aria-hidden />
            </Link>
          </li>
        </ul>
      </section>

      <ExamResourceLinks slug={slug} exam={exam} locale={locale} exclude={["calc", "guide"]} />
    </div>
  );
}
