import { expect, test } from "@playwright/test";
import pg from "pg";
import { confirmEmail, newEmail, signUp } from "./helpers";

/**
 * Temario en PDF (ADR-133): solo lo descarga quien tiene acceso al producto, el
 * PDF se genera al momento y el perfil enseña el botón de descarga.
 */
const DB_URL = process.env.LOCAL_DB_URL ?? "postgres://postgres@127.0.0.1:54322/academia";

async function db<T>(fn: (c: pg.Client) => Promise<T>) {
  const c = new pg.Client({ connectionString: DB_URL });
  await c.connect();
  try {
    return await fn(c);
  } finally {
    await c.end();
  }
}

test("PDF de temario: sin acceso 403; con acceso se descarga desde el perfil", async ({ page }) => {
  const email = newEmail("pdf");
  await signUp(page, email);
  await confirmEmail(page, email);

  const slug = `test-e2e-temari-pdf-${Date.now()}`;
  const { userId, productId } = await db(async (c) => {
    const u = await c.query("select id from auth.users where email = $1", [email]);
    // Un tema con preguntas publicadas, si la BD local tiene alguno
    const t = await c.query(
      `select t.slug from public.topics t
        where exists (select 1 from public.questions q where q.topic_id = t.id
                       and q.status = 'published' and q.is_test = false)
        limit 1`,
    );
    const config = {
      kind: "study_pdf",
      exam_slug: "mossos-esquadra",
      locale: "ca",
      title: "Oposició E2E",
      source_title: "Guia d'estudi de prova",
      source_url: "https://example.org/guia.pdf",
      pdf_topics: t.rows.map((r) => r.slug),
    };
    const p = await c.query(
      `insert into public.products (slug, type, status, title, is_test, included_in_premium, config)
       values ($1, 'pdf', 'published', 'Temari PDF E2E', true, false, $2) returning id`,
      [slug, config],
    );
    return { userId: u.rows[0].id as string, productId: p.rows[0].id as string };
  });

  try {
    const denied = await page.request.get(`/api/descargas/${slug}`);
    expect(denied.status()).toBe(403);
    expect((await page.request.get("/api/descargas/no-existeix")).status()).toBe(404);

    await db((c) =>
      c.query(
        `insert into public.access_grants (user_id, product_id, source) values ($1, $2, 'admin')`,
        [userId, productId],
      ),
    );
    await page.goto("/app/perfil");
    const link = page.getByRole("link", { name: "Descargar PDF" });
    await expect(link).toBeVisible();
    await expect(link).toHaveAttribute("href", `/api/descargas/${slug}`);

    const res = await page.request.get(`/api/descargas/${slug}`);
    expect(res.status()).toBe(200);
    expect(res.headers()["content-type"]).toBe("application/pdf");
    expect(res.headers()["content-disposition"]).toContain(`oposaprueba-${slug}.pdf`);
    const body = await res.body();
    expect(body.subarray(0, 5).toString()).toBe("%PDF-");
    // Lleva las fuentes de la marca (si faltan en el despliegue, saldría en Helvetica)
    expect(body.toString("latin1")).toContain("Inter-Regular");
  } finally {
    await db((c) => c.query("delete from public.products where id = $1", [productId]));
  }
});
