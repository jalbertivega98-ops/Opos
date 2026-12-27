import type { L } from "./exam-guides";

/**
 * Textos propios del test gratis por oposición. Viven aquí para no tocar
 * messages/*.json. Solo se sobreescribe cuando el texto genérico no basta.
 */
const SAMPLE_COPY: Record<string, { lead: L; intro: L }> = {
  "mossos-esquadra": {
    lead: {
      es: "5 preguntas con solución y explicación. Sin registrarte.",
      ca: "Test gratuït: 5 preguntes amb solució i explicació. Sense registrar-te.",
    },
    intro: {
      es: "Practica el test de Mossos d'Esquadra por ámbitos y temas de la Guia d'estudi. Cada pregunta trae la solución, la explicación y la referencia oficial. No hace falta registrarse.",
      ca: "Practica el test gratuït de Mossos d'Esquadra per àmbits i temes de la Guia d'estudi. Cada pregunta porta la solució, l'explicació i la referència oficial. No cal registrar-se.",
    },
  },
};

export function examSampleCopy(slug: string, locale: string) {
  const copy = SAMPLE_COPY[slug];
  if (!copy) return undefined;
  const lang = locale === "ca" ? "ca" : "es";
  return { lead: copy.lead[lang], intro: copy.intro[lang] };
}
