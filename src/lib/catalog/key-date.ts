/** Próxima fecha clave de una oposición a partir de sus convocatorias publicadas. */
export type CallDates = {
  is_published: boolean;
  exam_date: string | null;
  application_end: string | null;
};

export type KeyDate = { kind: "exam" | "applications"; date: string; days: number };

/** Fecha de hoy en Madrid como YYYY-MM-DD (la ficha se regenera cada 10 minutos). */
export function todayInMadrid(): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: "Europe/Madrid",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());
}

function daysBetween(from: string, to: string): number {
  return Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000);
}

/**
 * Elige la próxima fecha que importa al opositor: el examen si ya hay fecha oficial;
 * si no, el fin del plazo de solicitudes; si no, ninguna (se dice que aún no hay fecha).
 * Solo usa convocatorias publicadas en la base de datos (fuente oficial verificada).
 */
export function pickKeyDate(calls: CallDates[], today: string = todayInMadrid()): KeyDate | null {
  const published = calls.filter((c) => c.is_published);
  const exams = published
    .map((c) => c.exam_date)
    .filter((d): d is string => !!d && d >= today)
    .sort();
  if (exams[0]) return { kind: "exam", date: exams[0], days: daysBetween(today, exams[0]) };
  const ends = published
    .map((c) => c.application_end)
    .filter((d): d is string => !!d && d >= today)
    .sort();
  if (ends[0]) return { kind: "applications", date: ends[0], days: daysBetween(today, ends[0]) };
  return null;
}
