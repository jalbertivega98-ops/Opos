import type { Metadata } from "next";
import { ExamResourceLinks } from "@/components/seo/exam-resources";
import { notFound } from "next/navigation";
import { getFormatter, getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight, ExternalLink } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { PhysicalCalculator } from "@/components/seo/physical-calculator";
import { getExamBody, localized } from "@/lib/catalog/queries";
import { examShortName, getExamGuide } from "@/lib/seo/exam-guides";
import { JsonLd, calculatorLd, faqLd } from "@/lib/seo/json-ld";
import {
  formatTime,
  getPhysicalGuide,
  guideMax,
  scaleFor,
  type PhysicalGuide,
  type PhysicalExercise,
  type Sex,
} from "@/lib/seo/physical-tests";
import { tr } from "@/lib/seo/psycho-guides";
import { pageMetadata } from "@/lib/seo/site";

/**
 * Guía de la prueba física de una oposición (ADR-052): ejercicios, normas y
 * baremos de las bases oficiales, con una calculadora orientativa de la nota.
 */
/** Página estática (ISR): se genera en la primera visita y se renueva cada 10 minutos (ADR-060). */
export const revalidate = 600;

export function generateStaticParams() {
  return [];
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/oposiciones/[slug]/prueba-fisica">): Promise<Metadata> {
  const { locale, slug } = await params;
  const guide = getPhysicalGuide(slug);
  if (!guide) return {};
  return pageMetadata({
    path: `/oposiciones/${slug}/prueba-fisica`,
    locale,
    title: tr(guide.seoTitle, locale),
    description: tr(guide.seoDescription, locale),
    absoluteTitle: true,
  });
}

/** Marca de la tabla con el signo de la fila 0 o 10 («>21,5», «<16,3»). */
function cell(value: number, sign: "<" | ">" | "", locale: string) {
  const n = value.toLocaleString(locale === "ca" ? "ca-ES" : "es-ES");
  return `${sign}${n}`;
}

/**
 * Celda del baremo para los puntos `p`. Los tiempos en minutos (Bombers) se
 * muestran como en las bases: «≥ 6'06"», «6'00" a 6'05"», «≤ 3'56"».
 */
function scaleCell(
  guide: PhysicalGuide,
  ex: PhysicalExercise,
  sex: Sex,
  older: boolean,
  p: number,
  locale: string,
  to: string,
) {
  const s = scaleFor(guide, ex, sex, older);
  const unit = s.pointStep ?? 1;
  const max = s.max ?? 10;
  const i = Math.round(p / unit) - 1;
  if (ex.time) {
    if (p === 0) return `≥ ${formatTime(s.steps[0] + 1)}`;
    if (p === max) return `${s.top.strict ? "<" : "≤"} ${formatTime(s.top.value)}`;
    const better = i + 1 < s.steps.length ? s.steps[i + 1] : s.top.value;
    return `${formatTime(better + 1)} ${to} ${formatTime(s.steps[i])}`;
  }
  const worse = ex.lowerIsBetter ? ">" : "<";
  const better = ex.lowerIsBetter ? "<" : ">";
  if (p === 0) return cell(s.steps[0], worse, locale);
  if (p === max) return cell(s.top.value, s.top.strict ? better : "", locale);
  return cell(s.steps[i], "", locale);
}

