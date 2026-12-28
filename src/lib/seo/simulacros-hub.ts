import { FREE_PSYCHO_PER_TYPE } from "@/lib/learning/practice/free-quota";
import { examGuides, examShortName, tr, type ExamGuide, type L } from "./exam-guides";
import { getExamPsycho } from "./exam-psycho";
import { getScoreCalculator } from "./score-calculators";

/**
 * Hub público `/simulacros` (Fase 3 SEO). Textos propios de esta página, en es y ca,
 * para no tocar `messages/*.json`. La tabla de formatos lee solo `exam-guides.ts`.
 * Los límites de Gratis y Premium salen del código y de los textos ya publicados
 * de la oferta (3 temas, primer simulacro, muestra de psicotécnicos). No se
 * inventan cifras de convocatoria ni se cambian precios.
 */

export const SIMULACROS_HUB_PATH = "/simulacros";
/** Fecha ISO de revisión de esta página (visible como 27/12/2026). */
export const SIMULACROS_HUB_REVIEWED_ON = "2026-12-27";
export const SIMULACROS_HUB_REVIEWED_LABEL = "27/12/2026";

/** Temas de test gratis con cuenta, según la oferta publicada (ADR-035). */
export const FREE_TOPIC_COUNT = 3;
/**
 * Preguntas del test gratis por oposición. Debe coincidir con `EXAM_SAMPLE_SIZE`
 * (ADR-117); el test unitario lo comprueba leyendo ese módulo, que es server-only.
 */
export const HUB_EXAM_SAMPLE_SIZE = 5;

export type ExamScope = "catalunya" | "estado";

/**
 * Ámbito de cada guía publicada. Solo slugs que ya tienen guía verificada;
 * el test exige que coincidan exactamente con `examGuides()`.
 */
const SCOPE_BY_SLUG: Record<string, ExamScope> = {
  "mossos-esquadra": "catalunya",
  "guardia-urbana-barcelona": "catalunya",
  "policia-local": "catalunya",
  "bombers-generalitat": "catalunya",
  "serveis-penitenciaris-catalunya": "catalunya",
  "auxiliar-administrativo-estado": "estado",
  "administrativo-estado": "estado",
  "auxilio-judicial": "estado",
  "tramitacion-procesal": "estado",
  "policia-nacional-basica": "estado",
  "guardia-civil-cabos-guardias": "estado",
  "ayudantes-instituciones-penitenciarias": "estado",
  "tropa-marineria": "estado",
  "agentes-hacienda": "estado",
  "administrativo-seguridad-social": "estado",
  "correos-personal-laboral": "estado",
};

export const examScopeOf = (slug: string): ExamScope | undefined => SCOPE_BY_SLUG[slug];

export type HubPart = { name: string; detail: string };

export type SimulacroHubRow = {
  slug: string;
  name: string;
  scope: ExamScope;
  scopeLabel: string;
  parts: HubPart[];
  verifiedOn: string;
  testPath: string;
  psychoPath: string | null;
  calculatorPath: string | null;
  examPath: string;
};

const SCOPE_LABEL: Record<ExamScope, L> = {
  catalunya: { es: "Cataluña", ca: "Catalunya" },
  estado: { es: "Estado", ca: "Estat" },
};

export function simulacroHubRows(locale: string): SimulacroHubRow[] {
  return examGuides().map((guide) => rowFromGuide(guide, locale));
}

function rowFromGuide(guide: ExamGuide, locale: string): SimulacroHubRow {
  const scope = SCOPE_BY_SLUG[guide.slug];
  if (!scope) {
    throw new Error(`Falta el ámbito de ${guide.slug} en el hub de simulacros`);
  }
  return {
    slug: guide.slug,
    name: examShortName(guide, locale),
    scope,
    scopeLabel: tr(SCOPE_LABEL[scope], locale),
    parts: guide.parts.map((part) => ({
      name: tr(part.name, locale),
      detail: tr(part.detail, locale),
    })),
    verifiedOn: guide.verifiedOn,
    testPath: `/oposiciones/${guide.slug}/test`,
    psychoPath: getExamPsycho(guide.slug) ? `/oposiciones/${guide.slug}/psicotecnicos` : null,
    calculatorPath: getScoreCalculator(guide.slug)
      ? `/oposiciones/${guide.slug}/calcular-nota`
      : null,
    examPath: `/oposiciones/${guide.slug}`,
  };
}

