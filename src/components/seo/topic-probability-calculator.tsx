"use client";

import { useId, useState } from "react";
import { useTranslations } from "next-intl";
import { Card } from "@/components/ui/card";
import { Input, Label } from "@/components/ui/form";
import {
  isValidDraw,
  probabilityAtLeast,
  TOPIC_LIMITS,
  topicsNeeded,
  type TopicDraw,
} from "@/lib/seo/topic-probability";

const TARGETS = [0.5, 0.75, 0.9, 0.95, 0.99];
type Field = keyof TopicDraw;
const FIELDS: Field[] = ["total", "studied", "drawn", "need"];

/** Calculadora de probabilidad de temas (ADR-082): todo en el navegador, no se guarda nada. */
export function TopicProbabilityCalculator({ locale }: { locale: string }) {
  const t = useTranslations("seo.topicCalc");
  const id = useId();
  const [v, setV] = useState<Record<Field, string>>({
    total: "60",
    studied: "30",
    drawn: "2",
    need: "1",
  });
  const draw: TopicDraw = {
    total: Number(v.total),
    studied: Number(v.studied),
    drawn: Number(v.drawn),
    need: Number(v.need),
  };
  const valid = FIELDS.every((f) => v[f] !== "") && isValidDraw(draw);
  const pct = (p: number) =>
    new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", {
      style: "percent",
      maximumFractionDigits: 1,
    }).format(p);
  const resultId = `${id}-result`;

  return (
    <Card data-testid="topic-calculator">
      <div className="grid grid-cols-2 gap-3">
        {FIELDS.map((f) => (
          <div key={f}>
            <Label htmlFor={`${id}-${f}`}>{t(`field.${f}`)}</Label>
            <Input
              id={`${id}-${f}`}
              type="number"
              inputMode="numeric"
              min={f === "studied" ? 0 : 1}
              max={TOPIC_LIMITS.total}
              value={v[f]}
              onChange={(e) => setV((s) => ({ ...s, [f]: e.target.value }))}
              aria-describedby={resultId}
            />
          </div>
        ))}
      </div>
      <div id={resultId} aria-live="polite" className="mt-4">
        {!valid ? (
          <p className="text-danger text-sm">{t("invalid", { max: TOPIC_LIMITS.total })}</p>
        ) : (
          <>
            <p data-testid="topic-result">
              {t.rich("result", {
                p: pct(probabilityAtLeast(draw)),
                need: draw.need,
                drawn: draw.drawn,
                b: (c) => <strong className="text-2xl">{c}</strong>,
              })}
            </p>
            <h3 className="mt-4 text-sm font-semibold">{t("tableTitle")}</h3>
            <table className="mt-2 w-full text-left text-sm">
              <thead className="border-border border-b">
                <tr>
                  <th scope="col" className="py-1 font-semibold">
                    {t("colTarget")}
                  </th>
                  <th scope="col" className="py-1 font-semibold">
                    {t("colTopics")}
                  </th>
                </tr>
              </thead>
              <tbody>
                {TARGETS.map((target) => {
                  const k = topicsNeeded(draw, target);
                  return (
                    <tr key={target} className="border-border border-b last:border-0">
                      <td className="py-1">{pct(target)}</td>
                      <td className="py-1">{t("topicsOf", { k, total: draw.total })}</td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </>
        )}
      </div>
      <p className="text-muted-foreground mt-3 text-xs">{t("note")}</p>
    </Card>
  );
}
