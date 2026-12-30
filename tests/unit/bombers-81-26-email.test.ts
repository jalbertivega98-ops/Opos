import { describe, expect, it } from "vitest";
import {
  BOMBERS_81_26_CTA_URL,
  BOMBERS_81_26_SOURCE_URL,
  bombers8126Email,
  isBombers8126ExamDateAlert,
} from "@/lib/calls/bombers-81-26-email";
import { callAlertEmail } from "@/lib/calls/template";
import { bombersExcludedBecause, type BombersCampaignCandidate } from "@/lib/campaigns/core";

const UNSUB = "https://www.oposaprueba.com/baja?u=a&t=b";

describe("plantilla Bombers 81/26", () => {
  it("monta HTML y texto con fecha, UAB, formato, DOGC, CTA y baja", () => {
    const mail = bombers8126Email({
      unsubscribeUrl: UNSUB,
      why: "Et arriba aquest correu perquè tens compte a OPOSAPRUEBA.",
      unsubscribeLabel: "No vull rebre més correus com aquest",
    });
    expect(mail.subject).toBe(
      "Bombers de la Generalitat 81/26: data oficial de la prova de coneixements (30 de gener)",
    );
    for (const body of [mail.html, mail.text]) {
      expect(body).toContain("Hola,");
      expect(body).toContain("30 de gener de 2027 a les 9.30 h");
      expect(body).toContain("Campus de la UAB (Bellaterra, Barcelona)");
      expect(body).toContain("70 preguntes tipus test (+ 7 de reserva)");
      expect(body).toContain("34 temes oficials");
      expect(body).toContain("1 h 20 min");
      expect(body).toContain("1.360 preguntes");
      expect(body).toContain("5 simulacres");
      expect(body).toContain(BOMBERS_81_26_SOURCE_URL);
      expect(body).toContain(BOMBERS_81_26_CTA_URL);
      expect(body).toContain("Practicar per a Bombers a OPOSAPRUEBA");
      expect(body).toContain("Molts ànims amb la recta final!");
    }
    expect(mail.html).toContain("L&#39;equip d&#39;OPOSAPRUEBA");
    expect(mail.text).toContain("L'equip d'OPOSAPRUEBA");
    expect(mail.html).toContain('lang="ca"');
    expect(mail.html).toContain("baja?u=a&amp;t=b");
    expect(mail.html).toContain("No vull rebre més correus com aquest");
    expect(mail.text).toContain(`No vull rebre més correus com aquest: ${UNSUB}`);
  });

  it("escapa el pie y el enlace de baja", () => {
    const mail = bombers8126Email({
      unsubscribeUrl: 'https://example.test/baja?x="><script>',
      why: "Motiu <b>no</b>",
      unsubscribeLabel: "Baixa <script>",
    });
    expect(mail.html).toContain("Motiu &lt;b&gt;no&lt;/b&gt;");
    expect(mail.html).toContain("Baixa &lt;script&gt;");
    expect(mail.html).not.toContain("<script>");
    expect(mail.html).toContain("https://example.test/baja?x=&quot;&gt;&lt;script&gt;");
  });
});

