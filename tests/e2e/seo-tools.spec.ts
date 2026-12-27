import { expect, test } from "@playwright/test";
import pg from "pg";
import { randomUUID } from "node:crypto";
import { readFileSync } from "node:fs";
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

  test.describe("test de la Ley 39/2015 con su pack gratis (ADR-077)", () => {
    const LPAC = "https://www.boe.es/buscar/act.php?id=BOE-A-2015-10565";
    const TOPIC = "age-aux-b1-11-procedimiento";
    const PACK = "age-aux-ley-39-2015-gratis";
    const tag = `e2e-lpac-${randomUUID().slice(0, 8)}`;

    test.beforeAll(async () => {
      const db = new pg.Client({ connectionString: DB_URL });
      await db.connect();
      try {
        await db.query("begin");
        await db.query("set local session_replication_role = replica");
        await db.query(
          `insert into public.topics (slug, title) values ($1, 'I.11 Procedimiento') on conflict (slug) do nothing`,
          [TOPIC],
        );
        await db.query(
          `insert into public.exam_body_topics (exam_body_id, topic_id)
           select b.id, t.id from public.exam_bodies b, public.topics t
            where b.slug = $1 and t.slug = $2 on conflict do nothing`,
          [EXAM, TOPIC],
        );
        await db.query(
          `insert into public.sources (url, title) values ($1, 'LPAC') on conflict do nothing`,
          [LPAC],
        );
        // 25 preguntas del tema: el pack deja gratis 20 y el resto sigue siendo Premium.
        await db.query(
          `insert into public.questions (stem, explanation, category, content_hash, topic_id, source_id, source_ref, status, published_at)
           select 'LPAC ' || $1 || ' ' || g, 'Explicación LPAC.', 'prueba', md5($1 || g), t.id, s.id, 'Art. ' || g || ' LPAC', 'published', now()
             from generate_series(1, 25) g, public.topics t, public.sources s
            where t.slug = $2 and s.url = $3`,
          [tag, TOPIC, LPAC],
        );
        await db.query(
          `insert into public.question_options (question_id, label, body, is_correct)
           select q.id, l, 'Opción ' || l, l = 'B' from public.questions q, unnest(array['A','B','C','D']) l
            where q.stem like 'LPAC ' || $1 || ' %'`,
          [tag],
        );
        await db.query("commit");
        await db.query(readFileSync("supabase/preview/98-test-ley-39-2015-gratis.sql", "utf8"));
      } finally {
        await db.end();
      }
    });

    test.afterAll(async () => {
      const db = new pg.Client({ connectionString: DB_URL });
      await db.connect();
      try {
        await db.query("begin");
        await db.query("set local session_replication_role = replica");
        await db.query(
          "delete from public.product_items where product_id = (select id from public.products where slug = $1)",
          [PACK],
        );
        await db.query("delete from public.products where slug = $1", [PACK]);
        await db.query("delete from public.questions where stem like 'LPAC ' || $1 || ' %'", [tag]);
        await db.query(
          "delete from public.exam_body_topics where topic_id = (select id from public.topics where slug = $1)",
          [TOPIC],
        );
        await db.query("delete from public.topics where slug = $1", [TOPIC]);
        await db.query("delete from public.sources where url = $1", [LPAC]);
        await db.query("commit");
      } finally {
        await db.end();
      }
    });

    test("el índice /test enlaza solo los tests con preguntas (ADR-078)", async ({ page }) => {
      await page.goto("/test");
      await expect(page.getByRole("heading", { level: 1 })).toHaveText(
        "Test gratis de leyes y ofimática para oposiciones",
      );
      await expect(page.getByTestId("law-test-ley-39-2015")).toBeVisible();
      // Word y Excel no tienen pack publicado en local: ni se listan ni existe su página.
      await expect(page.getByTestId("law-test-word")).toHaveCount(0);
      expect((await page.goto("/test/word"))?.status()).toBe(404);
      await page.goto("/test");
      await page.getByTestId("law-test-ley-39-2015").click();
      await expect(page).toHaveURL(/\/test\/ley-39-2015$/);
      await expect(
        page.getByRole("contentinfo").getByRole("link", { name: "Test de leyes y ofimática" }),
      ).toBeVisible();
    });

    test("solo enseña preguntas del pack gratis y se corrigen sin cuenta", async ({ page }) => {
      await page.goto("/test/ley-39-2015");
      await expect(page.getByRole("heading", { level: 1 })).toHaveText(
        "Test de la Ley 39/2015 del Procedimiento Administrativo Común para oposiciones",
      );
      await expect(page).toHaveTitle(/^Test Ley 39\/2015 gratis/);
      await expect(page.getByText(new RegExp(`LPAC ${tag} \\d+`)).first()).toBeVisible();
      await expect(
        page.getByRole("rowheader", { name: "Título IV. Del procedimiento administrativo común" }),
      ).toBeVisible();
      await page.getByTestId("question-option").nth(1).click();
      await expect(page.getByText("Explicación LPAC.")).toBeVisible();

      // Solo 20 de las 25 son gratis: las otras 5 no se corrigen fuera de Premium.
      const db = new pg.Client({ connectionString: DB_URL });
      await db.connect();
      try {
        const { rows } = await db.query(
          `select count(*)::int as n from public.questions q
            where q.stem like 'LPAC ' || $1 || ' %'
              and q.id not in (select public.exam_free_question_ids($2))`,
          [tag, EXAM],
        );
        expect(rows[0].n).toBe(5);
      } finally {
        await db.end();
      }
    });
  });
});

test.describe("Calculadora de probabilidad de temas (ADR-082)", () => {
  test("la guía de probabilidad enlaza la calculadora de temas (ADR-127)", async ({ page }) => {
    await page.goto("/psicotecnicos/probabilidad");
    await page.getByTestId("psycho-related").getByRole("link").click();
    await expect(page).toHaveURL(/\/calculadora-probabilidad-temas$/);
  });

  test("calcula la probabilidad y los temas necesarios", async ({ page, request }) => {
    await page.goto("/calculadora-probabilidad-temas");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(
      "Calculadora de probabilidad de temas y simulador de sorteo",
    );
    // Valores iniciales: 60 temas, 30 estudiados, salen 2 → 1 − C(30,2)/C(60,2) = 75,4 %.
    await expect(page.getByTestId("topic-result")).toContainText("75,4");
    // Simulador de sorteo (ADR-126): 2 bolas y 1.000 sorteos.
    await page.getByRole("button", { name: "Sacar bolas" }).click();
    await expect(page.getByTestId("topic-balls").locator("li")).toHaveCount(2);
    await page.getByRole("button", { name: "Simular 1000 sorteos" }).click();
    await expect(page.getByTestId("topic-sim-many")).toContainText("de 1000 sorteos");
    await page.getByLabel("Temas que te sabes").fill("60");
    await expect(page.getByTestId("topic-result")).toContainText("100");
    await page.getByLabel("Temas que te sabes").fill("61");
    await expect(page.getByTestId("topic-calculator")).toContainText("Revisa los números");
    await expect(
      page
        .getByRole("contentinfo")
        .getByRole("link", { name: "Calculadora de probabilidad de temas" }),
    ).toBeVisible();
    const xml = await (await request.get("/sitemap.xml")).text();
    expect(xml).toContain("/ca/calculadora-probabilidad-temas");
    const llms = await (await request.get("/llms.txt")).text();
    expect(llms).toContain("/calculadora-probabilidad-temas");
    expect(llms).toContain("/oposiciones/mossos-esquadra/psicotecnicos");
  });
});
