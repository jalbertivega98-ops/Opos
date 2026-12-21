"use server";

import { headers } from "next/headers";
import { createRateLimiter } from "@/lib/rate-limit";
import { examAlertSchema } from "./schema";
import { saveExamAlert } from "./store";

export type AlertFormState = {
  status: "idle" | "ok" | "invalid" | "rate" | "unavailable" | "error";
  email?: boolean;
  consent?: boolean;
  /** Valores para no perderlos si React vacía el formulario al responder. */
  emailValue?: string;
  consentChecked?: boolean;
};

const alertLimiter = createRateLimiter({
  limit: 5,
  windowMs: 10 * 60 * 1000,
  onError: "closed",
});

async function clientKey(): Promise<string> {
  const h = await headers();
  const ip = h.get("x-forwarded-for")?.split(",")[0]?.trim() || h.get("x-real-ip") || "local";
  return `exam-alert:${ip}`;
}

export async function requestExamAlertAction(
  _: AlertFormState,
  formData: FormData,
): Promise<AlertFormState> {
  const company = formData.get("company");
  const honeypot = typeof company === "string" && company.trim() !== "";
  const rawEmail = formData.get("email");
  const emailValue = typeof rawEmail === "string" ? rawEmail.trim() : "";
  const consentChecked = formData.get("consent") === "on";
  const kept = { emailValue, consentChecked };

  const limit = await alertLimiter(await clientKey());
  if (honeypot) return { status: "ok" };
  if (!limit.ok) return { status: "rate", ...kept };

  const parsed = examAlertSchema.safeParse({
    slug: formData.get("slug"),
    email: formData.get("email"),
    locale: formData.get("locale"),
    consent: formData.get("consent"),
    company: typeof company === "string" ? company : undefined,
  });
  if (!parsed.success) {
    const paths = new Set(parsed.error.issues.map((issue) => String(issue.path[0])));
    if (!paths.has("email") && !paths.has("consent")) return { status: "error", ...kept };
    return {
      status: "invalid",
      email: paths.has("email"),
      consent: paths.has("consent"),
      ...kept,
    };
  }

  const saved = await saveExamAlert(parsed.data.slug, parsed.data.email, parsed.data.locale);
  if (saved.ok) return { status: "ok" };
  return { status: saved.missing ? "unavailable" : "error", ...kept };
}
