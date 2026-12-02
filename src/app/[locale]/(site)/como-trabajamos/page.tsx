import type { Metadata } from "next";
import type { ReactNode } from "react";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Card } from "@/components/ui/card";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { legalOwner } from "@/lib/legal/owner";
import { isExamIndexable, listPublicExams } from "@/lib/seo/catalog";
import { examShortName, getExamGuide } from "@/lib/seo/exam-guides";
import { JsonLd, aboutPageLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";
import { examOffer } from "@/lib/store/queries";

/** Fecha de la última revisión de los textos de esta página. */
const ABOUT_REVIEWED_ON = "2026-12-02";
const PATH = "/como-trabajamos";

// Los precios salen de la BD: se renuevan cada hora (ISR).
export const revalidate = 3600;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/como-trabajamos">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "seo.about" });
  return pageMetadata({
    path: PATH,
    locale,
    title: t("title"),
    description: t("description"),
    absoluteTitle: true,
  });
}

function money(cents: number, currency: string, locale: string) {
  return new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    style: "currency",
    currency: currency.toUpperCase(),
  }).format(cents / 100);
}

/**
 * «Cómo trabajamos» (ADR-075): quién hay detrás, fuentes, revisión, actualización,
 * corrección de errores, precios (de la BD, los mismos que la ficha) y contacto.
 * Señales de confianza (E-E-A-T) para buscadores y asistentes de IA.
 */
export default async function AboutPage({ params }: PageProps<"/[locale]/como-trabajamos">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("seo.about");
  const ts = await getTranslations("seo");
  const email = legalOwner().email;

  const exams = (await listPublicExams()).filter(isExamIndexable);
  const rows = (
    await Promise.all(
      exams.map(async (e) => {
        const guide = getExamGuide(e.slug);
        const offer = await examOffer(e.slug);
        const name = guide
          ? examShortName(guide, locale)
          : locale === "ca"
            ? (e.name_ca ?? e.name)
            : e.name;
        return { slug: e.slug, name, offer };
      }),
    )
  )
    // Solo oposiciones con Premium a la venta: el precio sale tal cual de la BD.
    .filter((r) => r.offer?.premium?.price);

  const mail = (chunks: ReactNode) => (
    <a href={`mailto:${email}`} className="text-accent font-medium hover:underline">
      {chunks}
    </a>
  );
  const sections = [
    ["who", t("whoTitle"), t("who")],
    ["sources", t("sourcesTitle"), t("sources")],
    ["review", t("reviewTitle"), t("review")],
    ["updates", t("updatesTitle"), t("updates")],
  ] as const;

  return (
    <div className="mx-auto max-w-3xl px-4 py-10 sm:py-14">
      <JsonLd
        data={aboutPageLd({
          name: t("h1"),
          description: t("description"),
          path: PATH,
          locale,
          dateModified: ABOUT_REVIEWED_ON,
        })}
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

      {sections.map(([id, title, body]) => (
        <section key={id} aria-labelledby={`about-${id}`} className="mt-10">
          <h2 id={`about-${id}`} className="text-2xl font-bold">
            {title}
          </h2>
          <p className="text-foreground/90 mt-2 leading-relaxed">{body}</p>
        </section>
      ))}

      <section aria-labelledby="about-errors" className="mt-10">
        <h2 id="about-errors" className="text-2xl font-bold">
          {t("errorsTitle")}
        </h2>
        <p className="text-foreground/90 mt-2 leading-relaxed">
          {t.rich("errors", { email, mail })}
        </p>
      </section>

      <section aria-labelledby="about-prices" className="mt-10" data-testid="about-prices">
        <h2 id="about-prices" className="text-2xl font-bold">
          {t("pricesTitle")}
        </h2>
        <p className="text-foreground/90 mt-2 leading-relaxed">{t("pricesIntro")}</p>
        {rows.length > 0 && (
          <Card className="mt-4 overflow-x-auto p-0">
            <table className="w-full text-left text-sm">
              <thead className="border-border border-b">
                <tr>
                  <th scope="col" className="px-4 py-3 font-semibold">
                    {t("colExam")}
                  </th>
                  <th scope="col" className="px-4 py-3 font-semibold">
                    {t("colFree")}
                  </th>
                  <th scope="col" className="px-4 py-3 font-semibold">
                    {t("colPremium")}
                  </th>
                </tr>
              </thead>
              <tbody>
                {rows.map(({ slug, name, offer }) => {
                  const p = offer?.premium?.price;
                  const y = offer?.premium?.price_year;
                  return (
                    <tr key={slug} className="border-border border-b last:border-0">
                      <th scope="row" className="px-4 py-3 font-medium">
                        <Link href={`/oposiciones/${slug}`} className="hover:underline">
                          {name}
                        </Link>
                      </th>
                      <td className="text-muted-foreground px-4 py-3">
                        {offer?.free_topics.length
                          ? t("freeTopics", { n: offer.free_topics.length })
                          : "—"}
                      </td>
                      <td className="px-4 py-3">
                        {p ? (
                          <>
                            {t("perMonth", { price: money(p.amount_cents, p.currency, locale) })}
                            {y && (
                              <span className="text-muted-foreground block text-xs">
                                {t("perYear", { price: money(y.amount_cents, y.currency, locale) })}
                              </span>
                            )}
                          </>
                        ) : (
                          <span className="text-muted-foreground">{t("noPrice")}</span>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </Card>
        )}
        <p className="text-muted-foreground mt-3 text-sm">
          {t.rich("pricesNote", {
            terms: (chunks) => (
              <Link href="/legal/condiciones" className="text-accent hover:underline">
                {chunks}
              </Link>
            ),
          })}
        </p>
      </section>

      <section aria-labelledby="about-contact" className="mt-10">
        <h2 id="about-contact" className="text-2xl font-bold">
          {t("contactTitle")}
        </h2>
        <p className="text-foreground/90 mt-2 leading-relaxed">
          {t.rich("contact", { email, mail })}
        </p>
      </section>

      <p className="text-muted-foreground mt-10 text-sm">
        {t("updated", { date: ABOUT_REVIEWED_ON })}
      </p>
    </div>
  );
}