export default async function PhysicalTestPage({
  params,
}: PageProps<"/[locale]/oposiciones/[slug]/prueba-fisica">) {
  const { locale, slug } = await params;
  setRequestLocale(locale);
  const guide = getPhysicalGuide(slug);
  if (!guide) notFound();
  const exam = await getExamBody(slug);
  if (!exam) notFound();
  const t = await getTranslations();
  const format = await getFormatter();
  const name = localized(locale, exam.name, exam.name_ca);
  const path = `/oposiciones/${slug}/prueba-fisica`;
  const faq = guide.faq.map(({ q, a }) => ({ q: tr(q, locale), a: tr(a, locale) }));
  const verified = format.dateTime(new Date(`${guide.verifiedOn}T12:00:00Z`), {
    day: "numeric",
    month: "long",
    year: "numeric",
  });
  const sexes: Sex[] = guide.groups ? ["women", "men"] : ["men", "women"];
  const groupName = (sex: Sex) =>
    guide.groups ? tr(guide.groups[sex], locale) : t(`seo.physical.${sex}`);
  // Filas del baremo: de punto en punto o de medio en medio (Bombers)
  const unit = guide.exercises[0]?.scale.men.pointStep ?? 1;
  const max = guideMax(guide);
  const rows = Array.from({ length: Math.round(max / unit) + 1 }, (_, i) => i * unit);
  // Tablas por sexo y, si el baremo cambia con la edad (Guardia Urbana), por tramo de edad.
  const tables = sexes.flatMap((sex) =>
    guide.olderFrom
      ? [
          {
            sex,
            older: false,
            id: `${sex}-young`,
            caption: `${groupName(sex)} · ${t("seo.physical.ageYounger", { age: guide.olderFrom - 1 })}`,
          },
          {
            sex,
            older: true,
            id: `${sex}-older`,
            caption: `${groupName(sex)} · ${t("seo.physical.ageOlder", { age: guide.olderFrom })}`,
          },
        ]
      : [{ sex, older: false, id: sex, caption: groupName(sex) }],
  );
  const fmtPoints = (n: number) => n.toLocaleString(locale === "ca" ? "ca-ES" : "es-ES");
  // Resumen y fechas (ADR-083): solo datos ya verificados de las guías.
  const exerciseNames = format.list(
    guide.exercises.map((ex) => tr(ex.name, locale).split(" (")[0]),
    { type: "conjunction" },
  );
  const examGuide = getExamGuide(slug);
  const dates = (examGuide?.calendar ?? []).filter((c) => /f[ií]sic/i.test(c.label.es));

  return (
    <div className="mx-auto max-w-4xl px-4 py-10 sm:py-14">
      <JsonLd
        data={[
          faqLd(faq),
          calculatorLd({
            name: t("seo.physical.calculatorName", { exam: name }),
            description: t("seo.physical.calculatorIntro"),
            path,
            locale,
          }),
        ]}
      />
      <Breadcrumbs
        locale={locale}
        label={t("seo.breadcrumbs")}
        items={[
          { name: t("seo.home_crumb"), path: "/" },
          { name: t("nav.catalog"), path: "/oposiciones" },
          { name, path: `/oposiciones/${slug}` },
          { name: t("seo.physical.crumb"), path },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{tr(guide.h1, locale)}</h1>
      <p className="text-muted-foreground mt-3 text-lg">{tr(guide.intro, locale)}</p>

      <div className="bg-surface-2 mt-6 rounded-2xl p-5" data-testid="physical-summary">
        <p className="font-semibold">{t("seo.physical.summary")}</p>
        <p className="mt-1">
          {guide.weights
            ? t("seo.physical.summaryTextWeighted", {
                exam: name,
                n: guide.exercises.length,
                list: exerciseNames,
                max,
                weights: format.list(
                  guide.weights.map((w) => `${Math.round(w * 100)} %`),
                  { type: "conjunction" },
                ),
              })
            : t("seo.physical.summaryText", {
                exam: name,
                n: guide.exercises.length,
                list: exerciseNames,
              })}{" "}
          {guide.minPerExercise > 0
            ? t("seo.physical.summaryPass", {
                pass: fmtPoints(guide.passMark),
                min: guide.minPerExercise,
              })
            : t("seo.physical.summaryPassNoMin", { pass: fmtPoints(guide.passMark) })}
        </p>
      </div>

      <dl className="border-border mt-8 divide-y rounded-2xl border">
        {guide.facts.map((f) => (
          <div key={f.label.es} className="grid gap-1 px-5 py-3 sm:grid-cols-[12rem_1fr]">
            <dt className="text-muted-foreground text-sm font-medium">{tr(f.label, locale)}</dt>
            <dd>{tr(f.value, locale)}</dd>
          </div>
        ))}
      </dl>

      {dates.length > 0 && examGuide && (
        <section aria-labelledby="pf-when" className="mt-10" data-testid="physical-dates">
          <h2 id="pf-when" className="text-2xl font-bold">
            {t("seo.physical.when")}
          </h2>
          <ul className="mt-3 grid gap-1">
            {dates.map((d) => (
              <li key={d.label.es}>
                <strong>{tr(d.label, locale)}:</strong> {tr(d.value, locale)}
              </li>
            ))}
          </ul>
          <p className="text-muted-foreground mt-2 text-sm">{tr(examGuide.calendarNote, locale)}</p>
        </section>
      )}

      <section aria-labelledby="pf-calc" className="mt-10">
        <h2 id="pf-calc" className="text-2xl font-bold">
          {t("seo.physical.calculator")}
        </h2>
        <p className="text-muted-foreground mt-2">{t("seo.physical.calculatorIntro")}</p>
        <div className="mt-4">
          <PhysicalCalculator examSlug={slug} />
        </div>
      </section>

      <section aria-labelledby="pf-scoring" className="mt-10">
        <h2 id="pf-scoring" className="text-2xl font-bold">
          {t("seo.physical.scoring")}
        </h2>
        <ul className="mt-4 grid list-disc gap-2 pl-5">
          {guide.scoring.map((s) => (
            <li key={s.es}>{tr(s, locale)}</li>
          ))}
        </ul>
      </section>

      <section aria-labelledby="pf-exercises" className="mt-10">
        <h2 id="pf-exercises" className="text-2xl font-bold">
          {t("seo.physical.exercises")}
        </h2>
        <div className="mt-4 grid gap-6">
          {guide.exercises.map((ex, i) => (
            <article key={ex.key} className="border-border rounded-2xl border p-5">
              <h3 className="text-lg font-semibold">
                {i + 1}. {tr(ex.name, locale)}
              </h3>
              <p className="text-muted-foreground mt-1">{tr(ex.goal, locale)}</p>
              <ol className="mt-3 grid list-decimal gap-1 pl-5">
                {ex.description.map((d) => (
                  <li key={d.es}>{tr(d, locale)}</li>
                ))}
              </ol>
              <h4 className="mt-4 font-semibold">{t("seo.physical.rules")}</h4>
              <ul className="mt-1 grid list-disc gap-1 pl-5">
                {ex.rules.map((r) => (
                  <li key={r.es}>{tr(r, locale)}</li>
                ))}
              </ul>
              <p className="mt-3 text-sm">
                <strong>{t("seo.physical.attempts")}</strong> {tr(ex.attempts, locale)}
              </p>
            </article>
          ))}
        </div>
      </section>

      <section aria-labelledby="pf-scales" className="mt-10">
        <h2 id="pf-scales" className="text-2xl font-bold">
          {t("seo.physical.scales")}
        </h2>
        <p className="text-muted-foreground mt-2">{t("seo.physical.scalesIntro", { max })}</p>
        <div className="mt-4 grid gap-6 md:grid-cols-2">
          {tables.map(({ sex, older, id, caption }) => (
            <div key={id} className="overflow-x-auto">
              <table className="border-border w-full border text-sm" data-testid={`scale-${id}`}>
                <caption className="mb-2 text-left font-semibold">{caption}</caption>
                <thead>
                  <tr className="bg-surface-2">
                    <th scope="col" className="px-2 py-1 text-left">
                      {t("seo.physical.pointsCol")}
                    </th>
                    {guide.exercises.map((ex) => (
                      <th key={ex.key} scope="col" className="px-2 py-1 text-left">
                        {tr(ex.name, locale).split(" (")[0]}
                        <span className="text-muted-foreground block text-xs font-normal">
                          {tr(ex.unit, locale)}
                        </span>
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {rows.map((p) => (
                    <tr key={p} className="border-border border-t">
                      <th scope="row" className="px-2 py-1 text-left tabular-nums">
                        {fmtPoints(p)}
                      </th>
                      {guide.exercises.map((ex) => (
                        <td key={ex.key} className="px-2 py-1 whitespace-nowrap tabular-nums">
                          {scaleCell(guide, ex, sex, older, p, locale, t("seo.physical.to"))}
                        </td>
                      ))}
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ))}
        </div>
      </section>

      <section aria-labelledby="pf-after" className="mt-10">
        <h2 id="pf-after" className="text-2xl font-bold">
          {t("seo.physical.after")}
        </h2>
        <p className="mt-3">{tr(guide.after, locale)}</p>
        <Link
          href={`/oposiciones/${slug}`}
          className="border-border hover:border-accent mt-4 flex items-center justify-between gap-4 rounded-xl border p-4 transition-colors"
        >
          <span className="font-semibold">{t("seo.physical.backToExam", { exam: name })}</span>
          <ArrowRight className="text-accent size-5 shrink-0" aria-hidden />
        </Link>
      </section>

      <section aria-labelledby="pf-faq" className="mt-10">
        <h2 id="pf-faq" className="text-2xl font-bold">
          {t("seo.physical.faq")}
        </h2>
        <div className="mt-4">
          <FaqList items={faq} />
        </div>
      </section>

      <section aria-labelledby="pf-sources" className="mt-10">
        <h2 id="pf-sources" className="text-2xl font-bold">
          {t("seo.physical.sources")}
        </h2>
        <ul className="mt-3 grid gap-2">
          {guide.sources.map((s) => (
            <li key={s.url}>
              <a
                href={s.url}
                target="_blank"
                rel="noopener noreferrer"
                className="text-accent inline-flex items-center gap-1 underline-offset-4 hover:underline"
              >
                {s.title}
                <ExternalLink className="size-3.5" aria-hidden />
              </a>
            </li>
          ))}
        </ul>
        <p className="text-muted-foreground mt-4 text-sm">
          {t("seo.guide.verified", { date: verified })}
        </p>
      </section>

      <ExamResourceLinks
        slug={slug}
        exam={
          examGuide ? examShortName(examGuide, locale) : localized(locale, exam.name, exam.name_ca)
        }
        locale={locale}
        exclude={["physical"]}
      />
    </div>
  );
}
