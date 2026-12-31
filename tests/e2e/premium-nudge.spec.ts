import { expect, test } from "@playwright/test";
import { readFileSync } from "node:fs";
import { randomUUID } from "node:crypto";
import pg from "pg";
import { confirmEmail, newEmail, signUp } from "./helpers";

const DB_URL = process.env.LOCAL_DB_URL ?? "postgres://postgres@127.0.0.1:54322/academia";
const PACK = JSON.parse(readFileSync("content/test/pack-prueba.json", "utf8")) as {
  questions: { stem: string; options: string[]; correct: number; explanation: string }[];
};
const QUESTIONS = PACK.questions.slice(0, 3);

async function withDb<T>(fn: (db: pg.Client) => Promise<T>) {
  const db = new pg.Client({ connectionString: DB_URL });
  await db.connect();
  try {
    return await fn(db);
  } finally {
    await db.end();
  }
}

/**
 * Tema gratis de Mossos con 3 preguntas y un Premium de Mossos con precio, solo si
 * no hay ya uno publicado (la BD local suele venir sin contenido).
 */
async function seed() {
  const id = randomUUID().slice(0, 8);
  const slug = `e2e-nudge-${id}`;
  const products = [`e2e-nudge-gratis-${id}`];
  await withDb(async (db) => {
    await db.query("begin");
    await db.query("set local session_replication_role = replica");
    const { rows } = await db.query(
      `with t as (insert into public.topics (slug, title) values ($1, $2) returning id),
            e as (insert into public.exam_body_topics (exam_body_id, topic_id, order_index)
                  select b.id, t.id, 997 from public.exam_bodies b, t where b.slug = 'mossos-esquadra')
       select id from t`,
      [slug, `Z.9 Tema gratis ${id}`],
    );
    for (const q of QUESTIONS) {
      const { rows: qr } = await db.query(
        `insert into public.questions (stem, explanation, category, content_hash, topic_id, source_ref, status)
         values ($1, $2, 'prueba', md5($1 || $3), $4, 'prueba', 'published') returning id`,
        [q.stem, q.explanation, id, rows[0].id],
      );
      for (const [i, body] of q.options.entries())
        await db.query(
          `insert into public.question_options (question_id, label, body, is_correct) values ($1, $2, $3, $4)`,
          [qr[0].id, String.fromCharCode(65 + i), body, i === q.correct],
        );
    }
    await db.query(
      `insert into public.products (slug, type, status, title, exam_body_id, is_free, included_in_premium, config)
       select $1, 'question_pack', 'published', 'Temas gratis e2e', b.id, true, false, $2
         from public.exam_bodies b where b.slug = 'mossos-esquadra'`,
      [products[0], JSON.stringify({ topic_slugs: [slug] })],
    );
    const premium = await db.query(
      `select 1 from public.products p join public.exam_bodies b on b.id = p.exam_body_id
        where b.slug = 'mossos-esquadra' and p.type = 'subscription' and p.status = 'published'`,
    );
    if (premium.rowCount === 0) {
      const sub = `e2e-nudge-premium-${id}`;
      products.push(sub);
      const { rows: pr } = await db.query(
        `insert into public.products (slug, type, status, title, exam_body_id, is_free, included_in_premium)
         select $1, 'subscription', 'published', 'Premium Mossos e2e', b.id, false, false
           from public.exam_bodies b where b.slug = 'mossos-esquadra' returning id`,
        [sub],
      );
      await db.query(
        `insert into public.product_prices (product_id, amount_cents, billing_interval)
         values ($1, 1299, 'month'), ($1, 7999, 'year')`,
        [pr[0].id],
      );
    }
    await db.query("commit");
  });
  return { slug, products };
}

async function drop(s: { slug: string; products: string[] }) {
  await withDb(async (db) => {
    await db.query("begin");
    await db.query("set local session_replication_role = replica");
    await db.query(
      "delete from public.mock_attempt_items where attempt_id in (select a.id from public.mock_attempts a join public.products p on p.id = a.product_id where p.slug = any($1))",
      [s.products],
    );
    await db.query(
      "delete from public.mock_attempts where product_id in (select id from public.products where slug = any($1))",
      [s.products],
    );
    await db.query(
      "delete from public.product_prices where product_id in (select id from public.products where slug = any($1))",
      [s.products],
    );
    await db.query("delete from public.products where slug = any($1)", [s.products]);
    const topic = `(select id from public.topics where slug = $1)`;
    await db.query(
      `delete from public.question_options where question_id in (select id from public.questions where topic_id = ${topic})`,
      [s.slug],
    );
    await db.query(`delete from public.questions where topic_id = ${topic}`, [s.slug]);
    await db.query(`delete from public.exam_body_topics where topic_id = ${topic}`, [s.slug]);
    await db.query("delete from public.topics where slug = $1", [s.slug]);
    await db.query("commit");
  });
}

