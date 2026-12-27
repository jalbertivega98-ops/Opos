/**
 * Enlazado interno contextual (es/ca). Los textos viven aquí para no tocar
 * messages/*.json ni exam-guides.ts. Solo nombres y relaciones ya publicadas
 * en las fichas; no se inventan convocatorias ni cifras.
 */

export type L = { es: string; ca: string };

export type RelatedExamLink = {
  slug: string;
  name: L;
  hint?: L;
};

export type RelatedExamBlock = {
  id: string;
  title: L;
  lead?: L;
  links: RelatedExamLink[];
};

export function pick(locale: string, text: L): string {
  return locale === "ca" ? text.ca : text.es;
}

const mossos: RelatedExamLink = {
  slug: "mossos-esquadra",
  name: { es: "Mossos d'Esquadra", ca: "Mossos d'Esquadra" },
};

const guardiaUrbana: RelatedExamLink = {
  slug: "guardia-urbana-barcelona",
  name: { es: "Guardia Urbana de Barcelona", ca: "Guàrdia Urbana de Barcelona" },
};

const policiaLocal: RelatedExamLink = {
  slug: "policia-local",
  name: { es: "Policía local de Cataluña", ca: "Policia local de Catalunya" },
};

const bombers: RelatedExamLink = {
  slug: "bombers-generalitat",
  name: { es: "Bombers de la Generalitat", ca: "Bombers de la Generalitat" },
};

const prisionesCatalunya: RelatedExamLink = {
  slug: "serveis-penitenciaris-catalunya",
  name: { es: "Prisiones de Cataluña", ca: "Presons de Catalunya" },
  hint: {
    es: "Cuerpo técnico, escala de servicios penitenciarios (C1) de la Generalitat.",
    ca: "Cos tècnic, escala de serveis penitenciaris (C1) de la Generalitat.",
  },
};

/** Fichas catalanas desde las que se enlaza el resto del grupo, incluida prisiones. */
const CATALONIA_CLUSTER: RelatedExamLink[] = [
  mossos,
  guardiaUrbana,
  policiaLocal,
  bombers,
  prisionesCatalunya,
];

const CATALONIA_SOURCES = new Set([
  "mossos-esquadra",
  "guardia-urbana-barcelona",
  "policia-local",
  "bombers-generalitat",
]);

const cataloniaTitle: L = {
  es: "Otras oposiciones en Cataluña",
  ca: "Altres oposicions a Catalunya",
};

const cataloniaLead: L = {
  es: "Si opositas en Cataluña, estas fichas resumen otras convocatorias de la Generalitat y de los ayuntamientos, con fuentes oficiales.",
  ca: "Si oposites a Catalunya, aquestes fitxes resumeixen altres convocatòries de la Generalitat i dels ajuntaments, amb fonts oficials.",
};

const soonHint: L = {
  es: "Ficha informativa y aviso por correo. Aún no hay temario ni test.",
  ca: "Fitxa informativa i avís per correu. Encara no hi ha temari ni test.",
};

const auxiliarGeneralitat: RelatedExamLink = {
  slug: "auxiliar-administratiu-generalitat",
  name: {
    es: "Auxiliar Administrativo de la Generalitat",
    ca: "Auxiliar administratiu de la Generalitat",
  },
  hint: soonHint,
};

const administratiuGeneralitat: RelatedExamLink = {
  slug: "administratiu-generalitat",
  name: {
    es: "Administrativo de la Generalitat",
    ca: "Administratiu de la Generalitat",
  },
  hint: soonHint,
};

const gestionProcesal: RelatedExamLink = {
  slug: "gestion-procesal",
  name: { es: "Gestión Procesal", ca: "Gestió Processal" },
  hint: soonHint,
};

const generalitatTitle: L = {
  es: "Oposiciones de administración en Cataluña",
  ca: "Oposicions d'administració a Catalunya",
};

const generalitatLead: L = {
  es: "Si también miras la Generalitat, estas fichas recogen la convocatoria de Auxiliar Administrativo y de Administrativo. El aviso por correo es gratis.",
  ca: "Si també mires la Generalitat, aquestes fitxes recullen la convocatòria d'auxiliar administratiu i d'administratiu. L'avís per correu és gratuït.",
};

const gestionTitle: L = {
  es: "Gestión Procesal, de la misma convocatoria",
  ca: "Gestió Processal, de la mateixa convocatòria",
};

const gestionLead: L = {
  es: "Gestión Procesal y Administrativa se convoca junto con Tramitación Procesal y Auxilio Judicial. La ficha resume plazas, ejercicios y temario; aún no se practica aquí.",
  ca: "Gestió Processal i Administrativa es convoca juntament amb Tramitació Processal i Auxili Judicial. La fitxa resumeix places, exercicis i temari; encara no es practica aquí.",
};

const COMING_SOON_FROM: Record<string, RelatedExamBlock> = {
  "auxiliar-administrativo-estado": {
    id: "generalitat",
    title: generalitatTitle,
    lead: generalitatLead,
    links: [auxiliarGeneralitat, administratiuGeneralitat],
  },
  "administrativo-estado": {
    id: "generalitat",
    title: generalitatTitle,
    lead: generalitatLead,
    links: [auxiliarGeneralitat, administratiuGeneralitat],
  },
  "tramitacion-procesal": {
    id: "gestion-procesal",
    title: gestionTitle,
    lead: gestionLead,
    links: [gestionProcesal],
  },
  "auxilio-judicial": {
    id: "gestion-procesal",
    title: gestionTitle,
    lead: gestionLead,
    links: [gestionProcesal],
  },
};

/** Bloques contextuales de la ficha pública. Vacío si esa oposición no aporta ninguno. */
export function relatedExamBlocks(slug: string): RelatedExamBlock[] {
  const blocks: RelatedExamBlock[] = [];
  if (CATALONIA_SOURCES.has(slug)) {
    blocks.push({
      id: "catalunya",
      title: cataloniaTitle,
      lead: cataloniaLead,
      links: CATALONIA_CLUSTER.filter((exam) => exam.slug !== slug),
    });
  }
  const soon = COMING_SOON_FROM[slug];
  if (soon) blocks.push(soon);
  return blocks;
}

/** Fichas «próximamente» que el pie enlaza desde toda la web. */
export function comingSoonFooterExams(): { slug: string; name: L }[] {
  return [
    { slug: auxiliarGeneralitat.slug, name: auxiliarGeneralitat.name },
    { slug: administratiuGeneralitat.slug, name: administratiuGeneralitat.name },
    { slug: gestionProcesal.slug, name: gestionProcesal.name },
  ];
}

/** Enlace contextual de la portada hacia /entrevista. */
export const homeInterviewLink = {
  href: "/entrevista" as const,
  before: {
    es: "En varias oposiciones de seguridad hay ",
    ca: "En diverses oposicions de seguretat hi ha ",
  },
  label: {
    es: "entrevista personal o test de personalidad",
    ca: "entrevista personal o test de personalitat",
  },
  after: {
    es: ". En esa guía resumimos qué pide cada convocatoria, con la fuente oficial.",
    ca: ". En aquesta guia resumim què demana cada convocatòria, amb la font oficial.",
  },
};