export const simulacrosHubSeo = {
  title: {
    es: "Simulacros de oposiciones gratis: examen online cronometrado",
    ca: "Simulacres d'oposicions gratis: Mossos, Urbana i Bombers",
  } satisfies L,
  description: {
    es: "Simulacros de oposiciones gratis y online, con tiempo y penalización oficial. Compara el examen y empieza el test de tu oposición.",
    ca: "Simulacre examen Mossos i simulacres d'oposicions gratis: Guàrdia Urbana, Bombers i presons Catalunya, amb temps i penalització.",
  } satisfies L,
  h1: {
    es: "Simulacros de oposiciones gratis",
    ca: "Simulacres d'oposicions gratis",
  } satisfies L,
  crumb: { es: "Simulacros", ca: "Simulacres" } satisfies L,
};

export const simulacrosHubCopy = {
  lead: {
    es: "Compara el formato del examen de cada oposición activa y practica online. El test de muestra no pide cuenta; el simulacro cronometrado, con la penalización de cada convocatoria, se hace con la cuenta gratis.",
    ca: "Compara el format de l'examen de cada oposició activa i practica en línia. El test de mostra no demana compte; el simulacre cronometrat, amb la penalització de cada convocatòria, es fa amb el compte gratuït.",
  } satisfies L,
  independent: {
    es: "OPOSAPRUEBA es una academia independiente. No está vinculada a ningún organismo convocante: el formato de cada examen sale de las guías ya verificadas con fuentes oficiales.",
    ca: "OPOSAPRUEBA és una acadèmia independent. No està vinculada a cap organisme convocant: el format de cada examen surt de les guies ja verificades amb fonts oficials.",
  } satisfies L,
  ctaTest: {
    es: "Elegir oposición y hacer el test",
    ca: "Tria l'oposició i fes el test",
  } satisfies L,
  ctaCatalog: { es: "Practicar psicotécnicos", ca: "Practicar psicotècnics" } satisfies L,
  tableTitle: {
    es: "Formato del examen de cada oposición",
    ca: "Format de l'examen de cada oposició",
  } satisfies L,
  tableLead: {
    es: "Nombre, ámbito y pruebas tal como constan en la guía pública de cada oposición. Si un dato no está en la guía, no se completa aquí.",
    ca: "Nom, àmbit i proves tal com consten a la guia pública de cada oposició. Si una dada no és a la guia, no s'omple aquí.",
  } satisfies L,
  colExam: { es: "Oposición", ca: "Oposició" } satisfies L,
  colScope: { es: "Ámbito", ca: "Àmbit" } satisfies L,
  colFormat: { es: "Estructura y pruebas", ca: "Estructura i proves" } satisfies L,
  colLinks: { es: "Practicar", ca: "Practicar" } satisfies L,
  linkTest: { es: "Test gratis", ca: "Test gratuït" } satisfies L,
  linkPsycho: { es: "Psicotécnicos", ca: "Psicotècnics" } satisfies L,
  linkCalc: { es: "Calcular nota", ca: "Calcular nota" } satisfies L,
  linkExam: { es: "Ver la guía", ca: "Veure la guia" } satisfies L,
  howTitle: {
    es: "Cómo funciona un simulacro eficaz",
    ca: "Com funciona un simulacre eficaç",
  } satisfies L,
  howLead: {
    es: "Un simulacro sirve si reproduce tres cosas del examen: el tiempo, la penalización por fallo y el repaso de lo que has fallado.",
    ca: "Un simulacre serveix si reprodueix tres coses de l'examen: el temps, la penalització per error i el repàs del que has fallat.",
  } satisfies L,
  howSteps: [
    {
      title: { es: "Tiempo", ca: "Temps" },
      body: {
        es: "Hazlo con el minutero de tu oposición, no a tu ritmo. En la tabla de arriba está la duración que publica cada guía (por ejemplo, 35 minutos en conocimientos de Mossos o 110 minutos en Auxiliar del Estado).",
        ca: "Fes-lo amb el temps de la teva oposició, no al teu ritme. A la taula de dalt hi ha la durada que publica cada guia (per exemple, 35 minuts en coneixements de Mossos o 110 minuts en Auxiliar de l'Estat).",
      },
    },
    {
      title: { es: "Penalización por fallo", ca: "Penalització per error" },
      body: {
        es: "Cada convocatoria dice cuánto resta un error y si dejar en blanco penaliza. No es igual en todas: Mossos resta 1/4, Auxiliar y Administrativo del Estado restan 1/3, y el psicotécnico de Mossos no penaliza. En el simulacro conviene aplicar la regla de tu examen.",
        ca: "Cada convocatòria diu quant resta un error i si deixar en blanc penalitza. No és igual a totes: Mossos resta 1/4, Auxiliar i Administratiu de l'Estat resten 1/3, i el psicotècnic de Mossos no penalitza. Al simulacre convé aplicar la regla del teu examen.",
      },
    },
    {
      title: { es: "Repaso de errores", ca: "Repàs d'errors" },
      body: {
        es: "Al entregar ves la corrección, distingue fallos y preguntas en blanco, y vuelve a las que no dominas. El primer simulacro de cada oposición es gratis con la cuenta; el repaso ilimitado de errores forma parte de Premium.",
        ca: "En lliurar, mira la correcció, distingeix errors i preguntes en blanc, i torna a les que no domines. El primer simulacre de cada oposició és gratuït amb el compte; el repàs il·limitat d'errors forma part de Premium.",
      },
    },
  ],
  plansTitle: { es: "Gratis y Premium", ca: "Gratuït i Premium" } satisfies L,
  plansLead: {
    es: "Esto es lo que hay ahora en la web. Los precios de Premium están en la ficha de cada oposición; aquí no se cambian condiciones comerciales.",
    ca: "Això és el que hi ha ara al web. Els preus de Premium són a la fitxa de cada oposició; aquí no es canvien condicions comercials.",
  } satisfies L,
  freeName: { es: "Gratis", ca: "Gratuït" } satisfies L,
  premiumName: { es: "Premium", ca: "Premium" } satisfies L,
  freePrice: {
    es: "0 € · test de muestra sin cuenta; el resto, con cuenta",
    ca: "0 € · test de mostra sense compte; la resta, amb compte",
  } satisfies L,
  premiumPrice: {
    es: "Suscripción por oposición · cancela cuando quieras",
    ca: "Subscripció per oposició · cancel·la quan vulguis",
  } satisfies L,
  faqTitle: { es: "Preguntas frecuentes", ca: "Preguntes freqüents" } satisfies L,
  reviewed: {
    es: `Última revisión: ${SIMULACROS_HUB_REVIEWED_LABEL}. Los formatos de examen se actualizan cuando cambia la guía de cada oposición.`,
    ca: `Darrera revisió: ${SIMULACROS_HUB_REVIEWED_LABEL}. Els formats d'examen s'actualitzen quan canvia la guia de cada oposició.`,
  } satisfies L,
};

