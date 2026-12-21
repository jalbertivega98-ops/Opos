"use client";

import { useActionState } from "react";
import { Button } from "@/components/ui/button";
import { Alert } from "@/components/ui/form";
import { unsubscribeCallAlertAction, type UnsubscribeAlertState } from "@/lib/calls/actions";
import { callCopy, type CallLocale } from "@/lib/calls/texts";

export function CallAlertUnsubscribeForm({
  locale,
  subscriptionId,
  token,
}: {
  locale: CallLocale;
  subscriptionId: string;
  token: string;
}) {
  const copy = callCopy(locale);
  const [state, action, pending] = useActionState<UnsubscribeAlertState, FormData>(
    unsubscribeCallAlertAction,
    { status: "idle" },
  );
  if (state.message === "done") {
    return <Alert tone="success">{copy.unsubDone}</Alert>;
  }
  return (
    <form action={action} className="space-y-3">
      <input type="hidden" name="s" value={subscriptionId} />
      <input type="hidden" name="t" value={token} />
      {state.message && (
        <Alert tone="error">
          {state.message === "invalid"
            ? copy.unsubInvalid
            : state.message === "rate"
              ? copy.messages.rate
              : copy.unsubError}
        </Alert>
      )}
      <Button type="submit" variant="outline" disabled={pending}>
        {copy.unsubButton}
      </Button>
    </form>
  );
}
