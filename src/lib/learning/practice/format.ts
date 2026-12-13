import { dayKey } from "@/lib/learning/calendar";

export const pct = (correct: number, total: number) =>
  total > 0 ? Math.round((correct / total) * 100) : 0;

export const secondsOf = (ms: number) => Math.round(ms / 100) / 10;

export function duration(ms: number) {
  const s = Math.round(ms / 1000);
  const m = Math.floor(s / 60);
  return m > 0 ? `${m} min ${s % 60} s` : `${s} s`;
}

const DAY_MS = 86_400_000;

/**
 * Los últimos `n` días (incluido hoy), del más antiguo al más reciente.
 * La clave AAAA-MM-DD es el día en hora peninsular, la misma que
 * `my_practice_stats`. Con la fecha UTC, entre las 00:00 y la 01:00 (02:00
 * en verano) el gráfico del panel pedía el día anterior y no pintaba lo de hoy.
 * `date` es el mediodía UTC de ese día, para que el nombre del día no cambie
 * según la zona del servidor.
 */
export function lastDays(n: number, now: number = Date.now()) {
  const [y, m, d] = dayKey(new Date(now)).split("-").map(Number);
  const todayNoon = Date.UTC(y, m - 1, d, 12);
  return Array.from({ length: n }, (_, i) => {
    const date = new Date(todayNoon - (n - 1 - i) * DAY_MS);
    return { date, key: date.toISOString().slice(0, 10) };
  });
}
