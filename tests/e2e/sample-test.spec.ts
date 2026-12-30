import { expect, test } from "@playwright/test";
import pg from "pg";
import { DB_URL, dropExam, seedExam } from "./sample-seed";

test.describe("Test gratis sin registro (ADR-041)", () => {
  let slug: string;
  test.beforeAll(async () => {
    slug = await seedExam();
  });
  test.afterAll(async () => {
    await dropExam(slug);
  });

  test("se llega desde la ficha, se hace sin cuenta y acaba invitando a registrarse", async ({
    page,
  }) => {
    await page.goto(`/oposiciones/${slug}`);
    await expect(page.getByTestId("sample-test-link")).toHaveAttribute(
      "href",
      `/oposiciones/${slug}/test`,
    );
    await page.goto(`/oposiciones/${slug}/test`);
    await expect(page.getByRole("heading", { level: 1 })).toContainText(
      "Test gratis de Oposición E2E",
    );
    await expect(page.locator('link[rel="canonical"]')).toHaveAttribute(
      "href",
      new RegExp(`/oposiciones/${slug}/test$`),
    );

    // El test de cada oposición tiene 5 preguntas (ADR-117), aunque haya más en el banco.
    for (let i = 0; i < 5; i++) {
      // Falla la primera, deja en blanco la segunda y acierta el resto
      if (i === 1) await page.getByTestId("question-skip").click();
      else
        await page
          .getByTestId("question-option")
          .nth(i === 0 ? 0 : 1)
          .click();
      await expect(
        page.getByText(
          i === 0
            ? "Incorrecta. La respuesta correcta es la B."
            : i === 1
              ? "En blanco. La respuesta correcta es la B."
              : "¡Correcto!",
        ),
      ).toBeVisible();
      await expect(page.getByText("Explicación de prueba.")).toBeVisible();
      // Desde la 3.ª pregunta se invita a guardar el progreso con una cuenta (ADR-056).
      await expect(page.getByTestId("sample-save-progress")).toHaveCount(i >= 2 ? 1 : 0);
      // Con 5 preguntas no hace falta «Terminar y ver mi nota» (ADR-089).
      await expect(page.getByTestId("sample-finish-early")).toHaveCount(0);
      await page.getByRole("button", { name: i === 4 ? "Ver resultados" : "Siguiente" }).click();
    }
    await expect(page.getByTestId("sample-result")).toContainText("Has acertado 3 de 5");
    await expect(page.getByTestId("sample-blank")).toHaveText("Has dejado 1 pregunta en blanco.");
    await expect(page.getByTestId("sample-result")).toContainText("Equivale a un 6 sobre 10");
    // Compartir el resultado con UTM para medir lo que trae (ADR-132).
    const wa = page.getByTestId("sample-share-whatsapp");
    await expect(wa).toHaveAttribute(
      "href",
      /^https:\/\/wa\.me\/\?text=He%20acertado%203%20de%205/,
    );
    await expect(wa).toHaveAttribute("href", /utm_source%3Dwhatsapp/);
    await expect(page.getByTestId("sample-share-telegram")).toHaveAttribute(
      "href",
      /^https:\/\/t\.me\/share\/url\?url=.*utm_source%3Dtelegram/,
    );
    // Repaso de lo no acertado: la fallada y la que quedó en blanco, con la respuesta buena.
    const misses = page.getByTestId("sample-misses").getByRole("listitem");
    await expect(misses).toHaveCount(2);
    await expect(misses.nth(1)).toContainText("Tu respuesta: En blanco");
    await expect(misses.first()).toContainText(`Pregunta E2E`);
    await expect(misses.first()).toContainText("Tu respuesta: Opción uno");
    await expect(misses.first()).toContainText("Correcta: B. Opción buena");
    // El registro conserva la oposición.
    await expect(page.getByTestId("sample-register")).toHaveAttribute(
      "href",
      `/registro?exam=${slug}`,
    );
    // Al acabar se explica qué se gana con la cuenta gratis (ADR-073), arriba y al final.
    const pitch = page.getByTestId("sample-result").getByTestId("signup-pitch");
    await expect(pitch).toContainText("¿Quieres seguir? Crea tu cuenta gratis");
    await expect(pitch.getByRole("listitem")).toHaveCount(4);
    await expect(pitch).toContainText("Tu primer simulacro gratis");
    // «Continuar con Google» en el mismo cuadro, sin pasar por /registro (ADR-137).
    await expect(pitch.getByTestId("google-sign-in")).toBeVisible();
    if (process.env.SHOT_DIR) {
      await page
        .getByTestId("sample-result")
        .screenshot({ path: `${process.env.SHOT_DIR}/final-test.png` });
    }
    await expect(page.getByTestId("sample-register-bottom")).toHaveAttribute(
      "href",
      `/registro?exam=${slug}`,
    );
    // El embudo del panel cuenta que se empezó y se terminó (ADR-047), sin datos personales.
    await expect
      .poll(async () => {
        const db = new pg.Client({ connectionString: DB_URL });
        await db.connect();
        try {
          const { rows } = await db.query(
            "select step, hits from public.funnel_daily where exam = $1 order by step",
            [slug],
          );
          return rows.map((r) => `${r.step}:${r.hits}`).join(",");
        } finally {
          await db.end();
        }
      })
      .toBe("sample_finish:1,sample_start:1");
    // Pulsar «Crear cuenta» desde el test también cuenta (ADR-070).
    await page.getByTestId("sample-register").click();
    await expect(page).toHaveURL(/\/registro\?exam=/);
    await expect
      .poll(async () => {
        const db = new pg.Client({ connectionString: DB_URL });
        await db.connect();
        try {
          const { rows } = await db.query(
            "select hits from public.funnel_daily where exam = $1 and step = 'sample_signup'",
            [slug],
          );
          return rows[0]?.hits ?? 0;
        } finally {
          await db.end();
        }
      })
      .toBe(1);
  });

  test("el test de la oposición tiene 5 preguntas y se puede repetir (ADR-117)", async ({
    page,
  }) => {
    const other = await seedExam();
    try {
      await page.goto(`/oposiciones/${other}/test`);
      await expect(page.getByRole("heading", { name: /Pregunta 1 de 5/ })).toBeVisible();
      for (let i = 0; i < 5; i++) {
        await page.getByTestId("question-option").nth(1).click();
        await expect(page.getByText("¡Correcto!")).toBeVisible();
        await page.getByRole("button", { name: i < 4 ? "Siguiente" : "Ver resultados" }).click();
      }
      await expect(page.getByTestId("sample-result")).toContainText("Has acertado 5 de 5");
      await expect(page.getByTestId("sample-partial")).toHaveCount(0);
      await expect(page.getByTestId("sample-register")).toBeVisible();
      await page.getByRole("button", { name: "Repetir el test" }).click();
      await expect(page.getByRole("heading", { name: /Pregunta 1 de 5/ })).toBeVisible();
    } finally {
      await dropExam(other);
    }
  });

  test("la portada pone el test gratis como acción principal (ADR-056)", async ({ page }) => {
    await page.goto("/");
    const picker = page.getByTestId("hero-free-tests");
    await expect(picker.getByLabel("Haz un test gratis de tu oposición")).toBeVisible();
    await picker.getByLabel("Haz un test gratis de tu oposición").selectOption(slug);
    await picker.getByRole("button", { name: "Empezar test gratis" }).click();
    await expect(page).toHaveURL(new RegExp(`/oposiciones/${slug}/test$`));
    await expect(page.getByTestId("question-stem")).toBeVisible();
    // Crear cuenta sigue a un clic, como segunda opción.
    await page.goto("/");
    await expect(page.getByTestId("hero-signup")).toHaveAttribute("href", "/registro");
  });

  test("móvil: el test gratis se ve en la primera pantalla sin desplazarse (ADR-065) @mobile", async ({
    page,
  }) => {
    // Pantalla útil típica del navegador de Instagram/TikTok en un móvil de 390 px.
    await page.setViewportSize({ width: 390, height: 640 });
    await page.goto("/");
    await expect(
      page.getByTestId("hero-free-tests").getByRole("button", { name: "Empezar test gratis" }),
    ).toBeInViewport();
  });

  test("«Preparar esta oposición» lleva al visitante a crear la cuenta con la oposición elegida", async ({
    page,
  }) => {
    await page.goto(`/oposiciones/${slug}`);
    await page.getByTestId("prepare-exam").click();
    await expect(page).toHaveURL(/\/registro\?next=/);
    expect(decodeURIComponent(page.url())).toContain(`/app/onboarding?exam=${slug}`);
    await expect(page.getByRole("heading", { level: 1 })).toContainText("Crea tu cuenta");
    await expect(page.locator('form input[name="next"]').last()).toHaveValue(
      `/app/onboarding?exam=${slug}`,
    );
    // «Ya tengo cuenta» también conserva el destino.
    await expect(page.getByRole("link", { name: "Entra", exact: true })).toHaveAttribute(
      "href",
      `/entrar?next=${encodeURIComponent(`/app/onboarding?exam=${slug}`)}`,
    );
  });

  test("aparece en el sitemap y una oposición sin preguntas gratis no tiene test", async ({
    request,
  }) => {
    const xml = await (await request.get("/sitemap.xml")).text();
    expect(xml).toContain(`/oposiciones/${slug}/test`);
    expect((await request.get("/oposiciones/gestion-procesal/test")).status()).toBe(404);
  });

  test("en el navegador de Instagram no se ofrece Google, se explica cómo abrir el navegador (ADR-137)", async ({
    browser,
  }) => {
    const ctx = await browser.newContext({
      userAgent:
        "Mozilla/5.0 (iPhone; CPU iPhone OS 18_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 Instagram 360.0.0.30.109",
    });
    const page = await ctx.newPage();
    await page.goto("/registro");
    await expect(page.getByTestId("google-in-app")).toContainText("Abrir en el navegador");
    await expect(page.getByTestId("google-sign-in")).toHaveCount(0);
    // El registro con correo sigue ahí.
    await expect(page.getByLabel("Correo electrónico")).toBeVisible();
    await ctx.close();
  });
});
