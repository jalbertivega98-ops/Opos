import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { setRequestLocale } from "next-intl/server";
import { z } from "zod";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Badge, Card } from "@/components/ui/card";
import { Alert, Input, Label } from "@/components/ui/form";
import { LiveCountdown } from "@/components/live-mock/countdown";
import { LiveMockPlayer } from "@/components/live-mock/player";
import { LiveRankingTable } from "@/components/live-mock/ranking";
import { requireUser } from "@/lib/auth/session";
import { localized } from "@/lib/catalog/queries";
import { joinLiveMockAction } from "@/lib/live-mock/actions";
import { liveCopy } from "@/lib/live-mock/copy";
import { livePaper, liveRanking, liveResult, liveReview } from "@/lib/live-mock/queries";
import { formatLiveNumber } from "@/lib/live-mock/rank";

const ERRORS = [
  "premium",
  "alias",
  "window",
  "closed",
  "pool",
  "auth",
  "start",
  "invalid",
  "format",
  "slug",
  "exam",
] as const;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/en-vivo/[id]">): Promise<Metadata> {
  const { locale } = await params;
  return { title: liveCopy(locale).title, robots: { index: false } };
}

const LETTERS = "ABCDEF";

export default async function LiveMockEditionPage({
  params,
  searchParams,
}: PageProps<"/[locale]/app/en-vivo/[id]">) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  if (!z.uuid().safeParse(id).success) notFound();
  const { user } = await requireUser(locale, `/app/en-vivo/${id}`);
  const copy = liveCopy(locale);
  const result = await liveResult(user.id, id);
  if (!result.found) notFound();
  const sp = await searchParams;
  const errorKey =
    typeof sp.error === "string" && ERRORS.includes(sp.error as (typeof ERRORS)[number])
      ? (sp.error as (typeof ERRORS)[number])
      : null;
  const edition = result.edition;
  const title = localized(locale, edition.title, edition.title_ca);

  if (result.playable && result.entry_id) {
    const paper = await livePaper(user.id, result.entry_id);
    if (paper.ok) {
      return (
        <div className="mx-auto max-w-3xl space-y-4">
          <p className="text-muted-foreground text-sm">
            <Link href="/app/en-vivo" className="hover:underline">
              {copy.back}
            </Link>
          </p>
          <h1 className="text-2xl font-bold">{title}</h1>
          <LiveMockPlayer
            locale={locale}
            entryId={result.entry_id}
            items={paper.items}
            initialChoices={paper.items.map((item) => item.chosen)}
            remainingMs={paper.remainingMs}
            penalty={edition.penalty}
          />
        </div>
      );
    }
  }

  const ranking = result.phase === "closed" ? await liveRanking(user.id, id) : null;
  const review = result.phase === "closed" ? await liveReview(user.id, id) : null;

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <p className="text-muted-foreground text-sm">
        <Link href="/app/en-vivo" className="hover:underline">
          {copy.back}
        </Link>
      </p>
      <div className="space-y-2">
        <h1 className="text-3xl font-bold">{title}</h1>
        <p className="text-muted-foreground text-sm">
          {localized(locale, edition.exam_name, edition.exam_name_ca)} ·{" "}
          {copy.formatLine(
            edition.questions,
            edition.minutes,
            formatLiveNumber(locale, edition.penalty),
          )}
        </p>
      </div>
      {errorKey && <Alert tone="error">{copy.errors[errorKey]}</Alert>}

      {result.phase !== "closed" && (
        <Card className="space-y-4">
          <LiveCountdown
            target={result.phase === "scheduled" ? edition.opens_at : edition.closes_at}
            label={result.phase === "scheduled" ? copy.countdownOpens : copy.countdownCloses}
          />
          {result.can_join && (
            <form action={joinLiveMockAction} className="space-y-3">
              <input type="hidden" name="editionId" value={edition.id} />
              <div className="space-y-2">
                <Label htmlFor="alias">{copy.aliasLabel}</Label>
                <Input id="alias" name="alias" maxLength={24} autoComplete="off" />
                <p className="text-muted-foreground text-xs">{copy.aliasHint}</p>
              </div>
              <Button type="submit" variant="accent" data-testid="live-start">
                {copy.start}
              </Button>
            </form>
          )}
          {result.needs_premium && (
            <div className="space-y-2" data-testid="live-premium-lock">
              <p className="font-semibold">{copy.premiumTitle}</p>
              <p className="text-muted-foreground text-sm">{copy.premiumBody}</p>
              <Button asChild variant="outline" size="sm">
                <Link href={`/oposiciones/${edition.exam_slug}`}>{copy.premiumCta}</Link>
              </Button>
            </div>
          )}
          {result.participated && !result.playable && (
            <div className="space-y-1">
              <p className="font-semibold">
                {result.status === "active" ? copy.timeUpTitle : copy.waitingTitle}
              </p>
              <p className="text-muted-foreground text-sm">
                {result.status === "active" ? copy.timeUpBody : copy.waitingBody}
              </p>
            </div>
          )}
        </Card>
      )}

      {result.phase === "closed" && result.score && (
        <Card className="space-y-4 text-center" data-testid="live-result">
          <h2 className="text-lg font-semibold">{copy.yourResult}</h2>
          <p className="text-5xl font-bold tabular-nums" data-testid="live-mark">
            {formatLiveNumber(locale, result.score.mark)}
            <span className="text-muted-foreground text-2xl font-semibold">
              {" "}
              / {formatLiveNumber(locale, edition.max_mark)}
            </span>
          </p>
          <p className="text-lg font-medium">
            {copy.place(result.score.place, result.score.participants)}
          </p>
          {edition.pass_mark > 0 ? (
            <Badge tone={result.score.passed ? "success" : "warning"}>
              {result.score.passed ? copy.passed : copy.failed}
            </Badge>
          ) : (
            <p className="text-muted-foreground text-sm">{copy.noMinimum}</p>
          )}
          <dl className="grid grid-cols-3 gap-2 text-sm">
            <div>
              <dt className="text-muted-foreground">{copy.correct}</dt>
              <dd className="text-lg font-semibold tabular-nums">{result.score.correct}</dd>
            </div>
            <div>
              <dt className="text-muted-foreground">{copy.wrong}</dt>
              <dd className="text-lg font-semibold tabular-nums">{result.score.wrong}</dd>
            </div>
            <div>
              <dt className="text-muted-foreground">{copy.blank}</dt>
              <dd className="text-lg font-semibold tabular-nums">{result.score.blank}</dd>
            </div>
          </dl>
          <p className="text-muted-foreground text-sm">
            {copy.percentile}: {result.score.percentile}. {copy.percentileHint}
          </p>
        </Card>
      )}

      {result.phase === "closed" && !result.participated && (
        <p className="text-muted-foreground text-sm">{copy.notParticipated}</p>
      )}

      {ranking?.ready && (
        <div className="space-y-3">
          <LiveRankingTable locale={locale} copy={copy} ranking={ranking} />
          <Card className="space-y-2 text-sm">
            {edition.pass_mark > 0 ? (
              <>
                <p>
                  <span className="font-semibold">{copy.cutoff}: </span>
                  {formatLiveNumber(locale, edition.pass_mark)} /{" "}
                  {formatLiveNumber(locale, edition.max_mark)}
                </p>
                <p className="text-muted-foreground">{copy.cutoffHint}</p>
                {ranking.passed_count !== null && <p>{copy.aboveCutoff(ranking.passed_count)}</p>}
              </>
            ) : (
              <p className="text-muted-foreground">{copy.noMinimum}</p>
            )}
            {ranking.cohort_cutoff !== null && (
              <>
                <p>
                  <span className="font-semibold">{copy.cohort}: </span>
                  {formatLiveNumber(locale, ranking.cohort_cutoff)}
                </p>
                <p className="text-muted-foreground">{copy.cohortHint}</p>
              </>
            )}
          </Card>
        </div>
      )}

      {result.score?.topics && (
        <Card className="space-y-3" data-testid="live-topics">
          <h2 className="text-lg font-semibold">{copy.topics}</h2>
          <div className="overflow-x-auto">
            <table className="w-full min-w-[18rem] text-left text-sm">
              <caption className="sr-only">{copy.topics}</caption>
              <thead>
                <tr className="text-muted-foreground border-border border-b">
                  <th scope="col" className="px-2 py-2 font-medium">
                    {copy.topic}
                  </th>
                  <th scope="col" className="px-2 py-2 text-right font-medium">
                    {copy.correct}
                  </th>
                  <th scope="col" className="px-2 py-2 text-right font-medium">
                    {copy.wrong}
                  </th>
                  <th scope="col" className="px-2 py-2 text-right font-medium">
                    {copy.blank}
                  </th>
                </tr>
              </thead>
              <tbody>
                {result.score.topics.map((topic) => (
                  <tr key={topic.slug} className="border-border border-b last:border-0">
                    <th scope="row" className="px-2 py-2 font-medium">
                      {localized(locale, topic.title, topic.title_ca) || topic.slug}
                    </th>
                    <td className="px-2 py-2 text-right tabular-nums">{topic.correct}</td>
                    <td className="px-2 py-2 text-right tabular-nums">{topic.wrong}</td>
                    <td className="px-2 py-2 text-right tabular-nums">{topic.blank}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Card>
      )}

      {result.phase === "closed" && result.participated && !result.premium && (
        <Card className="space-y-2" data-testid="live-premium-lock">
          <h2 className="font-semibold">{copy.detailTitle}</h2>
          <p className="text-muted-foreground text-sm">{copy.trialNote}</p>
          <Button asChild variant="outline" size="sm">
            <Link href={`/oposiciones/${edition.exam_slug}`}>{copy.premiumCta}</Link>
          </Button>
        </Card>
      )}

      {review?.unlocked && (
        <section className="space-y-3" data-testid="live-review">
          <h2 className="text-lg font-semibold">{copy.review}</h2>
          {review.items.length === 0 ? (
            <p className="text-muted-foreground text-sm">{copy.reviewEmpty}</p>
          ) : (
            <ol className="space-y-3">
              {review.items.map((item) => (
                <li key={item.position}>
                  <Card className="space-y-2">
                    <p className="text-muted-foreground text-xs">
                      {copy.question(item.position + 1, edition.questions)}
                      {item.topic || item.topic_ca
                        ? ` · ${localized(locale, item.topic, item.topic_ca)}`
                        : ""}
                    </p>
                    <p className="font-medium">{item.stem}</p>
                    <p className="text-sm">
                      <span className="text-muted-foreground">{copy.yourAnswer}: </span>
                      {item.chosen === null
                        ? copy.blankAnswer
                        : `${LETTERS[item.chosen] ?? ""}. ${item.options[item.chosen] ?? ""}`}
                    </p>
                    <p className="text-sm">
                      <span className="text-muted-foreground">{copy.rightAnswer}: </span>
                      {LETTERS[item.answer] ?? ""}. {item.options[item.answer] ?? ""}
                    </p>
                    {item.explanation && (
                      <p className="text-sm leading-relaxed">{item.explanation}</p>
                    )}
                  </Card>
                </li>
              ))}
            </ol>
          )}
        </section>
      )}
    </div>
  );
}
