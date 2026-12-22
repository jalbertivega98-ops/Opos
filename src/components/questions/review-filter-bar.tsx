"use client";

import { cn } from "@/lib/utils";
import {
  reviewFilterCopy,
  shouldShowReviewFilterBar,
  visibleReviewFilters,
  type ReviewFilter,
  type ReviewOutcomeCounts,
} from "@/lib/learning/review-filter";

export function ReviewFilterBar({
  counts,
  active,
  onChange,
  locale,
}: {
  counts: ReviewOutcomeCounts;
  active: ReviewFilter;
  onChange: (filter: ReviewFilter) => void;
  locale: string;
}) {
  if (!shouldShowReviewFilterBar(counts)) return null;

  const copy = reviewFilterCopy(locale);
  const keys = visibleReviewFilters(counts);

  return (
    <div
      role="group"
      aria-label={copy.groupLabel}
      className="mt-3 flex flex-wrap gap-2"
      data-testid="review-filter-bar"
    >
      {keys.map((key) => {
        const pressed = active === key;
        return (
          <button
            key={key}
            type="button"
            aria-pressed={pressed}
            onClick={() => onChange(key)}
            className={cn(
              "focus-visible:outline-ring min-h-11 rounded-xl border px-3 text-sm font-semibold transition-colors focus-visible:outline-2 focus-visible:outline-offset-2",
              pressed
                ? "border-accent bg-accent-soft"
                : "border-border bg-background hover:bg-surface",
              key === "wrong" && "text-danger",
              key === "correct" && "text-success",
            )}
          >
            {copy[key]} ({counts[key]})
          </button>
        );
      })}
    </div>
  );
}
