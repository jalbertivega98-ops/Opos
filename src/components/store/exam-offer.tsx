import { getTranslations } from "next-intl/server";
import { BookOpen, Brain, CalendarCheck, Check, RotateCcw, Timer } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Badge, Card } from "@/components/ui/card";
import { localized } from "@/lib/catalog/queries";
import { formatPrice } from "@/lib/store/schema";
import { FIRST_MONTH_PERCENT, firstMonthCents, firstMonthOfferActive } from "@/lib/billing/core";
import { isAttemptsPack, type ExamOffer, type OfferProduct } from "@/lib/store/queries";
import { BuyForm } from "@/components/billing/buy-form";
import { examHasPsycho } from "@/lib/catalog/exam-format";
import { FREE_PSYCHO_PER_TYPE } from "@/lib/learning/practice/free-quota";
import { signUpPath } from "@/lib/paths";
import { getExamPsycho } from "@/lib/seo/exam-psycho";
import { ProductBook, bookExamTitle, type BookVariant } from "@/components/store/product-book";

/**
 * «Qué incluye»: contenido real publicado, qué es gratis y qué es de pago (ADR-035).
 * Gratis: 3 temas en test, fichas, plan y estadísticas. De pago: el Premium de esta
 * oposición (una suscripción) y packs sueltos de intentos de simulacro.
 * Sin pagos activos (Stripe) el botón sale desactivado.
 */
