"use client";

import { useMemo, useState } from "react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { PremiumLock } from "@/components/interview/premium-lock";
import { interviewCopy } from "@/lib/interview/copy";
import {
  reviewPersonality,
  type Likert,
  type PersonalityItem,
} from "@/lib/interview/personality-score";
import { tx } from "@/lib/interview/text";

const SCALE: Likert[] = [1, 2, 3, 4, 5];

export function PersonalityPractice({
  locale,
  items,
  locked,
  plansHref,
}: {
  locale: string;
  items: PersonalityItem[];
  locked: number;
  plansHref: string;
}) {
  const [answers, setAnswers] = useState<Partial<Record<string, Likert>>>({});
  const [open, setOpen] = useState(false);
  const review = useMemo(() => reviewPersonality(answers, items), [answers, items]);

  return (
    <section className="space-y-4" aria-labelledby="personality-practice">
      <div>
        <h2 id="personality-practice" className="text-2xl font-bold">
          {tx(interviewCopy.personality, locale)}
        </h2>
        <p className="text-muted-foreground mt-2 text-sm">
          {tx(interviewCopy.personalityLead, locale)}{" "}
          {locked > 0 ? tx(interviewCopy.sample, locale) : ""}
        </p>
        <p className="text-muted-foreground mt-1 text-sm">{tx(interviewCopy.scale, locale)}</p>
      </div>
      <ol className="space-y-3">
        {items.map((item, index) => (
          <li key={item.id}>
            <Card className="space-y-3 p-4">
              <p className="font-medium">
                <span className="text-muted-foreground mr-2">{index + 1}.</span>
                {tx(item.text, locale)}
              </p>
              <div
                className="flex flex-wrap gap-2"
                role="radiogroup"
                aria-label={tx(item.text, locale)}
              >
                {SCALE.map((value) => (
                  <label
                    key={value}
                    className="border-border has-[:checked]:border-accent has-[:checked]:bg-accent-soft focus-within:outline-ring flex size-11 cursor-pointer items-center justify-center rounded-lg border focus-within:outline-2"
                  >
                    <input
                      type="radio"
                      className="sr-only"
                      name={item.id}
                      value={value}
                      checked={answers[item.id] === value}
                      onChange={() => setAnswers((prev) => ({ ...prev, [item.id]: value }))}
                    />
                    <span>{value}</span>
                  </label>
                ))}
              </div>
            </Card>
          </li>
        ))}
      </ol>
      <div className="flex flex-wrap gap-2">
        <Button type="button" variant="accent" onClick={() => setOpen(true)}>
          {tx(interviewCopy.see, locale)}
        </Button>
        <Button
          type="button"
          variant="outline"
          onClick={() => {
            setAnswers({});
            setOpen(false);
          }}
        >
          {tx(interviewCopy.reset, locale)}
        </Button>
      </div>
      {open && (
        <Card className="space-y-3" aria-live="polite">
          <h3 className="text-lg font-semibold">{tx(interviewCopy.reviewTitle, locale)}</h3>
          <p className="text-sm">
            {review.answered}/{review.total}
          </p>
          {review.inconsistentPairs.length === 0 ? (
            <p className="text-sm">{tx(interviewCopy.consistent, locale)}</p>
          ) : (
            <p className="text-sm">{tx(interviewCopy.inconsistent, locale)}</p>
          )}
          {review.answered < review.total && (
            <p className="text-muted-foreground text-sm">{tx(interviewCopy.needMore, locale)}</p>
          )}
          {review.extremeSincerity.length > 0 ? (
            <p className="text-sm">{tx(interviewCopy.extreme, locale)}</p>
          ) : (
            <p className="text-sm">{tx(interviewCopy.noExtreme, locale)}</p>
          )}
          <p className="text-muted-foreground text-sm">{tx(interviewCopy.notAScore, locale)}</p>
        </Card>
      )}
      <PremiumLock locale={locale} href={plansHref} count={locked} />
    </section>
  );
}
