import "server-only";

/**
 * Correo del regalo (ADR-081) con la API de Resend, desde no-responder@oposaprueba.com
 * (dominio ya verificado para los correos de Auth). Sin RESEND_API_KEY no se envía
 * nada y la web ofrece solo «abrir mi correo» (mailto).
 */
export const giftEmailEnabled = () => !!process.env.RESEND_API_KEY?.trim();

const FROM = process.env.GIFT_EMAIL_FROM?.trim() || "OPOSAPRUEBA <no-responder@oposaprueba.com>";

const esc = (s: string) =>
  s.replace(
    /[&<>"']/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!,
  );

export type GiftEmailTexts = {
  subject: string;
  title: string;
  subtitle: string;
  codeLabel: string;
  button: string;
  howTitle: string;
  steps: [string, string, string];
  includes: string;
  footer: string;
  /** Versión en texto plano (la misma que el mailto). */
  text: string;
};

export function giftEmailHtml(
  t: GiftEmailTexts,
  d: { code: string; url: string; message: string | null },
) {
  const msg = d.message
    ? `<div style="background:#fff6dc;border-left:4px solid #ffd166;padding:12px 16px;border-radius:6px;font-style:italic;margin:0 0 20px">«${esc(d.message)}»</div>`
    : "";
  return `<!doctype html><html lang="es"><body style="margin:0;background:#e3eaf4;font-family:Arial,Helvetica,sans-serif;color:#0b1b33">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#e3eaf4;padding:24px 0"><tr><td align="center">
<table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#ffffff">
<tr><td style="background:#0b2545;color:#ffffff;padding:28px 32px">
<div style="font-weight:800;font-size:18px">OPOS<span style="color:#2dd4bf">APRUEBA</span></div>
<h1 style="font-family:Georgia,serif;font-size:26px;margin:18px 0 6px">${esc(t.title)}</h1>
<p style="color:#bccae0;margin:0;font-size:15px">${esc(t.subtitle)}</p></td></tr>
<tr><td style="padding:24px 32px;font-size:15px;line-height:1.55">${msg}
<div style="text-align:center;border:2px dashed #086e65;border-radius:12px;padding:16px;margin:0 0 20px">
<div style="font-size:11px;letter-spacing:2px;text-transform:uppercase;color:#45556d;font-weight:bold">${esc(t.codeLabel)}</div>
<div style="font-family:'Courier New',monospace;font-size:24px;font-weight:bold;letter-spacing:2px">${esc(d.code)}</div></div>
<p style="text-align:center;margin:0 0 20px"><a href="${esc(d.url)}" style="display:inline-block;background:#086e65;color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 26px;border-radius:10px">${esc(t.button)}</a></p>
<p style="margin:0 0 6px"><b>${esc(t.howTitle)}</b></p>
<ol style="padding-left:20px;margin:0 0 12px">${t.steps.map((s) => `<li>${esc(s)}</li>`).join("")}</ol>
<p style="margin:0">${esc(t.includes)}</p></td></tr>
<tr><td style="padding:16px 32px 24px;font-size:12px;color:#45556d;border-top:1px solid #c9d4e4">${esc(t.footer)}</td></tr>
</table></td></tr></table></body></html>`;
}

/** Envía (o programa, con scheduledAt) el correo. Devuelve false si Resend lo rechaza. */
export async function sendGiftEmail(input: {
  to: string;
  texts: GiftEmailTexts;
  html: string;
  scheduledAt?: string;
}) {
  const key = process.env.RESEND_API_KEY?.trim();
  if (!key) return false;
  try {
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { authorization: `Bearer ${key}`, "content-type": "application/json" },
      body: JSON.stringify({
        from: FROM,
        to: [input.to],
        subject: input.texts.subject,
        html: input.html,
        text: input.texts.text,
        ...(input.scheduledAt ? { scheduled_at: input.scheduledAt } : {}),
      }),
    });
    if (!res.ok) console.error("[gift email]", res.status, await res.text());
    return res.ok;
  } catch (e) {
    console.error("[gift email]", e);
    return false;
  }
}
