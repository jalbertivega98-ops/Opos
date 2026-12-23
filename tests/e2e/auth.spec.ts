import { expect, test } from "@playwright/test";
import {
  PASSWORD,
  confirmEmail,
  grantRole,
  latestLink,
  newEmail,
  signIn,
  signOut,
  signUp,
} from "./helpers";

test.describe("Registro, verificación y onboarding", () => {
  test("flujo completo de alta hasta el panel", async ({ page }) => {
    const email = newEmail("alta");
    await signUp(page, email);

    // Sin confirmar no puede entrar
    await signIn(page, email);
    await expect(page.getByRole("alert").filter({ hasText: /./ })).toContainText(
      "Confirma tu correo",
    );

    await confirmEmail(page, email);
    await expect(page).toHaveURL(/\/app\/onboarding/);

    await page.getByLabel("¿Cómo te llamas? (opcional)").fill("Laura");
    await page.getByLabel("¿Qué oposición preparas?").selectOption("mossos-esquadra");
    await expect(page.getByText("está marcada como «Próximamente»")).toBeVisible();
    await page.getByText("Ya he estudiado algo").click();
    await page.getByText("Mejorar en psicotécnicos").click();
    await page.getByRole("button", { name: "Generar mi plan" }).click();

    await expect(page).toHaveURL(/\/app\?welcome=1/);
    await expect(page.getByRole("heading", { level: 1 })).toHaveText("Hola, Laura");
    await expect(page.locator("#main").getByText("Mossos d'Esquadra")).toBeVisible();
    await expect(page.getByText("Siguiendo")).toBeVisible();
    await expect(page.getByText("Onboarding completado")).toBeVisible();
  });

  test("quien viene de un psicotécnico de prueba sigue con ese tipo al crear la cuenta (ADR-079)", async ({
    page,
  }) => {
    const email = newEmail("psico");
    await signUp(page, email, "/registro?psico=matrices");
    await confirmEmail(page, email);
    await expect(page).toHaveURL(/\/app\/onboarding\?psico=matrices/);
    await page.getByLabel("¿Qué oposición preparas?").selectOption("auxilio-judicial");
    // El objetivo de psicotécnicos ya viene marcado.
    await expect(page.getByLabel("Mejorar en psicotécnicos")).toBeChecked();
    await page.getByRole("button", { name: "Generar mi plan" }).click();
    await expect(page).toHaveURL(/\/app\/practica\?tipo=matrices&welcome=1/);
    await expect(page.getByTestId("practice-welcome")).toContainText("Matrices visuales");
    await expect(page.locator('select[name="type"]')).toHaveValue("matrices");
  });

  test("lo elegido antes de registrarse sigue en el onboarding aunque el enlace llegue sin consulta (ADR-089)", async ({
    page,
  }) => {
    const email = newEmail("intencion");
    await signUp(page, email, "/registro?exam=auxilio-judicial&psico=matrices");
    await confirmEmail(page, email);
    await expect(page).toHaveURL(/\/app\/onboarding/);
    // Como el correo real (plantilla con next=/app/onboarding), sin ?exam ni ?psico.
    await page.goto("/app/onboarding");
    await expect(page.getByLabel("¿Qué oposición preparas?")).toHaveValue("auxilio-judicial");
    await expect(page.getByLabel("Mejorar en psicotécnicos")).toBeChecked();
    await page.getByRole("button", { name: "Generar mi plan" }).click();
    await expect(page).toHaveURL(/\/app\/practica\?tipo=matrices&welcome=1/);
  });

  test("tras crear la cuenta se puede abrir el correo y reenviar el enlace (ADR-089)", async ({
    page,
  }) => {
    const email = newEmail("reenvio");
    await signUp(page, email);
    await page.getByTestId("verify-resend").click();
    await expect(page.getByText("Te lo hemos vuelto a enviar")).toBeVisible();
    await expect(page.getByTestId("verify-resend")).toBeDisabled();
    // Con un correo de Gmail sale el botón que abre Gmail buscando nuestro correo.
    await page.goto("/verifica-tu-correo?email=alguien%40gmail.com");
    await expect(page.getByTestId("verify-open-mail")).toHaveText(/Abrir Gmail/);
    await expect(page.getByTestId("verify-open-mail")).toHaveAttribute("href", /mail\.google\.com/);
    await expect(page.getByRole("link", { name: "Crea la cuenta otra vez" })).toHaveAttribute(
      "href",
      "/registro",
    );
  });

  test("validaciones del formulario de registro", async ({ page }) => {
    await page.goto("/registro");
    await page.getByLabel("Correo electrónico").fill("no-es-un-email");
    await page.getByLabel("Contraseña").fill("corta");
    await page.getByRole("button", { name: "Crear cuenta" }).click();
    await expect(page.getByText("Formato no válido.")).toBeVisible();
    await expect(page.getByText("al menos 8 caracteres")).toBeVisible();
    // Sin casilla: el aviso de condiciones va bajo el botón (ADR-056)
    await expect(page.getByTestId("signup-terms")).toContainText("Al crear la cuenta aceptas");
    await expect(page.getByLabel("Correo electrónico")).toHaveValue("no-es-un-email");
  });

  test("onboarding valida que haya objetivos", async ({ page }) => {
    const email = newEmail("objetivos");
    await signUp(page, email);
    await confirmEmail(page, email);
    await page.getByLabel("¿Qué oposición preparas?").selectOption("auxilio-judicial");
    await page.getByRole("button", { name: "Generar mi plan" }).click();
    await expect(page.getByText("Elige al menos un objetivo")).toBeVisible();
  });
});

