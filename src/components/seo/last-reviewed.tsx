/** Fecha de última revisión visible en el HTML SSR (es/ca). */
export function LastReviewed({ date, locale }: { date: string; locale: string }) {
  const label = locale === "ca" ? "Darrera revisió" : "Última revisión";
  const formatted = new Intl.DateTimeFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(new Date(`${date}T12:00:00Z`));
  return (
    <p className="text-muted-foreground mt-2 text-xs" data-testid="last-reviewed">
      {label}: <time dateTime={date}>{formatted}</time>
    </p>
  );
}
