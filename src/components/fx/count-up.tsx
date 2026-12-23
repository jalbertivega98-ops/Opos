"use client";

import { useEffect, useRef } from "react";

/**
 * Número que sube hasta su valor al entrar en pantalla (inspirado en «Count Up» de React Bits).
 * El HTML del servidor ya trae la cifra final (SEO y lectores de pantalla); la animación
 * solo se arma en cliente y nunca con «reducir movimiento».
 */
export function CountUp({
  to,
  from = 0,
  decimals = 0,
  duration = 1200,
  suffix = "",
  className,
}: {
  to: number;
  from?: number;
  decimals?: number;
  duration?: number;
  suffix?: string;
  className?: string;
}) {
  const ref = useRef<HTMLSpanElement>(null);
  const textRef = useRef<HTMLSpanElement>(null);
  const fmt = (n: number) =>
    n.toLocaleString("es-ES", { minimumFractionDigits: decimals, maximumFractionDigits: decimals });

  useEffect(() => {
    const el = ref.current;
    const text = textRef.current;
    if (!el || !text || typeof IntersectionObserver === "undefined") return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    // Se escribe directamente en el DOM: sin re-renderizar React en cada fotograma.
    const show = (n: number) => {
      text.textContent = `${n.toLocaleString("es-ES", { minimumFractionDigits: decimals, maximumFractionDigits: decimals })}${suffix}`;
    };
    show(from);
    let raf = 0;
    const io = new IntersectionObserver((entries) => {
      if (!entries.some((e) => e.isIntersecting)) return;
      io.disconnect();
      const start = performance.now();
      const tick = (now: number) => {
        const p = Math.min(1, (now - start) / duration);
        const eased = 1 - Math.pow(1 - p, 3);
        show(from + (to - from) * eased);
        if (p < 1) raf = requestAnimationFrame(tick);
      };
      raf = requestAnimationFrame(tick);
    });
    io.observe(el);
    return () => {
      io.disconnect();
      cancelAnimationFrame(raf);
    };
  }, [to, from, duration, decimals, suffix]);

  return (
    <span ref={ref} className={className} aria-label={`${fmt(to)}${suffix}`}>
      <span ref={textRef} aria-hidden>
        {fmt(to)}
        {suffix}
      </span>
    </span>
  );
}
