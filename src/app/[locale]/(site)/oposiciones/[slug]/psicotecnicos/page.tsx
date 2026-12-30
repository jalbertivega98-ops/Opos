import type { Metadata } from "next";
import { ExamResourceLinks } from "@/components/seo/exam-resources";
import { connection } from "next/server";
import { randomInt } from "node:crypto";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { PsychoTrainer } from "@/components/psycho/trainer";
import { isGoogleAuthEnabled } from "@/lib/auth/providers";
import { WorkedExamples } from "@/components/psycho/worked-examples";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { examHasPsychoMock } from "@/lib/catalog/exam-format";
import { availableTypes, difficultyPlan, generateItem } from "@/lib/learning/psycho/registry";
import { toPublicItem } from "@/lib/learning/psycho/types";
import { examShortName, getExamGuide, tr } from "@/lib/seo/exam-guides";
import {
  examPsychoAptitudes,
  examPsychoDescription,
  examPsychoExtraFaq,
  examPsychoSlugs,
  examPsychoTitle,
  getExamPsycho,
} from "@/lib/seo/exam-psycho";
import { JsonLd, faqLd, quizLd } from "@/lib/seo/json-ld";
import { psychoGuideByType } from "@/lib/seo/psycho-guides";
import { pageMetadata } from "@/lib/seo/site";

const DEMO_SIZE = 10;
/** Semilla fija de los ejemplos resueltos (uno por tipo): el texto no cambia entre visitas. */
const EXAMPLE_SEED = 20261211;
const EXAMPLE_LEVELS = [3, 4] as const;

/**
 * «Psicotécnicos de <oposición> gratis» (ADR-063): formato oficial de la prueba (de la
 * guía verificada), 10 ejercicios mezclando los tipos que la entrenan y enlaces a cada tipo.
 */
export async function generateMetadata({
  params,
}: PageProps<"/[locale]/oposiciones/[slug]/psicotecnicos">): Promise<Metadata> {
  const { locale, slug } = await params;
  const p = getExamPsycho(slug);
  if (!p) return {};
  const t = await getTranslations({ locale, namespace: "seo.examPsycho" });
  // En el título, sin el paréntesis final («(agente)»): que quepa en 70 caracteres (ADR-075).
  const exam = examShortName(p.guide, locale).replace(/\s*\([^)]*\)$/, "");
  return pageMetadata({
    path: `/oposiciones/${slug}/psicotecnicos`,
    locale,
    title: examPsychoTitle(slug, locale) ?? t("title", { exam }),
    description:
      examPsychoDescription(slug, locale) ??
      t("description", { exam, n: p.guide.psychoTypes.length }),
    absoluteTitle: true,
  });
}

