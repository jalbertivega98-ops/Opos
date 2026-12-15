import { expect, test } from "@playwright/test";
import { confirmEmail, grantRole, newEmail, signUp } from "./helpers";

test.describe("Correo de campaña y promo de Navidad (ADR-094)", () => {
  test("/admin/correos muestra la audiencia y la vista previa", async ({ page }) => {
    test.setTimeout(120_000);
    const adminEmail = newEmail("admin");
    await signUp(page, adminEmail);
    await confirmEmail(page, adminEmail);
    grantRole(adminEmail, "admin");

    await page.goto("/admin/correos");
    await expect(page.getByRole("heading", { level: 1 })).toContainText("Correo de Navidad");
    await expect(page.getByTestId("campaign-counts")).toContainText("Cuentas en total");
    await expect(page.getByTestId("campaign-schedule-form")).toContainText("Todas las cuentas");
    await expect(page.getByTitle("Vista previa del correo")).toBeVisible();
  });

  test("un enlace de baja falso no da de baja a nadie", async ({ page }) => {
    await page.goto("/baja?u=11111111-1111-4111-8111-111111111111&t=firmafalsa1234");
    await page.getByRole("button", { name: "Darme de baja" }).click();
    await expect(page.getByText("El enlace no es válido")).toBeVisible();
  });
});
