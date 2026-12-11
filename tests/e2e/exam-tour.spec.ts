import { expect, test } from "@playwright/test";
import { dropExam, seedExam } from "./sample-seed";

// Visitante nuevo que llega desde las historias destacadas de Instagram.
test.use({ storageState: { cookies: [], origins: [] } });

test.describe("Guía de la ficha de una oposición (ADR-084, ADR-085)", () => {
  let slug: string;
  test.beforeAll(async () => {
    slug = await seedExam();
  });
  test.afterAll(async () => {
    await dropExam(slug);
  });

  test("sin ?guia=1 no sale", async ({ page }) => {
    await page.goto(`/oposiciones/${slug}`);
    await page.waitForTimeout(1200);
    await expect(page.getByTestId("exam-tour")).toHaveCount(0);
  });

  test("con ?guia=1 se recorre paso a paso y salta lo que la ficha no tiene", async ({ page }) => {
    await page.goto(`/oposiciones/${slug}?guia=1`);
    const tour = page.getByTestId("exam-tour");
    const card = tour.getByRole("dialog");
    await expect(card).toContainText("Te damos la bienvenida a tu oposición");
    // Si nadie pulsa, el botón de avanzar empieza a latir (ADR-085).
    await expect(page.getByTestId("tour-next")).not.toHaveAttribute("data-nudge");
    await expect(page.getByTestId("tour-next")).toHaveAttribute("data-nudge", "true", {
      timeout: 6000,
    });
    // Mientras late nunca está «quieto» para Playwright: se pulsa sin esperar a que pare.
    await card.getByRole("button", { name: "Empezar" }).click({ force: true });
    await expect(page.getByTestId("tour-next")).not.toHaveAttribute("data-nudge");
    await expect(page.getByTestId("tour-spot")).toBeVisible();
    // La ficha de prueba no tiene vídeo ni guía: el siguiente paso es el test gratis.
    await expect(card).toContainText("Pruébalo gratis");
    const finish = card.getByRole("button", { name: "Entendido" });
    for (let i = 0; i < 4 && !(await finish.isVisible()); i++) {
      await page.getByTestId("tour-next").click();
    }
    await expect(card).toContainText("Empieza a prepararla");
    await finish.click();
    await expect(tour).toHaveCount(0);
  });
});
