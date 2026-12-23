"use client";

import { useEffect, useRef } from "react";

const COLORS = ["#2dd4bf", "#5eead4", "#fbbf24", "#ffffff", "#99f6e4"];

/**
 * Celebración sobria al aprobar: una sola ráfaga de confeti de ~1,5 s en un canvas
 * que no captura clics (inspirado en las microinteracciones de React Bits). Sin librerías.
 * No se dispara con «reducir movimiento». Con `onceKey` sale solo la primera vez en este navegador
 * (volver a abrir el mismo resultado no la repite).
 */
export function Celebration({ active, onceKey }: { active: boolean; onceKey?: string }) {
  const ref = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    const canvas = ref.current;
    if (!active || !canvas) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const storageKey = onceKey ? `celebrated:${onceKey}` : null;
    try {
      if (storageKey && localStorage.getItem(storageKey)) return;
    } catch {
      // almacenamiento bloqueado: se celebra igual
    }
    const ctx = canvas.getContext("2d");
    if (!ctx) return;
    const dpr = Math.min(2, window.devicePixelRatio || 1);
    const { width, height } = canvas.getBoundingClientRect();
    canvas.width = width * dpr;
    canvas.height = height * dpr;
    ctx.scale(dpr, dpr);

    const parts = Array.from({ length: 90 }, () => {
      const angle = -Math.PI / 2 + (Math.random() - 0.5) * Math.PI * 0.9;
      const speed = 6 + Math.random() * 7;
      return {
        x: width / 2,
        y: height * 0.45,
        vx: Math.cos(angle) * speed,
        vy: Math.sin(angle) * speed,
        w: 5 + Math.random() * 5,
        h: 3 + Math.random() * 4,
        rot: Math.random() * Math.PI,
        vr: (Math.random() - 0.5) * 0.3,
        color: COLORS[Math.floor(Math.random() * COLORS.length)],
      };
    });

    let start = 0;
    let raf = 0;
    // Espera a que se vea: si el resultado queda fuera de pantalla, no se pierde la ráfaga.
    const io = new IntersectionObserver(
      (entries) => {
        if (!entries.some((e) => e.isIntersecting)) return;
        io.disconnect();
        start = performance.now();
        raf = requestAnimationFrame(frame);
      },
      { threshold: 0.2 },
    );
    const frame = (now: number) => {
      const t = (now - start) / 1600;
      ctx.clearRect(0, 0, width, height);
      for (const p of parts) {
        p.vy += 0.28;
        p.vx *= 0.985;
        p.x += p.vx;
        p.y += p.vy;
        p.rot += p.vr;
        ctx.save();
        ctx.globalAlpha = Math.max(0, 1 - t * t);
        ctx.translate(p.x, p.y);
        ctx.rotate(p.rot);
        ctx.fillStyle = p.color;
        ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
        ctx.restore();
      }
      if (t < 1) raf = requestAnimationFrame(frame);
      else ctx.clearRect(0, 0, width, height);
    };
    io.observe(canvas);
    return () => {
      io.disconnect();
      cancelAnimationFrame(raf);
    };
  }, [active, onceKey]);

  return (
    <canvas ref={ref} aria-hidden className="pointer-events-none absolute inset-0 h-full w-full" />
  );
}