export function simulacrosHubFreeItems(locale: string): string[] {
  const n = HUB_EXAM_SAMPLE_SIZE;
  const psico = FREE_PSYCHO_PER_TYPE;
  const topics = FREE_TOPIC_COUNT;
  if (locale === "ca") {
    return [
      `Test de ${n} preguntes sense registre a cada oposició amb temes de mostra`,
      `Test de ${topics} temes gratuïts amb el compte`,
      "Fitxes d'estudi de tots els temes",
      "Pla d'estudi setmanal",
      "El primer simulacre de cada oposició, amb nota i correcció",
      `Mostra de psicotècnics: ${psico} exercicis de cada tipus`,
      "Estadístiques de progrés i ratxa d'estudi",
    ];
  }
  return [
    `Test de ${n} preguntas sin registro en cada oposición con temas de muestra`,
    `Test de ${topics} temas gratis con la cuenta`,
    "Fichas de estudio de todos los temas",
    "Plan de estudio semanal",
    "El primer simulacro de cada oposición, con nota y corrección",
    `Muestra de psicotécnicos: ${psico} ejercicios de cada tipo`,
    "Estadísticas de progreso y racha de estudio",
  ];
}

export function simulacrosHubPremiumItems(locale: string): string[] {
  if (locale === "ca") {
    return [
      "Temari complet de la teva oposició en preguntes tipus test, amb font",
      "Simulacres amb el format oficial i exàmens rèplica",
      "Psicotècnics de pràctica il·limitats",
      "Repàs d'errors il·limitat",
      "Estadístiques de progrés per tema",
    ];
  }
  return [
    "Temario completo de tu oposición en preguntas tipo test, con su fuente",
    "Simulacros con el formato oficial y exámenes réplica",
    "Psicotécnicos de práctica ilimitados",
    "Repaso de errores ilimitado",
    "Estadísticas de progreso por tema",
  ];
}

