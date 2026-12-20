import type { L } from "./text";
import { tx } from "./text";

export type InterviewFaq = { q: L; a: L };

export type InterviewPageSeo = {
  title: L;
  h1: L;
  description: L;
  faq: InterviewFaq[];
};

/**
 * Títulos, descripciones y FAQ de /entrevista (es/ca).
 * Viven aquí para no tocar messages/*.json. Solo hechos ya publicados
 * en las fichas, con la convocatoria o la norma enlazada.
 */
export const interviewIndexSeo: InterviewPageSeo = {
  title: {
    es: "Entrevista personal y test de personalidad en oposiciones",
    ca: "Entrevista personal i test de personalitat a les oposicions",
  },
  h1: {
    es: "Entrevista personal y test de personalidad",
    ca: "Entrevista personal i test de personalitat",
  },
  description: {
    es: "Entrevista personal y test de personalidad en Guardia Civil, Policía Nacional, Mossos, Guardia Urbana y policía local. Qué dice cada convocatoria, con fuentes oficiales.",
    ca: "Entrevista personal i test de personalitat a Guàrdia Civil, Policia Nacional, Mossos, Guàrdia Urbana i policia local. Què diu cada convocatòria, amb fonts oficials.",
  },
  faq: [
    {
      q: {
        es: "¿Qué oposiciones tienen entrevista personal y test de personalidad?",
        ca: "Quines oposicions tenen entrevista personal i test de personalitat?",
      },
      a: {
        es: "Esta sección cubre Guardia Civil (cabos y guardias), Policía Nacional (escala básica), Mossos d'Esquadra, Guardia Urbana de Barcelona y las policías locales de Cataluña. En policía local, la entrevista depende de las bases de cada ayuntamiento.",
        ca: "Aquesta secció cobreix Guàrdia Civil (caporals i guàrdies), Policia Nacional (escala bàsica), Mossos d'Esquadra, Guàrdia Urbana de Barcelona i les policies locals de Catalunya. A la policia local, l'entrevista depèn de les bases de cada ajuntament.",
      },
    },
    {
      q: {
        es: "¿El test de personalidad sustituye a la entrevista personal?",
        ca: "El test de personalitat substitueix l'entrevista personal?",
      },
      a: {
        es: "No. En Guardia Civil, la segunda parte del psicotécnico evalúa personalidad, actitudes y motivación, y no sustituye a la entrevista. En Policía Nacional, la evaluación sale de la entrevista y no puede quedar condicionada solo a las pruebas de personalidad.",
        ca: "No. A Guàrdia Civil, la segona part del psicotècnic avalua personalitat, actituds i motivació, i no substitueix l'entrevista. A Policia Nacional, l'avaluació surt de l'entrevista i no pot quedar condicionada només a les proves de personalitat.",
      },
    },
    {
      q: {
        es: "¿Puedo preparar la entrevista personal sin Premium?",
        ca: "Puc preparar l'entrevista personal sense Premium?",
      },
      a: {
        es: "La explicación de cada ficha, con la convocatoria enlazada, es gratis. Sin Premium se puede probar una muestra del ensayo; el resto va con el Premium de esa oposición.",
        ca: "L'explicació de cada fitxa, amb la convocatòria enllaçada, és gratuïta. Sense Premium es pot provar una mostra de l'assaig; la resta va amb el Premium d'aquella oposició.",
      },
    },
  ],
};

