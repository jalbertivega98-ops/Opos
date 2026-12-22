import { describe, expect, it } from "vitest";
import { cronAuthorized } from "@/lib/calls/cron-auth";
import { formatLongDate, guideExamAnchor, parseSoloDate, pickAnchorDate } from "@/lib/calls/dates";
import { callAlertEmail } from "@/lib/calls/template";
import { consentSentence } from "@/lib/calls/texts";
import { alertUnsubscribeToken, verifyAlertUnsubscribeToken } from "@/lib/calls/token";
import { getExamGuide } from "@/lib/seo/exam-guides";

const SECRET = "test-secret";

describe("fechas para anclar el plan", () => {
  it("lee una fecha sola en castellano y en catalán, y descarta rangos", () => {
    expect(parseSoloDate("17 de octubre de 2026")).toBe("2026-10-17");
    expect(parseSoloDate("Previstos el 17 de noviembre de 2026")).toBe("2026-11-17");
    expect(parseSoloDate("17 d'octubre de 2026")).toBe("2026-10-17");
    expect(parseSoloDate("Del 9 al 22 de junio de 2026")).toBeNull();
    expect(
      parseSoloDate("20 días hábiles desde el 27/11/2026 (fecha de examen aún sin publicar)"),
    ).toBe(null);
    expect(parseSoloDate("31 de febrero de 2026")).toBeNull();
  });

  it("en la guía de Mossos solo ofrece la primera prueba mientras sea futura", () => {
    const calendar = getExamGuide("mossos-esquadra")?.calendar;
    const before = guideExamAnchor(calendar, "2026-10-01");
    expect(before).toMatchObject({
      date: "2026-10-17",
      kind: "expected",
      source: "guide",
      label: { es: "Primera prueba" },
    });
    expect(guideExamAnchor(calendar, "2026-12-21")).toBeNull();
  });

  it("la convocatoria publicada gana a la guía y no usa fechas pasadas", () => {
    const calendar = getExamGuide("mossos-esquadra")?.calendar;
    const anchor = pickAnchorDate({
      today: "2026-10-01",
      calendar,
      calls: [
        {
          exam_date: "2026-09-01",
          status: "finished",
          title: "Anterior",
          year: 2025,
        },
        {
          exam_date: "2026-11-02",
          status: "expected",
          title: "Previsión",
          year: 2026,
        },
        {
          exam_date: "2026-12-01",
          status: "announced",
          title: "Convocatoria oficial",
          year: 2026,
        },
      ],
    });
    expect(anchor).toMatchObject({
      date: "2026-12-01",
      kind: "official",
      source: "catalog",
    });
    expect(
      pickAnchorDate({
        today: "2026-11-01",
        calls: [{ exam_date: "2026-11-20", status: "expected", title: "Siguiente", year: 2027 }],
      }),
    ).toMatchObject({ date: "2026-11-20", kind: "expected", source: "catalog" });
  });

  it("formatea el día en el idioma del alumno", () => {
    expect(formatLongDate("2027-06-15", "es")).toMatch(/15/);
    expect(formatLongDate("2027-06-15", "es")).toMatch(/2027/);
    expect(formatLongDate("2027-06-15", "ca")).toMatch(/2027/);
  });
});

describe("baja firmada y correo", () => {
  it("la firma solo vale para esa suscripción", () => {
    const id = "11111111-1111-4111-8111-111111111111";
    const token = alertUnsubscribeToken(id, SECRET);
    expect(verifyAlertUnsubscribeToken(id, token, SECRET)).toBe(true);
    expect(verifyAlertUnsubscribeToken(id, token, "otra")).toBe(false);
    expect(verifyAlertUnsubscribeToken("22222222-2222-4222-8222-222222222222", token, SECRET)).toBe(
      false,
    );
  });

  it("el correo escapa el nombre y lleva el enlace de baja", () => {
    const mail = callAlertEmail({
      locale: "es",
      unsubscribeUrl: "https://oposaprueba.com/alertas/baja?s=1&t=abc",
      email: { type: "confirm", examName: "Mossos <script>" },
    });
    expect(mail.subject).toContain("Mossos <script>");
    expect(mail.html).toContain("Mossos &lt;script&gt;");
    expect(mail.html).not.toContain("<script>");
    expect(mail.html).toContain("https://oposaprueba.com/alertas/baja?s=1&amp;t=abc");
    expect(mail.text).toContain("Darme de baja");
    const event = callAlertEmail({
      locale: "ca",
      unsubscribeUrl: "https://oposaprueba.com/ca/alertas/baja?s=1&t=abc",
      email: {
        type: "event",
        examName: "Mossos",
        kind: "exam_date",
        title: "Convocatòria",
        detail: "",
        occursOn: "2027-06-15",
        sourceUrl: "https://dogc.gencat.cat/exemple",
      },
    });
    expect(event.subject).toContain("Data d'examen");
    expect(event.html).toContain("https://dogc.gencat.cat/exemple");
    expect(event.html).not.toContain("javascript:");
  });

  it("guarda una frase de consentimiento en los dos idiomas", () => {
    for (const locale of ["es", "ca"] as const) {
      const sentence = consentSentence(locale);
      expect(sentence.length).toBeGreaterThanOrEqual(20);
      expect(sentence.length).toBeLessThanOrEqual(500);
    }
    expect(consentSentence("es")).not.toBe(consentSentence("ca"));
  });
});

describe("cron de avisos", () => {
  it("solo acepta el secreto completo", () => {
    expect(cronAuthorized("Bearer secreto", "secreto")).toBe(true);
    expect(cronAuthorized("Bearer secreto", "secret")).toBe(false);
    expect(cronAuthorized("Bearer ", "secreto")).toBe(false);
    expect(cronAuthorized(null, "secreto")).toBe(false);
    expect(cronAuthorized("Bearer secreto", undefined)).toBe(false);
    expect(cronAuthorized("Bearer secreto", "   ")).toBe(false);
  });
});
