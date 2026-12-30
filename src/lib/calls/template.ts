import { bombers8126Email, isBombers8126ExamDateAlert } from "./bombers-81-26-email";
import { formatLongDate } from "./dates";
import { callCopy, type CallAlertKind, type CallLocale } from "./texts";

const esc = (s: string) =>
  s.replace(
    /[&<>"']/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!,
  );

export type CallEmail =
  | { type: "confirm"; examName: string }
  | {
      type: "event";
      examName: string;
      kind: CallAlertKind;
      title: string;
      detail: string;
      occursOn: string | null;
      sourceUrl: string | null;
      examSlug?: string | null;
    };

function shell(locale: CallLocale, title: string, body: string, unsubscribeUrl: string) {
  const t = callCopy(locale);
  const html = `<!doctype html><html lang="${locale}"><body style="margin:0;background:#e3eaf4;font-family:Arial,Helvetica,sans-serif;color:#0b1b33">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#e3eaf4;padding:24px 0"><tr><td align="center">
<table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#ffffff">
<tr><td style="background:#0b2545;color:#ffffff;padding:28px 32px">
<div style="font-weight:800;font-size:18px">OPOS<span style="color:#2dd4bf">APRUEBA</span></div>
<h1 style="font-family:Georgia,serif;font-size:24px;margin:18px 0 0">${esc(title)}</h1></td></tr>
<tr><td style="padding:24px 32px;font-size:15px;line-height:1.55">${body}</td></tr>
<tr><td style="padding:16px 32px 24px;font-size:12px;color:#45556d;border-top:1px solid #c9d4e4">${esc(t.why)}<br>
<a href="${esc(unsubscribeUrl)}" style="color:#45556d">${esc(t.unsubscribe)}</a></td></tr>
</table></td></tr></table></body></html>`;
  return html;
}

/** Correo de alta o de un aviso. Mismo remitente y la misma baja en cada mensaje. */
export function callAlertEmail(input: {
  locale: CallLocale;
  unsubscribeUrl: string;
  email: CallEmail;
}) {
  const t = callCopy(input.locale);
  const locale = input.locale;
  if (input.email.type === "confirm") {
    const subject = t.confirmSubject(input.email.examName);
    const body = `<p style="margin:0">${esc(t.confirmBody(input.email.examName))}</p>`;
    const text = [
      t.confirmBody(input.email.examName),
      "",
      `${t.unsubscribe}: ${input.unsubscribeUrl}`,
    ].join("\n");
    return {
      subject,
      html: shell(locale, t.confirmTitle, body, input.unsubscribeUrl),
      text,
    };
  }
  if (
    isBombers8126ExamDateAlert({
      examSlug: input.email.examSlug,
      kind: input.email.kind,
      occursOn: input.email.occursOn,
    })
  ) {
    const ca = callCopy("ca");
    return bombers8126Email({
      unsubscribeUrl: input.unsubscribeUrl,
      why: ca.why,
      unsubscribeLabel: ca.unsubscribe,
    });
  }
  const kind = t.kinds[input.email.kind];
  const subject = t.eventSubject(input.email.examName, kind);
  const when =
    input.email.occursOn && /^\d{4}-\d{2}-\d{2}$/.test(input.email.occursOn)
      ? formatLongDate(input.email.occursOn, locale)
      : null;
  const bits = [
    `<p style="margin:0 0 12px">${esc(t.eventIntro(input.email.examName))}</p>`,
    `<p style="margin:0 0 12px"><b>${esc(kind)}</b>`,
    input.email.title ? ` — ${esc(input.email.title)}` : "",
    `</p>`,
  ];
  if (input.email.detail) bits.push(`<p style="margin:0 0 12px">${esc(input.email.detail)}</p>`);
  if (when) bits.push(`<p style="margin:0 0 12px">${esc(t.eventWhen)}: ${esc(when)}</p>`);
  if (input.email.sourceUrl?.startsWith("https://")) {
    bits.push(
      `<p style="margin:0"><a href="${esc(input.email.sourceUrl)}" style="color:#086e65">${esc(t.eventSource)}</a></p>`,
    );
  }
  const text = [
    t.eventIntro(input.email.examName),
    "",
    input.email.title ? `${kind} — ${input.email.title}` : kind,
    input.email.detail,
    when ? `${t.eventWhen}: ${when}` : "",
    input.email.sourceUrl?.startsWith("https://") ? input.email.sourceUrl : "",
    "",
    `${t.unsubscribe}: ${input.unsubscribeUrl}`,
  ]
    .filter((line) => line !== "")
    .join("\n");
  return { subject, html: shell(locale, kind, bits.join(""), input.unsubscribeUrl), text };
}