test.describe("Sesión", () => {
  test("rutas protegidas redirigen a entrar y vuelven al destino", async ({ page }) => {
    const email = newEmail("sesion");
    await signUp(page, email);
    await confirmEmail(page, email);
    await signOut(page);

    await page.goto("/app");
    await expect(page).toHaveURL(/\/entrar\?next=%2Fapp/);
    await page.getByLabel("Correo electrónico").fill(email);
    await page.getByLabel("Contraseña").fill("ContraseñaMala1");
    await page.getByRole("button", { name: "Entrar", exact: true }).click();
    await expect(page.getByRole("alert").filter({ hasText: /./ })).toContainText(
      "Correo o contraseña incorrectos",
    );
    await page.getByLabel("Contraseña").fill(PASSWORD);
    await page.getByRole("button", { name: "Entrar", exact: true }).click();
    await expect(page).toHaveURL(/\/app$/);
    await expect(page.getByText("Inicio de sesión")).toBeVisible();

    // Cerrar sesión desde la cabecera
    await page.getByRole("button", { name: "Cerrar sesión" }).first().click();
    await expect(page).toHaveURL(/localhost:3000\/$/);
    await page.goto("/app");
    await expect(page).toHaveURL(/\/entrar/);
  });

  test("recuperación de contraseña", async ({ page }) => {
    const email = newEmail("recupera");
    await signUp(page, email);
    await confirmEmail(page, email);
    await signOut(page);

    const before = new Date(Date.now() - 1000);
    await page.goto("/recuperar");
    await page.getByLabel("Correo electrónico").fill(email);
    await page.getByRole("button", { name: "Enviar enlace" }).click();
    await expect(page.getByText("Si existe una cuenta con ese correo")).toBeVisible();

    const link = await latestLink(email, { subject: /reset|password|contraseña/i, after: before });
    await page.goto(link);
    await expect(page).toHaveURL(/\/restablecer/);
    await page.getByLabel("Contraseña", { exact: true }).fill("NuevaClave2026");
    await page.getByLabel("Repite la contraseña").fill("NuevaClave2026");
    await page.getByRole("button", { name: "Guardar contraseña" }).click();
    await expect(page).toHaveURL(/\/app\?pw=updated/);
    await expect(page.getByText("Contraseña actualizada")).toBeVisible();

    await signOut(page);
    await signIn(page, email, "NuevaClave2026");
    await expect(page).toHaveURL(/\/app$/);
  });

  test("la recuperación no revela si el email existe", async ({ page }) => {
    await page.goto("/recuperar");
    await page.getByLabel("Correo electrónico").fill(newEmail("noexiste"));
    await page.getByRole("button", { name: "Enviar enlace" }).click();
    await expect(page.getByText("Si existe una cuenta con ese correo")).toBeVisible();
  });
});

