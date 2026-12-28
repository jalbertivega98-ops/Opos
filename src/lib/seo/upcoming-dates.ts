import { examShortName, getExamGuide, tr } from "./exam-guides";

/**
 * Franja «Plazos y fechas» de la portada (ADR-087). Cada entrada apunta a una fecha
 * del calendario oficial que ya está en la guía de la oposición (`calendar`, por su
 * etiqueta en castellano): aquí no se escribe ninguna fecha nueva, solo hasta cuándo se
 * muestra (`until`, día incluido, hora de Madrid). Si la etiqueta deja de existir en la
 * guía, la entrada desaparece sola.
 */
const UPCOMING: { slug: string; label: string; until: string }[] = [
  {
    slug: "auxiliar-administrativo-estado",
    label: "Solicitudes de la convocatoria 2026",
    // 20 días hábiles desde el 27/11/2026 acaban el lunes 28/12 (8/12 y 25/12 son festivos).
    until: "2026-12-28",
  },
  {
    slug: "administrativo-estado",
    label: "Solicitudes de la convocatoria 2026",
    // 20 días hábiles desde el 27/11/2026 acaban el lunes 28/12 (8/12 y 25/12 son festivos).
    until: "2026-12-28",
  },
  {
    slug: "agentes-hacienda",
    label: "Solicitudes de la convocatoria 2026",
    until: "2027-01-25",
  },
  {
    slug: "administrativo-seguridad-social",
    label: "Solicitudes de la convocatoria 2026",
    // Solo decide hasta cuándo se ve en la portada; la ficha da el texto oficial (20 días hábiles
    // desde el 25/12/2026, con 25/12, 1/01 y 6/01 festivos: por nuestra cuenta, el 26/01/2027).
    until: "2027-01-26",
  },
];

/** Copia de las entradas configuradas, para comprobar que no queda ninguna caducada. */
export const upcomingSchedule = UPCOMING;

export type UpcomingDate = { slug: string; exam: string; label: string; value: string };

/** Día de hoy en Madrid, como «AAAA-MM-DD». */
const madridToday = (now: Date) =>
  new Intl.DateTimeFormat("en-CA", { timeZone: "Europe/Madrid" }).format(now);

export function upcomingDates(locale: string, now = new Date()): UpcomingDate[] {
  const today = madridToday(now);
  return UPCOMING.filter((u) => u.until >= today).flatMap((u) => {
    const g = getExamGuide(u.slug);
    const fact = g?.calendar.find((c) => c.label.es === u.label);
    if (!g || !fact) return [];
    return [
      {
        slug: u.slug,
        exam: examShortName(g, locale).replace(/\s*\([^)]*\)$/, ""),
        label: tr(fact.label, locale),
        value: tr(fact.value, locale),
      },
    ];
  });
}
