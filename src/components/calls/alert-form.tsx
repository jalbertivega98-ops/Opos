"use client";

import { useActionState } from "react";
import { Button } from "@/components/ui/button";
import { Alert, Input, Label } from "@/components/ui/form";
import { subscribeCallAlertAction, type CallAlertFormState } from "@/lib/calls/actions";
import { callCopy, type CallLocale } from "@/lib/calls/texts";

export function CallAlertForm({
  examSlug,
  locale,
  defaultEmail = "",
  heading = "h2",
}: {
  examSlug: string;
  locale: CallLocale;
  defaultEmail?: string;
  heading?: "h2" | "h3";
}) {
  const copy = callCopy(locale);
  const [state, action, pending] = useActionState<CallAlertFormState, FormData>(
    subscribeCallAlertAction,
    { status: "idle" },
  );
  const tone = state.status === "error" ? "error" : "success";
  return (
    <form action={action} className="mt-4 space-y-3" data-testid="call-alert-form">
      {heading === "h3" ? (
        <h3 className="text-lg font-semibold">{copy.formTitle}</h3>
      ) : (
        <h2 className="text-lg font-semibold">{copy.formTitle}</h2>
      )}
      <p className="text-muted-foreground text-sm">{copy.formLead}</p>
      <p className="text-sm">{copy.free}</p>
      <input type="hidden" name="examSlug" value={examSlug} />
      <input type="hidden" name="locale" value={locale} />
      <div className="space-y-1.5">
        <Label htmlFor={`call-alert-email-${examSlug}`}>{copy.email}</Label>
        <Input
          id={`call-alert-email-${examSlug}`}
          name="email"
          type="email"
          autoComplete="email"
          required
          maxLength={254}
          defaultValue={defaultEmail}
        />
      </div>
      <label className="flex items-start gap-3 text-sm">
        <input
          type="checkbox"
          name="consent"
          required
          className="border-input mt-0.5 size-4 shrink-0"
        />
        <span>{copy.consent}</span>
      </label>
      {state.message && <Alert tone={tone}>{copy.messages[state.message]}</Alert>}
      <Button type="submit" disabled={pending}>
        {pending ? copy.pending : copy.submit}
      </Button>
    </form>
  );
}