export async function ExamOfferSection({
  offer,
  locale,
  back,
  billing,
  examSlug,
}: {
  examSlug: string;
  offer: ExamOffer;
  locale: string;
  back: string;
  billing: { enabled: boolean; testMode: boolean };
}) {
  const t = await getTranslations("offer");
  const tp = await getTranslations("psycho.types");
  if (offer.products.length === 0) return null;
  const bySlug = new Map(offer.products.map((p) => [p.slug, p]));
  // Pack de una serie de exámenes tipo (bundle con config.set, ADR-099): se vende aparte
  const isSetPack = (p: OfferProduct) => p.type === "bundle" && !!p.config.set;
  const bundle = offer.products.find(
    (p) => p.type === "bundle" && !isAttemptsPack(p) && !isSetPack(p),
  );
  const extras = offer.products.filter((p) => (isAttemptsPack(p) || isSetPack(p)) && p.price);
  // Temario en PDF (ADR-133): producto aparte del Premium, pago único
  const pdf = offer.products.find((p) => p.type === "pdf" && p.price);
  const pdfTopics = pdf?.config.pdf_topics?.length ?? 0;
  const pdfMocks = pdf?.config.pdf_mocks?.length ?? 0;
  const included = bundle
    ? bundle.includes.map((s) => bySlug.get(s)).filter((p): p is OfferProduct => !!p)
    : offer.products.filter(
        (p) =>
          !p.is_free &&
          p.type !== "pdf" &&
          !isAttemptsPack(p) &&
          !isSetPack(p) &&
          (p.type !== "mock_exam" || p.included_in_premium),
      );
  const mocks = included.filter((p) => p.type === "mock_exam");
  // Una serie de exámenes tipo (config.set) ocupa una sola línea: «20 exámenes tipo»
  const setSize = new Map<string, number>();
  for (const m of mocks)
    if (m.config.set) setSize.set(m.config.set, (setSize.get(m.config.set) ?? 0) + 1);
  const mockLines = mocks.filter(
    (m, i) => !m.config.set || mocks.findIndex((x) => x.config.set === m.config.set) === i,
  );
  const packs = included.filter((p) => p.type === "question_pack");
  const questions = bundle?.questions || packs.reduce((n, p) => n + p.questions, 0);
  const premium = offer.premium;
  const price = premium?.price ?? null;
  const priceYear = premium?.price_year ?? null;
  // Ahorro del plan anual frente a 12 meses del mensual
  const savingPct =
    price && priceYear
      ? Math.round((1 - priceYear.amount_cents / (price.amount_cents * 12)) * 100)
      : 0;
  // Psicotécnicos: gratis solo una muestra por tipo (ADR-067); en Premium, sin límite
  const psychoTypes = getExamPsycho(examSlug)?.guide.psychoTypes ?? [];
  const psychoExamples = psychoTypes
    .slice(0, 2)
    .map((ty) => tp(`${ty}.name`).toLocaleLowerCase(locale))
    .join(", ");
  // Portada de los libros (ADR-100): el nombre de la oposición
  const cover = bookExamTitle(
    examSlug,
    locale,
    premium ? localized(locale, premium.title, premium.title_ca) : "",
  );
  const extraVariant = (x: OfferProduct): BookVariant =>
    isSetPack(x)
      ? "set"
      : x.includes.some((s) => bySlug.get(s)?.config.kind === "psycho")
        ? "psycho"
        : "mocks";
  const freeQuestions = offer.free_topics.reduce((n, tp) => n + tp.questions, 0);
  const freeItems = [
    ...(offer.free_topics.length > 0 ? (["topics"] as const) : []),
    ...(mocks.length > 0 ? (["mock"] as const) : []),
    ...(offer.topics > 0 ? (["notes"] as const) : []),
    "plan" as const,
    ...(examHasPsycho(examSlug) ? (["psycho"] as const) : []),
    "progress" as const,
  ];

  return (
    <section
      id="oferta"
      className="mt-10 scroll-mt-24 space-y-4"
      aria-labelledby="offer-title"
      data-testid="exam-offer"
      data-tour="e-offer"
    >
      <h2 id="offer-title" className="text-2xl font-bold">
        {t("title")}
      </h2>
      <p className="text-muted-foreground">
        {offer.topics > 0
          ? t("summary", { questions, topics: offer.topics, mocks: mocks.length })
          : t("summaryPsycho", { mocks: mocks.length })}
      </p>

      <div className="grid gap-4 md:grid-cols-2">
        <Card className="group space-y-3" data-testid="offer-free">
          <div className="pbook-stage -mx-6 -mt-6 rounded-t-xl pt-4">
            <ProductBook
              variant="free"
              title={cover.title}
              subtitle={cover.subtitle}
              kind={t("book.free")}
              chip={
                offer.free_topics.length > 0
                  ? t("book.freeChip", { count: offer.free_topics.length })
                  : undefined
              }
            />
          </div>
          <div>
            <h3 className="text-lg font-semibold">{t("free.title")}</h3>
            <p className="text-muted-foreground text-sm">{t("free.price")}</p>
          </div>
          <ul className="space-y-2 text-sm">
            {freeItems.map((k) => (
              <li key={k} className="flex gap-2">
                <Check className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                {k === "topics"
                  ? t("free.items.topics", {
                      topics: offer.free_topics.map((tp) => tp.title).join(" · "),
                      questions: freeQuestions,
                    })
                  : k === "psycho"
                    ? psychoTypes.length > 0
                      ? t.rich("free.items.psychoTypes", {
                          n: FREE_PSYCHO_PER_TYPE,
                          count: psychoTypes.length,
                          examples: psychoExamples,
                          link: (chunks) => (
                            <Link
                              href={`/oposiciones/${examSlug}/psicotecnicos`}
                              className="text-accent font-semibold hover:underline"
                              data-testid="offer-psycho-link"
                            >
                              {chunks}
                            </Link>
                          ),
                        })
                      : t("free.items.psycho", { n: FREE_PSYCHO_PER_TYPE })
                    : t(`free.items.${k}`)}
              </li>
            ))}
          </ul>
          <Button asChild className="w-full">
            <Link href={signUpPath(examSlug)}>{t("free.cta")}</Link>
          </Button>
        </Card>

        <Card className="group border-accent ring-accent space-y-3 ring-1" data-testid="offer-paid">
          <div className="pbook-stage pbook-stage-gold -mx-6 -mt-6 rounded-t-xl pt-4">
            <ProductBook
              variant="premium"
              title={cover.title}
              subtitle={cover.subtitle}
              kind={t("book.premium")}
              chip={t("book.premiumChip")}
            />
          </div>
          <div>
            <h3 className="text-lg font-semibold">
              {premium ? localized(locale, premium.title, premium.title_ca) : t("paid.title")}
            </h3>
            <p className="text-sm" data-testid="offer-price">
              {price
                ? t("paid.priceRecurring", {
                    price: formatPrice(price.amount_cents, locale),
                    interval: t(`paid.intervals.${price.interval ?? "month"}` as never),
                  })
                : t("paid.priceTbd")}
              {price && priceYear && (
                <span className="text-muted-foreground" data-testid="offer-price-year">
                  {" "}
                  {t("paid.yearlyNote", { price: formatPrice(priceYear.amount_cents, locale) })}
                </span>
              )}
            </p>
            {/* Oferta de bienvenida (ADR-090): Stripe la aplica sola en el pago. */}
            {price && price.interval === "month" && firstMonthOfferActive() && (
              <p className="mt-2" data-testid="offer-first-month">
                <Badge>
                  {t("paid.firstMonth", {
                    pct: FIRST_MONTH_PERCENT,
                    price: formatPrice(firstMonthCents(price.amount_cents), locale),
                  })}
                </Badge>{" "}
                <span className="text-muted-foreground text-xs">{t("paid.firstMonthNote")}</span>
              </p>
            )}
          </div>
          <ul className="space-y-3 text-sm">
            {questions > 0 && (
              <li className="flex gap-2">
                <BookOpen className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                <span>
                  <span className="font-medium">{t("paid.syllabus", { questions })}</span>
                  <br />
                  <span className="text-muted-foreground">
                    {packs.map((p) => localized(locale, p.title, p.title_ca)).join(" · ")}
                  </span>
                </span>
              </li>
            )}
            {mockLines.map((m) => (
              <li key={m.slug} className="flex gap-2">
                {m.config.kind === "psycho" ? (
                  <Brain className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                ) : (
                  <Timer className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                )}
                <span>
                  <span className="font-medium">
                    {m.config.set
                      ? t("paid.mockSet", { count: setSize.get(m.config.set) ?? 1 })
                      : localized(locale, m.title, m.title_ca)}
                  </span>
                  <br />
                  <span className="text-muted-foreground">
                    {t(
                      m.config.kind === "sections"
                        ? "paid.mockFormatSections"
                        : m.config.penalty
                          ? "paid.mockFormat"
                          : m.config.pass_mark === 0
                            ? "paid.mockFormatNoMin"
                            : "paid.mockFormatNoPenalty",
                      {
                        questions: m.config.questions ?? 30,
                        minutes: m.config.minutes ?? 35,
                        penalty: m.config.penalty ?? 0,
                        min: m.config.pass_mark ?? 5,
                      },
                    )}
                    {m.config.orientative && ` · ${t("paid.orientative")}`}
                  </span>
                </span>
              </li>
            ))}
            {examHasPsycho(examSlug) && (
              <li className="flex gap-2" data-testid="offer-paid-psycho">
                <Brain className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
                {t("paid.psycho")}
              </li>
            )}
            <li className="flex gap-2">
              <RotateCcw className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
              {t("paid.review")}
            </li>
            <li className="flex gap-2">
              <CalendarCheck className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
              {t("paid.plan")}
            </li>
          </ul>
          {billing.enabled && premium && price ? (
            <>
              <BuyForm
                slug={premium.slug}
                back={back}
                label={
                  priceYear
                    ? t("paid.buyPremiumPlain")
                    : t("paid.buyPremium", { price: formatPrice(price.amount_cents, locale) })
                }
                testMode={billing.testMode}
                intervalsLegend={priceYear ? t("paid.choose") : undefined}
                intervals={
                  priceYear
                    ? [
                        {
                          value: "month",
                          label: t("paid.monthly", {
                            price: formatPrice(price.amount_cents, locale),
                          }),
                        },
                        {
                          value: "year",
                          label: t("paid.yearly", {
                            price: formatPrice(priceYear.amount_cents, locale),
                            pct: savingPct,
                          }),
                        },
                      ]
                    : undefined
                }
              />
              <p className="text-muted-foreground text-center text-xs">{t("paid.cancel")}</p>
            </>
          ) : (
            <>
              <Button variant="accent" className="w-full" disabled>
                {t("paid.cta")}
              </Button>
              <p className="text-muted-foreground text-center text-xs">{t("paid.note")}</p>
            </>
          )}
        </Card>
      </div>

      {pdf && pdf.price && (
        <div className="space-y-3" data-testid="offer-pdf">
          <div>
            <h3 className="text-lg font-semibold">{t("pdf.title")}</h3>
            <p className="text-muted-foreground text-sm">{t("pdf.subtitle")}</p>
          </div>
          <Card className="group border-accent/40 flex flex-col gap-4 sm:flex-row sm:items-center">
            <div className="pbook-stage pbook-stage-gold -mx-6 -mt-6 rounded-t-xl pt-5 pb-3 sm:m-0 sm:rounded-xl sm:px-6">
              <ProductBook
                variant="pdf"
                size="lg"
                title={cover.title}
                subtitle={cover.subtitle}
                kind={t("pdf.book")}
                chip={pdfTopics > 0 ? t("pdf.chip", { count: pdfTopics }) : undefined}
              />
            </div>
            <div className="flex-1 space-y-2">
              <p className="font-semibold">{localized(locale, pdf.title, pdf.title_ca)}</p>
              <p className="text-sm" data-testid="offer-pdf-price">
                {t("pdf.format", { price: formatPrice(pdf.price.amount_cents, locale) })}
              </p>
              {pdfTopics > 0 && (
                <p className="text-muted-foreground text-sm">
                  {t("pdf.items", { topics: pdfTopics, mocks: pdfMocks })}
                </p>
              )}
              <p className="text-muted-foreground text-xs">{t("pdf.note")}</p>
              {billing.enabled && (
                <BuyForm
                  slug={pdf.slug}
                  back={back}
                  size="sm"
                  label={t("pdf.buy", { price: formatPrice(pdf.price.amount_cents, locale) })}
                  testMode={billing.testMode}
                />
              )}
            </div>
          </Card>
        </div>
      )}

      {extras.length > 0 && (
        <div className="space-y-3" data-testid="offer-extras">
          <div>
            <h3 className="text-lg font-semibold">{t("extras.title")}</h3>
            <p className="text-muted-foreground text-sm">{t("extras.subtitle")}</p>
          </div>
          <ul className="grid gap-4 md:grid-cols-2">
            {extras.map((x) => (
              <li key={x.slug}>
                <Card className="group flex h-full flex-col gap-3" data-testid="offer-extra">
                  <div className="pbook-stage -mx-6 -mt-6 rounded-t-xl pt-3">
                    <ProductBook
                      variant={extraVariant(x)}
                      title={cover.title}
                      subtitle={cover.subtitle}
                      kind={t(`book.${extraVariant(x)}`)}
                      chip={
                        isSetPack(x)
                          ? t("book.setChip", { count: x.includes.length })
                          : t("book.attemptsChip", { count: x.config.attempts ?? 0 })
                      }
                    />
                  </div>
                  <div className="flex-1 space-y-1">
                    <p className="font-semibold">{localized(locale, x.title, x.title_ca)}</p>
                    <p className="text-sm">
                      {isSetPack(x)
                        ? t("extras.forever", { count: x.includes.length })
                        : t("extras.attempts", { count: x.config.attempts ?? 0 })}{" "}
                      · {formatPrice(x.price!.amount_cents, locale)}
                    </p>
                    <p className="text-muted-foreground text-xs">
                      {isSetPack(x)
                        ? localized(locale, x.description ?? "", x.description_ca)
                        : t("extras.mocks", {
                            list: x.includes
                              .map((s) => bySlug.get(s))
                              .filter((p): p is OfferProduct => !!p)
                              .map((p) => localized(locale, p.title, p.title_ca))
                              .join(" · "),
                          })}
                    </p>
                  </div>
                  {billing.enabled && (
                    <BuyForm
                      slug={x.slug}
                      back={back}
                      size="sm"
                      label={t("extras.buy", { price: formatPrice(x.price!.amount_cents, locale) })}
                      testMode={billing.testMode}
                    />
                  )}
                </Card>
              </li>
            ))}
          </ul>
        </div>
      )}

      {offer.topic_list.length > 0 && (
        <details className="border-border rounded-xl border p-4">
          <summary className="cursor-pointer font-semibold">
            {t("topicsTitle", { count: offer.topic_list.length })}
          </summary>
          <ul className="mt-3 grid gap-1 text-sm sm:grid-cols-2" data-testid="offer-topics">
            {offer.topic_list.map((tp) => (
              <li key={tp.slug} className="flex justify-between gap-2">
                <span>{tp.title}</span>
                <Badge>{t("topicQuestions", { count: tp.questions })}</Badge>
              </li>
            ))}
          </ul>
          <p className="text-muted-foreground mt-3 text-xs">{t("sourceNote")}</p>
        </details>
      )}
    </section>
  );
}
