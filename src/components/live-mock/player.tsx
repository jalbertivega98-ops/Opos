"use client";

import { useCallback, useEffect, useRef, useState, useTransition } from "react";
import { Clock } from "lucide-react";
import { useRouter } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Alert } from "@/components/ui/form";
import { cn } from "@/lib/utils";
import { saveLiveAnswerAction, submitLiveMockAction } from "@/lib/live-mock/actions";
import { liveCopy } from "@/lib/live-mock/copy";
import { formatLiveNumber } from "@/lib/live-mock/rank";

const LETTERS = "ABCDEF";

function clock(totalSeconds: number) {
  const s = Math.max(0, totalSeconds);
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
}

export function LiveMockPlayer({
  locale,
  entryId,
  items,
  initialChoices,
  remainingMs,
  penalty,
}: {
  locale: string;
  entryId: string;
  items: { stem: string; options: string[] }[];
  initialChoices: (number | null)[];
  remainingMs: number;
  penalty: number;
}) {
  const copy = liveCopy(locale);
  const router = useRouter();
  const [choices, setChoices] = useState(initialChoices);
  const [index, setIndex] = useState(0);
  const [error, setError] = useState<string | null>(null);
  const [confirming, setConfirming] = useState(false);
  const [submitting, startSubmit] = useTransition();
  const [endAt] = useState(() => Date.now() + remainingMs);
  const [left, setLeft] = useState(Math.ceil(remainingMs / 1000));
  const submitted = useRef(false);
  const headingRef = useRef<HTMLHeadingElement>(null);

  const submit = useCallback(() => {
    if (submitted.current) return;
    submitted.current = true;
    startSubmit(async () => {
      await submitLiveMockAction({ entryId });
      router.refresh();
    });
  }, [entryId, router]);

  useEffect(() => {
    const id = setInterval(() => {
      const seconds = Math.ceil((endAt - Date.now()) / 1000);
      setLeft(seconds);
      if (seconds <= 0) {
        clearInterval(id);
        submit();
      }
    }, 1000);
    return () => clearInterval(id);
  }, [submit, endAt]);

  async function choose(choice: number | null) {
    if (submitting) return;
    const pos = index;
    const before = choices[pos];
    if (before === choice) return;
    setChoices((current) => current.map((value, i) => (i === pos ? choice : value)));
    setError(null);
    const result = await saveLiveAnswerAction({ entryId, position: pos, choice });
    if (!result.ok) {
      setChoices((current) => current.map((value, i) => (i === pos ? before : value)));
      setError(result.error === "closed" ? copy.closedError : copy.saveError);
      if (result.error === "closed") router.refresh();
    }
  }

  function go(next: number) {
    setIndex(next);
    setConfirming(false);
    requestAnimationFrame(() => headingRef.current?.focus());
  }

  const item = items[index];
  const answered = choices.filter((choice) => choice !== null).length;
  const blank = items.length - answered;
  const low = left <= 300;
  const penaltyLabel = formatLiveNumber(locale, penalty);

  if (!item) return null;

  return (
    <div className="space-y-4">
      <Card className="flex flex-wrap items-center justify-between gap-3">
        <p
          role="timer"
          aria-label={copy.timeLeft}
          className={cn(
            "inline-flex items-center gap-2 text-2xl font-bold tabular-nums",
            low && "text-danger",
          )}
          data-testid="live-timer"
        >
          <Clock className="size-6" aria-hidden />
          {clock(left)}
        </p>
        <p className="text-muted-foreground text-sm">{copy.answered(answered, items.length)}</p>
      </Card>

      <nav aria-label={copy.navigator} className="flex flex-wrap gap-1.5">
        {items.map((_, i) => (
          <button
            key={i}
            type="button"
            onClick={() => go(i)}
            aria-current={i === index ? "step" : undefined}
            aria-label={copy.goTo(i + 1, choices[i] === null)}
            className={cn(
              "border-border inline-flex size-9 items-center justify-center rounded-lg border text-sm tabular-nums",
              choices[i] !== null && "bg-accent-soft border-accent/40",
              i === index && "ring-accent ring-2",
            )}
          >
            {i + 1}
          </button>
        ))}
      </nav>

      <Card className="space-y-5">
        <h2 ref={headingRef} tabIndex={-1} className="font-semibold outline-none">
          {copy.question(index + 1, items.length)}
        </h2>
        <p className="text-lg leading-relaxed font-medium" data-testid="question-stem">
          {item.stem}
        </p>
        <div className="grid gap-3" role="radiogroup" aria-label={copy.options}>
          {item.options.map((option, i) => (
            <button
              key={i}
              type="button"
              role="radio"
              aria-checked={choices[index] === i}
              onClick={() => choose(choices[index] === i ? null : i)}
              disabled={submitting}
              data-testid="question-option"
              className={cn(
                "border-border hover:border-accent flex min-h-12 items-start gap-3 rounded-xl border px-4 py-3 text-left transition-colors",
                choices[index] === i && "border-accent bg-accent-soft font-medium",
              )}
            >
              <span className="bg-surface inline-flex size-7 shrink-0 items-center justify-center rounded-full text-sm font-semibold">
                {LETTERS[i]}
              </span>
              <span className="flex-1">{option}</span>
            </button>
          ))}
        </div>
        {error && <Alert tone="error">{error}</Alert>}
        <div className="flex flex-wrap items-center justify-between gap-2">
          <Button
            type="button"
            variant="outline"
            size="sm"
            onClick={() => choose(null)}
            disabled={choices[index] === null || submitting}
          >
            {copy.clear}
          </Button>
          <div className="flex gap-2">
            <Button
              type="button"
              variant="outline"
              size="sm"
              onClick={() => go(index - 1)}
              disabled={index === 0}
            >
              {copy.prev}
            </Button>
            <Button
              type="button"
              size="sm"
              onClick={() => go(index + 1)}
              disabled={index + 1 >= items.length}
            >
              {copy.nextQ}
            </Button>
          </div>
        </div>
      </Card>

      <Card className="space-y-3">
        <p className="text-muted-foreground text-sm">
          {penalty > 0 ? copy.rules(penaltyLabel) : copy.rulesNoPenalty}
        </p>
        {confirming ? (
          <div className="space-y-3" aria-live="polite">
            <p className="font-medium">{blank > 0 ? copy.confirmBlank(blank) : copy.confirmAll}</p>
            <div className="flex flex-wrap gap-2">
              <Button
                type="button"
                variant="accent"
                onClick={submit}
                disabled={submitting}
                data-testid="live-confirm"
              >
                {copy.submitConfirm}
              </Button>
              <Button
                type="button"
                variant="outline"
                onClick={() => setConfirming(false)}
                disabled={submitting}
              >
                {copy.keepGoing}
              </Button>
            </div>
          </div>
        ) : (
          <Button
            type="button"
            variant="accent"
            onClick={() => setConfirming(true)}
            disabled={submitting}
            data-testid="live-submit"
          >
            {copy.submit}
          </Button>
        )}
      </Card>
    </div>
  );
}
