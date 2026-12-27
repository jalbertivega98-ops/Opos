import { expect, test } from "@playwright/test";

test.describe("Psicotécnicos por oposición (ADR-063)", () => {
  test("Mossos: formato oficial, práctica gratis y enlaces", async ({ page }) => {
    await page.goto("/oposiciones/mossos-esquadra");
    await expect(page.getByTestId("exam-psycho-link")).toHaveAttribute(
      "href",
      "/oposiciones/mossos-esquadra/psicotecnicos",
    );

    await page.goto("/oposiciones/mossos-esquadra/psicotecnicos");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Psicotécnicos de Mossos d'Esquadra gratis",
    );
    await expect(page).toHaveTitle(/^Psicotécnico Mossos gratis: 80 preguntas en 35 minutos/);
    await expect(page.getByTestId("official-format")).toContainText("80 preguntas en 35 minutos");
    await expect(page.getByTestId("official-format")).toContainText(
      "Tipos de ejercicio que la entrenan",
    );

    // Ejemplos resueltos fijos en el HTML, uno por tipo (ADR-083).
    const examples = page.getByTestId("exam-psycho-examples");
    await expect(examples.locator("ol > li")).toHaveCount(14);
    await expect(examples).toContainText("Solución:");
    await expect(page.getByRole("heading", { name: "Ejercicio 1 de 10" })).toBeVisible();
    await expect(page.getByRole("link", { name: /Matrices/ }).first()).toHaveAttribute(
      "href",
      /\/psicotecnicos\//,
    );
    await expect(page.locator('link[rel="canonical"]')).toHaveAttribute(
      "href",
      /\/oposiciones\/mossos-esquadra\/psicotecnicos$/,
    );

    // FAQ con los datos de la guía y enlaces a otras oposiciones (ADR-082).
    const faq = page.getByTestId("exam-psycho-faq");
    await expect(faq).toContainText("¿Cómo es el psicotécnico de Mossos d'Esquadra?");
    await expect(faq).toContainText("80 preguntas en 35 minutos");
    const ld = await page.locator('script[type="application/ld+json"]').allTextContents();
    expect(ld.some((j) => j.includes('"FAQPage"'))).toBe(true);
    // Aptitudes de las bases con sus tipos y FAQ propias de Mossos (ADR-124)
    await expect(page.getByTestId("psycho-aptitudes").locator("tbody tr")).toHaveCount(5);
    await expect(page.getByTestId("exam-psycho-faq")).toContainText(
      "¿Resta fallar en el psicotécnico de Mossos?",
    );
    await expect(
      page.getByRole("link", { name: "Psicotécnicos de Guardia Urbana de Barcelona gratis" }),
    ).toHaveAttribute("href", "/oposiciones/guardia-urbana-barcelona/psicotecnicos");
  });

  test("el índice de psicotécnicos enlaza los de cada oposición", async ({ page }) => {
    await page.goto("/psicotecnicos");
    const section = page.getByTestId("psycho-by-exam");
    await expect(section.getByRole("link")).toHaveCount(7);
    await section.getByRole("link", { name: /Mossos/ }).click();
    await expect(page).toHaveURL(/\/oposiciones\/mossos-esquadra\/psicotecnicos$/);
  });

  test("Guardia Civil y Policía Nacional: formato de sus bases y título propio (ADR-107)", async ({
    page,
  }) => {
    await page.goto("/oposiciones/guardia-civil-cabos-guardias/psicotecnicos");
    await expect(page).toHaveTitle("Psicotécnico Guardia Civil gratis: 80 preguntas en 55 minutos");
    await expect(page.getByText(/80 preguntas en 55 minutos/).first()).toBeVisible();
    await expect(page.getByTestId("exam-psycho-examples").locator("ol > li")).toHaveCount(14);
    await expect(page.getByTestId("psycho-pdf-link")).toHaveAttribute("href", "/psicotecnicos/pdf");
    const pn = await page.goto("/oposiciones/policia-nacional-basica/psicotecnicos");
    expect(pn?.status()).toBe(200);
    await expect(page.getByRole("heading", { level: 1 })).toContainText("Policía Nacional");
  });

  test("Tropa: siete factores de las bases y FAQ propias; GC con FAQ de nota (ADR-125)", async ({
    page,
  }) => {
    await page.goto("/oposiciones/tropa-marineria/psicotecnicos");
    await expect(page.getByTestId("psycho-aptitudes").locator("tbody tr")).toHaveCount(7);
    await expect(page.getByTestId("exam-psycho-faq")).toContainText("¿Tiene nota mínima");
    await page.goto("/oposiciones/guardia-civil-cabos-guardias/psicotecnicos");
    await expect(page.getByTestId("psycho-aptitudes")).toHaveCount(0);
    await expect(page.getByTestId("exam-psycho-faq")).toContainText("de 0 a 30");
  });

  test("sitemap y oposiciones sin psicotécnico", async ({ request, page }) => {
    const xml = await (await request.get("/sitemap.xml")).text();
    expect(xml).toContain("/oposiciones/mossos-esquadra/psicotecnicos");
    expect(xml).toContain("/ca/oposiciones/auxiliar-administrativo-estado/psicotecnicos");
    expect(xml).not.toContain("/oposiciones/auxilio-judicial/psicotecnicos");
    expect((await request.get("/oposiciones/auxilio-judicial/psicotecnicos")).status()).toBe(404);

    await page.goto("/oposiciones/auxilio-judicial");
    await expect(page.getByTestId("exam-psycho-link")).toHaveCount(0);
  });
});
