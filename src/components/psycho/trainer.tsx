"use client";

import { useEffect, useRef, useState, useTransition } from "react";
import { useLocale, useTranslations } from "next-intl";
import { Check, Loader2, Minus, Timer, X } from "lucide-react";
import { Link, useRouter } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { SignupPitch } from "@/components/signup-pitch";
import { ShareButtons } from "@/components/share/share-buttons";
import { Alert } from "@/components/ui/form";
import { cn } from "@/lib/utils";
import { onboardingPath, signUpPath } from "@/lib/paths";
import { useQuestionShortcuts } from "@/components/questions/use-question-shortcuts";
import {
  answerPracticeAction,
  checkDemoAnswer,
  trackPsychoDemoStepAction,
  type AnswerResult,
} from "@/lib/learning/practice/actions";
import { psychoTrainerCopy } from "@/lib/learning/psycho/trainer-copy";
import type { Explanation, PublicPsychoItem } from "@/lib/learning/psycho/types";
import { PsychoStem, useExplain } from "./stem";
import { useAuth } from "@/components/auth/use-auth";
import { Token, useTokenText } from "./token";

const LETTERS = "ABCDEF";

type Result = { correct: boolean; answerIndex: number; explanation: Explanation };

/** Ejercicio (desde 0) a partir del cual sale la invitación a mitad de la prueba. */
const NUDGE_FROM = 3;

type Mode = { kind: "demo" } | { kind: "session"; sessionId: string; startAt: number };

/**
 * Entrenador de psicotécnicos. En modo `demo` corrige sin guardar nada
 * (anónimo); en modo `session` corrige y guarda en la sesión del alumno.
 */