export function simulacrosHubFaq(locale: string): { q: string; a: string }[] {
  const n = HUB_EXAM_SAMPLE_SIZE;
  const psico = FREE_PSYCHO_PER_TYPE;
  const topics = FREE_TOPIC_COUNT;
  const items: { q: L; a: L }[] = [
    {
      q: {
        es: "¿Puedo hacer simulacros de oposiciones gratis?",
        ca: "Puc fer simulacres d'oposicions gratis?",
      },
      a: {
        es: `Sí. Sin cuenta puedes hacer el test de ${n} preguntas de cada oposición que tenga temas de muestra. Con la cuenta gratis tienes el test de ${topics} temas, las fichas, el plan y el primer simulacro de cada oposición, con nota y corrección.`,
        ca: `Sí. Sense compte pots fer el test de ${n} preguntes de cada oposició que tingui temes de mostra. Amb el compte gratuït tens el test de ${topics} temes, les fitxes, el pla i el primer simulacre de cada oposició, amb nota i correcció.`,
      },
    },
    {
      q: {
        es: "¿Qué diferencia hay entre el test gratis y un simulacro de examen online?",
        ca: "Quina diferència hi ha entre el test gratuït i un simulacre d'examen en línia?",
      },
      a: {
        es: `El test de ${n} preguntas se corrige al momento y no lleva el cronómetro del examen. El simulacro reproduce el tiempo y la penalización de tu oposición, se entrega al acabar y después ves la corrección.`,
        ca: `El test de ${n} preguntes es corregeix a l'instant i no porta el cronòmetre de l'examen. El simulacre reprodueix el temps i la penalització de la teva oposició, es lliura en acabar i després veus la correcció.`,
      },
    },
    {
      q: {
        es: "¿Cómo se aplica la penalización por fallo?",
        ca: "Com s'aplica la penalització per error?",
      },
      a: {
        es: "Depende de cada convocatoria, y la tabla de esta página recoge lo que dice la guía. En Mossos, cada error de conocimientos resta 1/4 y en blanco no resta. En Auxiliar y Administrativo del Estado, cada error resta 1/3. El psicotécnico de Mossos no tiene penalización.",
        ca: "Depèn de cada convocatòria, i la taula d'aquesta pàgina recull el que diu la guia. A Mossos, cada error de coneixements resta 1/4 i en blanc no resta. A Auxiliar i Administratiu de l'Estat, cada error resta 1/3. El psicotècnic de Mossos no té penalització.",
      },
    },
    {
      q: {
        es: "¿Hay simulacro de Mossos, Guardia Urbana, Bombers o prisiones de Cataluña?",
        ca: "Hi ha simulacre d'examen Mossos, Guàrdia Urbana, Bombers o presons Catalunya?",
      },
      a: {
        es: "Sí. Esas oposiciones tienen guía pública y test de muestra. Mossos y Guardia Urbana incluyen psicotécnicos; Bombers y prisiones de Cataluña no tienen test de aptitudes de razonamiento. El formato concreto está en la tabla, copiado de cada guía.",
        ca: "Sí. Aquestes oposicions tenen guia pública i test de mostra. Mossos i Guàrdia Urbana inclouen psicotècnics; Bombers i presons de Catalunya no tenen test d'aptituds de raonament. El format concret és a la taula, copiat de cada guia.",
      },
    },
    {
      q: {
        es: "¿Hace falta registrarse para practicar?",
        ca: "Cal registrar-se per practicar?",
      },
      a: {
        es: `No para el test de ${n} preguntas ni para probar ${psico} psicotécnicos de cada tipo. El simulacro cronometrado, el plan y el progreso se guardan con la cuenta gratis.`,
        ca: `No per al test de ${n} preguntes ni per provar ${psico} psicotècnics de cada tipus. El simulacre cronometrat, el pla i el progrés es desen amb el compte gratuït.`,
      },
    },
    {
      q: {
        es: "¿Qué añade Premium respecto a lo gratis?",
        ca: "Què afegeix Premium respecte del que és gratuït?",
      },
      a: {
        es: "Premium es de una sola oposición: temario completo en test, más simulacros con el formato oficial, psicotécnicos ilimitados si la convocatoria los tiene, y repaso de errores sin tope. El precio actual está en la ficha de esa oposición.",
        ca: "Premium és d'una sola oposició: temari complet en test, més simulacres amb el format oficial, psicotècnics il·limitats si la convocatòria en té, i repàs d'errors sense límit. El preu actual és a la fitxa d'aquella oposició.",
      },
    },
  ];
  return items.map((item) => ({ q: tr(item.q, locale), a: tr(item.a, locale) }));
}

/** Comprueba que cada guía tiene ámbito y que no sobra ningún slug. */
export function simulacroHubScopeSlugs(): string[] {
  return Object.keys(SCOPE_BY_SLUG);
}
