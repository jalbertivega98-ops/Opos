import { expect, test } from "@playwright/test";
import { confirmEmail, grantRole, newEmail, signUp } from "./helpers";

/** Lee los bloques JSON-LD de la página. */
async function jsonLdTypes(page: import("@playwright/test").Page) {
  const blocks = await page.locator('script[type="application/ld+json"]').allTextContents();
  return blocks.flatMap((b) => {
    const data = JSON.parse(b);
    return (Array.isArray(data) ? data : [data]).flatMap((d) => d["@type"]);
  });
}

test.describe("SEO y GEO (ADR-025)", () => {
  test("robots.txt, sitemap.xml y llms.txt responden", async ({ request }) => {
    const robots = await request.get("/robots.txt");
    expect(robots.status()).toBe(200);
    // En local no es indexable: se bloquea todo.
    expect(await robots.text()).toContain("Disallow: /");

    const sitemap = await request.get("/sitemap.xml");
    expect(sitemap.status()).toBe(200);
    const xml = await sitemap.text();
    expect(xml).toContain("/oposiciones/mossos-esquadra");
    expect(xml).toContain("/ca/psicotecnicos/interpretacion-de-tablas");
    expect(xml).toContain('hreflang="ca"');
    // Fichas «próximamente» sin guía: fuera del sitemap.
    expect(xml).not.toContain("/oposiciones/correos-personal-laboral");
    expect(xml).toContain("/oposiciones/guardia-urbana-barcelona");
    expect(xml).toContain("/entrevista/mossos-esquadra");
    expect(xml).toContain('hreflang="x-default"');

    const llms = await request.get("/llms.txt");
    expect(llms.headers()["content-type"]).toContain("text/plain");
    expect(await llms.text()).toContain("# OPOSAPRUEBA");
  });

  test("guía de oposición: canonical, hreflang, datos oficiales y JSON-LD", async ({ page }) => {
    await page.goto("/oposiciones/auxiliar-administrativo-estado");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Oposiciones a Auxiliar Administrativo del Estado",
    );
    await expect(page.locator('link[rel="canonical"]')).toHaveAttribute(
      "href",
      /\/oposiciones\/auxiliar-administrativo-estado$/,
    );
    await expect(page.locator('link[rel="alternate"][hreflang="ca"]')).toHaveAttribute(
      "href",
      /\/ca\/oposiciones\/auxiliar-administrativo-estado$/,
    );
    await expect(
      page.getByText("1.450 (141 reservadas a personas con discapacidad)"),
    ).toBeVisible();
    await expect(page.getByRole("link", { name: /BOE-A-2026-24839/ })).toHaveAttribute(
      "href",
      /boe\.es/,
    );
    expect(await jsonLdTypes(page)).toEqual(
      expect.arrayContaining(["BreadcrumbList", "WebPage", "FAQPage"]),
    );
    // Enlace a la página del tipo de psicotécnico.
    await page.locator("#main").getByRole("link", { name: "Interpretación de tablas" }).click();
    await expect(page).toHaveURL(/\/psicotecnicos\/interpretacion-de-tablas$/);
  });

  test("página de tipo de psicotécnico: entrenador, método y datos estructurados", async ({
    page,
  }) => {
    await page.goto("/ca/psicotecnicos/matrices");
    await expect(page.locator("html")).toHaveAttribute("lang", "ca");
    await expect(page.getByRole("heading", { level: 1 })).toContainText("matrius");
    await page.getByTestId("psycho-option").first().click();
    await expect(page.getByText(/Correcte|Incorrecte/)).toBeVisible();
    expect(await page.content()).not.toContain("answerIndex");
    expect(await jsonLdTypes(page)).toEqual(expect.arrayContaining(["Quiz", "BreadcrumbList"]));
  });

  test("ejemplos resueltos y pie con enlaces a fichas y psicotécnicos (ADR-050)", async ({
    page,
  }) => {
    await page.goto("/psicotecnicos/probabilidad");
    await expect(page.getByRole("heading", { name: "Ejemplos resueltos" })).toBeVisible();
    await expect(page.getByText(/^Solución: [A-F]\.$/)).toHaveCount(3);
    // Las oposiciones relacionadas muestran su nombre, no el slug.
    await expect(
      page
        .locator("#exams")
        .locator("..")
        .getByRole("link", { name: /Auxiliar Administrativo/ }),
    ).toBeVisible();
    const footer = page.getByRole("contentinfo");
    await expect(
      footer.getByRole("link", { name: "Mossos d'Esquadra", exact: true }),
    ).toHaveAttribute("href", "/oposiciones/mossos-esquadra");
    await footer.getByRole("link", { name: "Series numéricas" }).click();
    await expect(page).toHaveURL(/\/psicotecnicos\/series-numericas$/);
  });

  test("«Cómo trabajamos»: fuentes, revisión, precios de la BD y enlace en el pie (ADR-075)", async ({
    page,
  }) => {
    await page.goto("/");
    await page.getByRole("contentinfo").getByRole("link", { name: "Cómo trabajamos" }).click();
    await expect(page).toHaveURL(/\/como-trabajamos$/);
    await expect(page.getByRole("heading", { level: 1 })).toHaveText("Cómo trabajamos");
    await expect(page.getByRole("heading", { name: "Si encuentras un error" })).toBeVisible();
    await expect(page.getByRole("link", { name: /@/ }).first()).toHaveAttribute("href", /^mailto:/);
    // La tabla solo lista oposiciones con Premium a la venta (en local no hay precios).
    await expect(page.getByTestId("about-prices")).toContainText("Premium");
    expect(await jsonLdTypes(page)).toEqual(
      expect.arrayContaining(["AboutPage", "BreadcrumbList"]),
    );

    await page.goto("/ca/como-trabajamos");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText("Com treballem");
  });

  test("la portada enlaza las páginas gratuitas sin registro (ADR-086)", async ({ page }) => {
    await page.goto("/");
    const free = page.getByTestId("free-resources");
    await expect(
      free.getByRole("link", { name: "Psicotécnicos de Mossos d'Esquadra" }),
    ).toHaveAttribute("href", "/oposiciones/mossos-esquadra/psicotecnicos");
    await expect(
      free.getByRole("link", { name: "Pruebas físicas de Bombers de la Generalitat" }),
    ).toHaveAttribute("href", "/oposiciones/bombers-generalitat/prueba-fisica");
    await expect(
      free.getByRole("link", { name: "Calculadora de nota de Auxiliar Administrativo del Estado" }),
    ).toHaveAttribute("href", "/oposiciones/auxiliar-administrativo-estado/calcular-nota");
    await expect(free.getByRole("link", { name: /Probabilidad de que salga/ })).toHaveAttribute(
      "href",
      "/calculadora-probabilidad-temas",
    );
  });

  test("?tipo= de psicotécnicos redirige de forma permanente a la URL limpia", async ({
    page,
    playwright,
    baseURL,
  }) => {
    const cases = [
      { from: "/psicotecnicos?tipo=equations", to: "/psicotecnicos/ecuaciones" },
      { from: "/psicotecnicos?tipo=series", to: "/psicotecnicos/series-numericas" },
      { from: "/psicotecnicos?tipo=codes", to: "/psicotecnicos/codificacion" },
      { from: "/ca/psicotecnicos?tipo=antonyms", to: "/ca/psicotecnicos/antonimos" },
      { from: "/ca/psicotecnicos?tipo=codes", to: "/ca/psicotecnicos/codificacion" },
    ] as const;
    // Sin cookies: si NEXT_LOCALE=ca, next-intl responde 307 a /ca/… antes del 308.
    const anon = await playwright.request.newContext({ baseURL });
    try {
      for (const { from, to } of cases) {
        const res = await anon.get(from, { maxRedirects: 0 });
        expect(res.status(), from).toBe(308);
        expect(res.headers().location, from).toMatch(new RegExp(`${to}$`));
        await page.context().clearCookies();
        await page.goto(from);
        await expect(page).toHaveURL(new RegExp(`${to}$`));
        await expect(page.locator('link[rel="canonical"]')).toHaveAttribute(
          "href",
          new RegExp(`${to}$`),
        );
      }
    } finally {
      await anon.dispose();
    }
    await page.context().clearCookies();
    await page.goto("/psicotecnicos?tipo=desconocido");
    await expect(page.locator('link[rel="canonical"]')).toHaveAttribute("href", /\/psicotecnicos$/);
  });

  test("test psicotécnico en PDF: 40 ejercicios fijos con soluciones (ADR-109)", async ({
    page,
  }) => {
    await page.goto("/psicotecnicos/pdf");
    await expect(page).toHaveTitle("Test psicotécnico gratis en PDF: 40 ejercicios con soluciones");
    await expect(page.getByTestId("psycho-pdf-questions").locator("ol > li")).toHaveCount(40);
    await expect(page.getByTestId("psycho-pdf-solutions").locator("ol > li")).toHaveCount(40);
    await expect(page.getByRole("button", { name: "Imprimir o guardar en PDF" })).toBeVisible();
    const first = await page.getByTestId("psycho-pdf-questions").innerText();
    await page.reload();
    expect(await page.getByTestId("psycho-pdf-questions").innerText()).toBe(first);
    const ld = await page.locator('script[type="application/ld+json"]').allTextContents();
    expect(ld.some((j) => j.includes('"Quiz"'))).toBe(true);
  });

  test("zonas privadas y búsquedas no indexables", async ({ page }) => {
    await page.goto("/entrar");
    await expect(page.locator('meta[name="robots"]')).toHaveAttribute("content", /noindex/);
    const search = await page.goto("/oposiciones?q=mossos");
    expect(search?.headers()["x-robots-tag"]).toMatch(/noindex/);
    await expect(page.locator('link[rel="canonical"]')).toHaveAttribute("href", /\/oposiciones$/);
  });

  test("el panel de tráfico registra visitas desde IA y solo lo ve el personal", async ({
    page,
    request,
  }) => {
    test.setTimeout(90_000);
    await request.get("/psicotecnicos/probabilidad", {
      headers: {
        accept: "text/html",
        "sec-fetch-dest": "document",
        referer: "https://www.perplexity.ai/search?q=psicotecnicos",
      },
    });
    // Enlace de campaña por oposición (ADR-080).
    await request.get(
      "/ca/oposiciones/bombers-generalitat?utm_source=telegram&utm_campaign=bombers",
      {
        headers: { accept: "text/html", "sec-fetch-dest": "document" },
      },
    );
    const email = newEmail("trafico");
    await signUp(page, email);
    await confirmEmail(page, email);
    await page.goto("/admin/trafico");
    await expect(page).not.toHaveURL(/\/admin\/trafico$/); // alumna: sin acceso
    grantRole(email, "admin");
    await page.goto("/admin/trafico");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Tráfico desde buscadores e IA",
    );
    await expect(page.getByTestId("traffic-landings")).toContainText(
      "/psicotecnicos/probabilidad · perplexity",
    );
    await expect(page.getByTestId("traffic-campaign-sources")).toContainText("bombers · telegram");
  });
});