export function PsychoTrainer({
  items,
  mode,
  google = false,
}: {
  items: PublicPsychoItem[];
  mode: Mode;
  /** «Continuar con Google» en el cuadro final de la prueba, sin pasar por /registro (ADR-137). */
  google?: boolean;
}) {
  const t = useTranslations("psycho");
  const copy = psychoTrainerCopy(useLocale());
  // Solo cambia el botón final (practicar o crear cuenta); se mira en el navegador.
  const signedIn = useAuth().status === "user";
  const explain = useExplain();
  const text = useTokenText();
  const router = useRouter();
  const first = mode.kind === "session" ? mode.startAt : 0;
  const [index, setIndex] = useState(first);
  const [choice, setChoice] = useState<number | null>(null);
  const [result, setResult] = useState<Result | null>(null);
  const [score, setScore] = useState(0);
  const [blanks, setBlanks] = useState(0);
  const [done, setDone] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, start] = useTransition();
  const [seconds, setSeconds] = useState(0);
  const startedAt = useRef<number>(0);
  const headingRef = useRef<HTMLHeadingElement>(null);
  const cardRef = useRef<HTMLDivElement>(null);
  // Embudo (ADR-070): el psicotécnico de prueba cuenta una sola vez al empezar.
  const tracked = useRef(false);

  useEffect(() => {
    startedAt.current = Date.now();
    const id = setInterval(() => {
      if (!done) setSeconds(Math.floor((Date.now() - startedAt.current) / 1000));
    }, 1000);
    return () => clearInterval(id);
  }, [done]);

  const item = items[index];
  // Registro con el psicotécnico elegido: al acabar, la cuenta sigue con este tipo (ADR-079).
  const signupHref = signUpPath(undefined, items[0].type);
  const trackSignup = () =>
    trackPsychoDemoStepAction({ type: items[0].type, step: "signup" }).catch(() => {});
  // A mitad de la prueba (desde el 4.º ejercicio) se recuerda qué se gana con la cuenta.
  const showNudge = mode.kind === "demo" && !signedIn && index >= NUDGE_FROM;

  /** `null` deja el ejercicio en blanco: no suma acierto y enseña la solución. */
  function answer(i: number | null) {
    if (result || pending) return;
    setChoice(i);
    setError(null);
    start(async () => {
      let r: AnswerResult | Awaited<ReturnType<typeof checkDemoAnswer>>;
      if (mode.kind === "session") {
        r = await answerPracticeAction({ sessionId: mode.sessionId, position: index, choice: i });
      } else {
        if (!tracked.current) {
          tracked.current = true;
          trackPsychoDemoStepAction({ type: item.type, step: "start" }).catch(() => {});
        }
        r = await checkDemoAnswer({
          type: item.type,
          seed: item.seed,
          difficulty: item.difficulty,
          choice: i,
        });
      }
      if (!r.ok) {
        setChoice(null);
        setError("error" in r ? r.error : "invalid");
        return;
      }
      setResult(r);
      if (r.correct) setScore((s) => s + 1);
      if (i === null) setBlanks((b) => b + 1);
    });
  }

  function next() {
    if (index + 1 >= items.length) {
      if (mode.kind === "session") {
        router.refresh(); // el servidor muestra el resumen guardado
      } else {
        setDone(true);
      }
      return;
    }
    setIndex(index + 1);
    setChoice(null);
    setResult(null);
    // La pregunta nueva, entera desde arriba (en el móvil la explicación anterior tapaba el enunciado).
    requestAnimationFrame(() => {
      cardRef.current?.scrollIntoView({ block: "start" });
      headingRef.current?.focus({ preventScroll: true });
    });
  }

  // Enter sobre el botón «Siguiente» (autoFocus) lo activa el navegador; el atajo
  // ignora Enter en BUTTON para no saltar dos ejercicios (igual que SamplePlayer).
  useQuestionShortcuts(
    item.options.length,
    {
      onSelect: !done && !result && !pending ? (i) => answer(i) : undefined,
      onNext: !done && result ? next : undefined,
      onAdvance: !done && result ? next : undefined,
    },
    !done,
  );

  if (done && mode.kind === "demo") {
    return (
      <Card className="space-y-4 text-center" data-testid="series-result">
        <h2 className="text-2xl font-bold">{t("resultTitle")}</h2>
        <p className="text-lg">{t("result", { correct: score, total: items.length, seconds })}</p>
        {blanks > 0 && (
          <p className="text-muted-foreground" data-testid="series-blank">
            {t("resultBlank", { blank: blanks })}
          </p>
        )}
        <p className="text-muted-foreground text-sm">{t("demoNotSaved")}</p>
        <div className="flex justify-center">
          <ShareButtons
            text={t("shareText", { correct: score, total: items.length, seconds })}
            campaign="psicotecnicos"
            testId="psycho-share"
          />
        </div>
        <div className="flex flex-wrap justify-center gap-3">
          <Button variant="outline" onClick={() => router.refresh()}>
            {t("again")}
          </Button>
          {signedIn && (
            <Button asChild variant="accent">
              <Link href="/app/practica">{t("ctaPractice")}</Link>
            </Button>
          )}
        </div>
        {!signedIn && (
          <SignupPitch
            className="text-left"
            href={signupHref}
            onClick={trackSignup}
            testId="psycho-register"
            variant="psycho"
            googleNext={google ? onboardingPath(undefined, items[0].type) : undefined}
          />
        )}
      </Card>
    );
  }

  const isVisual = item.options.some((o) => o.startsWith("g:") || o.startsWith("p:"));

  return (
    <div ref={cardRef} className="scroll-mt-20 space-y-4">
      <Card className="space-y-6">
        <div className="text-muted-foreground flex flex-wrap items-center justify-between gap-2 text-sm">
          <h2 ref={headingRef} tabIndex={-1} className="text-foreground font-semibold outline-none">
            {t("question", { n: index + 1, total: items.length })}
          </h2>
          <span>{t("difficulty", { level: item.difficulty })}</span>
          <span className="inline-flex items-center gap-1" aria-live="off">
            <Timer className="size-4" aria-hidden /> {t("time", { seconds })}
          </span>
        </div>
        <div
          className="bg-surface h-2 overflow-hidden rounded-full"
          role="progressbar"
          aria-label={t("progress")}
          aria-valuemin={0}
          aria-valuemax={items.length}
          aria-valuenow={index}
        >
          <div
            className="bg-accent h-2 transition-all"
            style={{ width: `${(index / items.length) * 100}%` }}
          />
        </div>

        <PsychoStem type={item.type} presentation={item.presentation} reveal={!!result} />

        <div
          className={cn("grid gap-3", isVisual ? "grid-cols-2 sm:grid-cols-4" : "grid-cols-2")}
          role="group"
          aria-label={t("options")}
        >
          {item.options.map((opt, i) => {
            const isAnswer = result?.answerIndex === i;
            const isWrongChoice = result && choice === i && !result.correct;
            const isChecking = pending && choice === i;
            return (
              <button
                key={i}
                type="button"
                onClick={() => answer(i)}
                disabled={!!result || pending}
                aria-pressed={choice === i}
                aria-keyshortcuts={`${i + 1} ${LETTERS[i]}`}
                aria-label={text(opt)}
                data-testid="psycho-option"
                className={cn(
                  "border-border hover:border-accent relative flex min-h-14 items-center justify-center gap-2 rounded-xl border px-2 py-2 text-lg font-semibold transition-colors disabled:cursor-default",
                  isChecking && "border-accent bg-accent-soft",
                  isAnswer && "border-success bg-accent-soft",
                  isWrongChoice && "border-danger bg-danger-soft",
                )}
              >
                <span
                  aria-hidden
                  className="text-muted-foreground absolute top-1 left-1.5 text-[10px] leading-none font-semibold sm:text-xs"
                >
                  {LETTERS[i]}
                </span>
                {isAnswer && <Check className="text-success size-5 shrink-0" aria-hidden />}
                {isWrongChoice && <X className="text-danger size-5 shrink-0" aria-hidden />}
                <Token value={opt} />
                {isChecking && (
                  <Loader2 className="text-accent size-5 shrink-0 animate-spin" aria-hidden />
                )}
              </button>
            );
          })}
        </div>

        {!result && (
          <Button
            variant="outline"
            size="sm"
            onClick={() => answer(null)}
            disabled={pending}
            data-testid="psycho-skip"
          >
            <Minus aria-hidden /> {t("skip")}
          </Button>
        )}

        {pending && (
          <p className="sr-only" role="status">
            {copy.checking}
          </p>
        )}

        {error && (
          <Alert tone="error">
            {t.has(`errors.${error}`) ? t(`errors.${error}`) : t("errors.invalid")}
          </Alert>
        )}
        {result && (
          <div className="space-y-4" aria-live="polite">
            <Alert tone={result.correct ? "success" : choice === null ? "info" : "error"}>
              <p className="font-semibold">
                {result.correct
                  ? t("correct")
                  : choice === null
                    ? t("blankResult", { answer: text(item.options[result.answerIndex]) })
                    : t("wrong", { answer: text(item.options[result.answerIndex]) })}
              </p>
              <p className="mt-1">{explain(result.explanation)}</p>
            </Alert>
            <Button onClick={next} autoFocus>
              {index + 1 >= items.length ? t("finish") : t("next")}
            </Button>
          </div>
        )}
      </Card>
      {showNudge && (
        <div
          className="border-accent/40 bg-accent-soft flex flex-wrap items-center justify-between gap-3 rounded-xl border p-3 text-sm"
          data-testid="psycho-nudge"
        >
          <p className="min-w-0 flex-1">{t("nudge")}</p>
          <Button asChild variant="accent" size="sm">
            <Link href={signupHref} onClick={trackSignup} data-testid="psycho-nudge-register">
              {t("nudgeCta")}
            </Link>
          </Button>
        </div>
      )}
    </div>
  );
}
