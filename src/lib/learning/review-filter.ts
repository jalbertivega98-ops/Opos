/**
 * Clasifica, cuenta y filtra ítems de corrección (acierto, fallo o en blanco).
 * Módulo puro: no toca el DOM ni depende de next-intl.
 */

export type ReviewOutcome = "correct" | "blank" | "wrong";
export type ReviewFilter = "all" | ReviewOutcome;

export type ReviewFilterItem = {
  is_correct: boolean | null;
  chosen_index: number | null;
};

export type ReviewOutcomeCounts = {
  all: number;
  wrong: number;
  blank: number;
  correct: number;
};

export type ReviewFilterCopy = {
  groupLabel: string;
  all: string;
  wrong: string;
  blank: string;
  correct: string;
};

const COPY: Record<"es" | "ca", ReviewFilterCopy> = {
  es: {
    groupLabel: "Filtrar la corrección por resultado",
    all: "Todas",
    wrong: "Fallos",
    blank: "En blanco",
    correct: "Aciertos",
  },
  ca: {
    groupLabel: "Filtrar la correcció per resultat",
    all: "Totes",
    wrong: "Errors",
    blank: "En blanc",
    correct: "Encerts",
  },
};

/** Acierto si `is_correct`; si no, en blanco cuando no hay elección; el resto es fallo. */
export function classifyReviewItem(item: ReviewFilterItem): ReviewOutcome {
  if (item.is_correct === true) return "correct";
  if (item.chosen_index === null) return "blank";
  return "wrong";
}

export function countReviewOutcomes(items: readonly ReviewFilterItem[]): ReviewOutcomeCounts {
  const counts: ReviewOutcomeCounts = {
    all: items.length,
    wrong: 0,
    blank: 0,
    correct: 0,
  };
  for (const item of items) {
    counts[classifyReviewItem(item)] += 1;
  }
  return counts;
}

/** Conserva el índice original (0-based) para no renumerar al filtrar. */
export function filterReviewItems<T extends ReviewFilterItem>(
  items: readonly T[],
  filter: ReviewFilter,
): { item: T; originalIndex: number }[] {
  const result: { item: T; originalIndex: number }[] = [];
  items.forEach((item, originalIndex) => {
    if (filter === "all" || classifyReviewItem(item) === filter) {
      result.push({ item, originalIndex });
    }
  });
  return result;
}

/** La barra solo aporta cuando hay al menos dos resultados distintos. */
export function shouldShowReviewFilterBar(counts: ReviewOutcomeCounts): boolean {
  const present = [counts.wrong, counts.blank, counts.correct].filter((n) => n > 0).length;
  return present >= 2;
}

/** «Todas» más las categorías con recuento > 0, en el orden Fallos / En blanco / Aciertos. */
export function visibleReviewFilters(counts: ReviewOutcomeCounts): ReviewFilter[] {
  const keys: ReviewFilter[] = ["all"];
  if (counts.wrong > 0) keys.push("wrong");
  if (counts.blank > 0) keys.push("blank");
  if (counts.correct > 0) keys.push("correct");
  return keys;
}

export function reviewFilterCopy(locale: string): ReviewFilterCopy {
  return locale === "ca" ? COPY.ca : COPY.es;
}