test.describe("Administración", () => {
  test("un alumno no accede; un admin ve métricas reales", async ({ page }) => {
    const email = newEmail("admin");
    await signUp(page, email);
    await confirmEmail(page, email);

    await page.goto("/admin");
    await expect(page).toHaveURL(/\/app$/);

    grantRole(email, "admin");
    await page.goto("/admin");
    await expect(page.getByRole("heading", { level: 1 })).toHaveText("Administración");
    // Resumen (ADR-072): 6 cifras clave con comparativa, 30 días por defecto,
    // y la previsión de ingresos a 30 días (ADR-112).
    const summary = page.getByTestId("admin-summary");
    await expect(summary.locator("> *")).toHaveCount(7);
    await expect(page.getByTestId("summary-forecast")).toContainText("Previsión próximos 30 días");
    await expect(page.getByTestId("forecast-lines")).toContainText("posible");
    const signups = page.getByTestId("summary-signups");
    await expect(signups).toContainText("Cuentas nuevas");
    await expect(signups.locator("p").nth(1)).not.toHaveText("0");
    await expect(page.getByTestId("summary-signups-trend")).toContainText(/▲|=/);
    await expect(page.getByTestId("summary-conversion")).toContainText("%");
    await expect(page.getByTestId("summary-revenue")).toContainText("€");
    await expect(page.getByTestId("summary-today")).toContainText("Hoy");
    await expect(page.getByTestId("summary-today")).toContainText(/cuentas? nuevas?/);
    // Alumnos que más lo usan y últimos en usarlo (sin cuentas de administración)
    await expect(page.getByTestId("ranking-top")).toContainText("los que más lo usan");
    await expect(page.getByTestId("ranking-recent")).toContainText("los últimos en usarlo");
    await expect(page.getByTestId("admin-audience")).toContainText("cuentas en total");
    await expect(page.getByTestId("chart-logins")).toContainText("Han entrado");
    await expect(page.getByTestId("chart-visits")).toContainText("media");
    await expect(page.getByTestId("chart-visits").locator("table tr")).toHaveCount(30);
    // Embudo de conversión (ADR-047): 9 pasos, sigue al periodo elegido.
    const funnel = page.getByTestId("admin-funnel");
    await expect(funnel).toContainText("Embudo de conversión");
    await expect(funnel.locator("ol > li")).toHaveCount(9);
    await expect(page.getByTestId("funnel-signups")).toContainText("Crean cuenta");
    await expect(page.getByTestId("period-30")).toHaveAttribute("aria-current", "true");
    if (process.env.SHOT_DIR)
      await page.screenshot({ path: `${process.env.SHOT_DIR}/admin-30.png`, fullPage: true });
    await page.getByTestId("period-7").click();
    await expect(page).toHaveURL(/periodo=7/);
    await expect(page.getByTestId("period-7")).toHaveAttribute("aria-current", "true");
    await expect(page.getByTestId("chart-visits").locator("table tr")).toHaveCount(7);
    await expect(funnel).toContainText("7 días");
    await page.getByTestId("period-90").click();
    await expect(page).toHaveURL(/periodo=90/);
    await expect(page.getByTestId("chart-visits").locator("table tr")).toHaveCount(90);
    await expect(page.getByTestId("recent-users")).toContainText("admin");
  });
});

