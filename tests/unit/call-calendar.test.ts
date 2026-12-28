import { describe, expect, it } from "vitest";
import { comingSoonSheets } from "@/lib/coming-soon/exams";
import {
  CALENDAR_REVIEWED_ON,
  calendarCopy,
  calendarFaq,
  calendarRows,
  calendarSourceCorpus,
} from "@/lib/seo/call-calendar";
import { examGuides, getExamGuide } from "@/lib/seo/exam-guides";
import { upcomingDates } from "@/lib/seo/upcoming-dates";

const REVIEW = new Date("2026-12-27T12:00:00+01:00");

function textsOf(value: unknown, out: string[] = []): string[] {
  if (typeof value === "string") out.push(value);
  else if (Array.isArray(value)) value.forEach((v) => textsOf(v, out));
  else if (value && typeof value === "object") Object.values(value).forEach((v) => textsOf(v, out));
  return out;
}

function bilingual(value: unknown, path = ""): void {
  if (!value || typeof value !== "object") return;
  if ("es" in value && "ca" in value) {
    const pair = value as { es: unknown; ca: unknown };
    expect(typeof pair.es, path).toBe("string");
    expect(typeof pair.ca, path).toBe("string");
    expect(String(pair.es).trim().length, path).toBeGreaterThan(0);
    expect(String(pair.ca).trim().length, path).toBeGreaterThan(0);
    return;
  }
  for (const [k, v] of Object.entries(value)) bilingual(v, `${path}.${k}`);
}

describe("calendario de convocatorias", () => {
  it("cubre todas las guías y las fichas próximamente, con slug único", () => {
    const rows = calendarRows("es", REVIEW);
    const slugs = rows.map((r) => r.slug);
    expect(new Set(slugs).size).toBe(slugs.length);
    for (const g of examGuides()) expect(slugs).toContain(g.slug);
    for (const s of comingSoonSheets()) expect(slugs).toContain(s.slug);
    for (const slug of slugs) {
      expect(getExamGuide(slug) || comingSoonSheets().some((s) => s.slug === slug)).toBeTruthy();
    }
  });

  it("a 27/12/2026 las abiertas coinciden con la franja de plazos de la portada", () => {
    const open = calendarRows("es", REVIEW)
      .filter((r) => r.bucket === "open")
      .map((r) => r.slug)
      .sort();
    expect(open).toEqual(
      upcomingDates("es", REVIEW)
        .map((d) => d.slug)
        .sort(),
    );
    expect(open).toEqual(
      [
        "administrativo-estado",
        "administrativo-seguridad-social",
        "agentes-hacienda",
        "auxiliar-administrativo-estado",
      ].sort(),
    );
  });

  it("solo marca como pendiente lo que la guía deja sin publicar", () => {
    const pending = calendarRows("es", REVIEW)
      .filter((r) => r.bucket === "pending")
      .map((r) => r.slug)
      .sort();
    expect(pending).toEqual(
      ["serveis-penitenciaris-catalunya", "tropa-marineria", "correos-personal-laboral"].sort(),
    );
  });

  it("tiene textos ES/CA completos y metadescripción ≤155", () => {
    bilingual(calendarCopy);
    bilingual(calendarFaq);
    expect(calendarCopy.description.es.length).toBeLessThanOrEqual(155);
    expect(calendarCopy.description.ca.length).toBeLessThanOrEqual(155);
    expect(CALENDAR_REVIEWED_ON).toBe("2026-12-27");
    const ca = calendarRows("ca", REVIEW);
    expect(ca.every((r) => r.name && r.status && r.milestone)).toBe(true);
  });

  it("no inventa fechas: cada hito sale de la guía o de la ficha próximamente", () => {
    const corpus = calendarSourceCorpus();
    for (const locale of ["es", "ca"] as const) {
      for (const row of calendarRows(locale, REVIEW)) {
        const guide = getExamGuide(row.slug);
        const soon = comingSoonSheets().find((s) => s.slug === row.slug);
        const source = guide ?? soon;
        expect(source, row.slug).toBeTruthy();
        const values = (source?.calendar ?? []).map((c) =>
          locale === "ca" ? c.value.ca : c.value.es,
        );
        expect(
          values.some((v) => row.milestone.includes(v)),
          row.slug,
        ).toBe(true);
      }
    }
    const dateLike =
      /\b\d{1,2}\/\d{1,2}\/\d{4}\b|\b\d{1,2} de [a-záéíóúñ]+ de \d{4}\b|\b\d{1,2} d'[a-záéíóúñ]+ de \d{4}\b/gi;
    for (const text of [...textsOf(calendarCopy), ...textsOf(calendarFaq)]) {
      for (const match of text.match(dateLike) ?? []) {
        expect(corpus.includes(match) || match === "27/12/2026", match).toBe(true);
      }
    }
  });
});