export default async function ExamPsychoPage({
  params,
}: PageProps<"/[locale]/oposiciones/[slug]/psicotecnicos">) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const google = await isGoogleAuthEnabled();
  const p = getExamPsycho(slug);
  if (!p) notFound();
  const t = await getTranslations();
  const tp = await getTranslations("psycho.types");
  // Ejercicios nuevos en cada visita.
  await connection();

  const exam = examShortName(p.guide, locale);
  const path = `/oposiciones/${slug}/psicotecnicos`;
  const types = p.guide.psychoTypes.filter((type) => availableTypes().includes(type));
  if (types.length === 0) notFound();
  // Mezcla los tipos de la oposición, con dificultad creciente.
  const items = difficultyPlan(DEMO_SIZE).map((d, i) =>
    toPublicItem(generateItem(types[i % types.length], randomInt(0, 2 ** 32), d)),
  );

  // FAQ solo con datos ya verificados de la guía (ADR-082): formato oficial y tipos.
  const typeNames = types.map((type) => tp(`${type}.name`)).join(", ");
  const faq = [
    ...(p.part
      ? [
          {
            q: t("seo.examPsycho.faqFormatQ", { exam }),
            a: `${tr(p.part.name, locale)}: ${tr(p.part.detail, locale)}`,
          },
        ]
      : []),
    {
      q: t("seo.examPsycho.faqTypesQ", { exam }),
      a: `${typeNames}. ${tr(p.guide.psychoNote, locale)}`,
    },
    ...examPsychoExtraFaq(slug, locale),
    { q: t("seo.examPsycho.faqFreeQ", { exam }), a: t("seo.examPsycho.faqFreeA", { exam }) },
  ];
  const aptitudes = examPsychoAptitudes(slug, locale);
  // Ejemplos resueltos en el HTML (ADR-083): dos por tipo (ADR-102), uno de dificultad media
  // y otro difícil, con solución y explicación. Semillas fijas: siempre los mismos.
  const examples = types.flatMap((type, i) =>
    EXAMPLE_LEVELS.map((level, k) => {
      const it = generateItem(type, EXAMPLE_SEED + i + k * 100, level);
      return {
        type,
        label: `${tp(`${type}.name`)} · ${k + 1}`,
        presentation: it.presentation,
        options: it.options,
        solution: it.answerIndex,
        explanation: it.explanation,
      };
    }),
  );
  // Enlazado interno entre las páginas de psicotécnicos de cada oposición.
  const others = examPsychoSlugs()
    .filter((s) => s !== slug)
    .map((s) => ({ slug: s, guide: getExamGuide(s) }))
    .filter((o) => !!o.guide);

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd data={faqLd(faq)} />
      <JsonLd
        data={quizLd({
          name: t("seo.examPsycho.h1", { exam }),
          description: t("seo.examPsycho.description", { exam, n: types.length }),
          path,
          locale,
          teaches: t("seo.examPsycho.teaches", { exam }),
        })}
      />
      <Breadcrumbs
        locale={locale}
        label={t("seo.breadcrumbs")}
        items={[
          { name: t("seo.home_crumb"), path: "/" },
          { name: t("nav.catalog"), path: "/oposiciones" },
          { name: exam, path: `/oposiciones/${slug}` },
          { name: t("seo.examPsycho.crumb"), path },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{t("seo.examPsycho.h1", { exam })}</h1>
      <p className="text-muted-foreground mt-3 text-lg">{t("seo.examPsycho.intro", { exam })}</p>

      {p.part && (
        <Card className="mt-6" data-testid="official-format">
          <h2 className="text-lg font-semibold">{t("seo.examPsycho.official")}</h2>
          <p className="mt-1 text-sm font-medium">{tr(p.part.name, locale)}</p>
          <p className="text-muted-foreground mt-1">{tr(p.part.detail, locale)}</p>
          <p className="mt-2 text-sm">{t("seo.examPsycho.trainedBy", { types: typeNames })}</p>
          <p className="text-muted-foreground mt-3 text-xs">
            {t("seo.examPsycho.verified", { date: p.guide.verifiedOn })}{" "}
            <Link href={`/oposiciones/${slug}`} className="text-accent hover:underline">
              {t("seo.examPsycho.sources")}
            </Link>
          </p>
        </Card>
      )}

      {aptitudes.length > 0 && (
        <section aria-labelledby="aptitudes" className="mt-10" data-testid="psycho-aptitudes">
          <h2 id="aptitudes" className="text-2xl font-bold">
            {t("seo.examPsycho.aptitudesTitle", { exam })}
          </h2>
          <p className="text-muted-foreground mt-1 text-sm">{t("seo.examPsycho.aptitudesNote")}</p>
          <div className="border-border mt-4 overflow-x-auto rounded-xl border">
            <table className="w-full text-sm">
              <thead className="bg-surface">
                <tr>
                  <th scope="col" className="px-3 py-2 text-left font-semibold">
                    {t("seo.examPsycho.aptitudeCol")}
                  </th>
                  <th scope="col" className="px-3 py-2 text-left font-semibold">
                    {t("seo.examPsycho.typesCol")}
                  </th>
                </tr>
              </thead>
              <tbody>
                {aptitudes.map((a) => (
                  <tr key={a.aptitude} className="border-border border-t">
                    <th scope="row" className="px-3 py-2 text-left font-medium">
                      {a.aptitude}
                    </th>
                    <td className="px-3 py-2">
                      {a.types.map((ty, i) => {
                        const g = psychoGuideByType(ty);
                        return (
                          <span key={ty}>
                            {i > 0 && ", "}
                            {g ? (
                              <Link
                                href={`/psicotecnicos/${g.slug}`}
                                className="text-accent hover:underline"
                              >
                                {tp(`${ty}.name`)}
                              </Link>
                            ) : (
                              tp(`${ty}.name`)
                            )}
                          </span>
                        );
                      })}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      )}

      <section aria-labelledby="practice" className="mt-10">
        <h2 id="practice" className="text-2xl font-bold">
          {t("seo.examPsycho.practice")}
        </h2>
        <p className="text-muted-foreground mt-1 text-sm">{t("seo.examPsycho.practiceNote")}</p>
        <div className="mt-6">
          <PsychoTrainer items={items} mode={{ kind: "demo" }} google={google} />
        </div>
      </section>

      <section
        aria-labelledby="psycho-examples"
        className="mt-12"
        data-testid="exam-psycho-examples"
      >
        <h2 id="psycho-examples" className="text-2xl font-bold">
          {t("seo.examPsycho.examples", { exam })}
        </h2>
        <p className="text-muted-foreground mt-1 text-sm">{t("seo.examPsycho.examplesNote")}</p>
        <WorkedExamples type={types[0]} items={examples} />
        <Link
          href="/psicotecnicos/pdf"
          className="text-accent mt-4 inline-flex items-center gap-1 text-sm font-semibold"
          data-testid="psycho-pdf-link"
        >
          {t("seo.psychoHub.pdfLink")} <ArrowRight aria-hidden className="size-4" />
        </Link>
      </section>

      <section aria-labelledby="types" className="mt-12">
        <h2 id="types" className="text-2xl font-bold">
          {t("seo.examPsycho.types", { exam })}
        </h2>
        <p className="text-muted-foreground mt-1 text-sm">{tr(p.guide.psychoNote, locale)}</p>
        <ul className="mt-4 grid gap-3 sm:grid-cols-2">
          {types.map((type) => {
            const g = psychoGuideByType(type);
            if (!g) return null;
            return (
              <li key={type}>
                <Link
                  href={`/psicotecnicos/${g.slug}`}
                  className="border-border hover:border-accent flex items-center justify-between gap-3 rounded-xl border p-4 transition-colors"
                >
                  <span>
                    <span className="block font-semibold">{tp(`${type}.name`)}</span>
                    <span className="text-muted-foreground text-sm">
                      {t("seo.examPsycho.typeHint")}
                    </span>
                  </span>
                  <ArrowRight className="text-accent size-5 shrink-0" aria-hidden />
                </Link>
              </li>
            );
          })}
        </ul>
      </section>

      {examHasPsychoMock(slug) && (
        <Card className="mt-12">
          <h2 className="text-xl font-bold">{t("seo.examPsycho.mock", { exam })}</h2>
          <p className="text-muted-foreground mt-1">{t("seo.examPsycho.mockHint")}</p>
          <Button asChild variant="accent" size="lg" className="mt-4">
            <Link href={`/app/onboarding?exam=${slug}`}>{t("seo.examPsycho.register")}</Link>
          </Button>
        </Card>
      )}

      <section aria-labelledby="psycho-faq" className="mt-12" data-testid="exam-psycho-faq">
        <h2 id="psycho-faq" className="text-2xl font-bold">
          {t("seo.examPsycho.faqTitle")}
        </h2>
        <dl className="mt-4 space-y-5">
          {faq.map(({ q, a }) => (
            <div key={q}>
              <dt className="font-semibold">{q}</dt>
              <dd className="text-foreground/90 mt-1 leading-relaxed">{a}</dd>
            </div>
          ))}
        </dl>
      </section>

      {others.length > 0 && (
        <section aria-labelledby="psycho-others" className="mt-12">
          <h2 id="psycho-others" className="text-xl font-bold">
            {t("seo.examPsycho.others")}
          </h2>
          <ul className="mt-3 flex flex-wrap gap-2">
            {others.map((o) => (
              <li key={o.slug}>
                <Link
                  href={`/oposiciones/${o.slug}/psicotecnicos`}
                  className="border-border hover:border-accent inline-block rounded-full border px-3 py-1 text-sm transition-colors"
                >
                  {t("seo.examPsycho.h1", {
                    exam: examShortName(o.guide!, locale).replace(/\s*\([^)]*\)$/, ""),
                  })}
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      <ExamResourceLinks slug={slug} exam={exam} locale={locale} exclude={["psycho", "guide"]} />

      <p className="mt-8">
        <Link
          href={`/oposiciones/${slug}`}
          className="text-accent inline-flex items-center gap-1 font-medium hover:underline"
        >
          {t("seo.examPsycho.guide", { exam })} <ArrowRight className="size-4" aria-hidden />
        </Link>
      </p>
    </div>
  );
}
