"use client";

import { useActionState } from "react";
import { Button } from "@/components/ui/button";
import { Alert } from "@/components/ui/form";
import { anchorPlanAction, type AnchorFormState } from "@/lib/learning/plan-actions";
import { callCopy, type CallLocale } from "@/lib/calls/texts";
import type { AnchorKind } from "@/lib/calls/dates";

export function PlanAnchorOffer({
  locale,
  anchor,
  targetDate,
  targetDateLabel,
  source,
}: {
  locale: CallLocale;
  anchor: { date: string; dateLabel: string; kind: AnchorKind; label: string } | null;
  targetDate: string | null;
  targetDateLabel: string | null;
  source: "manual" | "official" | "expected" | null;
}) {
  const copy = callCopy(locale);
  const [state, action, pending] = useActionState<AnchorFormState, FormData>(anchorPlanAction, {
    status: "idle",
  });
  if (!anchor) return null;
  const kind = copy.kindsDate[anchor.kind];
  const sameDay = targetDate === anchor.date;
  const anchored = sameDay && (source === "official" || source === "expected");
  return (
    <form
      action={action}
      className="border-border space-y-3 rounded-xl border p-4"
      data-testid="plan-anchor"
    >
      <h3 className="font-semibold">{copy.anchorTitle}</h3>
      <p className="text-sm">{copy.anchorOffer(kind, anchor.dateLabel, anchor.label)}</p>
      {anchored ? (
        <p className="text-muted-foreground text-sm">{copy.anchored(kind, anchor.dateLabel)}</p>
      ) : sameDay ? (
        <p className="text-muted-foreground text-sm">{copy.anchorMatch(kind, anchor.dateLabel)}</p>
      ) : (
        <>
          <p className="text-muted-foreground text-sm">
            {targetDateLabel ? copy.anchorReplace(targetDateLabel) : copy.anchorEmpty}{" "}
            {copy.anchorFree}
          </p>
          <Button
            type="submit"
            variant="outline"
            disabled={pending}
            data-testid="plan-anchor-button"
          >
            {pending ? copy.anchorSaving : copy.anchorButton(anchor.dateLabel)}
          </Button>
        </>
      )}
      {state.message && (
        <Alert tone={state.status === "error" ? "error" : "success"}>
          {copy.anchorMessages[state.message]}
        </Alert>
      )}
    </form>
  );
}
