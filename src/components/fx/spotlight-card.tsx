"use client";

import { useRef, type ReactNode } from "react";
import { cn } from "@/lib/utils";

/**
 * Tarjeta con un foco turquesa que sigue al puntero (inspirado en «Spotlight Card» de React Bits).
 * Solo CSS + una variable por movimiento: sin librerías. Con teclado se ilumina al enfocar.
 * Con «reducir movimiento» el foco queda fijo en el centro y sin transición.
 */
export function SpotlightCard({
  children,
  className,
}: {
  children: ReactNode;
  className?: string;
}) {
  const ref = useRef<HTMLDivElement>(null);
  return (
    <div
      ref={ref}
      onPointerMove={(e) => {
        const el = ref.current;
        if (!el || e.pointerType === "touch") return;
        const r = el.getBoundingClientRect();
        el.style.setProperty("--spot-x", `${e.clientX - r.left}px`);
        el.style.setProperty("--spot-y", `${e.clientY - r.top}px`);
      }}
      className={cn(
        "fx-spotlight group/spot relative isolate h-full overflow-hidden rounded-2xl",
        className,
      )}
    >
      {children}
      <span aria-hidden className="fx-spotlight-glow" />
    </div>
  );
}
