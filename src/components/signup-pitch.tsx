"use client";

import { useTranslations } from "next-intl";
import {
  ArrowRight,
  BrainCircuit,
  CalendarCheck,
  ClipboardList,
  History,
  RotateCcw,
  Timer,
} from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { GoogleSignIn } from "@/components/auth-forms";
import { cn } from "@/lib/utils";

const ITEMS = [
  { key: "plan", icon: CalendarCheck },
  { key: "topics", icon: ClipboardList },
  { key: "mock", icon: Timer },
  { key: "psycho", icon: BrainCircuit },
] as const;

/** Lo que gana quien llega por un psicotécnico de prueba (ADR-079). */
const PSYCHO_ITEMS = [
  { key: "progress", icon: History },
  { key: "review", icon: RotateCcw },
  { key: "plan", icon: CalendarCheck },
  { key: "topics", icon: ClipboardList },
] as const;

/**
 * Qué se gana con la cuenta gratis, al acabar una prueba sin registro (ADR-073).
 * En el embudo, 12 personas terminaron el test gratis y ninguna pulsó «Crear
 * cuenta»: el botón solo no explicaba para qué. Lo que se lista es el plan
 * gratuito real (ADR-035, ADR-048, ADR-067); no promete guardar el resultado
 * anónimo, que nunca se asocia a la cuenta (ADR-041).
 */
export function SignupPitch({
  href,
  onClick,
  testId,
  compact = false,
  prominent = false,
  variant = "exam",
  tone = "default",
  googleNext,
  className,
}: {
  href: string;
  onClick?: () => void;
  testId: string;
  /** Solo el botón y la nota, para repetirlo al final de la página. */
  compact?: boolean;
  /** Botón a todo el ancho y más grande: el final del test gratis (ADR-117). */
  prominent?: boolean;
  /** «psycho»: textos para quien viene de un psicotécnico de prueba (ADR-079). */
  variant?: "exam" | "psycho";
  /** Título según la nota del test gratis (ADR-137): «high» ≥ 8, «low» < 5. */
  tone?: "default" | "high" | "low";
  /**
   * Destino tras «Continuar con Google» en el mismo cuadro, sin pasar por /registro
   * (ADR-137). Sin valor, no se enseña (p. ej. si Google no está activado).
   */
  googleNext?: string;
  className?: string;
}) {
  const t = useTranslations("signupPitch");
  const psycho = variant === "psycho";
  const items = psycho ? PSYCHO_ITEMS : ITEMS;
  const button = (
    <div className="space-y-2">
      <Button
        asChild
        variant="accent"
        size="lg"
        className={cn("w-full sm:w-auto", prominent && "min-h-14 text-lg sm:w-full")}
      >
        <Link href={href} onClick={onClick} data-testid={testId}>
          {t("cta")}
          <ArrowRight aria-hidden />
        </Link>
      </Button>
      <p className="text-muted-foreground text-sm">{t("note")}</p>
      {googleNext && (
        <GoogleSignIn
          next={googleNext}
          separator={false}
          inAppHint={false}
          onSubmit={onClick}
          className={cn("pt-1", !prominent && "sm:max-w-sm")}
        />
      )}
    </div>
  );
  if (compact) {
    return (
      <div className={cn("border-accent/40 bg-accent-soft rounded-xl border p-4", className)}>
        <p className="mb-3 font-semibold">{t(psycho ? "psychoCompactTitle" : "compactTitle")}</p>
        {button}
      </div>
    );
  }
  return (
    <div
      className={cn(
        "border-accent/40 bg-accent-soft space-y-4 rounded-xl border-2 p-4 sm:p-5",
        className,
      )}
      data-testid="signup-pitch"
    >
      <p className="text-lg font-bold">
        {t(
          psycho
            ? "psychoTitle"
            : tone === "high"
              ? "titleHigh"
              : tone === "low"
                ? "titleLow"
                : "title",
        )}
      </p>
      <ul className="space-y-2">
        {items.map(({ key, icon: Icon }) => (
          <li key={key} className="flex items-start gap-2">
            <Icon className="text-accent mt-0.5 size-5 shrink-0" aria-hidden />
            <span>{t(psycho ? `psychoItems.${key}` : `items.${key}`)}</span>
          </li>
        ))}
      </ul>
      {button}
    </div>
  );
}
