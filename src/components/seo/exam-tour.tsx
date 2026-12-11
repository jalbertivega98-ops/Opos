"use client";

import { useCallback, useEffect, useState } from "react";
import { useTranslations } from "next-intl";
import { useSearchParams } from "next/navigation";
import { useAuth } from "@/components/auth/use-auth";
import { SpotlightTour, type SpotlightStep } from "@/components/tour/spotlight-tour";

/**
 * Pasos de la guía de la ficha de una oposición (ADR-084). `target` = `data-tour`
 * del elemento de la ficha; los que no existan en esa ficha (p. ej. sin vídeo o
 * sin test gratis) se saltan.
 */
export const EXAM_TOUR_STEPS: readonly SpotlightStep[] = [
  { key: "welcome", target: null },
  { key: "video", target: "e-video" },
  { key: "facts", target: "e-facts" },
  { key: "test", target: "e-test", interactive: true },
  { key: "offer", target: "e-offer" },
  { key: "prepare", target: "e-prepare", interactive: true },
];

/**
 * Guía paso a paso de la ficha de una oposición para visitantes sin cuenta. Solo
 * se abre con `?guia=1` (el enlace de las historias destacadas de Instagram): la
 * ficha se sirve en caché y nada cambia para quien entra sin ese parámetro.
 */
export function ExamTour() {
  const t = useTranslations("examTour");
  const [steps, setSteps] = useState<readonly SpotlightStep[] | null>(null);

  useEffect(() => {
    // Tras las animaciones de entrada, como la guía de la portada.
    const id = window.setTimeout(() => {
      setSteps(
        EXAM_TOUR_STEPS.filter(
          (s) => !s.target || document.querySelector(`[data-tour="${s.target}"]`),
        ),
      );
    }, 700);
    return () => window.clearTimeout(id);
  }, []);

  const close = useCallback(() => setSteps(null), []);

  if (!steps) return null;
  return (
    <SpotlightTour
      steps={steps}
      namespace="examTour"
      onClose={close}
      finishLabel={t("finish")}
      scrollBlock="center"
      testId="exam-tour"
    />
  );
}

/** Abre la guía solo con `?guia=1` y sin sesión (los alumnos tienen su tutorial). */
export function ExamTourGate() {
  const { status } = useAuth();
  const force = useSearchParams().get("guia") === "1";
  return force && status === "anon" ? <ExamTour /> : null;
}
