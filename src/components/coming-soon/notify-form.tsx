"use client";

import { useActionState } from "react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Alert, FieldError, Input, Label } from "@/components/ui/form";
import { requestExamAlertAction, type AlertFormState } from "@/lib/coming-soon/actions";
import { pick, type ComingSoonSlug, type L } from "@/lib/coming-soon/exams";

export function NotifyForm({
  slug,
  locale,
  copy,
}: {
  slug: ComingSoonSlug;
  locale: string;
  copy: Record<
    | "formTitle"
    | "formLead"
    | "emailLabel"
    | "emailPlaceholder"
    | "consent"
    | "privacy"
    | "submit"
    | "pending"
    | "ok"
    | "invalidEmail"
    | "invalidConsent"
    | "rate"
    | "unavailable"
    | "error"
    | "honeypot",
    L
  >;
}) {
  const [state, action, pending] = useActionState<AlertFormState, FormData>(
    requestExamAlertAction,
    { status: "idle" },
  );
  const t = (key: keyof typeof copy) => pick(locale, copy[key]);
  const emailError = state.status === "invalid" && state.email ? t("invalidEmail") : undefined;
  const consentError =
    state.status === "invalid" && state.consent ? t("invalidConsent") : undefined;

  return (
    <section
      id="aviso"
      aria-labelledby="aviso-title"
      className="border-accent/40 bg-accent-soft/40 rounded-2xl border p-5 sm:p-6"
    >
      <h2 id="aviso-title" className="text-xl font-bold">
        {t("formTitle")}
      </h2>
      <p className="text-muted-foreground mt-1 text-sm">{t("formLead")}</p>
      {state.status === "ok" ? (
        <Alert tone="success" className="mt-4">
          {t("ok")}
        </Alert>
      ) : (
        <form action={action} className="mt-4 grid gap-3" noValidate>
          <input type="hidden" name="slug" value={slug} />
          <input type="hidden" name="locale" value={locale === "ca" ? "ca" : "es"} />
          <div className="absolute -left-[9999px] h-px w-px overflow-hidden" aria-hidden="true">
            <label htmlFor={`${slug}-company`}>{t("honeypot")}</label>
            <input
              id={`${slug}-company`}
              name="company"
              tabIndex={-1}
              autoComplete="off"
              defaultValue=""
            />
          </div>
          <div className="grid gap-1.5">
            <Label htmlFor={`${slug}-email`}>{t("emailLabel")}</Label>
            <Input
              id={`${slug}-email`}
              name="email"
              type="email"
              autoComplete="email"
              required
              placeholder={t("emailPlaceholder")}
              defaultValue={state.emailValue ?? ""}
              key={state.emailValue ?? ""}
              aria-invalid={emailError ? true : undefined}
              aria-describedby={emailError ? `${slug}-email-error` : undefined}
            />
            <FieldError id={`${slug}-email-error`}>{emailError}</FieldError>
          </div>
          <div className="grid gap-1.5">
            <label className="flex items-start gap-2 text-sm">
              <input
                type="checkbox"
                name="consent"
                value="on"
                className="mt-1 size-4 shrink-0"
                defaultChecked={state.consentChecked}
                key={state.consentChecked ? "consent-on" : "consent-off"}
                aria-invalid={consentError ? true : undefined}
                aria-describedby={consentError ? `${slug}-consent-error` : undefined}
              />
              <span>
                {t("consent")}{" "}
                <Link href="/legal/privacidad" className="underline" target="_blank">
                  {t("privacy")}
                </Link>
              </span>
            </label>
            <FieldError id={`${slug}-consent-error`}>{consentError}</FieldError>
          </div>
          {state.status === "rate" && <Alert tone="error">{t("rate")}</Alert>}
          {state.status === "unavailable" && <Alert tone="info">{t("unavailable")}</Alert>}
          {state.status === "error" && <Alert tone="error">{t("error")}</Alert>}
          <Button type="submit" variant="accent" size="lg" disabled={pending}>
            {pending ? t("pending") : t("submit")}
          </Button>
        </form>
      )}
    </section>
  );
}
