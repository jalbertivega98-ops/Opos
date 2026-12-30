import "server-only";
import { publicEnv } from "@/lib/env";
import { createServiceClient } from "@/lib/supabase/service";
import { alertUnsubscribeApiUrl, alertUnsubscribeUrl } from "./token";
import { callAlertEmailEnabled, sendCallAlertEmail } from "./email";
import type { CallAlertKind, CallLocale } from "./texts";

type PendingRow = {
  event_id: string;
  subscription_id: string;
  email: string;
  locale: string;
  kind: CallAlertKind;
  title: string;
  title_ca: string | null;
  detail: string;
  detail_ca: string | null;
  occurs_on: string | null;
  source_url: string | null;
  exam_name: string;
  exam_name_ca: string | null;
  exam_slug: string;
};

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

const localeOf = (value: string): CallLocale => (value === "ca" ? "ca" : "es");

/**
 * Crea los avisos que faltan a partir de las convocatorias publicadas y envía
 * los pendientes. Sin RESEND_API_KEY sincroniza igual y no marca nada como enviado.
 */
export async function dispatchCallAlerts(limit = 15) {
  const db = createServiceClient();
  const synced = await db.rpc("sync_call_alert_events");
  if (synced.error) throw new Error(`sync_call_alert_events: ${synced.error.message}`);
  if (!callAlertEmailEnabled()) {
    return { mail: false as const, synced: Number(synced.data ?? 0), sent: 0, failed: 0 };
  }
  const pending = await db.rpc("pending_call_alert_deliveries", { p_limit: limit });
  if (pending.error) throw new Error(`pending_call_alert_deliveries: ${pending.error.message}`);
  const secret = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!secret) throw new Error("Falta SUPABASE_SERVICE_ROLE_KEY");
  const rows = (pending.data ?? []) as PendingRow[];
  let sent = 0;
  let failed = 0;
  for (const row of rows) {
    const locale = localeOf(row.locale);
    const examName = locale === "ca" && row.exam_name_ca ? row.exam_name_ca : row.exam_name;
    const title = locale === "ca" && row.title_ca ? row.title_ca : row.title;
    const detail = locale === "ca" && row.detail_ca ? row.detail_ca : row.detail;
    const ok = await sendCallAlertEmail({
      to: row.email,
      idempotencyKey: `call-alert/${row.event_id}/${row.subscription_id}`,
      locale,
      unsubscribeUrl: alertUnsubscribeUrl(
        publicEnv.NEXT_PUBLIC_SITE_URL,
        locale,
        row.subscription_id,
        secret,
      ),
      unsubscribeApiUrl: alertUnsubscribeApiUrl(
        publicEnv.NEXT_PUBLIC_SITE_URL,
        row.subscription_id,
        secret,
      ),
      email: {
        type: "event",
        examName,
        kind: row.kind,
        title,
        detail,
        occursOn: row.occurs_on,
        sourceUrl: row.source_url,
        examSlug: row.exam_slug,
      },
    });
    if (ok) {
      const recorded = await db.rpc("record_call_alert_delivery", {
        p_subscription: row.subscription_id,
        p_event: row.event_id,
      });
      if (recorded.error) failed += 1;
      else sent += 1;
    } else {
      failed += 1;
    }
    await sleep(400);
  }
  return { mail: true as const, synced: Number(synced.data ?? 0), sent, failed };
}
