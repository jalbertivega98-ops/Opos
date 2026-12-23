"use client";

import { useEffect, useState, type HTMLAttributes } from "react";
import { cn } from "@/lib/utils";

/**
 * Muestra su contenido (p. ej. una barra fija) solo cuando el usuario ha bajado más
 * de `offset` píxeles, para que no compita con la acción principal de la primera pantalla.
 */
export function ShowAfterScroll({
  offset = 600,
  className,
  children,
  ...rest
}: HTMLAttributes<HTMLDivElement> & { offset?: number }) {
  const [shown, setShown] = useState(false);
  useEffect(() => {
    const update = () => setShown(window.scrollY > offset);
    update();
    window.addEventListener("scroll", update, { passive: true });
    return () => window.removeEventListener("scroll", update);
  }, [offset]);
  return (
    <div
      {...rest}
      className={cn(
        "transition-[translate,opacity] duration-200 ease-out motion-reduce:transition-none",
        shown ? "translate-y-0 opacity-100" : "pointer-events-none translate-y-full opacity-0",
        className,
      )}
      aria-hidden={!shown}
      inert={!shown}
    >
      {children}
    </div>
  );
}
