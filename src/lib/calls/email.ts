import "server-only";
import { callAlertEmail, type CallEmail } from "./template";
import type { CallLocale } from "./texts";

/**
 * Mismo envío que los regalos y las campañas (API de Resend, remitente
 * no-responder@oposaprueba.com). Sin RESEND_API_KEY no se envía nada y la
 * suscripción queda guardada para cuando el correo esté activo.
 */
export const callAlertEmailEnabled = () => !!process.env.RESEND_API_KEY?.trim();

const FROM = process.env.GIFT_EMAIL_FROM?.trim() || "OPOSAPRUEBA <no-responder@oposaprueba.com>";

export async function sendCallAlertEmail(input: {
  to: string;
  idempotencyKey: string;
  locale: CallLocale;
  unsubscribeUrl: string;
  unsubscribeApiUrl: string;
  email: CallEmail;
}): Promise<boolean> {
  const key = process.env.RESEND_API_KEY?.trim();
  if (!key) return false;
  const built = callAlertEmail({
    locale: input.locale,
    unsubscribeUrl: input.unsubscribeUrl,
    email: input.email,
  });
  try {
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        authorization: `Bearer ${key}`,
        "content-type": "application/json",
        "idempotency-key": input.idempotencyKey,
      },
      body: JSON.stringify({
        from: FROM,
        to: [input.to],
        subject: built.subject,
        html: built.html,
        text: built.text,
        headers: {
          "List-Unsubscribe": `<${input.unsubscribeApiUrl}>`,
          "List-Unsubscribe-Post": "List-Unsubscribe=One-Click",
        },
      }),
    });
    if (!res.ok) console.error("[call alert email]", res.status);
    return res.ok;
  } catch (error) {
    console.error("[call alert email]", error instanceof Error ? error.name : "fetch");
    return false;
  }
}
