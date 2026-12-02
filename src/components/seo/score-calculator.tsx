"use client";

import { useId, useState } from "react";
import { useTranslations } from "next-intl";
import { Card } from "@/components/ui/card";
import { Input, Label } from "@/components/ui/form";
import { scorePart, type CalcPart } from "@/lib/seo/score-calculators";

type Props = {
  penalty: number;
  cutoffYear: string;
  parts: (Omit<CalcPart, "name"> & { name: string })[];
};

const fmt = (n: number, locale: string) =>
  new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", { maximumFractionDigits: 2 }).format(
    n,
  );

/** Calculadora de nota (ADR-076): todo en el navegador, no se envía ni se guarda nada. */
export function ScoreCalculator({
  penalty,
  cutoffYear,
  parts,
  locale,
}: Props & { locale: string }) {
  const t = useTranslations("seo.calc");
  const id = useId();
  const [values, setValues] = useState<Record<string, { right: string; wrong: string }>>({});

  return (
    <div className="space-y-4" data-testid="score-calculator">
      {parts.map((part) => {
        const v = values[part.key] ?? { right: "", wrong: "" };
        const touched = v.right !== "" || v.wrong !== "";
        const r = scorePart(part, penalty, Number(v.right), Number(v.wrong));
        const set = (field: "right" | "wrong", value: string) =>
          setValues((s) => ({ ...s, [part.key]: { ...v, [field]: value } }));
        const rightId = `${id}-${part.key}-right`;
        const wrongId = `${id}-${part.key}-wrong`;
        const resultId = `${id}-${part.key}-result`;
        return (
          <Card key={part.key}>
            <h3 className="font-semibold">{part.name}</h3>
            <div className="mt-3 grid grid-cols-2 gap-3">
              <div>
                <Label htmlFor={rightId}>{t("right")}</Label>
                <Input
                  id={rightId}
                  type="number"
                  inputMode="numeric"
                  min={0}
                  max={part.questions}
                  value={v.right}
                  onChange={(e) => set("right", e.target.value)}
                  aria-describedby={resultId}
                />
              </div>
              <div>
                <Label htmlFor={wrongId}>{t("wrong")}</Label>
                <Input
                  id={wrongId}
                  type="number"
                  inputMode="numeric"
                  min={0}
                  max={part.questions}
                  value={v.wrong}
                  onChange={(e) => set("wrong", e.target.value)}
                  aria-describedby={resultId}
                />
              </div>
            </div>
            <div id={resultId} aria-live="polite" className="mt-3 text-sm">
              {!touched ? (
                <p className="text-muted-foreground">
                  {t("hint", { cutoff: fmt(part.cutoff, locale), year: cutoffYear })}
                </p>
              ) : !r.valid ? (
                <p className="text-danger">{t("tooMany", { n: part.questions })}</p>
              ) : (
                <>
                  <p>
                    {t.rich("net", {
                      net: fmt(r.net, locale),
                      blank: r.blank,
                      b: (c) => <strong className="text-base">{c}</strong>,
                    })}
                  </p>
                  <p className={r.passes ? "text-success mt-1 font-medium" : "mt-1 font-medium"}>
                    {r.passes
                      ? t("above", { diff: fmt(-r.diff, locale), year: cutoffYear })
                      : t("below", { diff: fmt(r.diff, locale), year: cutoffYear })}
                  </p>
                </>
              )}
            </div>
          </Card>
        );
      })}
    </div>
  );
}
