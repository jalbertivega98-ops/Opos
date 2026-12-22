import type { ExamFact } from "@/lib/seo/exam-guides";

/**
 * Fecha a la que se puede anclar el plan (ADR-104). Solo fechas que ya están
 * en una convocatoria publicada o, si no hay, en el calendario de la guía.
 * No inventa días: un texto que no es una fecha sola se ignora.
 */

export type AnchorKind = "official" | "expected";

export type PlanAnchor = {
  date: string;
  kind: AnchorKind;
  source: "catalog" | "guide";
  label: { es: string; ca: string };
};

export type CatalogCallDate = {
  exam_date: string | null;
  status: string;
  title: string;
  year: number;
};

/** Día de hoy en Madrid, como «AAAA-MM-DD». */
export function madridToday(now = new Date()): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Europe/Madrid" }).format(now);
}

export function formatLongDate(iso: string, locale: "es" | "ca"): string {
  return new Intl.DateTimeFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "Europe/Madrid",
  }).format(new Date(`${iso}T12:00:00Z`));
}

const MONTHS: Record<string, number> = {
  enero: 1,
  gener: 1,
  febrero: 2,
  febrer: 2,
  marzo: 3,
  març: 3,
  marc: 3,
  abril: 4,
  mayo: 5,
  maig: 5,
  junio: 6,
  juny: 6,
  julio: 7,
  juliol: 7,
  agosto: 8,
  agost: 8,
  septiembre: 9,
  setiembre: 9,
  setembre: 9,
  octubre: 10,
  noviembre: 11,
  novembre: 11,
  diciembre: 12,
  desembre: 12,
};

const NOT_AN_EXAM =
  /nota de corte|nota de tall|resultad|solicitud|sol·licitud|sol\.licitud|físic|fisic/;
const EXAM_LABEL = /examen|prueba|prova/;
const SOLO_DATE =
  /^(?:previst[oa]s?\s+el\s+)?(\d{1,2})\s+d(?:e\s+|['’])([a-zàèéíïòóúüç]+)(?:\s+de\s+|\s+del\s+|\s+d['’])(\d{4})$/iu;

/** Una fecha sola («17 de octubre de 2026»). Rangos y textos sin día no valen. */
export function parseSoloDate(value: string): string | null {
  const match = SOLO_DATE.exec(value.trim().normalize("NFC"));
  if (!match) return null;
  const day = Number(match[1]);
  const month = MONTHS[match[2]!.toLowerCase()];
  const year = Number(match[3]);
  if (!month) return null;
  const dt = new Date(Date.UTC(year, month - 1, day));
  if (
    year < 2000 ||
    year > 2100 ||
    dt.getUTCFullYear() !== year ||
    dt.getUTCMonth() !== month - 1 ||
    dt.getUTCDate() !== day
  ) {
    return null;
  }
  return `${year}-${String(month).padStart(2, "0")}-${String(day).padStart(2, "0")}`;
}

function isExamFact(fact: ExamFact): boolean {
  const labels = `${fact.label.es} ${fact.label.ca}`.toLowerCase();
  if (NOT_AN_EXAM.test(labels)) return false;
  return EXAM_LABEL.test(labels);
}

/** La primera fecha de examen futura que la guía dice con un día concreto. */
export function guideExamAnchor(
  calendar: ExamFact[] | undefined,
  today: string,
): PlanAnchor | null {
  if (!calendar) return null;
  const found: PlanAnchor[] = [];
  for (const fact of calendar) {
    if (!isExamFact(fact)) continue;
    const date = parseSoloDate(fact.value.es) ?? parseSoloDate(fact.value.ca);
    if (!date || date < today) continue;
    found.push({
      date,
      kind: "expected",
      source: "guide",
      label: fact.label,
    });
  }
  found.sort((a, b) => a.date.localeCompare(b.date));
  return found[0] ?? null;
}

function earliest(rows: CatalogCallDate[]): CatalogCallDate | null {
  const dated = rows.filter((row) => row.exam_date);
  dated.sort((a, b) => a.exam_date!.localeCompare(b.exam_date!));
  return dated[0] ?? null;
}

/**
 * Fecha del plan: primero la convocatoria publicada (oficial si ya no es solo
 * una previsión) y, si no hay, la de la guía. Siempre de hoy en adelante.
 */
export function pickAnchorDate(input: {
  today: string;
  calls: CatalogCallDate[];
  calendar?: ExamFact[];
}): PlanAnchor | null {
  const future = input.calls.filter(
    (row) => row.exam_date !== null && row.exam_date >= input.today,
  );
  const chosen = earliest(future.filter((row) => row.status !== "expected")) ?? earliest(future);
  if (chosen?.exam_date) {
    const label = `${chosen.title} (${chosen.year})`;
    return {
      date: chosen.exam_date,
      kind: chosen.status === "expected" ? "expected" : "official",
      source: "catalog",
      label: { es: label, ca: label },
    };
  }
  return guideExamAnchor(input.calendar, input.today);
}
