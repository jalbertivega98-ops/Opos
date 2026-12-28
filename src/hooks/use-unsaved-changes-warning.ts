"use client";

import { useEffect } from "react";

/**
 * Pide confirmación al cerrar, recargar o salir de la pestaña.
 * Los navegadores ignoran textos personalizados: solo hace falta
 * `preventDefault` y `returnValue` vacío.
 */
export function useUnsavedChangesWarning(enabled: boolean) {
  useEffect(() => {
    if (!enabled) return;

    function onBeforeUnload(event: BeforeUnloadEvent) {
      event.preventDefault();
      event.returnValue = "";
    }

    window.addEventListener("beforeunload", onBeforeUnload);
    return () => window.removeEventListener("beforeunload", onBeforeUnload);
  }, [enabled]);
}
