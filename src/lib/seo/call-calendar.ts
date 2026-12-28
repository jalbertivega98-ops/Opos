import { comingSoonSheets, pick, type ComingSoonSheet } from "@/lib/coming-soon/exams";
import { examGuides, examShortName, tr, type ExamGuide, type L } from "@/lib/seo/exam-guides";
import { upcomingDates } from "@/lib/seo/upcoming-dates";

/**
 * Calendario público de convocatorias (Fase 2 SEO).
 * Solo reúne datos que ya están en exam-guides.ts, upcoming-dates.ts o en las
 * fichas «próximamente». No calcula plazos ni inventa fechas.
 */

export const CALENDAR_PATH = "/calendario-convocatorias";
export const COMPARE_INDEX_PATH = "/comparar";
/** Fecha de revisión visible en la página (27/12/2026). */
export const CALENDAR_REVIEWED_ON = "2026-12-27";
const REVIEW_NOW = new Date("2026-12-27T12:00:00+01:00");

export type CallBucket = "open" | "held2026" | "pending";

export type CalendarRow = {
  slug: string;
  name: string;
  bucket: CallBucket;
  status: string;
  seats: string;
  milestone: string;
  note: string;
  verifiedOn: string;
  hasSampleTest: boolean;
  alertHref: string;
  searchText: string;
};

