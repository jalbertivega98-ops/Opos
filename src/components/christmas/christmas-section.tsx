import { getTranslations } from "next-intl/server";
import { ArrowRight, Gift, Sparkles } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { FIRST_MONTH_PERCENT, firstMonthCents, firstMonthOfferActive } from "@/lib/billing/core";
import { formatPrice } from "@/lib/store/schema";
import { PromoCountdown, PromoGate } from "./promo-gate";

/** Bloque de la promo de Navidad en la portada (ADR-094): precio, cuenta atrás y regalo. */
export async function ChristmasSection({
  locale,
  cents,
}: {
  locale: "es" | "ca";
  /** Precio mensual del Premium (de la BD); sin él no se muestra el bloque. */
  cents: number | null;
}) {
  if (!firstMonthOfferActive() || cents === null) return null;
  const t = await getTranslations("christmas");
  return (
    <PromoGate>
      <section
        id="navidad"
        className="wrap scroll-mt-24 py-10 sm:py-14"
        data-testid="christmas-section"
      >
        <div className="christmas-card relative overflow-hidden rounded-3xl px-6 py-8 text-white shadow-xl sm:px-10 sm:py-12">
          <span
            aria-hidden
            className="absolute -top-6 -right-4 text-[7rem] opacity-20 select-none sm:text-[10rem]"
          >
            🎁
          </span>
          <div className="relative grid gap-8 lg:grid-cols-[1.3fr_1fr] lg:items-center">
            <div>
              <p className="inline-flex items-center gap-2 rounded-full bg-white/10 px-3 py-1 text-xs font-semibold tracking-wide text-[#ffd166] uppercase">
                <Sparkles className="size-4" aria-hidden />
                {t("eyebrow")}
              </p>
              <h2 className="mt-4 text-3xl leading-tight font-extrabold sm:text-4xl">
                {t("title", { pct: FIRST_MONTH_PERCENT })}
              </h2>
              <p className="mt-3 flex flex-wrap items-baseline gap-x-3 text-lg">
                <span className="text-4xl font-extrabold text-[#ffd166] sm:text-5xl">
                  {formatPrice(firstMonthCents(cents), locale)}
                </span>
                <span className="text-white/70 line-through">{formatPrice(cents, locale)}</span>
                <span className="text-white/80">{t("firstMonth")}</span>
              </p>
              <p className="mt-4 max-w-xl text-white/85">{t("body")}</p>
              <div className="mt-6 flex flex-col gap-3 sm:flex-row">
                <Button asChild size="lg" className="bg-[#ffd166] text-[#3d2a00] hover:opacity-90">
                  <Link href="/oposiciones" data-testid="christmas-cta">
                    {t("cta")}
                    <ArrowRight aria-hidden />
                  </Link>
                </Button>
                <Button
                  asChild
                  size="lg"
                  variant="outline"
                  className="border-white/40 bg-transparent text-white hover:bg-white/10"
                >
                  <Link href="/regalo">
                    <Gift aria-hidden />
                    {t("gift")}
                  </Link>
                </Button>
              </div>
              <p className="mt-3 text-xs text-white/70">{t("note")}</p>
            </div>
            <div className="rounded-2xl border border-white/15 bg-white/5 p-5 backdrop-blur-sm">
              <p className="text-sm font-semibold text-white/80">{t("endsIn")}</p>
              <p className="mt-2">
                <PromoCountdown labels={{ d: t("d"), h: t("h"), m: t("m") }} />
              </p>
              <ul className="mt-5 space-y-2 text-sm text-white/85">
                {(t.raw("perks") as string[]).map((p) => (
                  <li key={p} className="flex gap-2">
                    <span aria-hidden className="text-[#ffd166]">
                      ★
                    </span>
                    {p}
                  </li>
                ))}
              </ul>
            </div>
          </div>
        </div>
      </section>
    </PromoGate>
  );
}
