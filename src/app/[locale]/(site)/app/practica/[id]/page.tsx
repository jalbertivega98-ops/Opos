import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { z } from "zod";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { CountUp } from "@/components/fx/count-up";
import { PsychoTrainer } from "@/components/psycho/trainer";
import { PracticeReview } from "@/components/psycho/review";
import { QuestionPlayer } from "@/components/questions/player";
import { QuestionReview, type AnsweredQuestion } from "@/components/questions/review";
import type { PresentedQuestion } from "@/lib/learning/questions/schema";
import { requireUser } from "@/lib/auth/session";
import { getPracticeSession } from "@/lib/learning/practice/queries";
import { getSessionTopic } from "@/lib/learning/notes-queries";
import { TOPIC_DONE } from "@/lib/learning/plan";
import { localized } from "@/lib/catalog/queries";
import { TopicTestButton } from "@/components/plan/topic-test-button";
import { duration, pct, secondsOf } from "@/lib/learning/practice/format";
import { PremiumNudge } from "@/components/store/premium-nudge";
import { getFreeStatus } from "@/lib/store/free-status-queries";
import { getPrimaryExamSlug } from "@/lib/learning/plan-queries";
import type { NudgeReason } from "@/lib/store/free-status";
import type { PublicPsychoItem, PsychoType, Difficulty } from "@/lib/learning/psycho/types";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/practica/[id]">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "practice" });
  return { title: t("title"), robots: { index: false } };
}

export default async function PracticeSessionPage({
  params,
}: PageProps<"/[locale]/app/practica/[id]">) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  await requireUser(locale, `/app/practica/${id}`);
  if (!z.uuid().safeParse(id).success) notFound();
  const data = await getPracticeSession(id);
  if (!data) notFound(); // RLS: una sesión ajena es indistinguible de una inexistente
  const { session, items } = data;
  const t = await getTranslations("practice");

  const isQuestions = session.item_type === "question";

  if (session.status === "active" && isQuestions) {
    return (
      <div className="mx-auto max-w-2xl space-y-4">
        <h1 className="text-2xl font-bold">{t(`modes.${session.mode}`)}</h1>
        <QuestionPlayer
          key={session.answered_count}
          items={items.map((it) => it.presented as unknown as PresentedQuestion)}
          sessionId={session.id}
          startAt={session.answered_count}
        />
      </div>
    );
  }

  if (session.status === "active") {
    const pub: PublicPsychoItem[] = items.map((it) => ({
      type: it.item_type as PsychoType,
      seed: Number(it.seed),
      difficulty: it.difficulty as Difficulty,
      version: 0,
      presentation: it.presented.presentation,
      options: it.presented.options,
    }));
    return (
      <div className="mx-auto max-w-2xl space-y-4">
        <h1 className="text-2xl font-bold">{t(`modes.${session.mode}`)}</h1>
        <PsychoTrainer
          key={session.answered_count}
          items={pub}
          mode={{ kind: "session", sessionId: session.id, startAt: session.answered_count }}
        />
      </div>
    );
  }

  const answered = items.filter((i) => i.is_correct !== null);
  // en blanco: respondida (corregida) sin elegir opción; no cuenta como fallo
  const blank = answered.filter((i) => i.chosen_index === null).length;
  const wrong = answered.length - session.correct_count - blank;
  // Test de un tema: progreso hacia «dominado» y otras 10 preguntas (ADR-046)
  const topic = isQuestions ? await getSessionTopic(session.id) : null;
  const topicPct =
    topic && topic.answered > 0 ? Math.round((topic.correct / topic.answered) * 100) : 0;
  const mastered =
    !!topic && topic.answered >= TOPIC_DONE.answered && topicPct >= TOPIC_DONE.accuracy * 100;
  // Se le acaba lo gratis: tema gratis visto entero o psicotécnicos gratis gastados (ADR-139)
  const examSlug = await getPrimaryExamSlug();
  const free = examSlug ? await getFreeStatus(examSlug) : null;
  const nudge: NudgeReason | null =
    !free || free.status.premium
      ? null
      : topic
        ? free.status.doneTopics.includes(topic.slug)
          ? "topic"
          : null
        : !isQuestions && free.status.psycho?.left === 0
          ? "psycho"
          : null;
  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <Card className="space-y-3 text-center" data-testid="practice-summary">
        <h1 className="text-2xl font-bold">{t("summaryTitle")}</h1>
        <p className="font-display text-accent text-5xl font-extrabold tabular-nums">
          <CountUp
            to={pct(session.correct_count, session.item_count)}
            suffix=" %"
            locale={locale}
          />
        </p>
        <p className="text-lg">
          {t("summary", {
            correct: session.correct_count,
            total: session.item_count,
            pct: pct(session.correct_count, session.item_count),
            time: duration(session.total_time_ms),
          })}
        </p>
        {blank > 0 && (
          <p data-testid="practice-breakdown">
            {t("breakdown", { correct: session.correct_count, wrong, blank })}
          </p>
        )}
        {session.answered_count > 0 && (
          <p className="text-muted-foreground text-sm">
            {t("avgTime", { seconds: secondsOf(session.total_time_ms / session.answered_count) })}
          </p>
        )}
        {topic && (
          <div className="bg-surface space-y-1 rounded-lg p-3 text-sm" data-testid="topic-progress">
            <p className="font-medium">{localized(locale, topic.title, topic.titleCa)}</p>
            <p>
              {t("topicProgress", {
                answered: topic.answered,
                pct: topicPct,
                published: topic.published,
              })}
            </p>
            <p className={mastered ? "text-success font-semibold" : "text-muted-foreground"}>
              {mastered
                ? t("topicMastered")
                : t("topicGoal", {
                    answered: TOPIC_DONE.answered,
                    pct: TOPIC_DONE.accuracy * 100,
                  })}
            </p>
          </div>
        )}
        <div className="flex flex-wrap justify-center gap-3 pt-2">
          {topic ? (
            <>
              <TopicTestButton topic={topic.slug} size="md">
                {t("topicMore")}
              </TopicTestButton>
              <Button asChild variant="outline">
                <Link href={`/app/temario/${topic.slug}`}>{t("topicStudy")}</Link>
              </Button>
            </>
          ) : (
            <Button asChild variant="accent">
              <Link href={isQuestions ? "/app/temario" : "/app/practica"}>{t("again")}</Link>
            </Button>
          )}
          <Button asChild variant="outline">
            <Link href="/app/progreso">{t("toProgress")}</Link>
          </Button>
        </div>
      </Card>
      {nudge && free && examSlug && (
        <PremiumNudge
          reason={free.status.allDone ? "all" : nudge}
          status={free.status}
          offer={free.offer}
          examSlug={examSlug}
          locale={locale}
          back={`/app/practica/${session.id}`}
        />
      )}
      <section aria-labelledby="items-title">
        <h2 id="items-title" className="text-lg font-semibold">
          {t("itemsTitle")}
        </h2>
        {isQuestions ? (
          <QuestionReview items={answered as unknown as AnsweredQuestion[]} />
        ) : (
          <PracticeReview items={answered} />
        )}
      </section>
    </div>
  );
}
