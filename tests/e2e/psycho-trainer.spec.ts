import { expect, test } from "@playwright/test";

test.describe("Entrenador de psicotécnicos: atajos y flujo", () => {
  test("responde con 1-4 y A-D, y Enter no salta dos ejercicios", async ({ page }) => {
    await page.goto("/psicotecnicos");
    await expect(page.getByRole("heading", { name: "Ejercicio 1 de 10" })).toBeVisible();

    const options = page.getByTestId("psycho-option");
    await expect(options).toHaveCount(4);
    await expect(options.first()).toHaveAttribute("aria-keyshortcuts", "1 A");
    await expect(options.nth(1)).toHaveAttribute("aria-keyshortcuts", "2 B");

    await page.keyboard.press("1");
    await expect(page.getByText(/¡Correcto!|Incorrecto\. La respuesta era/)).toBeVisible();
    const next = page.getByRole("button", { name: "Siguiente" });
    await expect(next).toBeFocused();

    // Enter con el foco en «Siguiente» avanza un solo ejercicio.
    await page.keyboard.press("Enter");
    await expect(page.getByRole("heading", { name: "Ejercicio 2 de 10" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Ejercicio 3 de 10" })).toHaveCount(0);

    await page.keyboard.press("b");
    await expect(page.getByText(/¡Correcto!|Incorrecto\. La respuesta era/)).toBeVisible();
    await page.keyboard.press("ArrowRight");
    await expect(page.getByRole("heading", { name: "Ejercicio 3 de 10" })).toBeVisible();
  });

  test("en matrices las opciones visuales conservan la cuadrícula y el atajo", async ({ page }) => {
    await page.goto("/psicotecnicos/matrices");
    await expect(page.getByTestId("psycho-stem")).toBeVisible();
    const group = page.getByRole("group", { name: "Opciones de respuesta" });
    await expect(group).toHaveClass(/grid-cols-2/);
    await expect(group).toHaveClass(/sm:grid-cols-4/);
    const first = page.getByTestId("psycho-option").first();
    await expect(first).toHaveAttribute("aria-keyshortcuts", "1 A");
    await expect(first).toHaveAttribute("aria-label", /.+/);
    await page.keyboard.press("d");
    await expect(page.getByText(/¡Correcto!|Incorrecto\. La respuesta era/)).toBeVisible();
  });

  test("en catalán el teclado corrige y avanza", async ({ page }) => {
    await page.goto("/ca/psicotecnicos");
    await expect(page.getByRole("heading", { name: "Exercici 1 de 10" })).toBeVisible();
    await page.keyboard.press("2");
    await expect(page.getByText(/Correcte!|Incorrecte\. La resposta era/)).toBeVisible();
    await page.keyboard.press("Enter");
    await expect(page.getByRole("heading", { name: "Exercici 2 de 10" })).toBeVisible();
  });
});

test.describe("Entrenador de psicotécnicos en móvil @mobile", () => {
  test("a 390 px las opciones de texto y las visuales siguen usables con teclado", async ({
    page,
  }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/psicotecnicos");
    await expect(page.getByRole("heading", { name: "Ejercicio 1 de 10" })).toBeVisible();
    await page.keyboard.press("1");
    await expect(page.getByRole("button", { name: "Siguiente" })).toBeVisible();
    await page.keyboard.press("Enter");
    await expect(page.getByRole("heading", { name: "Ejercicio 2 de 10" })).toBeVisible();

    await page.goto("/psicotecnicos/matrices");
    const group = page.getByRole("group", { name: "Opciones de respuesta" });
    await expect(group).toHaveClass(/grid-cols-2/);
    await page.keyboard.press("a");
    await expect(page.getByText(/¡Correcto!|Incorrecto\. La respuesta era/)).toBeVisible();
  });
});
