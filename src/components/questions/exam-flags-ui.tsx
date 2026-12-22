"use client";

import { Flag } from "lucide-react";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";
import { examFlagCopy } from "@/lib/learning/exam-flags";

export function FlagQuestionButton({
  flagged,
  locale,
  disabled,
  onToggle,
}: {
  flagged: boolean;
  locale: string;
  disabled?: boolean;
  onToggle: () => void;
}) {
  const copy = examFlagCopy(locale);
  return (
    <Button
      type="button"
      variant="outline"
      size="sm"
      aria-pressed={flagged}
      aria-keyshortcuts="m"
      data-testid="flag-question"
      disabled={disabled}
      onClick={onToggle}
      className={cn(flagged && "border-warning bg-warning-soft text-warning")}
    >
      <Flag className={cn(flagged && "fill-current")} aria-hidden />
      {flagged ? copy.flagged : copy.flag}
    </Button>
  );
}

export function FlaggedJumpBar({
  count,
  locale,
  disabled,
  onNext,
}: {
  count: number;
  locale: string;
  disabled?: boolean;
  onNext: () => void;
}) {
  if (count < 1) return null;
  const copy = examFlagCopy(locale);
  return (
    <div className="flex flex-wrap items-center gap-2 text-sm" data-testid="flagged-jump-bar">
      <p className="text-warning font-medium">{copy.flaggedCount(count)}</p>
      <Button
        type="button"
        variant="outline"
        size="sm"
        disabled={disabled}
        onClick={onNext}
        data-testid="next-flagged"
      >
        {copy.nextFlagged}
      </Button>
    </div>
  );
}

export function FlaggedConfirmNotice({
  count,
  locale,
  disabled,
  onReview,
}: {
  count: number;
  locale: string;
  disabled?: boolean;
  onReview: () => void;
}) {
  if (count < 1) return null;
  const copy = examFlagCopy(locale);
  return (
    <div className="space-y-2" data-testid="flagged-confirm">
      <p className="text-warning text-sm font-medium">{copy.confirmFlagged(count)}</p>
      <Button
        type="button"
        variant="outline"
        size="sm"
        disabled={disabled}
        onClick={onReview}
        data-testid="review-flagged"
      >
        {copy.reviewFlagged}
      </Button>
    </div>
  );
}

export function FlaggedNavMark({ flagged }: { flagged: boolean }) {
  if (!flagged) return null;
  return (
    <span className="bg-warning absolute -top-0.5 -right-0.5 size-2 rounded-full" aria-hidden />
  );
}

export function flaggedNavClass(flagged: boolean, answered: boolean, current: boolean): string {
  return cn(
    "border-border relative inline-flex size-9 items-center justify-center rounded-lg border text-sm tabular-nums",
    answered && "bg-accent-soft border-accent/40",
    flagged && "border-warning",
    current && "ring-accent ring-2",
  );
}

export function flaggedNavLabel(base: string, flagged: boolean, locale: string): string {
  return flagged ? `${base}${examFlagCopy(locale).navigatorFlagged}` : base;
}
