import { describe, expect, it } from "vitest";
import { psychoTipoRedirectPath } from "@/lib/seo/psycho-tipo-redirect";
import { psychoGuides } from "@/lib/seo/psycho-guides";

describe("psychoTipoRedirectPath", () => {
  it("mapea cada tipo conocido a su URL limpia en es y ca", () => {
    for (const g of psychoGuides()) {
      expect(psychoTipoRedirectPath("es", g.type)).toBe(`/psicotecnicos/${g.slug}`);
      expect(psychoTipoRedirectPath("ca", g.type)).toBe(`/ca/psicotecnicos/${g.slug}`);
    }
  });

  it("usa los slugs reales del catálogo (codes → codificacion)", () => {
    expect(psychoTipoRedirectPath("es", "codes")).toBe("/psicotecnicos/codificacion");
    expect(psychoTipoRedirectPath("ca", "codes")).toBe("/ca/psicotecnicos/codificacion");
    expect(psychoTipoRedirectPath("es", "synonyms")).toBe("/psicotecnicos/sinonimos");
    expect(psychoTipoRedirectPath("ca", "spelling")).toBe("/ca/psicotecnicos/ortografia");
    expect(psychoTipoRedirectPath("es", "letters")).toBe("/psicotecnicos/series-de-letras");
    expect(psychoTipoRedirectPath("es", "series")).toBe("/psicotecnicos/series-numericas");
    expect(psychoTipoRedirectPath("ca", "antonyms")).toBe("/ca/psicotecnicos/antonimos");
    expect(psychoTipoRedirectPath("es", "equations")).toBe("/psicotecnicos/ecuaciones");
  });

  it("no redirige si no hay tipo o el valor es desconocido", () => {
    expect(psychoTipoRedirectPath("es", undefined)).toBeNull();
    expect(psychoTipoRedirectPath("ca", undefined)).toBeNull();
    expect(psychoTipoRedirectPath("es", "")).toBeNull();
    expect(psychoTipoRedirectPath("es", "desconocido")).toBeNull();
    expect(psychoTipoRedirectPath("ca", "codigos")).toBeNull();
    expect(psychoTipoRedirectPath("es", ["codes"])).toBeNull();
  });
});
