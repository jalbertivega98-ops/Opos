import { examPsychoSlugs } from "./exam-psycho";
import { examGuides, examShortName, tr } from "./exam-guides";
import { lawTests } from "./law-tests";
import { scoreCalculators } from "./score-calculators";
import { physicalGuides } from "./physical-tests";
import { psychoGuides } from "./psycho-guides";
import { BRAND, absoluteUrl, siteUrl } from "./site";
import type { PublicExam } from "./catalog";
import { CONTACT_EMAIL } from "./json-ld";

/**
 * /llms.txt (propuesta llmstxt.org): resumen en Markdown para asistentes de IA,
 * con enlaces a las páginas públicas y solo datos verificados (ADR-025).
 */
/** Precio de Premium por oposición (de la BD), ya formateado: «12,99 €/mes · 79,99 €/año». */
export type PremiumPrices = Record<string, string>;

const eur = (cents: number) =>
  `${new Intl.NumberFormat("es-ES", { minimumFractionDigits: 2 }).format(cents / 100)} €`;

export function formatPremium(
  month: { amount_cents: number } | null | undefined,
  year?: { amount_cents: number } | null,
): string | null {
  if (!month) return null;
  return `${eur(month.amount_cents)}/mes${year ? ` · ${eur(year.amount_cents)}/año` : ""}`;
}

export function buildLlmsTxt(exams: PublicExam[], prices: PremiumPrices = {}): string {
  const L: string[] = [];
  L.push(`# ${BRAND}`);
  L.push("");
  L.push(
    "> Academia digital independiente para preparar oposiciones en España (castellano y catalán): test de temario redactados a partir de fuentes oficiales y revisados por una persona, psicotécnicos interactivos gratuitos y simulacros con el formato del examen oficial. No está vinculada a ningún organismo convocante.",
  );
  L.push("");
  L.push(
    "Cada pregunta de temario cita el artículo o la página de la fuente oficial (BOE, DOGC, Guia d'estudi). Los psicotécnicos se generan y se verifican automáticamente: cada ejercicio tiene una única respuesta correcta y una explicación. Las oposiciones sin contenido revisado se marcan como «próximamente».",
  );
  L.push("");
  L.push(
    `Cómo trabajamos (fuentes, revisión humana, actualización, corrección de errores y precios): ${absoluteUrl("/como-trabajamos")}. Contacto: ${CONTACT_EMAIL}. Avisos de errores en las preguntas: al mismo correo, con la fuente que lo contradice.`,
  );
  L.push("");

  L.push("## Planes y precios");
  L.push("");
  L.push(
    "- Gratis, sin tarjeta: guías del examen, test de los primeros temas de cada oposición y psicotécnicos de práctica.",
  );
  L.push(
    `- Premium por oposición: desbloquea todo su contenido y se cancela cuando quieras. El precio actual de cada oposición está en su ficha y en ${absoluteUrl("/como-trabajamos")}.`,
  );
  L.push("");

  L.push("## Oposiciones con guía del examen");
  L.push("");
  for (const g of examGuides()) {
    const exam = exams.find((e) => e.slug === g.slug);
    const name = exam?.name ?? g.slug;
    L.push(
      `- [${name}](${absoluteUrl(`/oposiciones/${g.slug}`)}): ${tr(g.seoDescription, "es")} (datos verificados el ${g.verifiedOn})`,
    );
  }
  L.push("");

  const available = exams.filter((e) => e.availability !== "coming_soon");
  if (available.length) {
    L.push("## Preparaciones disponibles");
    L.push("");
    for (const e of available) {
      L.push(
        `- [${e.name}](${absoluteUrl(`/oposiciones/${e.slug}`)})${e.short_description ? `: ${e.short_description}` : ""}${prices[e.slug] ? ` Premium: ${prices[e.slug]}.` : ""}`,
      );
    }
    L.push("");
  }

  L.push("## Psicotécnicos gratuitos (sin registro)");
  L.push("");
  L.push(
    `- [Todos los psicotécnicos](${absoluteUrl("/psicotecnicos")}): 10 ejercicios de dificultad creciente con la solución explicada.`,
    `- [Test psicotécnico en PDF](${absoluteUrl("/psicotecnicos/pdf")}): 40 ejercicios fijos para imprimir, con la plantilla de soluciones; sin registro ni correo.`,
  );
  for (const g of psychoGuides()) {
    L.push(
      `- [${tr(g.title, "es")}](${absoluteUrl(`/psicotecnicos/${g.slug}`)}): ${tr(g.description, "es")}`,
    );
  }
  L.push("");
  // Psicotécnicos por oposición, con el formato oficial de su prueba (ADR-082).
  L.push("### Psicotécnicos por oposición");
  L.push("");
  for (const slug of examPsychoSlugs()) {
    const g = examGuides().find((x) => x.slug === slug);
    if (g)
      L.push(
        `- [Psicotécnicos de ${examShortName(g, "es")}](${absoluteUrl(`/oposiciones/${slug}/psicotecnicos`)}): formato oficial de la prueba de aptitudes y 10 ejercicios con solución.`,
      );
  }
  L.push("");

  L.push("## Tests por ley y calculadoras (gratis, sin registro)");
  L.push("");
  for (const l of lawTests())
    L.push(
      l.kind === "office"
        ? `- [Test de ${tr(l.name, "es")}](${absoluteUrl(`/test/${l.slug}`)}): preguntas tipo Bloque II de Auxiliar del Estado corregidas al momento.`
        : `- [Test de la ${tr(l.name, "es")}](${absoluteUrl(`/test/${l.slug}`)}): preguntas tipo oposición corregidas al momento con el artículo del BOE (${l.boe.id}).`,
    );
  for (const c of scoreCalculators()) {
    const g = examGuides().find((x) => x.slug === c.examSlug);
    if (g)
      L.push(
        `- [Calculadora de nota de ${examShortName(g, "es")}](${absoluteUrl(`/oposiciones/${c.examSlug}/calcular-nota`)}): aciertos netos por parte (cada error resta 1/3) frente a la nota de corte de ${c.cutoffYear}.`,
      );
  }
  L.push(
    `- [Calculadora de probabilidad de temas y simulador de sorteo](${absoluteUrl("/calculadora-probabilidad-temas")}): probabilidad de que salga un tema estudiado en un sorteo de temas, simulación del sorteo de bolas y cuántos temas hay que estudiar para llegar al 90 % o al 95 %.`,
  );
  // Pruebas físicas con baremos oficiales y calculadora (ADR-128).
  for (const pg of physicalGuides())
    L.push(
      `- [${tr(pg.seoTitle, "es")}](${absoluteUrl(`/oposiciones/${pg.examSlug}/prueba-fisica`)}): ejercicios, normas y baremos oficiales de las bases, con calculadora de la nota.`,
    );
  L.push("");

  L.push("## Otras páginas");
  L.push("");
  L.push(`- [Catálogo de oposiciones](${absoluteUrl("/oposiciones")})`);
  L.push(`- [Cómo trabajamos: fuentes, revisión y precios](${absoluteUrl("/como-trabajamos")})`);
  L.push(`- [Versión en catalán](${absoluteUrl("/", "ca")})`);
  L.push(`- [Mapa del sitio](${siteUrl()}/sitemap.xml)`);
  L.push("");
  return L.join("\n");
}
