import { describe, expect, it } from "vitest";
import { upcomingDates } from "@/lib/seo/upcoming-dates";

describe("upcomingDates (ADR-087)", () => {
  it("toma las fechas de la guía y oculta las pasadas", () => {
    const dec12 = upcomingDates("es", new Date("2026-12-12T10:00:00Z"));
    expect(dec12.map((d) => d.slug)).toEqual([
      "auxiliar-administrativo-estado",
      "administrativo-estado",
      "agentes-hacienda",
      "mossos-esquadra",
    ]);
    expect(dec12[3].value).toBe("Del 23 de noviembre al 21 de diciembre de 2026");
    expect(dec12[0].exam).toBe("Auxiliar Administrativo del Estado");
    // El 22/12 ya no sale la prueba física de Mossos; en enero, solo Agentes de Hacienda (hasta el 25/01).
    expect(upcomingDates("es", new Date("2026-12-22T10:00:00Z")).map((d) => d.slug)).not.toContain(
      "mossos-esquadra",
    );
    expect(upcomingDates("es", new Date("2027-01-02T10:00:00Z")).map((d) => d.slug)).toEqual([
      "agentes-hacienda",
    ]);
    expect(upcomingDates("es", new Date("2027-01-26T10:00:00Z"))).toEqual([]);
  });

  it("traduce al catalán", () => {
    const [first] = upcomingDates("ca", new Date("2026-12-12T10:00:00Z"));
    expect(first.label).toBe("Sol·licituds de la convocatòria 2026");
  });
});
