"use client";

import { useTranslations } from "next-intl";
import { Printer } from "lucide-react";
import { Button } from "@/components/ui/button";
import type { Explanation, Presentation, PsychoType } from "@/lib/learning/psycho/types";
import { PsychoStem, useExplain } from "./stem";
import { Token } from "./token";

export type SheetItem = {
  type: PsychoType;
  label: string;
  presentation: Presentation;
  options: string[];
  solution: number;
  explanation: Explanation;
};

const letter = (i: number) => String.fromCharCode(65 + i);

/** Botón «Imprimir o guardar en PDF» (usa el diálogo de impresión del navegador). */
export function PrintButton({ label }: { label: string }) {
  return (
    <Button type="button" onClick={() => window.print()} className="print:hidden">
      <Printer aria-hidden className="size-4" />
      {label}
    </Button>
  );
}

/**
 * Hoja de ejercicios para imprimir (ADR-109): primero los enunciados con sus opciones y, al
 * final, la plantilla de soluciones con la explicación de cada uno.
 */
export function PrintableSheet({
  items,
  questionsTitle,
  solutionsTitle,
}: {
  items: SheetItem[];
  questionsTitle: string;
  solutionsTitle: string;
}) {
  const t = useTranslations("seo.psychoType");
  const explain = useExplain();
  return (
    <>
      <section
        aria-labelledby="sheet-questions"
        className="mt-10"
        data-testid="psycho-pdf-questions"
      >
        <h2 id="sheet-questions" className="text-2xl font-bold">
          {questionsTitle}
        </h2>
        <ol className="mt-6 space-y-4">
          {items.map((it, n) => (
            <li
              key={n}
              className="border-border break-inside-avoid space-y-3 rounded-2xl border p-4 sm:p-5"
            >
              <p className="text-accent text-sm font-semibold">
                {n + 1}. {it.label}
              </p>
              <PsychoStem type={it.type} presentation={it.presentation} testId={null} reveal />
              <ul className="flex flex-wrap gap-2 text-sm" aria-label={t("options")}>
                {it.options.map((o, i) => (
                  <li key={i} className="border-border rounded-lg border px-3 py-1.5">
                    <span className="text-muted-foreground mr-1">{letter(i)}.</span>
                    <Token value={o} />
                  </li>
                ))}
              </ul>
            </li>
          ))}
        </ol>
      </section>
      <section
        aria-labelledby="sheet-solutions"
        className="mt-12 break-before-page"
        data-testid="psycho-pdf-solutions"
      >
        <h2 id="sheet-solutions" className="text-2xl font-bold">
          {solutionsTitle}
        </h2>
        <ol className="mt-4 space-y-2 text-sm">
          {items.map((it, n) => (
            <li key={n} className="break-inside-avoid">
              <span className="font-semibold">
                {n + 1}. {letter(it.solution)}
              </span>{" "}
              <span className="text-muted-foreground">{explain(it.explanation)}</span>
            </li>
          ))}
        </ol>
      </section>
    </>
  );
}
