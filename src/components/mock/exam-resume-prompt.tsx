"use client";

import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { examProgressCopy } from "@/lib/learning/exam-progress";

/** Ofrece reanudar o volver al inicio. El foco entra en «Continuar». */
export function ExamResumePrompt({
  locale,
  onContinue,
  onRestart,
}: {
  locale: string;
  onContinue: () => void;
  onRestart: () => void;
}) {
  const copy = examProgressCopy(locale);

  return (
    <Card
      className="space-y-4"
      role="region"
      aria-labelledby="exam-resume-title"
      data-testid="exam-resume"
    >
      <div className="space-y-2">
        <h2 id="exam-resume-title" className="text-lg font-semibold">
          {copy.title}
        </h2>
        <p className="text-muted-foreground text-sm">{copy.body}</p>
      </div>
      <div className="flex flex-wrap gap-2">
        <Button
          type="button"
          variant="accent"
          autoFocus
          onClick={onContinue}
          data-testid="exam-resume-continue"
        >
          {copy.continue}
        </Button>
        <Button
          type="button"
          variant="outline"
          onClick={onRestart}
          data-testid="exam-resume-restart"
        >
          {copy.restart}
        </Button>
      </div>
      <p className="text-muted-foreground text-xs">{copy.restartHint}</p>
    </Card>
  );
}
