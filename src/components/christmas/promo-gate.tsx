"use client";

import { useEffect, useState, useSyncExternalStore, type ReactNode } from "react";
import { FIRST_MONTH_ENDS_AT } from "@/lib/billing/core";

/**
 * Oculta la promo de Navidad cuando termina (ADR-094). Las páginas se sirven en
 * caché hasta 10 minutos, así que la fecha se comprueba también en el navegador.
 */
const noopSubscribe = () => () => {};

export function PromoGate({ children }: { children: ReactNode }) {
  const over = useSyncExternalStore(
    noopSubscribe,
    () => !!FIRST_MONTH_ENDS_AT && Date.now() > Date.parse(FIRST_MONTH_ENDS_AT),
    () => false,
  );
  return over ? null : <>{children}</>;
}

/** Cuenta atrás hasta el final de la promo: «3 d 04 h 12 min». */
export function PromoCountdown({ labels }: { labels: { d: string; h: string; m: string } }) {
  const [left, setLeft] = useState<number | null>(null);
  useEffect(() => {
    if (!FIRST_MONTH_ENDS_AT) return;
    const end = Date.parse(FIRST_MONTH_ENDS_AT);
    const tick = () => setLeft(Math.max(0, end - Date.now()));
    tick();
    const id = setInterval(tick, 30_000);
    return () => clearInterval(id);
  }, []);
  if (left === null) return <span className="tabular-nums">··</span>;
  const mins = Math.floor(left / 60_000);
  const parts = [
    [Math.floor(mins / 1440), labels.d],
    [Math.floor((mins % 1440) / 60), labels.h],
    [mins % 60, labels.m],
  ] as const;
  return (
    <span className="inline-flex gap-1.5 tabular-nums" data-testid="promo-countdown">
      {parts.map(([n, l]) => (
        <span
          key={l}
          className="rounded-md bg-white/10 px-2 py-1 font-mono text-base font-bold sm:text-lg"
        >
          {String(n).padStart(2, "0")}
          <span className="ml-0.5 text-xs font-medium opacity-80">{l}</span>
        </span>
      ))}
    </span>
  );
}