describe("aviso de convocatoria Bombers 81/26", () => {
  it("usa la plantilla mejorada solo para Bombers, exam_date y 2027-01-30", () => {
    expect(
      isBombers8126ExamDateAlert({
        examSlug: "bombers-generalitat",
        kind: "exam_date",
        occursOn: "2027-01-30",
      }),
    ).toBe(true);
    const mail = callAlertEmail({
      locale: "es",
      unsubscribeUrl: "https://oposaprueba.com/alertas/baja?s=1&t=abc",
      email: {
        type: "event",
        examName: "Bombers de la Generalitat",
        examSlug: "bombers-generalitat",
        kind: "exam_date",
        title: "Convocatòria",
        detail: "",
        occursOn: "2027-01-30",
        sourceUrl: "https://dogc.gencat.cat/exemple",
      },
    });
    expect(mail.subject).toContain("data oficial de la prova de coneixements");
    expect(mail.html).toContain("Campus de la UAB");
    expect(mail.html).toContain("/ca/oposiciones/bombers-generalitat");
    expect(mail.html).toContain("https://oposaprueba.com/alertas/baja?s=1&amp;t=abc");
    expect(mail.text).toContain("Donar-me de baixa d'aquests avisos");
  });

  it("mantiene el formato genérico para otra oposición u otro evento", () => {
    const otherExam = callAlertEmail({
      locale: "ca",
      unsubscribeUrl: "https://oposaprueba.com/ca/alertas/baja?s=1&t=abc",
      email: {
        type: "event",
        examName: "Mossos",
        examSlug: "mossos-esquadra",
        kind: "exam_date",
        title: "Convocatòria",
        detail: "",
        occursOn: "2027-01-30",
        sourceUrl: "https://dogc.gencat.cat/exemple",
      },
    });
    expect(otherExam.subject).toContain("Data d'examen");
    expect(otherExam.html).not.toContain("Campus de la UAB");
    const otherKind = callAlertEmail({
      locale: "ca",
      unsubscribeUrl: "https://oposaprueba.com/ca/alertas/baja?s=1&t=abc",
      email: {
        type: "event",
        examName: "Bombers de la Generalitat",
        examSlug: "bombers-generalitat",
        kind: "admitted",
        title: "Llista",
        detail: "",
        occursOn: "2027-01-30",
        sourceUrl: null,
      },
    });
    expect(otherKind.subject).toContain("Llista d'admesos");
    expect(otherKind.html).not.toContain("Campus de la UAB");
    const otherDate = callAlertEmail({
      locale: "ca",
      unsubscribeUrl: "https://oposaprueba.com/ca/alertas/baja?s=1&t=abc",
      email: {
        type: "event",
        examName: "Bombers de la Generalitat",
        examSlug: "bombers-generalitat",
        kind: "exam_date",
        title: "Convocatòria",
        detail: "",
        occursOn: "2027-06-15",
        sourceUrl: null,
      },
    });
    expect(otherDate.html).not.toContain("Campus de la UAB");
  });
});

const bomber: BombersCampaignCandidate = {
  id: "11111111-1111-4111-8111-111111111111",
  email: "alumna@ejemplo.es",
  confirmed: true,
  role: "student",
  status: "active",
  marketingConsent: true,
  optedOut: false,
  hadPremium: false,
  locale: "ca",
  examSlugs: ["bombers-generalitat"],
  inCallAlerts: false,
};

describe("audiencia de la campaña Bombers 81/26", () => {
  it("incluye Bombers gratis y Premium, y respeta consentimiento y bajas", () => {
    expect(bombersExcludedBecause(bomber, "consent")).toBeNull();
    expect(bombersExcludedBecause({ ...bomber, hadPremium: true }, "consent")).toBeNull();
    expect(bombersExcludedBecause({ ...bomber, marketingConsent: false }, "consent")).toBe(
      "noConsent",
    );
    expect(bombersExcludedBecause({ ...bomber, marketingConsent: false }, "all")).toBeNull();
    expect(bombersExcludedBecause({ ...bomber, optedOut: true }, "consent")).toBe("optedOut");
    expect(
      bombersExcludedBecause({ ...bomber, optedOut: true, marketingConsent: true }, "all"),
    ).toBe("optedOut");
  });

  it("excluye otras oposiciones, internos, inactivos, no confirmados y alertas activas", () => {
    expect(bombersExcludedBecause({ ...bomber, examSlugs: ["mossos-esquadra"] }, "consent")).toBe(
      "otherExam",
    );
    expect(bombersExcludedBecause({ ...bomber, examSlugs: [] }, "all")).toBe("otherExam");
    expect(bombersExcludedBecause({ ...bomber, email: "oposaprueba@gmail.com" }, "consent")).toBe(
      "internal",
    );
    expect(bombersExcludedBecause({ ...bomber, confirmed: false }, "consent")).toBe("unconfirmed");
    expect(bombersExcludedBecause({ ...bomber, status: "suspended" }, "consent")).toBe("inactive");
    expect(bombersExcludedBecause({ ...bomber, role: "admin" }, "consent")).toBe("staff");
    expect(bombersExcludedBecause({ ...bomber, inCallAlerts: true }, "consent")).toBe(
      "inCallAlerts",
    );
  });
});
