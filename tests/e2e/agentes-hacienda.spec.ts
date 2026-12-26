import { expect, test } from "@playwright/test";

/** Agentes de la Hacienda Pública (ADR-121): ficha con los datos del BOE y sin psicotécnicos. */
test.describe("Agentes de la Hacienda Pública", () => {
  test("ficha con la guía de la convocatoria 2026", async ({ page }) => {
    await page.goto("/oposiciones/agentes-hacienda");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Oposiciones a Agentes de la Hacienda Pública",
    );
    await expect(page.getByText(/80 preguntas de 4 respuestas/).first()).toBeVisible();
    await expect(
      page.getByText(/10 supuestos prácticos de las materias específicas/).first(),
    ).toBeVisible();
    await expect(page.getByText(/1\.065 de acceso libre/).first()).toBeVisible();
    // La convocatoria no tiene psicotécnico: ni enlace ni página propia
    await expect(page.getByTestId("exam-psycho-link")).toHaveCount(0);
    const res = await page.goto("/oposiciones/agentes-hacienda/psicotecnicos");
    expect(res?.status()).toBe(404);
  });

  test("ficha en catalán", async ({ page }) => {
    await page.goto("/ca/oposiciones/agentes-hacienda");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Oposicions a Agents de la Hisenda Pública",
    );
  });
});
