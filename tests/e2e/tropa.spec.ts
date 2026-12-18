import { expect, test } from "@playwright/test";
import pg from "pg";
import { fixedSeeds } from "../../src/lib/learning/mock/psycho";
import { confirmEmail, newEmail, signUp } from "./helpers";

async function db<T>(fn: (c: pg.Client) => Promise<T>) {
  const c = new pg.Client({
    connectionString: process.env.LOCAL_DB_URL ?? "postgres://postgres@127.0.0.1:54322/academia",
  });
  await c.connect();
  try {
    return await fn(c);
  } finally {
    await c.end();
  }
}

/** Tropa y Marinería (ADR-096): oposición sin temario, solo prueba de aptitudes. */
test.describe("Tropa y Marinería", () => {
  test("ficha con la guía y psicotécnicos por oposición", async ({ page }) => {
    await page.goto("/oposiciones/tropa-marineria");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Oposiciones a Tropa y Marinería (Fuerzas Armadas)",
    );
    await expect(page.getByText("(7 × aptitudes + 3 × méritos) / 10")).toBeVisible();
    await expect(page.getByTestId("exam-psycho-link")).toHaveAttribute(
      "href",
      "/oposiciones/tropa-marineria/psicotecnicos",
    );
    await page.goto("/oposiciones/tropa-marineria/psicotecnicos");
    await expect(page.getByRole("link", { name: /Razonamiento mecánico/ }).first()).toBeVisible();
    await expect(page.getByRole("link", { name: /Memoria visual/ }).first()).toBeVisible();
  });

  test("memoria visual: el cuadro se oculta antes de responder", async ({ page }) => {
    await page.goto("/psicotecnicos/memoria-visual");
    const trainer = page.getByRole("region", { name: "Practica ahora" });
    await expect(trainer.getByTestId("memory-grid")).toBeVisible();
    await trainer.getByRole("button", { name: "Ya lo tengo" }).click();
    await expect(trainer.getByTestId("memory-grid")).toHaveCount(0);
    await expect(trainer.getByTestId("psycho-stem")).toContainText("?");
    await trainer.getByTestId("psycho-option").first().click();
    // Al corregir vuelve a verse el cuadro para entender la solución
    await expect(trainer.getByTestId("memory-grid")).toBeVisible();
  });

  test("simulacro de aptitudes de 105 ejercicios", async ({ page }) => {
    test.setTimeout(120_000);
    const email = newEmail("tropa");
    await signUp(page, email);
    await confirmEmail(page, email);
    const slug = `test-e2e-tropa-${Date.now()}`;
    await db(async (c) => {
      const u = await c.query("select id from auth.users where email = $1", [email]);
      const exam = await c.query(
        "select id from public.exam_bodies where slug = 'tropa-marineria'",
      );
      await c.query(
        `insert into public.user_exam_targets (user_id, exam_body_id, is_primary) values ($1, $2, true)
         on conflict do nothing`,
        [u.rows[0].id, exam.rows[0].id],
      );
      await c.query(
        `insert into public.products (slug, type, status, title, exam_body_id, config)
         values ($1, 'mock_exam', 'published', 'Simulacro Tropa E2E', $2,
                 '{"kind":"psycho","fixed_seed":4242,"questions":105,"minutes":49,"penalty":0,"pass_mark":0,"max_mark":10,
                   "item_types":{"analogies":4,"synonyms":4,"antonyms":4,"spelling":3,"numeric":7,
                   "percentages":4,"equations":4,"spatial":15,"mechanical":15,"attention":15,
                   "memory":15,"series":5,"letters":5,"matrices":5}}')`,
        [slug, exam.rows[0].id],
      );
    });
    try {
      // Plan sin temario: solo psicotécnicos y simulacros
      await page.goto("/app/plan");
      await expect(
        page.locator("#main").getByText("esta oposición no tiene temario"),
      ).toBeVisible();
      await expect(page.getByTestId("plan-topics")).toHaveCount(0);
      await expect(page.getByTestId("plan-task").first()).toBeVisible();
      await page.screenshot({ path: "test-results/tropa-plan.png", fullPage: true });

      await page.goto("/app/simulacros");
      const card = page.getByTestId("library-item").filter({ hasText: "Simulacro Tropa E2E" });
      await expect(card.getByTestId("mock-format")).toContainText("sin nota mínima");
      await card.getByTestId("mock-start").click();
      await expect(page).toHaveURL(/\/app\/simulacros\/[0-9a-f-]{36}$/);
      await expect(page.getByRole("heading", { name: /de 105$/ })).toBeVisible();
      const types = await db(async (c) => {
        const r = await c.query(
          `select i.item_type, count(*)::int as n from public.mock_attempt_items i
             join public.mock_attempts a on a.id = i.attempt_id
             join public.products p on p.id = a.product_id
            where p.slug = $1 group by 1`,
          [slug],
        );
        return Object.fromEntries(r.rows.map((x) => [x.item_type, x.n]));
      });
      // Examen tipo (ADR-098): las semillas salen de fixed_seed, siempre las mismas
      const seeds = await db(async (c) => {
        const r = await c.query(
          `select i.seed::text from public.mock_attempt_items i
             join public.mock_attempts a on a.id = i.attempt_id
             join public.products p on p.id = a.product_id
            where p.slug = $1 order by i.position`,
          [slug],
        );
        return r.rows.map((x) => Number(x.seed));
      });
      const next = fixedSeeds(4242);
      expect(seeds.slice(0, 3)).toEqual([next(), next(), next()]);
      expect(types.mechanical).toBe(15);
      expect(types.memory).toBe(15);
      expect(Object.values(types).reduce((a: number, b) => a + (b as number), 0)).toBe(105);
    } finally {
      await db((c) =>
        c.query("delete from public.products where slug = $1", [slug]).catch(() => null),
      );
    }
  });
});
