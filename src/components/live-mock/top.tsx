import { Trophy } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Link } from "@/i18n/navigation";
import { liveCopy } from "@/lib/live-mock/copy";
import type { LiveMockTop } from "@/lib/live-mock/promo";

/** Con menos participantes se avisa de que el grupo aún es pequeño. */
const FEW = 10;

/**
 * Top 10 público de la última edición cerrada (ADR-110). Solo participantes
 * reales; la nota de corte va aparte, marcada como referencia.
 */
export function LiveMockTopSection({
  top,
  examSlug,
  locale,
}: {
  top: LiveMockTop;
  examSlug: string;
  locale: string;
}) {
  const copy = liveCopy(locale);
  const fmt = new Intl.NumberFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    maximumFractionDigits: 2,
  });
  const title = locale === "ca" && top.titleCa ? top.titleCa : top.title;
  const reference = top.cohortCutoff ?? (top.passMark > 0 ? top.passMark : null);
  return (
    <section aria-labelledby="live-top-title" className="mt-10" data-testid="live-mock-top">
      <h2 id="live-top-title" className="flex items-center gap-2 text-2xl font-bold">
        <Trophy className="text-accent size-6" aria-hidden />
        {copy.topTitle}
      </h2>
      <p className="text-muted-foreground mt-1 text-sm">{copy.topIntro(title, top.participants)}</p>
      {top.participants < FEW && (
        <p className="text-accent mt-1 text-sm font-medium">{copy.topFew(top.participants)}</p>
      )}
      <div className="border-border mt-4 overflow-x-auto rounded-xl border">
        <table className="w-full text-sm">
          <thead className="bg-muted/50 text-muted-foreground text-left">
            <tr>
              <th scope="col" className="w-20 px-4 py-2 font-medium">
                {copy.topPlace}
              </th>
              <th scope="col" className="px-4 py-2 font-medium">
                {copy.topAlias}
              </th>
              <th scope="col" className="px-4 py-2 text-right font-medium">
                {copy.topMark}
              </th>
            </tr>
          </thead>
          <tbody>
            {top.rows.map((row) => (
              <tr key={`${row.place}-${row.alias}`} className="border-border border-t">
                <td className="px-4 py-2 font-semibold">{row.place}.º</td>
                <td className="px-4 py-2">{row.alias}</td>
                <td className="px-4 py-2 text-right tabular-nums">
                  {fmt.format(row.mark)} / {fmt.format(top.maxMark)}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {reference !== null && (
        <p className="text-muted-foreground mt-2 text-xs">
          {copy.topReference(fmt.format(reference))}
        </p>
      )}
      <Button asChild variant="outline" className="mt-4">
        <Link href={`/registro?exam=${examSlug}`}>{copy.topNext}</Link>
      </Button>
    </section>
  );
}
