"use client";

import type { ReactNode } from "react";
import { Check, X } from "lucide-react";
import { cn } from "@/lib/utils";

const LETTERS = "ABCDEF";

/** Foco visible al tabular o al mover el foco al enunciado. */
export const STEM_FOCUS_CLASS =
  "rounded-sm focus:outline-2 focus:outline-offset-2 focus:outline-ring";

const OPTION_FOCUS_CLASS =
  "focus-visible:outline-ring focus-visible:outline-2 focus-visible:outline-offset-2";

/**
 * Opciones de un test con corrección inmediata: botones nativos agrupados
 * en un fieldset etiquetado por el enunciado.
 */
export function ImmediateAnswerOptions({
  stemId,
  legend,
  options,
  choice,
  result,
  pending,
  onChoose,
  correctLabel,
  wrongLabel,
}: {
  stemId: string;
  legend: string;
  options: string[];
  choice: number | null;
  result: { answerIndex: number; correct: boolean } | null;
  pending: boolean;
  onChoose: (index: number) => void;
  correctLabel: string;
  wrongLabel: string;
}) {
  const locked = !!result || pending;
  return (
    <fieldset className="grid gap-3" aria-labelledby={stemId} disabled={locked}>
      <legend className="sr-only">{legend}</legend>
      {options.map((opt, i) => {
        const isAnswer = result?.answerIndex === i;
        const isWrongChoice = !!result && choice === i && !result.correct;
        return (
          <button
            key={i}
            type="button"
            onClick={() => onChoose(i)}
            disabled={locked}
            aria-pressed={choice === i}
            aria-keyshortcuts={`${i + 1} ${LETTERS[i]}`}
            data-testid="question-option"
            className={cn(
              "border-border hover:border-accent flex min-h-12 items-start gap-3 rounded-xl border px-4 py-3 text-left transition-colors disabled:cursor-default",
              OPTION_FOCUS_CLASS,
              isAnswer && "border-success bg-accent-soft",
              isWrongChoice && "border-danger bg-danger-soft",
            )}
          >
            <span className="bg-surface inline-flex size-7 shrink-0 items-center justify-center rounded-full text-sm font-semibold">
              {LETTERS[i]}
            </span>
            <span className="flex-1">{opt}</span>
            {isAnswer && (
              <Check className="text-success size-5 shrink-0" aria-label={correctLabel} />
            )}
            {isWrongChoice && <X className="text-danger size-5 shrink-0" aria-label={wrongLabel} />}
          </button>
        );
      })}
    </fieldset>
  );
}

/** Región viva siempre montada para anunciar la corrección. */
export function AnswerLiveRegion({ children }: { children?: ReactNode }) {
  return (
    <div className="space-y-4" aria-live="polite" aria-atomic="true" data-testid="answer-live">
      {children}
    </div>
  );
}

export type ExamChoice = {
  content: ReactNode;
};

/**
 * Opciones de un simulacro: radios nativos de ARIA, etiquetados por el enunciado.
 * El clic en la opción ya marcada la deja en blanco (mismo comportamiento).
 */
export function ExamAnswerOptions({
  stemId,
  options,
  selected,
  disabled,
  onChoose,
}: {
  stemId: string;
  options: ExamChoice[];
  selected: number | null;
  disabled: boolean;
  onChoose: (index: number) => void;
}) {
  return (
    <div className="grid gap-3" role="radiogroup" aria-labelledby={stemId}>
      {options.map((opt, i) => (
        <button
          key={i}
          type="button"
          role="radio"
          aria-checked={selected === i}
          aria-keyshortcuts={`${i + 1} ${LETTERS[i]}`}
          onClick={() => onChoose(i)}
          disabled={disabled}
          data-testid="question-option"
          className={cn(
            "border-border hover:border-accent flex min-h-12 items-start gap-3 rounded-xl border px-4 py-3 text-left transition-colors",
            OPTION_FOCUS_CLASS,
            selected === i && "border-accent bg-accent-soft font-medium",
          )}
        >
          <span className="bg-surface inline-flex size-7 shrink-0 items-center justify-center rounded-full text-sm font-semibold">
            {LETTERS[i]}
          </span>
          <span className="flex-1">{opt.content}</span>
        </button>
      ))}
    </div>
  );
}