export const calendarCopy = {
  title: {
    es: "Calendario de convocatorias de oposiciones 2026 y 2027",
    ca: "Calendari de convocatòries d'oposicions 2026 i 2027",
  },
  h1: {
    es: "Calendario de convocatorias de oposiciones",
    ca: "Calendari de convocatòries d'oposicions",
  },
  description: {
    es: "Calendario de oposiciones: plazos abiertos, procesos de 2026 y próximas pendientes de BOE o DOGC. Revisado el 27/12/2026.",
    ca: "Calendari d'oposicions: terminis oberts, processos del 2026 i properes pendents de BOE o DOGC. Revisat el 27/12/2026.",
  },
  crumb: { es: "Calendario de convocatorias", ca: "Calendari de convocatòries" },
  intro: {
    es: "Tabla con el estado real de las convocatorias que ya tienen ficha en OPOSAPRUEBA. Cada fecha, plaza y plazo sale de la guía de esa oposición, contrastada con el BOE, el DOGC u otra fuente oficial. Si un dato no está publicado, aquí no aparece.",
    ca: "Taula amb l'estat real de les convocatòries que ja tenen fitxa a OPOSAPRUEBA. Cada data, plaça i termini surt de la guia d'aquella oposició, contrastada amb el BOE, el DOGC o una altra font oficial. Si una dada no està publicada, aquí no hi surt.",
  },
  reviewed: {
    es: "Revisado el 27/12/2026. Las fechas pueden cambiar: consulta siempre el boletín oficial.",
    ca: "Revisat el 27/12/2026. Les dates poden canviar: consulta sempre el butlletí oficial.",
  },
  answerTitle: { es: "Respuesta directa", ca: "Resposta directa" },
  answer: {
    es: "A 27/12/2026 siguen en plazo de solicitudes Auxiliar Administrativo del Estado, Administrativo del Estado y Agentes de la Hacienda Pública. El resto de fichas recogen procesos de 2026 en curso o ya celebrados, o la siguiente convocatoria aún no publicada.",
    ca: "A 27/12/2026 encara són en termini de sol·licituds Auxiliar Administratiu de l'Estat, Administratiu de l'Estat i Agents de la Hisenda Pública. La resta de fitxes recullen processos del 2026 en curs o ja celebrats, o la convocatòria següent encara no publicada.",
  },
  filterLabel: { es: "Filtrar el calendario", ca: "Filtrar el calendari" },
  filterAll: { es: "Todas", ca: "Totes" },
  filterSearch: { es: "Buscar oposición", ca: "Cercar oposició" },
  filterEmpty: {
    es: "Ninguna convocatoria coincide con el filtro. Quita el filtro para ver la tabla completa.",
    ca: "Cap convocatòria no coincideix amb el filtre. Treu el filtre per veure la taula completa.",
  },
  colExam: { es: "Oposición", ca: "Oposició" },
  colStatus: { es: "Estado", ca: "Estat" },
  colSeats: { es: "Plazas", ca: "Places" },
  colMilestone: { es: "Hito publicado", ca: "Fita publicada" },
  colLinks: { es: "Enlaces", ca: "Enllaços" },
  openTitle: {
    es: "Convocatorias abiertas / en plazo",
    ca: "Convocatòries obertes / en termini",
  },
  openLead: {
    es: "Plazos de solicitud que la portada sigue mostrando a 27/12/2026, con el texto oficial de cada guía. No calculamos aquí el último día hábil.",
    ca: "Terminis de sol·licitud que la portada encara mostra a 27/12/2026, amb el text oficial de cada guia. Aquí no calculem l'últim dia hàbil.",
  },
  heldTitle: {
    es: "Convocatorias 2026 en curso o ya celebradas",
    ca: "Convocatòries 2026 en curs o ja celebrades",
  },
  heldLead: {
    es: "Procesos cuya convocatoria de 2026 (o la última publicada) ya tiene bases, examen o fases posteriores. Sirven para preparar la siguiente, sin inventar su fecha.",
    ca: "Processos la convocatòria dels quals del 2026 (o l'última publicada) ja té bases, examen o fases posteriors. Serveixen per preparar la següent, sense inventar-ne la data.",
  },
  pendingTitle: {
    es: "Próximas convocatorias 2027 (pendientes de publicación en BOE/DOGC)",
    ca: "Properes convocatòries 2027 (pendents de publicació al BOE/DOGC)",
  },
  pendingLead: {
    es: "Solo entran aquí las fichas cuya guía dice que la siguiente convocatoria aún no está publicada. No adelantamos fechas ni plazas de 2027.",
    ca: "Només hi entren les fitxes la guia de les quals diu que la convocatòria següent encara no està publicada. No avancem dates ni places del 2027.",
  },
  linkGuide: { es: "Ficha", ca: "Fitxa" },
  linkTest: { es: "Test gratis", ca: "Test gratuït" },
  linkAlert: { es: "Avisarme", ca: "Avisa'm" },
  noTest: {
    es: "Aún no hay test: deja el correo en la ficha.",
    ca: "Encara no hi ha test: deixa el correu a la fitxa.",
  },
  alertsTitle: { es: "Alertas de convocatoria", ca: "Alertes de convocatòria" },
  alertsBody: {
    es: "En cada ficha hay un formulario para recibir un aviso cuando se publiquen bases, plazos, admitidos o fecha de examen. El alta es gratis y pide consentimiento.",
    ca: "A cada fitxa hi ha un formulari per rebre un avís quan es publiquin bases, terminis, admesos o data d'examen. L'alta és gratuïta i demana consentiment.",
  },
  compareLink: { es: "Comparar oposiciones parecidas", ca: "Comparar oposicions semblants" },
  catalogLink: { es: "Ver el catálogo", ca: "Veure el catàleg" },
  faqTitle: { es: "Preguntas frecuentes", ca: "Preguntes freqüents" },
  footerCalendar: { es: "Calendario de convocatorias", ca: "Calendari de convocatòries" },
  footerCompare: { es: "Comparar oposiciones", ca: "Comparar oposicions" },
  catalogPromo: {
    es: "Consulta el calendario de convocatorias y las comparativas entre oposiciones parecidas.",
    ca: "Consulta el calendari de convocatòries i les comparatives entre oposicions semblants.",
  },
} as const;

