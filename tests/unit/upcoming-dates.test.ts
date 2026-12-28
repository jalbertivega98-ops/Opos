import { describe, expect, it } from "vitest";
import { upcomingDates } from "@/lib/seo/upcoming-dates";

describe("upcomingDates (ADR-087)", () => {
  it("toma las fechas de la guía y oculta las pasadas", () => {
    const dec12 = upcomingDates("es", new Date("2026-12-12T10:00:00Z"));
    expect(dec12.map((d) => d.slug)).toEqual([
      "auxiliar-administrativo-estado",
      "administrativo-estado",
      "agentes-hacienda",
      "administrativo-seguridad-social",
    ]);
    expect(dec12[0].exam).toBe("Auxiliar Administrativo del Estado");
    expect(upcomingDates("es", new Date("2026-12-22T10:00:00Z")).map((d) => d.slug)).not.toContain(
      "mossos-esquadra",
    );
    // El plazo de la AGE acaba el 28/12 (ADR-132): el 29/12 quedan Hacienda y Seguridad Social.
    expect(upcomingDates("es", new Date("2026-12-28T20:00:00Z")).map((d) => d.slug)).toContain(
      "administrativo-estado",
    );
    expect(upcomingDates("es", new Date("2026-12-29T10:00:00Z")).map((d) => d.slug)).toEqual([
      "agentes-hacienda",
      "administrativo-seguridad-social",
    ]);
    expect(upcomingDates("es", new Date("2027-01-02T10:00:00Z")).map((d) => d.slug)).toEqual([
      "agentes-hacienda",
      "administrativo-seguridad-social",
    ]);
    expect(upcomingDates("es", new Date("2027-01-26T10:00:00Z")).map((d) => d.slug)).toEqual([
      "administrativo-seguridad-social",
    ]);
    expect(upcomingDates("es", new Date("2027-01-27T10:00:00Z"))).toEqual([]);
  });

  it("traduce al catalán", () => {
    const [first] = upcomingDates("ca", new Date("2026-12-12T10:00:00Z"));
    expect(first.label).toBe("Sol·licituds de la convocatòria 2026");
  });

  it("no deja entradas caducadas a 27/12/2026", async () => {
    const { upcomingSchedule } = await import("@/lib/seo/upcoming-dates");
    expect(upcomingSchedule.every((u) => u.until >= "2026-12-27")).toBe(true);
    expect(upcomingSchedule.map((u) => u.slug)).not.toContain("mossos-esquadra");
  });
});
