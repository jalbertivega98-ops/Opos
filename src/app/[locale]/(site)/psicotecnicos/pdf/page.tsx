import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { ArrowRight } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { PrintButton, PrintableSheet } from "@/components/psycho/printable-sheet";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { FaqList } from "@/components/seo/faq-list";
import { availableTypes, difficultyPlan, generateItem } from "@/lib/learning/psycho/registry";
import type { PsychoType } from "@/lib/learning/psycho/types";
import { JsonLd, faqLd, quizLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";

/** Número de ejercicios de la hoja y semilla fija: el contenido no cambia entre visitas. */
const PDF_SIZE = 40;
const PDF_SEED = 20261223;
/** La memoria visual necesita ver la figura y ocultarla: en papel no tiene sentido. */
const NOT_ON_PAPER: PsychoType[] = ["memory"];

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/psicotecnicos/pdf">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.psychoPdf" });
  return pageMetadata({
    path: "/psicotecnicos/pdf",
    locale,
    title: t("title", { n: PDF_SIZE }),
    description: t("description", { n: PDF_SIZE }),
    absoluteTitle: true,
  });
}

/**
 * Test psicotécnico para imprimir o guardar en PDF (ADR-109): 40 ejercicios fijos de todos
 * los tipos, con dificultad creciente y la plantilla de soluciones al final. Sin registro
 * ni correo: se imprime desde el navegador.
 */
export default async function PsychoPdfPage({ params }: PageProps<"/[locale]/psicotecnicos/pdf">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("seo.psychoPdf");
  const tSeo = await getTranslations("seo");
  const tp = await getTranslations("psycho");

  const types = availableTypes().filter((ty) => !NOT_ON_PAPER.includes(ty));
  const items = difficultyPlan(PDF_SIZE).map((d, i) => {
    const type = types[i % types.length];
    const it = generateItem(type, PDF_SEED + i, d);
    return {
      type,
      label: tp(`types.${type}.name`),
      presentation: it.presentation,
      options: it.options,
      solution: it.answerIndex,
      explanation: it.explanation,
    };
  });
  const faq = (["q1", "q2", "q3"] as const).map((q) => ({
    q: t(`faq.${q}`),
    a: t(`faq.${q.replace("q", "a")}`, { n: PDF_SIZE, types: types.length }),
  }));
  const path = "/psicotecnicos/pdf";

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd
        data={[
          quizLd({
            name: t("h1", { n: PDF_SIZE }),
            description: t("description", { n: PDF_SIZE }),
            path,
            locale,
            teaches: tp("title"),
          }),
          faqLd(faq),
        ]}
      />
      <div className="print:hidden">
        <Breadcrumbs
          locale={locale}
          label={tSeo("breadcrumbs")}
          items={[
            { name: tSeo("home_crumb"), path: "/" },
            { name: tp("title"), path: "/psicotecnicos" },
            { name: t("crumb"), path },
          ]}
        />
      </div>
      <h1 className="mt-4 text-3xl font-bold">{t("h1", { n: PDF_SIZE })}</h1>
      <p className="text-muted-foreground mt-3 leading-relaxed">
        {t("intro", { n: PDF_SIZE, types: types.length })}
      </p>
      <div className="mt-6 flex flex-wrap items-center gap-3 print:hidden">
        <PrintButton label={t("print")} />
        <Link
          href="/psicotecnicos"
          className="text-accent inline-flex items-center gap-1 text-sm font-semibold"
        >
          {t("online")} <ArrowRight aria-hidden className="size-4" />
        </Link>
      </div>
      <p className="text-muted-foreground mt-3 text-sm print:hidden">{t("howTo")}</p>

      <PrintableSheet
        items={items}
        questionsTitle={t("questions")}
        solutionsTitle={t("solutions")}
      />

      <section
        aria-labelledby="pdf-faq"
        className="mt-14 print:hidden"
        data-testid="psycho-pdf-faq"
      >
        <h2 id="pdf-faq" className="text-2xl font-bold">
          {t("faqTitle")}
        </h2>
        <FaqList items={faq} />
      </section>
    </div>
  );
}
