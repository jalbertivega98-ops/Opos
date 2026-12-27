"use client";

import { useMemo, useState } from "react";

type Bucket = "all" | "open" | "held2026" | "pending";

/**
 * Filtro progresivo del calendario. El HTML de las tablas lo pinta el servidor;
 * sin JavaScript se ve el listado completo. Con JavaScript se ocultan filas.
 */
export function CalendarFilter({
  labels,
}: {
  labels: {
    legend: string;
    all: string;
    open: string;
    held: string;
    pending: string;
    search: string;
    empty: string;
  };
}) {
  const [bucket, setBucket] = useState<Bucket>("all");
  const [q, setQ] = useState("");

  const apply = (nextBucket: Bucket, nextQ: string) => {
    const query = nextQ.trim().toLocaleLowerCase();
    const rows = document.querySelectorAll<HTMLElement>("[data-cal-row]");
    let visible = 0;
    rows.forEach((row) => {
      const matchBucket = nextBucket === "all" || row.dataset.bucket === nextBucket;
      const matchQ = !query || (row.dataset.search ?? "").includes(query);
      const show = matchBucket && matchQ;
      row.hidden = !show;
      if (show) visible += 1;
    });
    document.querySelectorAll<HTMLElement>("[data-cal-section]").forEach((section) => {
      const any = section.querySelector("[data-cal-row]:not([hidden])");
      section.hidden = !any;
    });
    const empty = document.getElementById("calendar-empty");
    if (empty) empty.hidden = visible > 0;
  };

  const buttons = useMemo(
    () =>
      [
        ["all", labels.all],
        ["open", labels.open],
        ["held2026", labels.held],
        ["pending", labels.pending],
      ] as const,
    [labels],
  );

  return (
    <div className="border-border bg-surface mt-6 space-y-3 rounded-2xl border p-4">
      <p className="text-sm font-semibold" id="calendar-filter-label">
        {labels.legend}
      </p>
      <div className="flex flex-wrap gap-2" role="group" aria-labelledby="calendar-filter-label">
        {buttons.map(([id, text]) => (
          <button
            key={id}
            type="button"
            className={`min-h-11 rounded-xl border px-3 text-sm font-semibold ${
              bucket === id
                ? "border-accent bg-accent-soft text-accent"
                : "border-input bg-background hover:bg-surface"
            }`}
            aria-pressed={bucket === id}
            onClick={() => {
              setBucket(id);
              apply(id, q);
            }}
          >
            {text}
          </button>
        ))}
      </div>
      <label className="block text-sm">
        <span className="sr-only">{labels.search}</span>
        <input
          type="search"
          value={q}
          onChange={(e) => {
            setQ(e.target.value);
            apply(bucket, e.target.value);
          }}
          placeholder={labels.search}
          className="border-input bg-background min-h-11 w-full rounded-xl border px-3"
        />
      </label>
      <p id="calendar-empty" hidden className="text-muted-foreground text-sm">
        {labels.empty}
      </p>
    </div>
  );
}
