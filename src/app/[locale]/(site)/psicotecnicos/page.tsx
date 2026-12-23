import type { Metadata } from "next";
import { randomInt } from "node:crypto";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { PsychoTrainer } from "@/components/psycho/trainer";
import { WorkedExamples } from "@/components/psycho/worked-examples";
import { availableTypes, difficultyPlan, generateItem } from "@/lib/learning/psycho/registry";
import { toPublicItem, type PsychoType } from "@/lib/learning/psycho/types";
import { examShortName, getExamGuide } from "@/lib/seo/exam-guides";
import { examPsychoSlugs } from "@/lib/seo/exam-psycho";
import { psychoGuideByType, tr } from "@/lib/seo/psycho-guides";
import { pageMetadata } from "@/lib/seo/site";
import { JsonLd, breadcrumbLd, faqLd, itemListLd } from "@/lib/seo/json-ld";
import { cn } from "@/lib/utils";

/** Tipos con ejemplo resuelto fijo en el índice (los más habituales en las bases). */
const HUB_EXAMPLE_TYPES: PsychoType[] = [
  "series",
  "letters",
  "numeric",
  "analogies",
  "matrices",
  "spatial",
  "percentages",
  "spelling",
];
const HUB_EXAMPLE_SEED = 20261221;

export async function generateMetadata({
  params,
  searchParams,
}: PageProps<"/[locale]/psicotecnicos">): Promise<Metadata> {
  const { locale } = await params;
  const { tipo } = await searchParams;
  const t = await getTranslations({ locale, namespace: "seo.psycho" });
  // ?tipo=… sigue funcionando, pero su versión canónica es la URL limpia (ADR-101): la
  // página del tipo (series incluida) o, si el valor no existe, /psicotecnicos. Canonical y
  // hreflang apuntan juntos a esa URL para que Google no indexe las variantes con parámetro.
  const guide = typeof tipo === "string" ? psychoGuideByType(tipo) : undefined;
  if (guide) {
    return pageMetadata({
      path: `/psicotecnicos/${guide.slug}`,
      locale,
      title: tr(guide.title, locale),
      description: tr(guide.description, locale),
    });
  }
  return pageMetadata({
    path: "/psicotecnicos",
    locale,
    title: t("title"),
    description: t("description"),
    absoluteTitle: false,
  });
}

const DEMO_SIZE = 10;

/** Los chips enlazan a la página canónica de cada tipo, no a ?tipo=… (ADR-071). */
function chipHref(ty: PsychoType): string {
  if (ty === "series") return "/psicotecnicos";
  const g = psychoGuideByType(ty);
  return g ? `/psicotecnicos/${g.slug}` : `/psicotecnicos?tipo=${ty}`;
}

