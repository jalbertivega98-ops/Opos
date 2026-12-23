import { getFormatter, getLocale, getTranslations } from "next-intl/server";
import { Card } from "@/components/ui/card";
import { newSubscriberDiscount, revenueForecast, type ForecastInput } from "@/lib/admin/forecast";
import { FIRST_MONTH_PERCENT, firstMonthOfferActive } from "@/lib/billing/core";
import { formatPrice } from "@/lib/store/schema";

/**
 * Previsión de ingresos de los próximos 30 días (ADR-112): renovaciones a precio
 * completo, packs al ritmo actual y posibles pagadores según la tasa histórica.
 * El descuento del primer mes solo se aplica a las altas nuevas si la oferta
 * sigue en marcha a mitad del periodo.
 */
export async function ForecastCard({ input }: { input: ForecastInput }) {
  const t = await getTranslations("admin.forecast");
  const format = await getFormatter();
  const locale = await getLocale();
  const f = revenueForecast(
    input,
    newSubscriberDiscount(FIRST_MONTH_PERCENT, firstMonthOfferActive),
  );
  const money = (cents: number) => formatPrice(cents, locale);

  return (
    <Card data-testid="summary-forecast" className="sm:col-span-2 lg:col-span-3">
      <div className="grid gap-4 lg:grid-cols-[1fr_2fr]">
        <div>
          <p className="text-muted-foreground text-sm font-medium">{t("title")}</p>
          <p className="font-display mt-1 text-4xl font-extrabold tabular-nums">
            {money(f.likelyCents)}
          </p>
          <p className="text-muted-foreground mt-1 text-sm">
            {t("likely")} ·{" "}
            {t("range", { safe: money(f.safeCents), ceiling: money(f.ceilingCents) })}
          </p>
        </div>
        <ul className="space-y-1 text-sm lg:mt-1" data-testid="forecast-lines">
          <li>{t("renew", { n: input.renewCount, amount: money(input.renewCents) })}</li>
          <li>
            {t("canceling", { n: input.cancelingCount, amount: money(input.cancelingCents) })}
          </li>
          <li>{t("packs", { amount: money(input.packCents30d) })}</li>
          <li>
            {t("potential", {
              n: f.potential,
              free: input.freeActive,
              gifts: input.giftsExpiring,
              rate: format.number(f.rate * 100, { maximumFractionDigits: 1 }),
              expected: format.number(f.expectedNew, { maximumFractionDigits: 1 }),
              price: money(f.newPriceCents),
            })}
          </li>
        </ul>
      </div>
      <p className="text-muted-foreground mt-3 text-xs">{t("hint")}</p>
    </Card>
  );
}
