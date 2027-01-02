"use client";

import { useEffect, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";
import { formatProblemCopy, formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Presentation, PsychoType } from "@/lib/learning/psycho/types";
import { Token, useTokenText } from "./token";

/** Enunciado de un psicotécnico según su presentación. */
export function PsychoStem({
  type,
  presentation,
  testId = "psycho-stem",
  reveal = false,
}: {
  type: PsychoType;
  presentation: Presentation;
  /** null en los ejemplos resueltos, para no duplicar el del entrenador. */
  testId?: string | null;
  /** Ejemplos resueltos y repaso: el cuadro de memoria se ve siempre, sin cuenta atrás. */
  reveal?: boolean;
}) {
  const t = useTranslations("psycho");
  const locale = useLocale();
  const text = useTokenText();
  const values = (v?: Record<string, string | number>) =>
    Object.fromEntries(Object.entries(v ?? {}).map(([k, x]) => [k, text(x)]));
  const problem = (key: string, v?: Record<string, string | number>) =>
    formatProblemCopy(locale, key, v) ?? t(`problems.${key}`, values(v));

  switch (presentation.kind) {
    case "memory":
      return (
        <MemoryStem
          key={presentation.cells.join("|")}
          presentation={presentation}
          question={t(`problems.${presentation.key}`, values(presentation.values))}
          testId={testId}
          reveal={reveal}
        />
      );
    case "sequence":
      return (
        <div className="space-y-3">
          <p className="font-medium">{t(`types.${type}.prompt`)}</p>
          <p
            className="font-display text-2xl font-bold tracking-wide break-words sm:text-3xl"
            data-testid={testId ?? undefined}
          >
            {presentation.terms.join(", ")}, <span className="text-accent">?</span>
          </p>
        </div>
      );
    case "text":
      return (
        <p className="text-lg" data-testid={testId ?? undefined}>
          {problem(presentation.key, presentation.values)}
        </p>
      );
    case "analogy":
      return (
        <div className="space-y-3">
          <p className="font-medium">{t(`types.${type}.prompt`)}</p>
          <p
            className="font-display text-xl font-bold sm:text-2xl"
            data-testid={testId ?? undefined}
          >
            <Token value={presentation.a} /> <span className="text-muted-foreground">→</span>{" "}
            <Token value={presentation.b} />
            <span className="text-muted-foreground"> · </span>
            <Token value={presentation.c} /> <span className="text-muted-foreground">→</span>{" "}
            <span className="text-accent">?</span>
          </p>
        </div>
      );
    case "matrix":
      return (
        <div className="space-y-3">
          <p className="font-medium">{t(`types.${type}.prompt`)}</p>
          <div
            className="border-border mx-auto grid w-fit gap-1 rounded-xl border p-2"
            style={{ gridTemplateColumns: `repeat(${presentation.size}, minmax(0, 1fr))` }}
            data-testid={testId ?? undefined}
          >
            {presentation.cells.map((c, i) => (
              <div
                key={i}
                className="bg-surface flex size-20 items-center justify-center rounded-lg sm:size-24"
              >
                {c ? (
                  <Token value={c} />
                ) : (
                  <span className="text-accent text-2xl font-bold">?</span>
                )}
              </div>
            ))}
          </div>
        </div>
      );
    case "figure":
      return (
        <div className="space-y-3">
          <p className="font-medium">{t(`figures.${presentation.key}`)}</p>
          <div className="flex justify-center" data-testid={testId ?? undefined}>
            <Token value={presentation.figure} className="scale-125 p-3" />
          </div>
        </div>
      );
    case "grid":
      return (
        <div className="space-y-3">
          <p className="font-medium">{problem(presentation.key, presentation.values)}</p>
          <div
            className={
              presentation.key === "attention_pairs_alnum"
                ? "bg-surface overflow-x-auto rounded-xl p-3 font-mono text-base tracking-wide sm:text-lg"
                : "bg-surface overflow-x-auto rounded-xl p-3 font-mono text-lg tracking-[0.3em] sm:text-xl"
            }
            data-testid={testId ?? undefined}
          >
            {presentation.rows.map((r, i) => (
              <div key={i}>{r}</div>
            ))}
          </div>
        </div>
      );
    case "table":
      return (
        <div className="space-y-3">
          <p className="font-medium">{problem(presentation.key, presentation.values)}</p>
          <div
            className="border-border overflow-x-auto rounded-xl border"
            data-testid={testId ?? undefined}
          >
            <table className="w-full text-sm">
              <caption className="sr-only">
                {text(String(presentation.values?.table ?? ""))}
              </caption>
              <thead className="bg-surface">
                <tr>
                  {presentation.header.map((h) => (
                    <th key={h} scope="col" className="px-2 py-1.5 text-left font-semibold">
                      <Token value={h} />
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {presentation.rows.map((r, i) => (
                  <tr key={i} className="border-border border-t">
                    {r.map((c, j) => (
                      <td key={j} className="px-2 py-1 whitespace-nowrap tabular-nums">
                        <Token value={c} />
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      );
  }
}

type MemoryPresentation = Extract<Presentation, { kind: "memory" }>;

/** Cuadros ya memorizados en esta pestaña: volver a la pregunta no lo enseña otra vez. */
const studied = new Set<string>();

function MemoryGrid({ p }: { p: MemoryPresentation }) {
  return (
    <div
      className="border-border mx-auto grid w-fit gap-1 rounded-xl border p-2"
      style={{ gridTemplateColumns: `repeat(${p.cols}, minmax(0, 1fr))` }}
      data-testid="memory-grid"
    >
      {p.cells.map((c, i) => (
        <div
          key={i}
          className="bg-surface flex size-16 items-center justify-center rounded-lg font-mono text-xl font-bold sm:size-20"
        >
          <Token value={c} />
        </div>
      ))}
    </div>
  );
}

function MemoryStem({
  presentation: p,
  question,
  testId,
  reveal,
}: {
  presentation: MemoryPresentation;
  question: string;
  testId: string | null;
  reveal: boolean;
}) {
  const t = useTranslations("psycho.memory");
  const id = p.cells.join("|");
  const [left, setLeft] = useState(() => (reveal || studied.has(id) ? 0 : p.seconds));
  useEffect(() => {
    if (left <= 0) {
      studied.add(id);
      return;
    }
    const timer = setTimeout(() => setLeft((s) => s - 1), 1000);
    return () => clearTimeout(timer);
  }, [left, id]);

  if (reveal)
    return (
      <div className="space-y-3">
        <MemoryGrid p={p} />
        <p className="font-medium" data-testid={testId ?? undefined}>
          {question}
        </p>
      </div>
    );
  if (left > 0)
    return (
      <div className="space-y-3">
        <p className="font-medium" aria-live="polite">
          {t("study", { seconds: left })}
        </p>
        <MemoryGrid p={p} />
        <div className="flex justify-center">
          <Button type="button" variant="outline" size="sm" onClick={() => setLeft(0)}>
            {t("ready")}
          </Button>
        </div>
      </div>
    );
  return (
    <div className="space-y-2">
      <p className="text-muted-foreground text-sm">{t("hidden")}</p>
      <p className="text-lg font-medium" data-testid={testId ?? undefined}>
        {question}
      </p>
    </div>
  );
}

export function useExplain() {
  const t = useTranslations("psycho");
  const locale = useLocale();
  const text = useTokenText();
  return (e: { key: string; values?: Record<string, string | number> }) => {
    const custom = formatRuleCopy(locale, e);
    if (custom) return custom;
    return t(
      `rules.${e.key}`,
      Object.fromEntries(Object.entries(e.values ?? {}).map(([k, v]) => [k, text(v)])),
    );
  };
}