export const interviewCorpsSeo: Record<string, InterviewPageSeo> = {
  "guardia-civil-cabos-guardias": {
    title: {
      es: "Entrevista personal Guardia Civil: test de personalidad",
      ca: "Entrevista personal Guàrdia Civil: test de personalitat",
    },
    h1: {
      es: "Entrevista personal de Guardia Civil · Cabos y Guardias",
      ca: "Entrevista personal de Guàrdia Civil · Caporals i Guàrdies",
    },
    description: {
      es: "Entrevista personal y test de personalidad en Guardia Civil (cabos y guardias, 2026): perfil, cuestionario biográfico y entrevista eliminatoria, según el BOE-A-2026-9982.",
      ca: "Entrevista personal i test de personalitat a Guàrdia Civil (caporals i guàrdies, 2026): perfil, qüestionari biogràfic i entrevista eliminatòria, segons el BOE-A-2026-9982.",
    },
    faq: [
      {
        q: {
          es: "¿Hay entrevista personal en las oposiciones a Guardia Civil de cabos y guardias?",
          ca: "Hi ha entrevista personal a les oposicions a Guàrdia Civil de caporals i guàrdies?",
        },
        a: {
          es: "Sí. La convocatoria de 2026 (BOE-A-2026-9982) incluye un perfil de personalidad, un cuestionario biográfico que no puntúa y una entrevista personal eliminatoria, distinta de las pruebas físicas.",
          ca: "Sí. La convocatòria del 2026 (BOE-A-2026-9982) inclou un perfil de personalitat, un qüestionari biogràfic que no puntua i una entrevista personal eliminatòria, diferent de les proves físiques.",
        },
      },
      {
        q: {
          es: "¿El test de personalidad de Guardia Civil sustituye a la entrevista?",
          ca: "El test de personalitat de Guàrdia Civil substitueix l'entrevista?",
        },
        a: {
          es: "No. La prueba psicotécnica tiene dos partes. La segunda evalúa características de personalidad, actitudinales y motivacionales. Sus resultados se pueden usar para ver si la persona encaja en el perfil profesional. No sustituyen a la entrevista.",
          ca: "No. La prova psicotècnica té dues parts. La segona avalua característiques de personalitat, actituds i motivació. Els resultats es poden fer servir per veure si la persona encaixa en el perfil professional. No substitueixen l'entrevista.",
        },
      },
      {
        q: {
          es: "¿Qué se valora en la entrevista personal de Guardia Civil?",
          ca: "Què es valora a l'entrevista personal de Guàrdia Civil?",
        },
        a: {
          es: "Es una prueba independiente, semiestructurada, con al menos un psicólogo. Se valoran seis competencias: adecuación a normas y código de conducta, responsabilidad y madurez, espíritu de sacrificio y abnegación, autocontrol, habilidades sociales y de comunicación, y adaptación. El resultado es apto o no apto provisional.",
          ca: "És una prova independent, semiestructurada, amb almenys un psicòleg. Es valoren sis competències: adequació a normes i codi de conducta, responsabilitat i maduresa, esperit de sacrifici i abnegació, autocontrol, habilitats socials i de comunicació, i adaptació. El resultat és apte o no apte provisional.",
        },
      },
      {
        q: {
          es: "¿Para qué sirve el cuestionario biográfico de Guardia Civil?",
          ca: "Per a què serveix el qüestionari biogràfic de Guàrdia Civil?",
        },
        a: {
          es: "Se rellena antes de la entrevista. No puntúa. Sirve solo de apoyo, igual que el informe de vida laboral o, si es personal militar, la hoja de servicios.",
          ca: "S'omple abans de l'entrevista. No puntua. Serveix només de suport, igual que l'informe de vida laboral o, si és personal militar, el full de serveis.",
        },
      },
    ],
  },
  "policia-nacional-basica": {
    title: {
      es: "Entrevista personal Policía Nacional: test de personalidad",
      ca: "Entrevista personal Policia Nacional: test de personalitat",
    },
    h1: {
      es: "Entrevista personal de Policía Nacional · Escala Básica",
      ca: "Entrevista personal de Policia Nacional · Escala Bàsica",
    },
    description: {
      es: "Entrevista personal y test de personalidad en Policía Nacional (escala básica): la entrevista profesional y personal es eliminatoria. El perfil, si se hace, solo la orienta.",
      ca: "Entrevista personal i test de personalitat a Policia Nacional (escala bàsica): l'entrevista professional i personal és eliminatòria. El perfil, si es fa, només l'orienta.",
    },
    faq: [
      {
        q: {
          es: "¿La entrevista personal de Policía Nacional escala básica es eliminatoria?",
          ca: "L'entrevista personal de Policia Nacional escala bàsica és eliminatòria?",
        },
        a: {
          es: "Sí. La entrevista profesional y personal es eliminatoria, según la Resolución de 7 de julio de 2026 (BOE-A-2026-15055).",
          ca: "Sí. L'entrevista professional i personal és eliminatòria, segons la Resolució de 7 de juliol de 2026 (BOE-A-2026-15055).",
        },
      },
      {
        q: {
          es: "¿El test de personalidad decide la entrevista de Policía Nacional?",
          ca: "El test de personalitat decideix l'entrevista de Policia Nacional?",
        },
        a: {
          es: "No. El cuestionario biográfico y el perfil de personalidad, si se hacen, solo orientan la entrevista: no pueden decidirla ellos solos. La evaluación sale de lo que ocurre en la entrevista.",
          ca: "No. El qüestionari biogràfic i el perfil de personalitat, si es fan, només orienten l'entrevista: no la poden decidir ells sols. L'avaluació surt del que passa a l'entrevista.",
        },
      },
      {
        q: {
          es: "¿Cómo se puntúa la entrevista personal de Policía Nacional?",
          ca: "Com es puntua l'entrevista personal de Policia Nacional?",
        },
        a: {
          es: "Se parte de seis puntos, uno por criterio: socialización, comunicación, orientación hacia las metas, características de la personalidad, observaciones clínicas y competencias profesionales. Hay que mantener los seis. Por debajo de seis la calificación es no apto y la persona queda fuera.",
          ca: "Es parteix de sis punts, un per criteri: socialització, comunicació, orientació cap a les metes, característiques de la personalitat, observacions clíniques i competències professionals. Cal mantenir-ne els sis. Per sota de sis la qualificació és no apte i la persona queda fora.",
        },
      },
    ],
  },
  "mossos-esquadra": {
    title: {
      es: "Entrevista personal Mossos d'Esquadra y test de personalidad",
      ca: "Entrevista personal Mossos d'Esquadra i test de personalitat",
    },
    h1: {
      es: "Entrevista personal y test de personalidad de Mossos d'Esquadra",
      ca: "Entrevista personal i test de personalitat de Mossos d'Esquadra",
    },
    description: {
      es: "Entrevista personal y test de personalidad en Mossos d'Esquadra: la tercera prueba es un test de competencias y una entrevista. Bases: Resolució ISP/1763/2026.",
      ca: "Entrevista personal i test de personalitat a Mossos d'Esquadra: la tercera prova és un test de competències i una entrevista. Bases: Resolució ISP/1763/2026.",
    },
    faq: [
      {
        q: {
          es: "¿Hay entrevista personal en las oposiciones a Mossos d'Esquadra?",
          ca: "Hi ha entrevista personal a les oposicions a Mossos d'Esquadra?",
        },
        a: {
          es: "En la descripción oficial del acceso al cuerpo, la tercera prueba es un test de competencias y una entrevista. Las bases que mandan en la 46/26 son la Resolució ISP/1763/2026.",
          ca: "En la descripció oficial de l'accés al cos, la tercera prova és un test de competències i una entrevista. Les bases que manen a la 46/26 són la Resolució ISP/1763/2026.",
        },
      },
      {
        q: {
          es: "¿El test de competencias de Mossos es el psicotécnico de aptitudes?",
          ca: "El test de competències de Mossos és el psicotècnic d'aptituds?",
        },
        a: {
          es: "No. El test de competencias y la entrevista valoran el grado de adecuación a las competencias de la categoría de mosso/a. Van después de la prueba física. No es el psicotécnico de aptitudes de la primera prueba.",
          ca: "No. El test de competències i l'entrevista valoren el grau d'adequació a les competències de la categoria de mosso/a. Van després de la prova física. No és el psicotècnic d'aptituds de la primera prova.",
        },
      },
      {
        q: {
          es: "¿Dónde está el detalle del test de personalidad de Mossos?",
          ca: "On és el detall del test de personalitat de Mossos?",
        },
        a: {
          es: "Hay que leerlo en la Resolució ISP/1763/2026. Esta ficha no copia el número de preguntas, una nota de corte ni el nombre de un test comercial.",
          ca: "Cal llegir-lo a la Resolució ISP/1763/2026. Aquesta fitxa no copia el nombre de preguntes, una nota de tall ni el nom d'un test comercial.",
        },
      },
    ],
  },
  "guardia-urbana-barcelona": {
    title: {
      es: "Entrevista personal Guardia Urbana: test de personalidad",
      ca: "Entrevista personal Guàrdia Urbana: test de personalitat",
    },
    h1: {
      es: "Entrevista personal y test de personalidad de Guardia Urbana",
      ca: "Entrevista personal i test de personalitat de Guàrdia Urbana",
    },
    description: {
      es: "Entrevista personal y test de personalidad en Guardia Urbana de Barcelona: las bases de agente 29/2025 incluyen esa fase, además de conocimientos, aptitudes, idioma y físicas.",
      ca: "Entrevista personal i test de personalitat a Guàrdia Urbana de Barcelona: les bases d'agent 29/2025 inclouen aquesta fase, a més de coneixements, aptituds, idioma i físiques.",
    },
    faq: [
      {
        q: {
          es: "¿Hay entrevista y test de personalidad en Guardia Urbana de Barcelona?",
          ca: "Hi ha entrevista i test de personalitat a Guàrdia Urbana de Barcelona?",
        },
        a: {
          es: "Sí. Las bases de agente de la convocatoria 29/2025 incluyen, además de las pruebas de conocimientos, aptitudes, idioma y físicas, una fase de personalidad y entrevista.",
          ca: "Sí. Les bases d'agent de la convocatòria 29/2025 inclouen, a més de les proves de coneixements, aptituds, idioma i físiques, una fase de personalitat i entrevista.",
        },
      },
      {
        q: {
          es: "¿Cuándo se hace la entrevista personal de Guardia Urbana?",
          ca: "Quan es fa l'entrevista personal de Guàrdia Urbana?",
        },
        a: {
          es: "Después de la prueba cultural y teórica, los tests aptitudinales, el idioma y las pruebas físicas. Después viene el reconocimiento médico.",
          ca: "Després de la prova cultural i teòrica, els tests aptitudinals, l'idioma i les proves físiques. Després ve el reconeixement mèdic.",
        },
      },
      {
        q: {
          es: "¿Dónde está cómo se puntúa la entrevista de Guardia Urbana?",
          ca: "On és com es puntua l'entrevista de Guàrdia Urbana?",
        },
        a: {
          es: "El detalle de cómo se puntúa esa fase está en el PDF de las bases de la convocatoria 29/2025, no en un banco de preguntas comercial.",
          ca: "El detall de com es puntua aquesta fase és al PDF de les bases de la convocatòria 29/2025, no en un banc de preguntes comercial.",
        },
      },
    ],
  },
  "policia-local": {
    title: {
      es: "Entrevista personal policía local: test de personalidad",
      ca: "Entrevista personal policia local: test de personalitat",
    },
    h1: {
      es: "Entrevista personal y test de personalidad de policía local",
      ca: "Entrevista personal i test de personalitat de policia local",
    },
    description: {
      es: "Entrevista personal y test de personalidad en policía local de Cataluña: el Decreto 233/2002 exige aptitud y personalidad. La entrevista depende de las bases de cada ayuntamiento.",
      ca: "Entrevista personal i test de personalitat a la policia local de Catalunya: el Decret 233/2002 exigeix aptitud i personalitat. L'entrevista depèn de les bases de cada ajuntament.",
    },
    faq: [
      {
        q: {
          es: "¿Hay test de personalidad en las oposiciones a policía local de Cataluña?",
          ca: "Hi ha test de personalitat a les oposicions a policia local de Catalunya?",
        },
        a: {
          es: "Sí. El Decreto 233/2002 exige pruebas de aptitud y de personalidad para agente (artículos 14.a y 18.1.a).",
          ca: "Sí. El Decret 233/2002 exigeix proves d'aptitud i de personalitat per a agent (articles 14.a i 18.1.a).",
        },
      },
      {
        q: {
          es: "¿La entrevista personal es igual en todas las policías locales?",
          ca: "L'entrevista personal és igual a totes les policies locals?",
        },
        a: {
          es: "No. La entrevista depende de las bases de cada ayuntamiento. En Terrassa 2026 constan entrevista y prueba competencial; otro ayuntamiento puede no copiarlas. Esta página no describe «la» entrevista de todas las policías locales.",
          ca: "No. L'entrevista depèn de les bases de cada ajuntament. A Terrassa 2026 hi consten entrevista i prova competencial; un altre ajuntament pot no copiar-les. Aquesta pàgina no descriu «l'»entrevista de totes les policies locals.",
        },
      },
      {
        q: {
          es: "¿El Decreto 233/2002 fija el número de preguntas del test de personalidad?",
          ca: "El Decret 233/2002 fixa el nombre de preguntes del test de personalitat?",
        },
        a: {
          es: "No. El reglamento prevé pruebas aptitudinales y de personalidad, pero no fija el número de preguntas ni el nombre del test.",
          ca: "No. El reglament preveu proves aptitudinals i de personalitat, però no fixa el nombre de preguntes ni el nom del test.",
        },
      },
    ],
  },
};

export function getInterviewCorpsSeo(slug: string): InterviewPageSeo | undefined {
  return interviewCorpsSeo[slug];
}

export function localizeInterviewFaq(faq: InterviewFaq[], locale: string) {
  return faq.map(({ q, a }) => ({ q: tx(q, locale), a: tx(a, locale) }));
}