export const calendarFaq: { q: L; a: L }[] = [
  {
    q: {
      es: "¿Qué convocatorias siguen abiertas a 27/12/2026?",
      ca: "Quines convocatòries continuen obertes a 27/12/2026?",
    },
    a: {
      es: "Según las guías y la franja de plazos de la portada: Auxiliar Administrativo del Estado y Administrativo del Estado (20 días hábiles desde el 27/11/2026, BOE-A-2026-24839) y Agentes de la Hacienda Pública (20 días hábiles desde el 24/12/2026, BOE-A-2026-26950). La fecha de examen de las tres aún no está publicada.",
      ca: "Segons les guies i la franja de terminis de la portada: Auxiliar Administratiu de l'Estat i Administratiu de l'Estat (20 dies hàbils des del 27/11/2026, BOE-A-2026-24839) i Agents de la Hisenda Pública (20 dies hàbils des del 24/12/2026, BOE-A-2026-26950). La data d'examen de les tres encara no està publicada.",
    },
  },
  {
    q: {
      es: "¿De dónde salen las fechas de este calendario?",
      ca: "D'on surten les dates d'aquest calendari?",
    },
    a: {
      es: "De las guías públicas de cada oposición (exam-guides.ts), de la franja de plazos de la portada (upcoming-dates.ts) y de las fichas «próximamente». Esas fuentes citan el BOE, el DOGC u otra web oficial. Si un hito no está en la guía, no se añade aquí.",
      ca: "De les guies públiques de cada oposició (exam-guides.ts), de la franja de terminis de la portada (upcoming-dates.ts) i de les fitxes «properament». Aquestes fonts citen el BOE, el DOGC o un altre web oficial. Si una fita no és a la guia, no s'afegeix aquí.",
    },
  },
  {
    q: {
      es: "¿Hay ya fechas de las convocatorias de 2027?",
      ca: "Hi ha ja dates de les convocatòries del 2027?",
    },
    a: {
      es: "Solo cuando la guía lo dice. Tropa y Marinería indica que la convocatoria de 2027 está pendiente de publicar (la de 2026 salió el 8 de enero). Prisiones de Cataluña indica que la siguiente convocatoria no estaba publicada a 27 de diciembre de 2026, con 133 plazas de la oferta de 2026. El resto no tiene fecha de 2027 en la ficha.",
      ca: "Només quan la guia ho diu. Tropa i Marineria indica que la convocatòria del 2027 està pendent de publicar (la del 2026 va sortir el 8 de gener). Presons de Catalunya indica que la convocatòria següent no estava publicada a 27 de desembre de 2026, amb 133 places de l'oferta del 2026. La resta no té data del 2027 a la fitxa.",
    },
  },
  {
    q: {
      es: "¿Cómo me entero cuando se abra el plazo?",
      ca: "Com me n'assabento quan s'obri el termini?",
    },
    a: {
      es: "En la ficha de cada oposición hay un formulario de alertas de convocatoria. Dejas el correo, confirmas el consentimiento y te avisamos de bases, plazos, admitidos o fecha de examen cuando se publiquen.",
      ca: "A la fitxa de cada oposició hi ha un formulari d'alertes de convocatòria. Hi deixes el correu, confirmes el consentiment i t'avisem de bases, terminis, admesos o data d'examen quan es publiquin.",
    },
  },
];

const PENDING_SLUGS = new Set([
  "tropa-marineria",
  "serveis-penitenciaris-catalunya",
  "correos-personal-laboral",
]);

const STATUS: Record<CallBucket, L> = {
  open: { es: "Abierta / en plazo", ca: "Oberta / en termini" },
  held2026: { es: "2026 en curso o celebrada", ca: "2026 en curs o celebrada" },
  pending: {
    es: "Siguiente convocatoria pendiente de publicar",
    ca: "Convocatòria següent pendent de publicar",
  },
};

function factByLabel(facts: { label: L; value: L }[], locale: string, keys: string[]): string {
  const hit = facts.find((f) => keys.some((k) => f.label.es.toLowerCase().includes(k)));
  return hit
    ? tr(hit.value, locale)
    : locale === "ca"
      ? "No consta a la fitxa"
      : "No consta en la ficha";
}

function milestoneOf(calendar: { label: L; value: L }[], locale: string): string {
  if (calendar.length === 0)
    return locale === "ca" ? "Sense fites a la fitxa" : "Sin hitos en la ficha";
  const preferred = calendar.find((c) =>
    /solicitud|prueba|examen|convocatoria|publicaci|ciclo|próxima|propera/i.test(c.label.es),
  );
  const item = preferred ?? calendar[0];
  return `${tr(item.label, locale)}: ${tr(item.value, locale)}`;
}