/** ADR-139: al terminar lo gratis, el resultado y el panel le ofrecen el Premium. */
test("al acabar el tema gratis se ofrece el Premium con lo que incluye", async ({ page }) => {
  test.setTimeout(120_000);
  const s = await seed();
  try {
    const email = newEmail("nudge");
    await signUp(page, email);
    await confirmEmail(page, email);
    await page.getByLabel("¿Qué oposición preparas?").selectOption("mossos-esquadra");
    await page.getByText("Empiezo de cero").click();
    await page.getByText("Mejorar en psicotécnicos").click();
    await page.getByRole("button", { name: "Generar mi plan" }).click();
    await expect(page).toHaveURL(/\/app\?welcome=1/);
    // Aún no ha hecho nada: sin oferta en el panel
    await expect(page.getByTestId("premium-nudge")).toHaveCount(0);

    const task = page.getByTestId("plan-task").filter({ hasText: "Tema gratis" });
    await task.getByRole("button", { name: "Empezar test" }).click();
    await expect(page).toHaveURL(/\/app\/practica\/[0-9a-f-]{36}$/);
    for (let i = 0; i < QUESTIONS.length; i++) {
      await page.getByTestId("question-option").first().click();
      await page
        .getByRole("button", { name: i === QUESTIONS.length - 1 ? "Ver resultados" : "Siguiente" })
        .click();
    }

    const nudge = page.getByTestId("premium-nudge");
    await expect(nudge).toBeVisible();
    await expect(nudge).toHaveAttribute("data-reason", "topic");
    await expect(nudge).toContainText("Has terminado el tema gratis");
    await expect(nudge.getByTestId("nudge-done")).toContainText("Temas gratis: 1 de 1");
    await expect(nudge.getByTestId("nudge-gains")).toContainText("Psicotécnicos ilimitados");
    await expect(nudge.getByTestId("nudge-gains")).toContainText("El tema en 3 preguntas");
    await expect(nudge.getByTestId("nudge-price")).toContainText("12,99");
    await expect(nudge.getByTestId("nudge-more")).toHaveAttribute(
      "href",
      "/oposiciones/mossos-esquadra#oferta",
    );
    await page.screenshot({ path: "test-results/premium-nudge-resultado.png", fullPage: true });

    // En el panel, la versión corta
    await page.goto("/app");
    await expect(page.getByTestId("premium-nudge")).toBeVisible();
    await page.screenshot({ path: "test-results/premium-nudge-panel.png", fullPage: true });

    // Simulacro gratis: al acabarlo (aquí, se le agota el tiempo) ya no puede hacer otro
    const mock = `e2e-nudge-mock-${Date.now()}`;
    s.products.push(mock);
    await withDb((db) =>
      db.query(
        `insert into public.products (slug, type, status, title, exam_body_id, included_in_premium, config)
         select $1, 'mock_exam', 'published', 'Simulacro nudge E2E', b.id, true,
                '{"kind":"psycho","questions":5,"minutes":5,"penalty":0,"pass_mark":5,"max_mark":10}'
           from public.exam_bodies b where b.slug = 'mossos-esquadra'`,
        [mock],
      ),
    );
    await page.goto("/app/simulacros");
    await page
      .getByTestId("library-item")
      .filter({ hasText: "Simulacro nudge E2E" })
      .getByTestId("mock-start")
      .click();
    await expect(page).toHaveURL(/\/app\/simulacros\/[0-9a-f-]{36}$/);
    const attempt = page.url().split("/").pop()!;
    await withDb((db) =>
      db.query(
        "update public.mock_attempts set started_at = now() - interval '10 minutes', deadline = now() - interval '5 minutes' where id = $1",
        [attempt],
      ),
    );
    await page.reload();
    await expect(page.getByTestId("mock-result")).toBeVisible();
    await expect(page.getByTestId("premium-nudge")).toHaveAttribute("data-reason", "mock");
    await expect(page.getByTestId("nudge-done")).toContainText("Simulacro gratis hecho");
  } finally {
    await drop(s);
  }
});
