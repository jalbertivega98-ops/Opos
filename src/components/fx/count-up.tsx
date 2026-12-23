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
  locale = "es",
  className,
}: {
  to: number;
  from?: number;
  decimals?: number;
  duration?: number;
  suffix?: string;
  locale?: string;
  className?: string;
}) {
  const ref = useRef<HTMLSpanElement>(null);
  const textRef = useRef<HTMLSpanElement>(null);
  const fmt = (n: number) =>
    n.toLocaleString(locale, { minimumFractionDigits: decimals, maximumFractionDigits: decimals });

  useEffect(() => {
    const el = ref.current;
    const text = textRef.current;
    if (!el || !text || typeof IntersectionObserver === "undefined") return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    // Se escribe directamente en el DOM: sin re-renderizar React en cada fotograma.
    const show = (n: number) => {
      text.textContent = `${n.toLocaleString(locale, { minimumFractionDigits: decimals, maximumFractionDigits: decimals })}${suffix}`;
    };
    let raf = 0;
    let timer = 0;
    const io = new IntersectionObserver((entries) => {
      if (!entries.some((e) => e.isIntersecting)) return;
      io.disconnect();
      // En una pestaña de fondo no hay fotogramas: se deja la cifra final.
      if (document.hidden) return;
      // Se arma justo al empezar: si el observador nunca avisa, se queda la cifra final.
      show(from);
      // Red de seguridad por si el navegador frena los fotogramas a medias.
      timer = window.setTimeout(() => show(to), duration + 400);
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
      window.clearTimeout(timer);
      show(to);
    };
  }, [to, from, duration, decimals, suffix, locale]);

  return (
    <span ref={ref} className={className} aria-label={`${fmt(to)}${suffix}`}>
      <span ref={textRef} aria-hidden>
        {fmt(to)}
        {suffix}
      </span>
    </span>
  );
}
