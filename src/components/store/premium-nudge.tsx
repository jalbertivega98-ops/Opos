import { getTranslations } from "next-intl/server";
import { BookOpen, Brain, CalendarCheck, Check, RotateCcw, Sparkles, Timer } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Badge, Card } from "@/components/ui/card";
import { BuyForm } from "@/components/billing/buy-form";
import { localized } from "@/lib/catalog/queries";
import { examHasPsycho } from "@/lib/catalog/exam-format";
import { formatPrice } from "@/lib/store/schema";
import { FIRST_MONTH_PERCENT, firstMonthCents, firstMonthOfferActive } from "@/lib/billing/core";
import { billingStatus } from "@/lib/billing/queries";
import type { ExamOffer } from "@/lib/store/queries";
import type { FreeStatus, NudgeReason } from "@/lib/store/free-status";

/**
 * Oferta Premium al acabar lo gratis (ADR-139): se enseña en el resultado del test
 * de tema, del simulacro o de los psicotécnicos, y en el panel, cuando el alumno ya
 * ha gastado esa parte gratis. Dice qué ha hecho gratis y a qué tendrá acceso.
 */
export async function PremiumNudge({
  reason,
  status,
  offer,
  examSlug,
  locale,
  back,
  compact = false,
}: {
  reason: NudgeReason;
  status: FreeStatus;
  offer: ExamOffer;
  examSlug: string;
  locale: string;
  back: string;
  /** En el panel: sin lista larga, solo lo esencial y el botón. */
  compact?: boolean;
}) {
  const premium = offer.premium;
  if (!premium || status.premium) return null;
  const t = await getTranslations("upsell");
  const to = await getTranslations("offer.paid");
  const billing = billingStatus();
  const price = premium.price;
  const priceYear = premium.price_year ?? null;
  const savingPct =
    price && priceYear
      ? Math.round((1 - priceYear.amount_cents / (price.amount_cents * 12)) * 100)
      : 0;
  const mocks = offer.products.filter((p) => p.type === "mock_exam" && p.included_in_premium);
  const knowledgeMocks = mocks.filter((m) => m.config.kind !== "psycho").length;
  const psychoMocks = mocks.length - knowledgeMocks;
  const name = localized(locale, premium.title, premium.title_ca);
  const allTopics = status.topicsTotal > 0 && status.topicsDone === status.topicsTotal;
  const title =
    reason === "topic" && allTopics
      ? t("titles.allTopics", { count: status.topicsTotal })
      : t(`titles.${reason}`);

  const gains = [
    offer.topics > 0 && {
      key: "topics",
      icon: BookOpen,
      text: t("gains.topics", { topics: offer.topics, questions: offer.questions }),
    },
    knowledgeMocks > 0 && {
      key: "mocks",
      icon: Timer,
      text: t("gains.mocks", { count: knowledgeMocks }),
    },
    psychoMocks > 0 && {
      key: "psychoMocks",
      icon: Brain,
      text: t("gains.psychoMocks", { count: psychoMocks }),
    },
    examHasPsycho(examSlug) && { key: "psycho", icon: Brain, text: t("gains.psycho") },
    { key: "review", icon: RotateCcw, text: t("gains.review") },
    { key: "plan", icon: CalendarCheck, text: t("gains.plan") },
  ].filter((g): g is { key: string; icon: typeof BookOpen; text: string } => !!g);

  const done = [
    status.topicsTotal > 0 &&
      t("done.topics", { done: status.topicsDone, total: status.topicsTotal }),
    status.mockUsed !== null && t(status.mockUsed ? "done.mockUsed" : "done.mockLeft"),
    status.psycho &&
      status.psycho.left < status.psycho.total &&
      t("done.psycho", {
        used: status.psycho.total - status.psycho.left,
        total: status.psycho.total,
      }),
  ].filter((x): x is string => !!x);

  return (
    <Card
      className="border-accent ring-accent space-y-4 text-left ring-1"
      data-testid="premium-nudge"
      data-reason={reason}
    >
      <div className="space-y-1">
        <p className="text-accent flex items-center gap-1.5 text-sm font-semibold">
          <Sparkles className="size-4" aria-hidden />
          {t("eyebrow")}
        </p>
        <h2 className="text-xl font-bold">{title}</h2>
        <p className="text-muted-foreground text-sm">{t("lead", { name })}</p>
      </div>

      {done.length > 0 && (
        <ul className="flex flex-wrap gap-2" aria-label={t("doneLabel")} data-testid="nudge-done">
          {done.map((d) => (
            <li key={d}>
              <Badge>
                <Check className="mr-1 inline size-3" aria-hidden />
                {d}
              </Badge>
            </li>
          ))}
        </ul>
      )}

      <ul className="space-y-2 text-sm" data-testid="nudge-gains">
        {(compact ? gains.slice(0, 3) : gains).map(({ key, icon: Icon, text }) => (
          <li key={key} className="flex gap-2">
            <Icon className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
            <span>{text}</span>
          </li>
        ))}
      </ul>

      {price && (
        <p className="text-sm" data-testid="nudge-price">
          <span className="font-semibold">
            {to("priceRecurring", {
              price: formatPrice(price.amount_cents, locale),
              interval: to("intervals.month"),
            })}
          </span>
          {priceYear && (
            <span className="text-muted-foreground">
              {" "}
              {to("yearlyNote", { price: formatPrice(priceYear.amount_cents, locale) })}
            </span>
          )}
          {price.interval === "month" && firstMonthOfferActive() && (
            <>
              {" "}
              <Badge>
                {to("firstMonth", {
                  pct: FIRST_MONTH_PERCENT,
                  price: formatPrice(firstMonthCents(price.amount_cents), locale),
                })}
              </Badge>
            </>
          )}
        </p>
      )}

      <div className="space-y-2">
        {billing.enabled && price ? (
          <BuyForm
            slug={premium.slug}
            back={back}
            label={to("buyPremiumPlain")}
            testMode={billing.testMode}
            intervalsLegend={!compact && priceYear ? to("choose") : undefined}
            intervals={
              !compact && priceYear
                ? [
                    {
                      value: "month",
                      label: to("monthly", { price: formatPrice(price.amount_cents, locale) }),
                    },
                    {
                      value: "year",
                      label: to("yearly", {
                        price: formatPrice(priceYear.amount_cents, locale),
                        pct: savingPct,
                      }),
                    },
                  ]
                : undefined
            }
          />
        ) : (
          <Button asChild variant="accent" className="w-full">
            <Link href={`/oposiciones/${examSlug}#oferta`}>{to("buyPremiumPlain")}</Link>
          </Button>
        )}
        <p className="text-muted-foreground text-center text-xs">
          {to("cancel")}{" "}
          <Link
            href={`/oposiciones/${examSlug}#oferta`}
            className="text-accent font-medium hover:underline"
            data-testid="nudge-more"
          >
            {t("more")}
          </Link>
        </p>
      </div>
    </Card>
  );
}