export default async function PsychoDemoPage({
  params,
  searchParams,
}: PageProps<"/[locale]/psicotecnicos">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const { tipo } = await searchParams;
  const t = await getTranslations("psycho");
  const ts = await getTranslations("seo.psychoType");
  const tseo = await getTranslations("seo");
  const th = await getTranslations("seo.psychoHub");
  const types = availableTypes();
  // Guía breve y FAQ del índice (ADR-089): contenido propio y genérico; lo de cada
  // oposición se enlaza a su página, que sale de la guía verificada.
  const hubFaq = (["q1", "q2", "q3", "q4"] as const).map((q) => ({
    q: th(`faq.${q}`),
    a: th(`faq.${q.replace("q", "a")}`, { n: types.length }),
  }));
  const type: PsychoType = types.includes(tipo as PsychoType) ? (tipo as PsychoType) : "series";

  // Semillas aleatorias en servidor; al cliente solo llega la vista pública (sin respuesta).
  const items = difficultyPlan(DEMO_SIZE).map((d) =>
    toPublicItem(generateItem(type, randomInt(0, 2 ** 32), d)),
  );
  // Ejemplos resueltos fijos en el HTML (ADR-102): uno de cada tipo frecuente, con solución.
  const tt = await getTranslations("psycho.types");
  const hubExamples = HUB_EXAMPLE_TYPES.filter((ty) => types.includes(ty)).map((ty, i) => {
    const it = generateItem(ty, HUB_EXAMPLE_SEED + i, 3);
    return {
      type: ty,
      label: tt(`${ty}.name`),
      presentation: it.presentation,
      options: it.options,
      solution: it.answerIndex,
      explanation: it.explanation,
    };
  });
  // Psicotécnicos de cada oposición con esa prueba (ADR-082): enlazado interno desde el índice.
  const byExam = examPsychoSlugs().flatMap((slug) => {
    const g = getExamGuide(slug);
    // Sin el paréntesis final («(agente)»), como en el título de su página.
    return g ? [{ slug, name: examShortName(g, locale).replace(/\s*\([^)]*\)$/, "") }] : [];
  });
  return (
    <div className="mx-auto max-w-2xl px-4 py-10 sm:py-14">
      {/* Índice de psicotécnicos para buscadores e IA (ADR-072). */}
      <JsonLd
        data={[
          breadcrumbLd(
            [
              { name: tseo("home_crumb"), path: "/" },
              { name: t("title"), path: "/psicotecnicos" },
            ],
            locale,
          ),
          itemListLd(
            ts("allTypes"),
            types.flatMap((ty) => {
              const g = psychoGuideByType(ty);
              return g ? [{ name: tr(g.title, locale), path: `/psicotecnicos/${g.slug}` }] : [];
            }),
            locale,
          ),
          faqLd(hubFaq),
        ]}
      />
      <h1 className="text-3xl font-bold">{th("h1")}</h1>
      <p className="text-muted-foreground mt-2">{t("subtitle")}</p>
      {types.length > 1 && (
        <nav aria-label={t("typesLabel")} className="mt-6 flex flex-wrap gap-2">
          {types.map((ty) => (
            <Link
              key={ty}
              href={chipHref(ty)}
              aria-current={ty === type ? "page" : undefined}
              className={cn(
                "border-border rounded-full border px-3 py-1 text-sm",
                ty === type ? "bg-accent text-accent-foreground border-accent" : "hover:bg-surface",
              )}
            >
              {t(`types.${ty}.name`)}
            </Link>
          ))}
        </nav>
      )}
      <div className="mt-8">
        <PsychoTrainer key={type} items={items} mode={{ kind: "demo" }} />
      </div>

      {byExam.length > 0 && (
        <section aria-labelledby="psycho-by-exam" className="mt-14" data-testid="psycho-by-exam">
          <h2 id="psycho-by-exam" className="text-2xl font-bold">
            {ts("byExam")}
          </h2>
          <p className="text-muted-foreground mt-1 text-sm">{ts("byExamIntro")}</p>
          <ul className="mt-4 grid gap-3 sm:grid-cols-2">
            {byExam.map(({ slug, name }) => (
              <li key={slug}>
                <Link
                  href={`/oposiciones/${slug}/psicotecnicos`}
                  className="group border-border hover:border-accent flex h-full items-center justify-between gap-2 rounded-2xl border p-4 font-semibold"
                >
                  <span className="group-hover:text-accent">
                    {tseo("examPsycho.h1", { exam: name })}
                  </span>
                  <ArrowRight className="size-4 shrink-0" aria-hidden />
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      {/* Guías por tipo: contenido rastreable y enlaces internos (ADR-025). */}
      <section aria-labelledby="psycho-types" className="mt-14">
        <h2 id="psycho-types" className="text-2xl font-bold">
          {ts("allTypes")}
        </h2>
        <ul className="mt-4 grid gap-3 sm:grid-cols-2">
          {types.map((ty) => {
            const g = psychoGuideByType(ty);
            if (!g) return null;
            return (
              <li key={ty}>
                <Link
                  href={`/psicotecnicos/${g.slug}`}
                  className="group border-border hover:border-accent flex h-full flex-col gap-1 rounded-2xl border p-4"
                >
                  <span className="group-hover:text-accent inline-flex items-center gap-1 font-semibold">
                    {tr(g.title, locale)} <ArrowRight className="size-4" aria-hidden />
                  </span>
                  <span className="text-muted-foreground text-sm">
                    {t(`types.${ty}.description`)}
                  </span>
                </Link>
              </li>
            );
          })}
        </ul>
      </section>

      {hubExamples.length > 0 && (
        <section
          aria-labelledby="psycho-hub-examples"
          className="mt-14"
          data-testid="psycho-hub-examples"
        >
          <h2 id="psycho-hub-examples" className="text-2xl font-bold">
            {th("examplesTitle")}
          </h2>
          <p className="text-muted-foreground mt-1 text-sm">{th("examplesNote")}</p>
          <WorkedExamples type={hubExamples[0].type} items={hubExamples} />
          <Link
            href="/psicotecnicos/pdf"
            className="text-accent mt-4 inline-flex items-center gap-1 text-sm font-semibold"
            data-testid="psycho-pdf-link"
          >
            {th("pdfLink")} <ArrowRight aria-hidden className="size-4" />
          </Link>
        </section>
      )}

      <section aria-labelledby="psycho-what" className="mt-14" data-testid="psycho-hub-guide">
        <h2 id="psycho-what" className="text-2xl font-bold">
          {th("whatTitle")}
        </h2>
        <p className="mt-3 leading-relaxed">{th("what", { n: types.length })}</p>
        <h3 className="mt-6 text-lg font-semibold">{th("howTitle")}</h3>
        <ol className="mt-2 list-decimal space-y-2 pl-5">
          {(["how1", "how2", "how3", "how4"] as const).map((k) => (
            <li key={k}>{th(k)}</li>
          ))}
        </ol>
      </section>

      <section aria-labelledby="psycho-hub-faq" className="mt-14" data-testid="psycho-hub-faq">
        <h2 id="psycho-hub-faq" className="text-2xl font-bold">
          {th("faqTitle")}
        </h2>
        <dl className="mt-4 space-y-5">
          {hubFaq.map(({ q, a }) => (
            <div key={q}>
              <dt className="font-semibold">{q}</dt>
              <dd className="text-foreground/90 mt-1 leading-relaxed">{a}</dd>
            </div>
          ))}
        </dl>
      </section>
    </div>
  );
}
