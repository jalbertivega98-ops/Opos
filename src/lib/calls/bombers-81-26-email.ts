/**
 * Correo de la fecha oficial de la 1.ª prueba de Bombers 81/26 (ADR-136).
 * Texto aprobado en catalán. El pie (motivo y baja) lo pone cada canal.
 */

export const BOMBERS_EXAM_SLUG = "bombers-generalitat";
export const BOMBERS_81_26_EXAM_DATE = "2027-01-30";
/** Preguntas publicadas de los 34 temas oficiales (exam_offer; sin la réplica 81/25). */
export const BOMBERS_81_26_TOPIC_QUESTIONS = 1360;
export const BOMBERS_81_26_CTA_URL =
  "https://www.oposaprueba.com/ca/oposiciones/bombers-generalitat";
export const BOMBERS_81_26_SOURCE_URL =
  "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1062219";

const SUBJECT =
  "Bombers de la Generalitat 81/26: data oficial de la prova de coneixements (30 de gener)";
const HELLO = "Hola,";
const INTRO =
  "El DOGC ja ha publicat la data oficial de la primera prova (prova de coneixements) de la convocatòria Bombers de la Generalitat 81/26:";
const FACTS = [
  "Data i hora: 30 de gener de 2027 a les 9.30 h",
  "Lloc: Campus de la UAB (Bellaterra, Barcelona). La facultat concreta es publicarà a la llista de distribució per aules.",
  "Format: 70 preguntes tipus test (+ 7 de reserva) sobre els 34 temes oficials, 1 h 20 min, penalització d'−1/4 per error i nota mínima de 4 sobre 8.",
  `Font oficial: ${BOMBERS_81_26_SOURCE_URL}`,
] as const;
const QUESTION_LABEL = "1.360";
const OFFER = `Si vols arribar-hi rodat, a OPOSAPRUEBA ja tens disponible tot el material en català per a aquesta prova: ${QUESTION_LABEL} preguntes dels 34 temes oficials, apunts i 5 simulacres amb el format real d'examen (els 3 primers temes i el primer simulacre són gratuïts).`;
const CTA = "Practicar per a Bombers a OPOSAPRUEBA";
const BYE = "Molts ànims amb la recta final!";
const TEAM = "L'equip d'OPOSAPRUEBA";

const esc = (s: string) =>
  s.replace(
    /[&<>"']/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!,
  );

/** Día AAAA-MM-DD, también si PostgREST devuelve un timestamp. */
export function isoDay(value: string | null | undefined): string | null {
  if (!value) return null;
  const day = String(value).slice(0, 10);
  return /^\d{4}-\d{2}-\d{2}$/.test(day) ? day : null;
}

export function isBombers8126ExamDateAlert(input: {
  examSlug?: string | null;
  kind?: string | null;
  occursOn?: string | null;
}): boolean {
  return (
    input.examSlug === BOMBERS_EXAM_SLUG &&
    input.kind === "exam_date" &&
    isoDay(input.occursOn) === BOMBERS_81_26_EXAM_DATE
  );
}

export type Bombers8126EmailInput = {
  unsubscribeUrl: string;
  why: string;
  unsubscribeLabel: string;
};

/** HTML y texto plano. `why` y `unsubscribeLabel` los pone el canal (alertas o campaña). */
export function bombers8126Email(input: Bombers8126EmailInput) {
  const factsHtml = FACTS.map((line) => `<li style="margin:0 0 8px">${esc(line)}</li>`).join("");
  const html = `<!doctype html><html lang="ca"><body style="margin:0;background:#e3eaf4;font-family:Arial,Helvetica,sans-serif;color:#0b1b33">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#e3eaf4;padding:24px 0"><tr><td align="center">
<table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#ffffff">
<tr><td style="background:#0b2545;color:#ffffff;padding:28px 32px">
<div style="font-weight:800;font-size:18px">OPOS<span style="color:#2dd4bf">APRUEBA</span></div>
<h1 style="font-family:Georgia,serif;font-size:24px;margin:18px 0 0">${esc(SUBJECT)}</h1></td></tr>
<tr><td style="padding:24px 32px 8px;font-size:15px;line-height:1.55">
<p style="margin:0 0 12px">${esc(HELLO)}</p>
<p style="margin:0 0 12px">${esc(INTRO)}</p>
<ul style="margin:0 0 16px;padding-left:20px">${factsHtml}</ul>
<p style="margin:0 0 20px">${esc(OFFER)}</p>
<p style="text-align:center;margin:0 0 24px"><a href="${esc(BOMBERS_81_26_CTA_URL)}" style="display:inline-block;background:#086e65;color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 26px;border-radius:10px">${esc(CTA)}</a></p>
<p style="margin:0 0 4px">${esc(BYE)}</p>
<p style="margin:0 0 16px">${esc(TEAM)}</p></td></tr>
<tr><td style="padding:16px 32px 24px;font-size:12px;color:#45556d;border-top:1px solid #c9d4e4">${esc(input.why)}<br>
<a href="${esc(input.unsubscribeUrl)}" style="color:#45556d">${esc(input.unsubscribeLabel)}</a></td></tr>
</table></td></tr></table></body></html>`;
  const text = [
    HELLO,
    "",
    INTRO,
    "",
    ...FACTS.map((line) => `- ${line}`),
    "",
    OFFER,
    "",
    `${CTA}: ${BOMBERS_81_26_CTA_URL}`,
    "",
    BYE,
    TEAM,
    "",
    "--",
    input.why,
    `${input.unsubscribeLabel}: ${input.unsubscribeUrl}`,
  ].join("\n");
  return { subject: SUBJECT, html, text };
}
