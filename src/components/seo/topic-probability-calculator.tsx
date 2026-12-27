"use client";

import { useId, useState } from "react";
import { useTranslations } from "next-intl";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input, Label } from "@/components/ui/form";
import {
  isValidDraw,
  probabilityAtLeast,
  TOPIC_LIMITS,
  topicsNeeded,
  type TopicDraw,
} from "@/lib/seo/topic-probability";

const TARGETS = [0.5, 0.75, 0.9, 0.95, 0.99];
const SIM_RUNS = 1000;

/** Saca `drawn` temas distintos del 1 al `total` (Fisher-Yates parcial), ordenados. */
function drawTopics(total: number, drawn: number): number[] {
  const pool = Array.from({ length: total }, (_, i) => i + 1);
  for (let i = 0; i < drawn; i++) {
    const j = i + Math.floor(Math.random() * (total - i));
    [pool[i], pool[j]] = [pool[j], pool[i]];
  }
  return pool.slice(0, drawn).sort((a, b) => a - b);
}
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
  // Simulador de sorteo (ADR-126): cuenta como estudiados los temas del 1 al `studied`.
  const [balls, setBalls] = useState<number[] | null>(null);
  const [runs, setRuns] = useState<number | null>(null);
  const simulateOne = () => {
    setRuns(null);
    setBalls(drawTopics(draw.total, draw.drawn));
  };
  const simulateMany = () => {
    let ok = 0;
    for (let r = 0; r < SIM_RUNS; r++) {
      const known = drawTopics(draw.total, draw.drawn).filter((b) => b <= draw.studied).length;
      if (known >= draw.need) ok++;
    }
    setBalls(null);
    setRuns(ok);
  };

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
              onChange={(e) => {
                setV((s) => ({ ...s, [f]: e.target.value }));
                setBalls(null);
                setRuns(null);
              }}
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
      {valid && (
        <div className="border-border mt-5 border-t pt-4" data-testid="topic-simulator">
          <h3 className="text-sm font-semibold">{t("simTitle")}</h3>
          <p className="text-muted-foreground mt-1 text-xs">
            {t("simNote", { studied: draw.studied })}
          </p>
          <div className="mt-3 flex flex-wrap gap-2">
            <Button type="button" size="sm" onClick={simulateOne}>
              {t("simOne")}
            </Button>
            <Button type="button" size="sm" variant="outline" onClick={simulateMany}>
              {t("simMany", { n: SIM_RUNS })}
            </Button>
          </div>
          <div aria-live="polite" className="mt-3">
            {balls && (
              <>
                <ul className="flex flex-wrap gap-2" data-testid="topic-balls">
                  {balls.map((b) => {
                    const known = b <= draw.studied;
                    return (
                      <li
                        key={b}
                        className={`flex size-10 items-center justify-center rounded-full border text-sm font-semibold ${known ? "border-accent bg-accent/15" : "border-border"}`}
                        aria-label={t(known ? "simKnown" : "simUnknown", { n: b })}
                      >
                        {b}
                      </li>
                    );
                  })}
                </ul>
                <p className="mt-2 text-sm">
                  {t("simOneResult", {
                    known: balls.filter((b) => b <= draw.studied).length,
                    drawn: draw.drawn,
                  })}
                </p>
              </>
            )}
            {runs !== null && (
              <p className="text-sm" data-testid="topic-sim-many">
                {t("simManyResult", {
                  ok: runs,
                  n: SIM_RUNS,
                  need: draw.need,
                  p: pct(probabilityAtLeast(draw)),
                })}
              </p>
            )}
          </div>
        </div>
      )}
      <p className="text-muted-foreground mt-3 text-xs">{t("note")}</p>
    </Card>
  );
}
