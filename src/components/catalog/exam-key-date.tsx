import { getTranslations } from "next-intl/server";
import { CalendarDays } from "lucide-react";
import { pickKeyDate, type CallDates } from "@/lib/catalog/key-date";

/** Franja con la próxima fecha clave, justo bajo el título de la ficha (revisión de diseño, F1). */
export async function ExamKeyDate({
  calls,
  locale,
  datesHref,
}: {
  calls: CallDates[];
  locale: string;
  /** Ancla de la sección de fechas y avisos de la propia ficha. */
  datesHref: string;
}) {
  const t = await getTranslations("catalog.keyDate");
  const key = pickKeyDate(calls);
  const fmt = new Intl.DateTimeFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  });
  return (
    <div
      className="border-accent/40 bg-accent/10 mt-5 flex items-start gap-3 rounded-xl border p-4"
      data-testid="exam-key-date"
    >
      <CalendarDays className="text-accent mt-0.5 size-5 shrink-0" aria-hidden />
      <div className="min-w-0 flex-1">
        <p className="text-muted-foreground text-sm">{t("label")}</p>
        {key ? (
          <p className="font-semibold">
            {t(key.kind, { date: fmt.format(new Date(`${key.date}T00:00:00Z`)) })}
            <span className="text-accent"> · {t("daysLeft", { days: key.days })}</span>
          </p>
        ) : (
          <>
            <p className="font-semibold">{t("pending")}</p>
            <p className="text-muted-foreground text-sm">{t("pendingHint")}</p>
          </>
        )}
        <a
          href={datesHref}
          className="text-accent mt-1 inline-block text-sm font-semibold hover:underline"
        >
          {t("seeDates")}
        </a>
      </div>
    </div>
  );
}
