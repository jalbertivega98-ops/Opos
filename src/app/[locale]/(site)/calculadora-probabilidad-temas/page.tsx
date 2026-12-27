import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { TopicProbabilityCalculator } from "@/components/seo/topic-probability-calculator";
import { JsonLd, calculatorLd, faqLd } from "@/lib/seo/json-ld";
import { probabilityAtLeast, topicsNeeded } from "@/lib/seo/topic-probability";
import { pageMetadata } from "@/lib/seo/site";

const PATH = "/calculadora-probabilidad-temas";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/calculadora-probabilidad-temas">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.topicCalc" });
  return pageMetadata({
    path: PATH,
    locale,
    title: t("title"),
    description: t("description"),
    absoluteTitle: true,
  });
}

/**
 * Calculadora de probabilidad de temas (ADR-082): responde a «calcular probabilidad temas
 * oposiciones». Solo matemáticas (hipergeométrica): no usa ningún dato de convocatoria.
 */
export default async function TopicProbabilityPage({
  params,
}: PageProps<"/[locale]/calculadora-probabilidad-temas">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("seo.topicCalc");
  const ts = await getTranslations("seo");
  const pct = (p: number) =>
    new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", {
      style: "percent",
      maximumFractionDigits: 1,
    }).format(p);
  // Ejemplo calculado, no escrito a mano: 60 temas, 30 estudiados, salen 2.
  const example = pct(probabilityAtLeast({ total: 60, studied: 30, drawn: 2, need: 1 }));
  const faq = [
    { q: t("q1"), a: t("a1") },
    { q: t("q2"), a: t("a2", { p: example }) },
    {
      q: t("q4"),
      a: t("a4", {
        k90: topicsNeeded({ total: 60, drawn: 2, need: 1 }, 0.9),
        k95: topicsNeeded({ total: 60, drawn: 2, need: 1 }, 0.95),
      }),
    },
    { q: t("q5"), a: t("a5") },
    { q: t("q3"), a: t("a3") },
  ];

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd
        data={[
          calculatorLd({ name: t("h1"), description: t("description"), path: PATH, locale }),
          faqLd(faq),
        ]}
      />
      <Breadcrumbs
        locale={locale}
        label={ts("breadcrumbs")}
        items={[
          { name: ts("home_crumb"), path: "/" },
          { name: t("crumb"), path: PATH },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{t("h1")}</h1>
      <p className="text-muted-foreground mt-3 text-lg">{t("intro")}</p>

      <div className="mt-8">
        <TopicProbabilityCalculator locale={locale} />
      </div>

      <section aria-labelledby="topic-how" className="mt-10">
        <h2 id="topic-how" className="text-2xl font-bold">
          {t("howTitle")}
        </h2>
        <p className="text-foreground/90 mt-2 leading-relaxed">{t("how")}</p>
        <p className="text-foreground/90 mt-2 leading-relaxed">{t("example", { p: example })}</p>
      </section>

      <section aria-labelledby="topic-faq" className="mt-10">
        <h2 id="topic-faq" className="text-2xl font-bold">
          {t("faqTitle")}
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

      <p className="mt-10">
        <Link
          href="/oposiciones"
          className="text-accent inline-flex items-center gap-1 font-medium hover:underline"
        >
          {t("more")} <ArrowRight className="size-4" aria-hidden />
        </Link>
      </p>
    </div>
  );
}
