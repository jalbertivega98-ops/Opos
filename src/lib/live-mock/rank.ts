/** Misma fórmula que `live_mock_cohort_cutoff` (ADR-103): nota del 30 % mejor. */
export function cohortCutoff(marks: number[]): number | null {
  if (marks.length < 2) return null;
  const sorted = [...marks].sort((a, b) => b - a);
  return sorted[Math.ceil(marks.length * 0.3) - 1] ?? null;
}

/** Porcentaje de participantes con una nota estrictamente menor. */
export function percentile(marks: number[], mine: number): number {
  if (marks.length === 0) return 0;
  const below = marks.filter((mark) => mark < mine).length;
  return Math.round((100 * below) / marks.length);
}

/** Puesto con empates (1 + cuántos van por delante). */
export function competitionRank(marks: number[], mine: number): number {
  return 1 + marks.filter((mark) => mark > mine).length;
}

/**
 * Nota del simulacro, igual que `mockMark`: los blancos no restan y las
 * preguntas anuladas no entran en el divisor.
 */
export function liveMark(
  correct: number,
  wrong: number,
  valid: number,
  penalty: number,
  maxMark: number,
) {
  if (valid <= 0) return { score: 0, mark: 0 };
  const score = Math.round(Math.max(0, correct - wrong * penalty) * 100) / 100;
  const mark = Math.round(((score * maxMark) / valid) * 100) / 100;
  return { score, mark };
}

export function formatLiveNumber(locale: string, value: number) {
  return new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    maximumFractionDigits: 2,
  }).format(value);
}

/** `datetime-local` interpretado en Europe/Madrid. null si la hora no existe. */
export function madridWallToDate(wall: string): Date | null {
  if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(wall)) return null;
  const [date, time] = wall.split("T");
  const [year, month, day] = date.split("-").map(Number);
  const [hour, minute] = time.split(":").map(Number);
  if (!year || month < 1 || month > 12 || day < 1 || day > 31 || hour > 23 || minute > 59) {
    return null;
  }
  const timeZone = "Europe/Madrid";
  const utcGuess = Date.UTC(year, month - 1, day, hour, minute, 0);
  const offset = madridOffsetMs(new Date(utcGuess), timeZone);
  const instant = new Date(utcGuess - offset);
  const seen = madridParts(instant, timeZone);
  if (
    seen.year !== year ||
    seen.month !== month ||
    seen.day !== day ||
    seen.hour !== hour ||
    seen.minute !== minute
  ) {
    return null;
  }
  return instant;
}

export function windowError(opens: Date, closes: Date): "order" | "short" | "long" | null {
  const ms = closes.getTime() - opens.getTime();
  if (!(ms > 0)) return "order";
  if (ms < 5 * 60 * 1000) return "short";
  if (ms > 24 * 60 * 60 * 1000) return "long";
  return null;
}

function madridOffsetMs(instant: Date, timeZone: string) {
  const seen = madridParts(instant, timeZone);
  const asUtc = Date.UTC(seen.year, seen.month - 1, seen.day, seen.hour, seen.minute, seen.second);
  return asUtc - instant.getTime();
}

function madridParts(instant: Date, timeZone: string) {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
    hourCycle: "h23",
  }).formatToParts(instant);
  const pick = (type: Intl.DateTimeFormatPartTypes) =>
    Number(parts.find((part) => part.type === type)?.value);
  return {
    year: pick("year"),
    month: pick("month"),
    day: pick("day"),
    hour: pick("hour"),
    minute: pick("minute"),
    second: pick("second"),
  };
}
