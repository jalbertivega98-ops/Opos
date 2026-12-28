"use client";

import { useId, useRef, useState, useTransition } from "react";
import { useTranslations } from "next-intl";
import { Minus } from "lucide-react";
import { useRouter } from "@/i18n/navigation";
import { answeredCount } from "@/components/questions/answered-count";
import {
  AnswerLiveRegion,
  ImmediateAnswerOptions,
  STEM_FOCUS_CLASS,
} from "@/components/questions/answer-options";
import { useQuestionShortcuts } from "@/components/questions/use-question-shortcuts";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Alert } from "@/components/ui/form";
import { cn } from "@/lib/utils";
import { answerQuestionAction, type QuestionAnswerResult } from "@/lib/learning/questions/actions";
import type { PresentedQuestion } from "@/lib/learning/questions/schema";

const LETTERS = "ABCDEF";

/** Test de preguntas del banco: responde, ve la corrección y la referencia legal. */
export function QuestionPlayer({
  items,
  sessionId,
  startAt,
}: {
  items: PresentedQuestion[];
  sessionId: string;
  startAt: number;
}) {
  const t = useTranslations("questions");
  const tMock = useTranslations("mock");
  const router = useRouter();
  const [index, setIndex] = useState(startAt);
  const [choice, setChoice] = useState<number | null>(null);
  const [result, setResult] = useState<Extract<QuestionAnswerResult, { ok: true }> | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [pending, start] = useTransition();
  const stemRef = useRef<HTMLParagraphElement>(null);
  const stemId = useId();
  const item = items[index];
  const answered = answeredCount(index, result !== null);

  /** `null` deja la pregunta en blanco: no suma acierto y enseña la solución. */
  function answer(i: number | null) {
    if (result || pending) return;
    setChoice(i);
    setError(null);
    start(async () => {
      const r = await answerQuestionAction({ sessionId, position: index, choice: i });
      if (!r.ok) {
        setChoice(null);
        setError(r.error);
        return;
      }
      setResult(r);
    });
  }

  function next() {
    if (index + 1 >= items.length) {
      router.refresh();
      return;
    }
    setIndex(index + 1);
    setChoice(null);
    setResult(null);
    requestAnimationFrame(() => stemRef.current?.focus());
  }

  useQuestionShortcuts(item.options.length, {
    onSelect: !result && !pending ? (i) => answer(i) : undefined,
    onNext: result ? next : undefined,
    onAdvance: result ? next : undefined,
  });

  return (
    <Card className="space-y-5">
      <div className="text-muted-foreground flex flex-wrap items-center justify-between gap-2 text-sm">
        <h2 className="text-foreground font-semibold">
          {t("question", { n: index + 1, total: items.length })}
        </h2>
        {item.ref && <span>{item.ref}</span>}
      </div>
      <div
        className="bg-surface h-2 overflow-hidden rounded-full"
        role="progressbar"
        aria-label={t("progress")}
        aria-valuemin={0}
        aria-valuemax={items.length}
        aria-valuenow={answered}
        aria-valuetext={tMock("answered", { answered, total: items.length })}
      >
        <div
          className="bg-accent h-2 transition-all"
          style={{ width: `${items.length ? (answered / items.length) * 100 : 0}%` }}
        />
      </div>

      <p
        ref={stemRef}
        id={stemId}
        tabIndex={-1}
        className={cn("text-lg leading-relaxed font-medium", STEM_FOCUS_CLASS)}
        data-testid="question-stem"
      >
        {item.stem}
      </p>

      <ImmediateAnswerOptions
        stemId={stemId}
        legend={t("options")}
        options={item.options}
        choice={choice}
        result={result}
        pending={pending}
        onChoose={answer}
        correctLabel={t("correct")}
        wrongLabel={t("wrongShort")}
      />

      {!result && (
        <Button
          variant="outline"
          size="sm"
          onClick={() => answer(null)}
          disabled={pending}
          data-testid="question-skip"
        >
          <Minus aria-hidden /> {t("skip")}
        </Button>
      )}

      {error && <Alert tone="error">{t(`errors.${error}` as never)}</Alert>}
      <AnswerLiveRegion>
        {result && (
          <>
            <Alert tone={result.correct ? "success" : choice === null ? "info" : "error"}>
              <p className="font-semibold">
                {result.correct
                  ? t("correct")
                  : choice === null
                    ? t("blankResult", { letter: LETTERS[result.answerIndex] })
                    : t("wrong", { letter: LETTERS[result.answerIndex] })}
              </p>
              {result.explanation.text && <p className="mt-1">{result.explanation.text}</p>}
              {result.explanation.ref && (
                <p className="mt-1 text-sm opacity-80">
                  {t("reference", { ref: result.explanation.ref })}
                </p>
              )}
            </Alert>
            <Button onClick={next} autoFocus>
              {index + 1 >= items.length ? t("finish") : t("next")}
            </Button>
          </>
        )}
      </AnswerLiveRegion>
    </Card>
  );
}
