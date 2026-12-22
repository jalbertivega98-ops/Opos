import { Badge, Card } from "@/components/ui/card";
import type { LiveCopy } from "@/lib/live-mock/copy";
import { formatLiveNumber } from "@/lib/live-mock/rank";
import type { LiveRanking } from "@/lib/live-mock/schema";
import { cn } from "@/lib/utils";

export function LiveRankingTable({
  locale,
  copy,
  ranking,
}: {
  locale: string;
  copy: LiveCopy;
  ranking: LiveRanking;
}) {
  return (
    <Card className="space-y-4" data-testid="live-ranking">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <h2 className="text-lg font-semibold">{copy.ranking}</h2>
        <p className="text-muted-foreground text-sm">{copy.participants(ranking.participants)}</p>
      </div>
      {ranking.rows.length === 0 ? (
        <p className="text-muted-foreground text-sm">{copy.rankingEmpty}</p>
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full min-w-[20rem] text-left text-sm">
            <caption className="sr-only">{copy.ranking}</caption>
            <thead>
              <tr className="text-muted-foreground border-border border-b">
                <th scope="col" className="px-2 py-2 font-medium">
                  {copy.placeLabel}
                </th>
                <th scope="col" className="px-2 py-2 font-medium">
                  {copy.aliasLabel}
                </th>
                <th scope="col" className="px-2 py-2 text-right font-medium">
                  {copy.mark}
                </th>
                <th scope="col" className="px-2 py-2 text-right font-medium">
                  {copy.percentile}
                </th>
              </tr>
            </thead>
            <tbody>
              {ranking.rows.map((row) => (
                <tr
                  key={`${row.place}-${row.alias}`}
                  className={cn(
                    "border-border border-b last:border-0",
                    row.mine && "bg-accent-soft",
                  )}
                >
                  <td className="px-2 py-3 tabular-nums">{row.place}</td>
                  <td className="px-2 py-3 font-medium">
                    {row.alias}
                    {row.mine && (
                      <Badge tone="accent" className="ml-2">
                        {copy.you}
                      </Badge>
                    )}
                  </td>
                  <td className="px-2 py-3 text-right tabular-nums">
                    {formatLiveNumber(locale, row.mark)}
                  </td>
                  <td className="px-2 py-3 text-right tabular-nums">{row.percentile}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </Card>
  );
}
