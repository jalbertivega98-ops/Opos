"use client";

import { useState, type ReactNode } from "react";
import { Pause, Play } from "lucide-react";

/** Veces que se repite el mensaje en cada mitad de la cinta (cubre pantallas de 1600 px). */
const COPIES = 3;

/**
 * Cinta que desplaza el mensaje de derecha a izquierda sin cortes (ADR-118).
 * Solo la primera copia es accesible; las demás son decorativas (`inert`).
 * Se para al pasar el ratón, al enfocar un enlace o con el botón (WCAG 2.2.2),
 * y queda fija si el sistema pide reducir el movimiento.
 */
export function PromoMarquee({
  children,
  labels,
}: {
  children: ReactNode;
  labels: { pause: string; play: string };
}) {
  const [paused, setPaused] = useState(false);
  const items = Array.from({ length: COPIES * 2 }, (_, i) => (
    <div
      key={i}
      className="promo-marquee-item flex shrink-0 items-center gap-x-2 pr-12 sm:gap-x-3 sm:pr-20"
      aria-hidden={i > 0 || undefined}
      inert={i > 0}
    >
      {children}
    </div>
  ));
  return (
    <div className="promo-marquee flex items-center" data-paused={paused || undefined}>
      <div className="promo-marquee-viewport min-w-0 flex-1 overflow-hidden">
        <div className="promo-marquee-track flex w-max items-center">{items}</div>
      </div>
      <button
        type="button"
        onClick={() => setPaused((p) => !p)}
        className="promo-marquee-toggle mr-2 ml-1 grid size-7 shrink-0 place-items-center rounded-full text-white/80 hover:bg-white/10 hover:text-white focus-visible:outline-2 focus-visible:outline-[#ffd166]"
        aria-label={paused ? labels.play : labels.pause}
        aria-pressed={paused}
        data-testid="promo-marquee-toggle"
      >
        {paused ? (
          <Play className="size-3.5" aria-hidden />
        ) : (
          <Pause className="size-3.5" aria-hidden />
        )}
      </button>
    </div>
  );
}
