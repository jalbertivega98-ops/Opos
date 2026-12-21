import "server-only";
import { createServiceClient } from "@/lib/supabase/service";
import { verifyAlertUnsubscribeToken } from "./token";

/** Marca la baja si la firma coincide. Repetirla no es un error. */
export async function unsubscribeCallAlert(
  subscriptionId: string,
  token: string,
): Promise<"done" | "invalid" | "error"> {
  const secret = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!secret) return "error";
  if (!verifyAlertUnsubscribeToken(subscriptionId, token, secret)) return "invalid";
  try {
    const db = createServiceClient();
    const { error } = await db
      .from("call_alert_subscriptions")
      .update({ unsubscribed_at: new Date().toISOString() })
      .eq("id", subscriptionId)
      .is("unsubscribed_at", null);
    if (error) return "error";
    return "done";
  } catch (error) {
    console.error("[call alert unsubscribe]", error instanceof Error ? error.name : "error");
    return "error";
  }
}
