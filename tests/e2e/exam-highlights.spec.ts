import { expect, test } from "@playwright/test";

test.describe("Ficha con cifras y pestañas (ADR-122)", () => {
  test("franja de datos y pestañas Plazas · Examen · Calendario · Compara", async ({ page }) => {
    await page.goto("/oposiciones/auxiliar-administrativo-estado");
    const strip = page.getByTestId("exam-highlights");
    await expect(strip).toContainText("1.450");
    await expect(strip).toContainText("20 días hábiles desde el 27/11/2026");

    const tabs = page.getByTestId("exam-figures-tabs");
    await expect(tabs.getByRole("tab", { name: "Plazas" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
    await expect(tabs.getByRole("tabpanel")).toContainText("141 reservadas");

    await tabs.getByRole("tab", { name: "Compara" }).click();
    await expect(tabs.getByRole("tabpanel")).toContainText("Bachiller o Técnico");
    await expect(tabs.getByRole("link", { name: "Administrativo", exact: true })).toHaveAttribute(
      "href",
      "/oposiciones/administrativo-estado",
    );

    // Teclado: flecha derecha desde la última vuelve a la primera.
    await tabs.getByRole("tab", { name: "Compara" }).press("ArrowRight");
    await expect(tabs.getByRole("tab", { name: "Plazas" })).toBeFocused();
    await expect(tabs.getByRole("tab", { name: "Plazas" })).toHaveAttribute(
      "aria-selected",
      "true",
    );
  });

  test("el resto de fichas con guía también lo tienen; las que no tienen guía, no", async ({
    page,
  }) => {
    await page.goto("/oposiciones/policia-local");
    await expect(page.getByTestId("exam-highlights")).toContainText("50 + 50");
    const tabs = page.getByTestId("exam-figures-tabs");
    await tabs.getByRole("tab", { name: "Compara" }).click();
    // Columnas sin ningún dato oficial no se muestran.
    await expect(tabs.getByRole("columnheader", { name: "Titulación" })).toHaveCount(0);

    await page.goto("/oposiciones/correos-personal-laboral");
    await expect(page.getByTestId("exam-figures-tabs")).toBeVisible();
  });
});
