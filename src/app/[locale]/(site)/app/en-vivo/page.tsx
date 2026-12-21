import type { Metadata } from "next";
import { setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Badge, Card, EmptyState } from "@/components/ui/card";
import { LiveCountdown } from "@/components/live-mock/countdown";
import { requireUser } from "@/lib/auth/session";
import { localized } from "@/lib/catalog/queries";
import { liveCopy } from "@/lib/live-mock/copy";
import { liveOverview } from "@/lib/live-mock/queries";
import { formatLiveNumber } from "@/lib/live-mock/rank";
import type { LiveExamCard } from "@/lib/live-mock/schema";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/en-vivo">): Promise<Metadata> {
  const { locale } = await params;
  return { title: liveCopy(locale).title, robots: { index: false } };
}

function when(locale: string, iso: string) {
  return new Intl.DateTimeFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    dateStyle: "medium",
    timeStyle: "short",
    timeZone: "Europe/Madrid",
  }).format(new Date(iso));
}

export default async function LiveMocksPage({ params }: PageProps<"/[locale]/app/en-vivo">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const { user } = await requireUser(locale, "/app/en-vivo");
  const copy = liveCopy(locale);
  const overview = await liveOverview(user.id);

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold">{copy.title}</h1>
        <p className="text-muted-foreground mt-1 max-w-2xl">{copy.subtitle}</p>
      </div>
      <p className="text-muted-foreground max-w-2xl text-sm">{copy.trialNote}</p>
      {overview.exams.length === 0 ? (
        <EmptyState
          title={copy.emptyTitle}
          description={copy.emptyBody}
          action={
            <Button asChild variant="accent">
              <Link href="/app/onboarding">{copy.emptyCta}</Link>
            </Button>
          }
        />
      ) : (
        <ul className="space-y-4">
          {overview.exams.map((exam) => (
            <li key={exam.id}>
              <ExamBlock locale={locale} exam={exam} />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

function ExamBlock({ locale, exam }: { locale: string; exam: LiveExamCard }) {
  const copy = liveCopy(locale);
  const name = localized(locale, exam.name, exam.name_ca);
  const upcoming = exam.upcoming;
  return (
    <Card className="space-y-4" data-testid="live-exam">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h2 className="text-xl font-semibold">{name}</h2>
        {exam.premium && <Badge tone="accent">Premium</Badge>}
      </div>
      {upcoming ? (
        <div className="space-y-3">
          <div className="flex flex-wrap items-center gap-2">
            <h3 className="font-semibold">
              {localized(locale, upcoming.title, upcoming.title_ca)}
            </h3>
            <Badge tone={upcoming.phase === "open" ? "success" : "neutral"}>
              {upcoming.phase === "open" ? copy.openNow : copy.scheduled}
            </Badge>
          </div>
          <p className="text-muted-foreground text-sm">
            {copy.formatLine(
              upcoming.questions,
              upcoming.minutes,
              formatLiveNumber(locale, upcoming.penalty),
            )}
          </p>
          <LiveCountdown
            target={upcoming.phase === "open" ? upcoming.closes_at : upcoming.opens_at}
            label={upcoming.phase === "open" ? copy.countdownCloses : copy.countdownOpens}
          />
          <p className="text-muted-foreground text-xs">
            {when(locale, upcoming.opens_at)} – {when(locale, upcoming.closes_at)}
          </p>
          <div className="flex flex-wrap gap-2">
            {upcoming.resume && (
              <Button asChild variant="accent" size="sm">
                <Link href={`/app/en-vivo/${upcoming.id}`}>{copy.resume}</Link>
              </Button>
            )}
            {upcoming.can_join && (
              <Button asChild variant="accent" size="sm">
                <Link href={`/app/en-vivo/${upcoming.id}`}>{copy.start}</Link>
              </Button>
            )}
            {upcoming.needs_premium && (
              <Button asChild variant="outline" size="sm">
                <Link href={`/oposiciones/${exam.slug}`}>{copy.premiumCta}</Link>
              </Button>
            )}
            {upcoming.joined && !upcoming.resume && (
              <Button asChild variant="outline" size="sm">
                <Link href={`/app/en-vivo/${upcoming.id}`}>{copy.waitingTitle}</Link>
              </Button>
            )}
          </div>
        </div>
      ) : (
        <p className="text-muted-foreground text-sm">{copy.examEmpty}</p>
      )}
      {exam.latest_closed && (
        <div className="border-border flex flex-wrap items-center justify-between gap-2 border-t pt-4">
          <div>
            <p className="text-sm font-medium">
              {localized(locale, exam.latest_closed.title, exam.latest_closed.title_ca)}
            </p>
            <p className="text-muted-foreground text-xs">
              {copy.closed} · {copy.participants(exam.latest_closed.participants)}
            </p>
          </div>
          <Button asChild variant="outline" size="sm">
            <Link href={`/app/en-vivo/${exam.latest_closed.id}`}>{copy.seeRanking}</Link>
          </Button>
        </div>
      )}
      <div className="space-y-2">
        <h3 className="text-sm font-semibold">{copy.history}</h3>
        {exam.history.length === 0 ? (
          <p className="text-muted-foreground text-sm">{copy.historyEmpty}</p>
        ) : (
          <ul className="divide-border divide-y rounded-xl border">
            {exam.history.map((item) => (
              <li key={item.id}>
                <Link
                  href={`/app/en-vivo/${item.id}`}
                  className="hover:bg-surface flex flex-wrap items-center justify-between gap-2 px-4 py-3 text-sm"
                >
                  <span className="font-medium">
                    {localized(locale, item.title, item.title_ca)}
                  </span>
                  <span className="tabular-nums">
                    {formatLiveNumber(locale, item.mark)} /{" "}
                    {formatLiveNumber(locale, item.max_mark)}
                  </span>
                  <span className="text-muted-foreground">
                    {copy.place(item.place, item.participants)}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
        {exam.hidden_history > 0 && (
          <p className="text-muted-foreground text-sm">{copy.hidden(exam.hidden_history)}</p>
        )}
      </div>
    </Card>
  );
}
