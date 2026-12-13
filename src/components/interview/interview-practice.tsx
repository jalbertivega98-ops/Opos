"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { PremiumLock } from "@/components/interview/premium-lock";
import { INTERVIEW_CHECKLIST } from "@/lib/interview/checklist";
import { interviewCopy } from "@/lib/interview/copy";
import type { InterviewQuestion } from "@/lib/interview/question-type";
import { tx } from "@/lib/interview/text";

export function InterviewPractice({
  locale,
  questions,
  locked,
  plansHref,
}: {
  locale: string;
  questions: InterviewQuestion[];
  locked: number;
  plansHref: string;
}) {
  const [current, setCurrent] = useState(0);
  const [checks, setChecks] = useState<Record<string, boolean>>({});
  const question = questions[current];
  if (!question) return null;

  function select(index: number) {
    setCurrent(index);
    setChecks({});
  }

  return (
    <section className="space-y-4" aria-labelledby="interview-practice">
      <div>
        <h2 id="interview-practice" className="text-2xl font-bold">
          {tx(interviewCopy.practice, locale)}
        </h2>
        <p className="text-muted-foreground mt-2 text-sm">
          {tx(interviewCopy.practiceLead, locale)}{" "}
          {locked > 0 ? tx(interviewCopy.sample, locale) : ""}
        </p>
      </div>
      <div
        className="flex flex-wrap gap-2"
        role="listbox"
        aria-label={tx(interviewCopy.practice, locale)}
      >
        {questions.map((item, index) => (
          <Button
            key={item.id}
            type="button"
            size="sm"
            variant={index === current ? "accent" : "outline"}
            aria-pressed={index === current}
            onClick={() => select(index)}
          >
            {tx(item.competency, locale)}
          </Button>
        ))}
      </div>
      <QuestionCard
        key={question.id}
        locale={locale}
        question={question}
        checks={checks}
        onToggle={setChecks}
      />
      <PremiumLock locale={locale} href={plansHref} count={locked} />
    </section>
  );
}

function QuestionCard({
  locale,
  question,
  checks,
  onToggle,
}: {
  locale: string;
  question: InterviewQuestion;
  checks: Record<string, boolean>;
  onToggle: (next: Record<string, boolean>) => void;
}) {
  return (
    <Card className="space-y-5">
      <p className="text-lg font-medium">{tx(question.prompt, locale)}</p>
      <div>
        <h3 className="font-semibold">{tx(interviewCopy.looksFor, locale)}</h3>
        <p className="mt-1 text-sm">{tx(question.looksFor, locale)}</p>
      </div>
      <div>
        <h3 className="font-semibold">{tx(interviewCopy.structure, locale)}</h3>
        <p className="mt-1 text-sm">{tx(question.structure, locale)}</p>
      </div>
      <label className="block space-y-1.5 text-sm">
        <span className="font-medium">{tx(interviewCopy.write, locale)}</span>
        <textarea
          rows={4}
          maxLength={2000}
          className="border-input bg-background w-full rounded-lg border px-3 py-2"
          aria-describedby="answer-hint"
        />
        <span id="answer-hint" className="text-muted-foreground block">
          {tx(interviewCopy.writeHint, locale)}
        </span>
      </label>
      <fieldset className="space-y-2">
        <legend className="font-semibold">{tx(interviewCopy.checklist, locale)}</legend>
        <p className="text-muted-foreground text-sm">{tx(interviewCopy.checklistHint, locale)}</p>
        {INTERVIEW_CHECKLIST.map((item) => (
          <label key={item.id} className="flex items-start gap-2 text-sm">
            <input
              type="checkbox"
              className="mt-1 size-4 accent-[var(--accent)]"
              checked={checks[item.id] ?? false}
              onChange={(event) => onToggle({ ...checks, [item.id]: event.target.checked })}
            />
            <span>{tx(item.label, locale)}</span>
          </label>
        ))}
      </fieldset>
    </Card>
  );
}
