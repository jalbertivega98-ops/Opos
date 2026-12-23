import { Radio } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Link } from "@/i18n/navigation";
import { liveCopy } from "@/lib/live-mock/copy";
import type { LiveMockPromo } from "@/lib/live-mock/promo";
import { cn } from "@/lib/utils";

const TZ = "Europe/Madrid";

function when(iso: string, locale: string) {
  return new Intl.DateTimeFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    weekday: "long",
    day: "numeric",
    month: "long",
    hour: "2-digit",
    minute: "2-digit",
    timeZone: TZ,
  }).format(new Date(iso));
}

/**
 * Aviso destacado de un simulacro en vivo abierto o próximo (ADR-110).
 * `guest`: visitante sin cuenta en la ficha pública; el botón lleva al registro.
 */
export function LiveMockPromoCard({
  promo,
  locale,
  guest = false,
  className,
}: {
  promo: LiveMockPromo;
  locale: string;
  guest?: boolean;
  className?: string;
}) {
  const copy = liveCopy(locale);
  const exam = locale === "ca" && promo.examNameCa ? promo.examNameCa : promo.examName;
  const live = promo.phase === "open";
  const target = `/app/en-vivo/${promo.editionId}`;
  // El registro solo acepta la oposición: tras el onboarding, el panel muestra este aviso.
  const href = guest ? `/registro?exam=${promo.examSlug}` : target;
  return (
    <section
      aria-labelledby={`live-promo-${promo.editionId}`}
      className={cn(
        "bg-ink text-ink-foreground border-accent/40 rounded-3xl border p-5 sm:p-6",
        className,
      )}
      data-testid="live-mock-promo"
    >
      <div className="flex flex-wrap items-center gap-2 text-xs font-bold tracking-wide uppercase">
        <span
          className={cn(
            "inline-flex items-center gap-1.5 rounded-full px-2.5 py-1",
            live ? "bg-red-600 text-white" : "bg-accent text-accent-foreground",
          )}
        >
          <Radio className={cn("size-3.5", live && "animate-pulse")} aria-hidden />
          {live ? copy.promoLive : copy.promoSoon}
        </span>
        {promo.free !== false && (
          <span className="bg-accent-soft text-accent rounded-full px-2.5 py-1">
            {copy.promoFree}
          </span>
        )}
      </div>
      <h2 id={`live-promo-${promo.editionId}`} className="mt-3 text-xl font-extrabold sm:text-2xl">
        {copy.promoTitle(exam)}
      </h2>
      <p className="text-ink-muted mt-1 text-sm">{copy.promoBody}</p>
      <div className="mt-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <p className="text-sm font-medium">
          {live
            ? copy.promoClosesAt(when(promo.closesAt, locale))
            : copy.promoOpensAt(when(promo.opensAt, locale))}
          <span className="text-ink-muted">
            {" "}
            · {copy.promoFormat(promo.questions, promo.minutes)}
          </span>
        </p>
        <Button asChild variant="accent">
          <Link href={href}>{guest ? copy.promoCtaGuest : copy.promoCta}</Link>
        </Button>
      </div>
    </section>
  );
}
