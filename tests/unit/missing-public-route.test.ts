import { describe, expect, it } from "vitest";
import {
  examSlugFromPublicPath,
  isUnknownClosedPublicRoute,
  localeFromPathname,
  unmatchedNotFoundPath,
} from "@/lib/seo/missing-public-route";

describe("localeFromPathname", () => {
  it("distingue el prefijo catalán", () => {
    expect(localeFromPathname("/oposiciones/no-existe")).toBe("es");
    expect(localeFromPathname("/ca/oposiciones/no-existe")).toBe("ca");
    expect(unmatchedNotFoundPath("ca")).toBe("/ca/__not-found");
  });
});

describe("isUnknownClosedPublicRoute", () => {
  it("marca parámetros públicos que la página resolvería con notFound()", () => {
    expect(isUnknownClosedPublicRoute("/test/no-existe")).toBe(true);
    expect(isUnknownClosedPublicRoute("/psicotecnicos/no-existe")).toBe(true);
    expect(isUnknownClosedPublicRoute("/ca/psicotecnicos/no-existe")).toBe(true);
    expect(isUnknownClosedPublicRoute("/legal/inventado")).toBe(true);
    expect(isUnknownClosedPublicRoute("/comparar/no-existe")).toBe(true);
    expect(isUnknownClosedPublicRoute("/entrevista/no-existe")).toBe(true);
    expect(isUnknownClosedPublicRoute("/oposiciones/mossos-esquadra/calcular-nota")).toBe(true);
  });

  it("deja pasar las páginas públicas válidas", () => {
    expect(isUnknownClosedPublicRoute("/test/constitucion-espanola")).toBe(false);
    expect(isUnknownClosedPublicRoute("/psicotecnicos/series-numericas")).toBe(false);
    expect(isUnknownClosedPublicRoute("/psicotecnicos/pdf")).toBe(false);
    expect(isUnknownClosedPublicRoute("/legal/aviso-legal")).toBe(false);
    expect(isUnknownClosedPublicRoute("/oposiciones/mossos-esquadra")).toBe(false);
    expect(isUnknownClosedPublicRoute("/")).toBe(false);
  });
});

describe("examSlugFromPublicPath", () => {
  it("pide el slug de las fichas dinámicas y de sus hijas", () => {
    expect(examSlugFromPublicPath("/oposiciones/no-existe")).toBe("no-existe");
    expect(examSlugFromPublicPath("/oposiciones/no-existe/test")).toBe("no-existe");
    expect(examSlugFromPublicPath("/ca/oposiciones/mossos-esquadra")).toBe("mossos-esquadra");
  });

  it("no consulta el catálogo en el índice ni en las fichas estáticas", () => {
    expect(examSlugFromPublicPath("/oposiciones")).toBeNull();
    expect(examSlugFromPublicPath("/oposiciones/gestion-procesal")).toBeNull();
    expect(examSlugFromPublicPath("/test/no-existe")).toBeNull();
  });
});
