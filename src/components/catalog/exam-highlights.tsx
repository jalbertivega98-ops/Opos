import { getTranslations } from "next-intl/server";
import {
  ArrowRight,
  Gauge,
  GraduationCap,
  ListChecks,
  Megaphone,
  Timer,
  UserRound,
  Users,
} from "lucide-react";
import { Link } from "@/i18n/navigation";
import { tr, type ExamGuide } from "@/lib/seo/exam-guides";
import type { CompareRow, ExamHighlights, HighlightIcon } from "@/lib/seo/exam-highlights";
import { Tabs } from "@/components/ui/tabs";

const ICONS: Record<HighlightIcon, typeof Users> = {
  seats: Users,
  questions: ListChecks,
  time: Timer,
  degree: GraduationCap,
  age: UserRound,
  score: Gauge,
};

type CompareCol = "group" | "degree" | "seats" | "exam";
const COMPARE_COLS: { key: CompareCol; label: string }[] = [
  { key: "group", label: "colGroup" },
  { key: "degree", label: "colDegree" },
  { key: "seats", label: "colSeats" },
  { key: "exam", label: "colFormat" },
];

function cell(row: CompareRow, key: CompareCol, locale: string): string {
  const v = row[key];
  if (!v) return "";
  return typeof v === "string" ? v : tr(v, locale);
}

/** Franja con los datos clave del examen, justo bajo el título (ADR-122). */
export function ExamHighlightStrip({ h, locale }: { h: ExamHighlights; locale: string }) {
  const cols = h.strip.length === 4 ? "sm:grid-cols-4" : "sm:grid-cols-3";
  return (
    <div className="mt-6" data-testid="exam-highlights">
      <ul
        className={`border-border bg-surface-2/60 grid grid-cols-2 gap-px overflow-hidden rounded-2xl border ${cols}`}
      >
        {h.strip.map((s, i) => {
          const Icon = ICONS[s.icon];
          return (
            <li
              key={i}
              className={`bg-background flex items-center gap-3 p-4 ${h.strip.length === 3 && i === 2 ? "col-span-2 sm:col-span-1" : ""}`}
            >
              <span className="bg-accent/10 text-accent flex size-10 shrink-0 items-center justify-center rounded-xl">
                <Icon className="size-5" aria-hidden />
              </span>
              <span className="min-w-0">
                <span className="block text-lg leading-tight font-bold">{tr(s.value, locale)}</span>
                <span className="text-muted-foreground block text-xs">{tr(s.label, locale)}</span>
              </span>
            </li>
          );
        })}
      </ul>
      {h.notice && (
        <p className="text-muted-foreground mt-3 flex items-start gap-2 text-sm">
          <Megaphone className="text-accent mt-0.5 size-4 shrink-0" aria-hidden />
          <span>{tr(h.notice, locale)}</span>
        </p>
      )}
    </div>
  );
}

/** «La convocatoria en cifras»: tarjetas grandes en pestañas Plazas · Examen · Calendario · Compara. */
export async function ExamFigures({
  guide,
  h,
  locale,
}: {
  guide: ExamGuide;
  h: ExamHighlights;
  locale: string;
}) {
  const compare = h.compare ?? [];
  const cols = COMPARE_COLS.filter((c) => compare.some((r) => r[c.key]));
  const t = await getTranslations("catalog.figures");
  const card = "border-border bg-background rounded-2xl border p-5";

  const items = [
    {
      id: "seats",
      label: t("tabSeats"),
      content: (
        <div
          className={`grid gap-3 sm:grid-cols-2 ${h.figures.length === 3 ? "lg:grid-cols-3" : "lg:grid-cols-4"}`}
        >
          {h.figures.map((f) => (
            <div key={f.label.es} className={card}>
              <p className="text-accent text-4xl font-bold tracking-tight">{tr(f.value, locale)}</p>
              <p className="mt-2 font-semibold">{tr(f.label, locale)}</p>
              <p className="text-muted-foreground mt-1 text-sm">{tr(f.detail, locale)}</p>
            </div>
          ))}
        </div>
      ),
    },
    {
      id: "exam",
      label: t("tabExam"),
      content: (
        <div className="grid gap-3 md:grid-cols-3">
          {guide.parts.map((p, i) => (
            <div key={p.name.es} className={card}>
              <p className="text-accent text-sm font-bold">{String(i + 1).padStart(2, "0")}</p>
              <p className="mt-1 font-semibold">{tr(p.name, locale)}</p>
              <p className="text-muted-foreground mt-2 text-sm">{tr(p.detail, locale)}</p>
            </div>
          ))}
        </div>
      ),
    },
    {
      id: "calendar",
      label: t("tabCalendar"),
      content: (
        <div>
          <ol className="border-accent/40 ml-2 space-y-4 border-l-2 pl-5">
            {guide.calendar.map((c) => (
              <li key={c.label.es} className="relative">
                <span
                  className="bg-accent ring-background absolute top-1.5 -left-[1.6rem] size-3 rounded-full ring-4"
                  aria-hidden
                />
                <p className="text-muted-foreground text-sm">{tr(c.label, locale)}</p>
                <p className="font-semibold">{tr(c.value, locale)}</p>
              </li>
            ))}
          </ol>
          <p className="text-muted-foreground mt-4 text-xs">{tr(guide.calendarNote, locale)}</p>
        </div>
      ),
    },
    ...(compare.length > 1
      ? [
          {
            id: "compare",
            label: t("tabCompare"),
            content: (
              <div className="border-border overflow-x-auto rounded-2xl border">
                <table className="w-full min-w-[34rem] text-left text-sm">
                  <thead className="bg-surface-2 text-muted-foreground">
                    <tr>
                      <th scope="col" className="px-4 py-3 font-medium">
                        {t("colExam")}
                      </th>
                      {cols.map((c) => (
                        <th key={c.key} scope="col" className="px-4 py-3 font-medium">
                          {t(c.label)}
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody className="divide-border divide-y">
                    {compare.map((c) => {
                      const current = c.slug === guide.slug;
                      return (
                        <tr key={c.slug} className={current ? "bg-accent/5" : undefined}>
                          <th scope="row" className="px-4 py-3 font-semibold">
                            {current ? (
                              <span>
                                {tr(c.name, locale)}{" "}
                                <span className="text-accent text-xs font-semibold">
                                  · {t("current")}
                                </span>
                              </span>
                            ) : (
                              <Link
                                href={`/oposiciones/${c.slug}`}
                                className="text-accent inline-flex items-center gap-1 hover:underline"
                              >
                                {tr(c.name, locale)} <ArrowRight className="size-3" aria-hidden />
                              </Link>
                            )}
                          </th>
                          {cols.map((col) => (
                            <td key={col.key} className="px-4 py-3">
                              {cell(c, col.key, locale)}
                            </td>
                          ))}
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
            ),
          },
        ]
      : []),
  ];

  return (
    <section aria-labelledby="exam-figures" className="mt-10" data-tour="e-figures">
      <h2 id="exam-figures" className="text-2xl font-bold sm:text-3xl">
        {t.rich("title", { accent: (chunks) => <span className="text-accent">{chunks}</span> })}
      </h2>
      <p className="text-muted-foreground mt-2 text-sm">{t("subtitle")}</p>
      <Tabs items={items} label={t("tabsLabel")} className="mt-5" testId="exam-figures-tabs" />
    </section>
  );
}
