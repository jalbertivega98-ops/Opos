"use client";

import { useActionState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { ExternalLink } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Alert } from "@/components/ui/form";
import { resendSignupAction, type FormState } from "@/lib/auth/actions";
import { mailAppFor } from "@/lib/auth/mail-apps";

const initial: FormState = { status: "idle" };

/**
 * Ayudas tras crear la cuenta (ADR-086): abrir el correo, reenviar el enlace y
 * volver a registrarse si la dirección estaba mal.
 */
export function VerifyActions({ email }: { email: string }) {
  const t = useTranslations();
  const locale = useLocale();
  const [state, action, pending] = useActionState(resendSignupAction, initial);
  const app = email ? mailAppFor(email) : undefined;
  return (
    <div className="space-y-4" data-testid="verify-actions">
      {app && (
        <Button asChild variant="accent" size="lg" className="w-full">
          <a
            href={app.url}
            target="_blank"
            rel="noopener noreferrer"
            data-testid="verify-open-mail"
          >
            {t("auth.verify.openApp", { app: app.name })}
            <ExternalLink aria-hidden />
          </a>
        </Button>
      )}
      {email && (
        <form action={action} className="space-y-3">
          <input type="hidden" name="email" value={email} />
          <input type="hidden" name="locale" value={locale} />
          {state.message && (
            <Alert tone={state.status === "success" ? "success" : "error"}>
              {t(state.message)}
            </Alert>
          )}
          <Button
            type="submit"
            variant="outline"
            className="w-full"
            disabled={pending || state.status === "success"}
            data-testid="verify-resend"
          >
            {t("auth.verify.resend")}
          </Button>
        </form>
      )}
      <p className="text-muted-foreground text-sm">
        {t("auth.verify.wrongEmail")}{" "}
        <Link href="/registro" className="text-accent font-semibold hover:underline">
          {t("auth.verify.signUpAgain")}
        </Link>
      </p>
    </div>
  );
}
