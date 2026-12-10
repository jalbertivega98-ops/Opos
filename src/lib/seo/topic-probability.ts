/**
 * Calculadora de probabilidad de temas (ADR-082): en las pruebas en las que se sortean
 * temas del temario (bolas), probabilidad de que salga al menos `need` de los que llevas
 * estudiados. Es la distribución hipergeométrica: no depende de ningún dato de convocatoria.
 */
export type TopicDraw = {
  /** Temas del temario. */
  total: number;
  /** Temas que llevas estudiados. */
  studied: number;
  /** Temas que se sortean. */
  drawn: number;
  /** Cuántos de los sorteados necesitas saber (por defecto, 1). */
  need: number;
};

export const TOPIC_LIMITS = { total: 400 } as const;

/** C(n, k) como número de coma flotante (suficiente para temarios de hasta 400 temas). */
function logChoose(n: number, k: number): number {
  if (k < 0 || k > n) return Number.NEGATIVE_INFINITY;
  let s = 0;
  for (let i = 1; i <= k; i++) s += Math.log(n - k + i) - Math.log(i);
  return s;
}

export function isValidDraw(d: TopicDraw): boolean {
  const ints = [d.total, d.studied, d.drawn, d.need].every((x) => Number.isInteger(x) && x >= 0);
  return (
    ints &&
    d.total >= 1 &&
    d.total <= TOPIC_LIMITS.total &&
    d.studied <= d.total &&
    d.drawn >= 1 &&
    d.drawn <= d.total &&
    d.need >= 1 &&
    d.need <= d.drawn
  );
}

/** P(de los `drawn` temas sorteados, al menos `need` son de los `studied`). Entre 0 y 1. */
export function probabilityAtLeast(d: TopicDraw): number {
  if (!isValidDraw(d)) return Number.NaN;
  const all = logChoose(d.total, d.drawn);
  let p = 0;
  for (let x = d.need; x <= Math.min(d.drawn, d.studied); x++) {
    p += Math.exp(logChoose(d.studied, x) + logChoose(d.total - d.studied, d.drawn - x) - all);
  }
  return Math.min(1, Math.max(0, p));
}

/** Mínimo de temas que hay que estudiar para llegar a `target` (0–1). */
export function topicsNeeded(d: Omit<TopicDraw, "studied">, target: number): number {
  for (let k = 0; k <= d.total; k++) {
    const p = probabilityAtLeast({ ...d, studied: k });
    if (p >= target - 1e-12) return k;
  }
  return d.total;
}