test.describe("Administración de alumnos", () => {
  test("buscar, ver ficha, suspender y exportar CSV", async ({ page, browser }) => {
    const adminEmail = newEmail("adm");
    const studentEmail = newEmail("alumno");

    // Alumno que será suspendido
    const studentCtx = await browser.newContext();
    const sp = await studentCtx.newPage();
    await signUp(sp, studentEmail);
    await confirmEmail(sp, studentEmail);
    await sp.getByLabel("¿Qué oposición preparas?").selectOption("mossos-esquadra");
    await sp.getByText("Crear un hábito de estudio").click();
    await sp.getByRole("button", { name: "Generar mi plan" }).click();
    await expect(sp).toHaveURL(/\/app\?welcome=1/);

    await signUp(page, adminEmail);
    await confirmEmail(page, adminEmail);
    grantRole(adminEmail, "admin");

    await page.goto("/admin/alumnos");
    await page.getByLabel("Buscar por email o nombre").fill(studentEmail);
    await page.getByRole("button", { name: "Filtrar" }).click();
    await expect(page.getByText("1 alumno")).toBeVisible();
    await expect(page.getByRole("row").nth(1)).toContainText("Mossos d'Esquadra");

    // CSV con los mismos filtros
    const csv = await page.request.get(`/api/admin/users?q=${encodeURIComponent(studentEmail)}`);
    expect(csv.status()).toBe(200);
    expect(csv.headers()["content-type"]).toContain("text/csv");
    expect(await csv.text()).toContain(studentEmail);

    await page.getByRole("link", { name: studentEmail }).click();
    await expect(page.getByRole("heading", { level: 1 })).toHaveText(studentEmail);
    await expect(page.getByText("Onboarding completado")).toBeVisible();
    await page.getByRole("button", { name: "Suspender cuenta" }).click();
    await expect(page.getByText("Estado actualizado.")).toBeVisible();
    await expect(page.getByRole("button", { name: "Reactivar cuenta" })).toBeVisible();

    // El alumno suspendido pierde el acceso a su zona
    await sp.goto("/app");
    await expect(sp).toHaveURL(/cuenta-suspendida/);
    await studentCtx.close();
  });

  test("ficha: accesos, regalar Premium, tiempo dentro y entradas", async ({ page, browser }) => {
    const adminEmail = newEmail("adm360");
    const studentEmail = newEmail("alu360");
    const studentCtx = await browser.newContext();
    const sp = await studentCtx.newPage();
    await signUp(sp, studentEmail);
    await confirmEmail(sp, studentEmail);
    await sp.getByLabel("¿Qué oposición preparas?").selectOption("mossos-esquadra");
    await sp.getByText("Crear un hábito de estudio").click();
    await sp.getByRole("button", { name: "Generar mi plan" }).click();
    await expect(sp).toHaveURL(/\/app\?welcome=1/);
    // la zona del alumno avisa de que está dentro (latido)
    await sp.mouse.move(10, 10);
    await expect
      .poll(async () => (await sp.request.post("/api/account/presence")).status())
      .toBe(204);

    await signUp(page, adminEmail);
    await confirmEmail(page, adminEmail);
    grantRole(adminEmail, "admin");
    await page.goto(`/admin/alumnos?q=${encodeURIComponent(studentEmail)}`);
    await page.getByRole("link", { name: studentEmail }).click();

    await expect(page.getByTestId("user-access")).toContainText("No tiene Premium");
    await expect(page.getByTestId("user-presence")).toContainText("Tiempo dentro");
    await expect(page.getByTestId("user-presence").getByText("Hoy")).toBeVisible();
    await expect(page.getByTestId("user-presence")).not.toContainText("Aún no hay tiempo");
    await expect(page.getByTestId("user-sessions")).toContainText("Entra");
    await expect(page.getByTestId("user-study")).toContainText("Tests hechos");

    // Premium regalado de 30 días
    const form = page.getByTestId("user-grant-form");
    const premium = form.locator("optgroup").first().locator("option").first();
    const premiumTitle = (await premium.textContent())!.trim();
    await form.getByLabel("Producto").selectOption({ label: premiumTitle });
    await form.getByLabel("Días").fill("30");
    await form.getByLabel("Nota interna").fill("Regalo e2e");
    await form.getByRole("button", { name: "Asignar" }).click();
    await expect(page.getByText("Acceso asignado.")).toBeVisible();
    await expect(page.getByTestId("user-access")).toContainText(premiumTitle);
    await expect(page.getByTestId("user-access")).toContainText("Regalado");
    if (process.env.SHOT_DIR)
      await page.screenshot({ path: `${process.env.SHOT_DIR}/ficha-alumno.png`, fullPage: true });

    // y se puede quitar
    await page.getByRole("button", { name: "Quitar Premium" }).click();
    await expect(page.getByTestId("user-access")).toContainText("No tiene Premium");
    await studentCtx.close();
  });

  test("un alumno no puede exportar CSV", async ({ page }) => {
    const email = newEmail("nocsv");
    await signUp(page, email);
    await confirmEmail(page, email);
    const res = await page.request.get("/api/admin/users");
    expect(res.status()).toBe(403);
  });
});
