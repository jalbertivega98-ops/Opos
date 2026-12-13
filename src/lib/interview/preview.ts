/** Muestra gratis: el resto no se envía al navegador. */
export const PREVIEW_QUESTIONS = 2;
export const PREVIEW_PERSONALITY = 3;

export type PremiumSub = {
  status: string;
  current_period_end: string | null;
  product: { exam_body_id: string | null; slug: string };
};

/**
 * Premium vigente de esta oposición, o el Premium global antiguo (sin oposición).
 * `past_due` y un periodo ya acabado no cuentan. Misma regla que el acceso a productos.
 */
export function hasInterviewPremium(
  subs: PremiumSub[],
  premiumSlug: string | null,
  now = Date.now(),
): boolean {
  return subs.some((sub) => {
    if (sub.status !== "active" && sub.status !== "trialing") return false;
    if (sub.current_period_end && Date.parse(sub.current_period_end) <= now) return false;
    if (sub.product.exam_body_id === null) return true;
    return premiumSlug !== null && sub.product.slug === premiumSlug;
  });
}

/** Si no hay Premium, solo viajan los primeros `preview` elementos. */
export function visibleSlice<T>(items: T[], unlocked: boolean, preview: number) {
  if (unlocked) return { visible: items, locked: 0 };
  const visible = items.slice(0, preview);
  return { visible, locked: Math.max(0, items.length - visible.length) };
}
