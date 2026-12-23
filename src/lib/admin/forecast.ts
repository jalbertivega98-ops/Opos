/**
 * Previsión de ingresos de los próximos 30 días (ADR-112), sin dependencias de
 * servidor para poder probarla. Los datos de partida vienen de la función SQL
 * admin_revenue_forecast().
 */
export type ForecastInput = {
  /** Premium de pago que renuevan en 30 días (sin baja programada). */
  renewCount: number;
  /** Lo que pagarán al renovar, a precio de lista (sin el 50 % del primer mes). */
  renewCents: number;
  /** Premium de pago con la baja programada en 30 días: no renuevan. */
  cancelingCount: number;
  cancelingCents: number;
  /** Cobrado en packs los últimos 30 días. */
  packCents30d: number;
  /** Alumnos que han practicado en 30 días y no tienen Premium. */
  freeActive: number;
  /** Premium regalados que caducan en 30 días. */
  giftsExpiring: number;
  /** Alumnos que alguna vez practicaron y, de ellos, los que alguna vez pagaron Premium. */
  practicedEver: number;
  paidEver: number;
  /** Precio de lista del Premium mensual (mediana de los que se venden). */
  priceMonthCents: number;
};

export type Forecast = {
  /** Solo renovaciones: lo más seguro. */
  safeCents: number;
  /** Renovaciones + packs al ritmo actual + posibles pagadores × tasa histórica. */
  likelyCents: number;
  /** Como el probable, pero si pagaran todos los posibles pagadores. */
  ceilingCents: number;
  /** Posibles pagadores (activos sin Premium + regalos que caducan). */
  potential: number;
  /** Tasa histórica de pago (0-1). */
  rate: number;
  /** Altas de Premium esperadas (sin redondear). */
  expectedNew: number;
  /** Precio que pagaría un alta nueva el primer mes. */
  newPriceCents: number;
};

/**
 * `firstMonthPercent` = descuento que tendría un alta nueva (0 si la oferta ya no
 * estará en marcha). Las renovaciones van siempre a precio de lista.
 */
export function revenueForecast(input: ForecastInput, firstMonthPercent = 0): Forecast {
  const rate = input.practicedEver > 0 ? Math.min(1, input.paidEver / input.practicedEver) : 0;
  const potential = input.freeActive + input.giftsExpiring;
  const newPriceCents = Math.round((input.priceMonthCents * (100 - firstMonthPercent)) / 100);
  const expectedNew = potential * rate;
  const base = input.renewCents + input.packCents30d;
  return {
    safeCents: input.renewCents,
    likelyCents: Math.round(base + expectedNew * newPriceCents),
    ceilingCents: base + potential * newPriceCents,
    potential,
    rate,
    expectedNew,
    newPriceCents,
  };
}

/**
 * Descuento que tendría un alta nueva en el periodo: el del primer mes si la
 * oferta sigue en marcha a mitad de los 30 días; si no, 0.
 */
export function newSubscriberDiscount(
  percent: number,
  offerActive: (at: Date) => boolean,
  now: Date = new Date(),
): number {
  const midPeriod = new Date(now.getTime() + 15 * 24 * 3600 * 1000);
  return offerActive(midPeriod) ? percent : 0;
}
