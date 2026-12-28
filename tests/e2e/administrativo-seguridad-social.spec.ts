import { expect, test } from "@playwright/test";

/** Administrativo de la Seguridad Social (ADR-131): ficha con los datos del BOE y sin psicotécnicos. */
test.describe("Administrativo de la Seguridad Social", () => {
  test("ficha con la guía de la convocatoria 2026", async ({ page }) => {
    await page.goto("/oposiciones/administrativo-seguridad-social");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Oposiciones a Administrativo de la Seguridad Social",
    );
    // Franja de datos bajo el título (el detalle del examen va en pestañas ocultas hasta pulsarlas)
    const strip = page.getByTestId("exam-highlights");
    await expect(strip).toContainText("1.100");
    await expect(strip).toContainText("70 + 20");
    await expect(strip).toContainText("120 min");
    await expect(page.getByText(/70 preguntas de 4 respuestas/).first()).toBeAttached();
    await expect(page.getByTestId("exam-psycho-link")).toHaveCount(0);
    const res = await page.goto("/oposiciones/administrativo-seguridad-social/psicotecnicos");
    expect(res?.status()).toBe(404);
  });

  test("ficha en catalán", async ({ page }) => {
    await page.goto("/ca/oposiciones/administrativo-seguridad-social");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Oposicions a Administratiu de la Seguretat Social",
    );
  });
});