function bucketOf(slug: string, openSlugs: Set<string>): CallBucket {
  if (PENDING_SLUGS.has(slug)) return "pending";
  if (openSlugs.has(slug)) return "open";
  return "held2026";
}

function rowFromGuide(g: ExamGuide, locale: string, openSlugs: Set<string>): CalendarRow {
  const bucket = bucketOf(g.slug, openSlugs);
  const name = examShortName(g, locale);
  const seats = factByLabel(g.facts, locale, ["plaza", "plaça", "oferta"]);
  const milestone = milestoneOf(g.calendar, locale);
  const note = tr(g.calendarNote, locale);
  return {
    slug: g.slug,
    name,
    bucket,
    status: tr(STATUS[bucket], locale),
    seats,
    milestone,
    note,
    verifiedOn: g.verifiedOn,
    hasSampleTest: true,
    alertHref: `/oposiciones/${g.slug}#guide-calendar`,
    searchText: `${name} ${seats} ${milestone} ${note}`.toLocaleLowerCase(locale),
  };
}

function comingSoonName(sheet: ComingSoonSheet, locale: string): string {
  return pick(locale, sheet.h1)
    .replace(/^Oposici(?:ones|ons) (?:a la |a |d')/i, "")
    .replace(/\s*\((?:convocatoria|convocatòria) [^)]*\)$/i, "");
}

function rowFromComingSoon(sheet: ComingSoonSheet, locale: string): CalendarRow {
  const name = comingSoonName(sheet, locale);
  const seats = factByLabel(sheet.facts, locale, ["plaza", "plaça"]);
  const milestone = milestoneOf(sheet.calendar, locale);
  const note = pick(locale, sheet.calendarNote);
  return {
    slug: sheet.slug,
    name,
    bucket: "held2026",
    status: tr(STATUS.held2026, locale),
    seats,
    milestone,
    note,
    verifiedOn: sheet.verifiedOn,
    hasSampleTest: false,
    alertHref: `/oposiciones/${sheet.slug}#soon-calendar`,
    searchText: `${name} ${seats} ${milestone} ${note}`.toLocaleLowerCase(locale),
  };
}

export function calendarRows(locale: string, now = REVIEW_NOW): CalendarRow[] {
  const openSlugs = new Set(upcomingDates(locale, now).map((d) => d.slug));
  const fromGuides = examGuides().map((g) => rowFromGuide(g, locale, openSlugs));
  const fromSoon = comingSoonSheets().map((s) => rowFromComingSoon(s, locale));
  return [...fromGuides, ...fromSoon].sort((a, b) => a.name.localeCompare(b.name, locale));
}

export function calendarRowsByBucket(locale: string, bucket: CallBucket, now = REVIEW_NOW) {
  return calendarRows(locale, now).filter((r) => r.bucket === bucket);
}

export function localizeFaq(faq: { q: L; a: L }[], locale: string) {
  return faq.map(({ q, a }) => ({ q: tr(q, locale), a: tr(a, locale) }));
}

export function calendarSourceCorpus(): string {
  const chunks: string[] = [];
  for (const g of examGuides()) {
    chunks.push(g.verifiedOn, g.intro.es, g.intro.ca, g.calendarNote.es, g.calendarNote.ca);
    for (const f of [...g.facts, ...g.calendar]) {
      chunks.push(f.label.es, f.label.ca, f.value.es, f.value.ca);
    }
  }
  for (const s of comingSoonSheets()) {
    chunks.push(s.verifiedOn, s.calendarNote.es, s.calendarNote.ca);
    for (const f of [...s.facts, ...s.calendar]) {
      chunks.push(f.label.es, f.label.ca, f.value.es, f.value.ca);
    }
  }
  chunks.push(CALENDAR_REVIEWED_ON, "27/12/2026", "27/11/2026", "24/12/2026");
  return chunks.join("\n");
}
