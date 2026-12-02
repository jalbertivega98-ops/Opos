import { expect, test } from "@playwright/test";
import pg from "pg";
import { randomUUID } from "node:crypto";
import { DB_URL } from "./sample-seed";

const EXAM = "auxiliar-administrativo-estado";

/** 6 preguntas publicadas en un tema gratis temporal de Auxiliar (la BD local no trae las reales). */
async function seedFreeTopic(tag: string) {
  const db = new pg.Client({ connectionString: DB_URL });
  await db.connect();
  try {
    await db.query("begin");
    await db.query("set local session_replication_role = replica");
    await db.query(
      `with b as (select id from public.exam_bodies where slug = $1),
            t as (insert into public.topics (slug, title) values ($2, 'Constitución E2E') returning id),
            et as (insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from b, t)
       insert into public.products (slug, type, status, title, exam_body_id, is_free, config)
       select $2, 'question_pack', 'published', 'Gratis E2E', b.id, true,
              jsonb_build_object('topic_slugs', jsonb_build_array($2::text)) from b`,
      [EXAM, tag],
    );
    for (let i = 0; i < 6; i++) {
      const { rows } = await db.query(
        `insert into public.questions (stem, explanation, category, content_hash, topic_id, source_ref, status, published_at)
         select $1, 'Explicación.', 'prueba', md5($1), t.id, 'art. 1 CE', 'published', now()
           from public.topics t where t.slug = $2 returning id`,
        [`Pregunta constitución ${tag} ${i}`, tag],
      );
      await db.query(
        `insert into public.question_options (question_id, label, body, is_correct)
         values ($1,'A','Uno',false), ($1,'B','Buena',true), ($1,'C','Tres',false), ($1,'D','Cuatro',false)`,
        [rows[0].id],
      );
    }
    await db.query("commit");
  } finally {
    await db.end();
  }
}

async function dropFreeTopic(tag: string) {
  const db = new pg.Client({ connectionString: DB_URL });
  await db.connect();
  try {
    await db.query("begin");
    await db.query("set local session_replication_role = replica");
    const topic = "(select id from public.topics where slug = $1)";
    await db.query(`delete from public.questions where topic_id = ${topic}`, [tag]);
    await db.query(`delete from public.exam_body_topics where topic_id = ${topic}`, [tag]);
    await db.query("delete from public.products where slug = $1", [tag]);
    await db.query("delete from public.topics where slug = $1", [tag]);
    await db.query("commit");
  } finally {
    await db.end();
  }
}

test.describe("Calculadora de nota y tests por ley (ADR-076)", () => {
  test("la calculadora da los aciertos netos y compara con el último corte", async ({ page }) => {
    await page.goto(`/oposiciones/${EXAM}/calcular-nota`);
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Calculadora de nota de Auxiliar Administrativo del Estado",
    );
    const calc = page.getByTestId("score-calculator");
    await calc.getByLabel("Aciertos").first().fill("40");
    await calc.getByLabel("Errores").first().fill("12");
    await expect(calc.getByText("Aciertos netos: 36 · en blanco: 8")).toBeVisible();
    await expect(calc.getByText("7 netas por encima del corte de 2025.")).toBeVisible();
    await calc.getByLabel("Aciertos").nth(1).fill("20");
    await calc.getByLabel("Errores").nth(1).fill("6");
    await expect(calc.getByText("Te faltan 3,33 netas para el corte de 2025.")).toBeVisible();
    await calc.getByLabel("Errores").nth(1).fill("40");
    await expect(calc.getByText("Aciertos y errores suman más de 50 preguntas.")).toBeVisible();
    const types = (await page.locator('script[type="application/ld+json"]').allTextContents())
      .flatMap((b) => [JSON.parse(b)].flat())
      .map((d) => d["@type"]);
    expect(types).toEqual(expect.arrayContaining(["WebApplication", "FAQPage", "BreadcrumbList"]));
    // Solo existe para las oposiciones con datos de corte verificados.
    expect((await page.goto("/oposiciones/mossos-esquadra/calcular-nota"))?.status()).toBe(404);
  });

  test.describe("test de la Constitución", () => {
    const tag = `e2e-ce-${randomUUID().slice(0, 8)}`;
    test.beforeAll(() => seedFreeTopic(tag));
    test.afterAll(() => dropFreeTopic(tag));

    test("muestra preguntas gratis sin solución, la estructura y las oposiciones", async ({
      page,
    }) => {
      await page.goto("/test/constitucion-espanola");
      await expect(page.getByRole("heading", { level: 1 })).toHaveText(
        "Test de la Constitución Española para oposiciones",
      );
      await expect(page.getByText(`Pregunta constitución ${tag}`).first()).toBeVisible();
      expect(await page.content()).not.toContain("is_correct");
      await expect(
        page.getByRole("rowheader", { name: "Título X. Reforma constitucional" }),
      ).toBeVisible();
      await expect(
        page.getByRole("link", { name: "Haz un test gratis de Policía Nacional (Escala Básica)" }),
      ).toHaveAttribute("href", "/oposiciones/policia-nacional-basica/test");
      await page.getByTestId("question-option").nth(1).click();
      await expect(page.getByText("Explicación.")).toBeVisible();
      expect((await page.goto("/test/ley-inventada"))?.status()).toBe(404);
    });
  });
});
