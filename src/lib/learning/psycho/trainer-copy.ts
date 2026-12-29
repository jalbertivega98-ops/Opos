/**
 * Textos del entrenador de psicotécnicos que no viven en messages/*.json.
 * El indicador de corrección replica el del test gratis, sin tocar esos ficheros.
 */

export type PsychoTrainerCopy = {
  checking: string;
};

const COPY: Record<"es" | "ca", PsychoTrainerCopy> = {
  es: { checking: "Corrigiendo…" },
  ca: { checking: "Corregint…" },
};

export function psychoTrainerCopy(locale: string): PsychoTrainerCopy {
  return locale === "ca" ? COPY.ca : COPY.es;
}
