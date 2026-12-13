import type { L } from "./text";

export type PhasePoint = { title: L; body: L };

/**
 * Qué dice el proceso oficial de cada oposición de seguridad del catálogo.
 * Solo lo que está en la convocatoria o en la página oficial enlazada.
 */
export type InterviewCorps = {
  slug: string;
  name: L;
  interview: boolean;
  personality: boolean;
  biodata: boolean;
  /** La entrevista no es igual en todos los ayuntamientos. */
  interviewDependsOnCall: boolean;
  summary: L;
  points: PhasePoint[];
  sources: { title: string; url: string }[];
};

export const INTERVIEW_CORPS: InterviewCorps[] = [
  {
    slug: "guardia-civil-cabos-guardias",
    name: { es: "Guardia Civil · Cabos y Guardias", ca: "Guàrdia Civil · Caporals i Guàrdies" },
    interview: true,
    personality: true,
    biodata: true,
    interviewDependsOnCall: false,
    summary: {
      es: "La convocatoria de 2026 incluye perfil de personalidad, un cuestionario biográfico que no puntúa y una entrevista personal eliminatoria, distinta de las pruebas físicas.",
      ca: "La convocatòria del 2026 inclou perfil de personalitat, un qüestionari biogràfic que no puntua i una entrevista personal eliminatòria, diferent de les proves físiques.",
    },
    points: [
      {
        title: { es: "Perfil de personalidad", ca: "Perfil de personalitat" },
        body: {
          es: "La prueba psicotécnica tiene dos partes. La segunda evalúa características de personalidad, actitudinales y motivacionales. Sus resultados se pueden usar para ver si la persona encaja en el perfil profesional. No sustituyen a la entrevista.",
          ca: "La prova psicotècnica té dues parts. La segona avalua característiques de personalitat, actituds i motivació. Els resultats es poden fer servir per veure si la persona encaixa en el perfil professional. No substitueixen l'entrevista.",
        },
      },
      {
        title: { es: "Cuestionario biográfico", ca: "Qüestionari biogràfic" },
        body: {
          es: "Antes de la entrevista se rellena un cuestionario de información biográfica (biodata). No puntúa. Sirve solo de apoyo, igual que el informe de vida laboral o, si es personal militar, la hoja de servicios.",
          ca: "Abans de l'entrevista s'omple un qüestionari d'informació biogràfica (biodata). No puntua. Serveix només de suport, igual que l'informe de vida laboral o, si és personal militar, el full de serveis.",
        },
      },
      {
        title: { es: "Entrevista personal", ca: "Entrevista personal" },
        body: {
          es: "Es una prueba independiente, semiestructurada, con al menos un psicólogo. Se valoran seis competencias: adecuación a normas y código de conducta, responsabilidad y madurez, espíritu de sacrificio y abnegación, autocontrol, habilidades sociales y de comunicación, y adaptación. El resultado es apto o no apto provisional. El no apto provisional se puede revisar. En ningún caso la entrevista puede depender solo del psicotécnico.",
          ca: "És una prova independent, semiestructurada, amb almenys un psicòleg. Es valoren sis competències: adequació a normes i codi de conducta, responsabilitat i maduresa, esperit de sacrifici i abnegació, autocontrol, habilitats socials i de comunicació, i adaptació. El resultat és apte o no apte provisional. El no apte provisional es pot revisar. En cap cas l'entrevista pot dependre només del psicotècnic.",
        },
      },
    ],
    sources: [
      {
        title: "Resolución 160/38243/2026 (BOE-A-2026-9982), bases 6.1.2, 6.1.3 y 8.2",
        url: "https://www.boe.es/buscar/doc.php?id=BOE-A-2026-9982",
      },
    ],
  },
  {
    slug: "policia-nacional-basica",
    name: { es: "Policía Nacional · Escala Básica", ca: "Policia Nacional · Escala Bàsica" },
    interview: true,
    personality: true,
    biodata: true,
    interviewDependsOnCall: false,
    summary: {
      es: "La entrevista profesional y personal es eliminatoria. El cuestionario biográfico y el perfil de personalidad, si se hacen, solo orientan la entrevista: no pueden decidirla ellos solos.",
      ca: "L'entrevista professional i personal és eliminatòria. El qüestionari biogràfic i el perfil de personalitat, si es fan, només orienten l'entrevista: no la poden decidir ells sols.",
    },
    points: [
      {
        title: { es: "Qué se puede hacer antes", ca: "Què es pot fer abans" },
        body: {
          es: "Antes de la entrevista se puede pasar un cuestionario de información biográfica y pruebas de perfil de personalidad, con el currículum y la vida laboral. El cuestionario recoge datos de la vida de la persona y su opinión. La entrevista se graba.",
          ca: "Abans de l'entrevista es pot passar un qüestionari d'informació biogràfica i proves de perfil de personalitat, amb el currículum i la vida laboral. El qüestionari recull dades de la vida de la persona i la seva opinió. L'entrevista s'enregistra.",
        },
      },
      {
        title: { es: "Seis criterios, seis puntos", ca: "Sis criteris, sis punts" },
        body: {
          es: "Se parte de seis puntos, uno por criterio: socialización, comunicación, orientación hacia las metas, características de la personalidad, observaciones clínicas y competencias profesionales. Hay que mantener los seis. Si un criterio se valora en negativo, se resta. Por debajo de seis la calificación es no apto y la persona queda fuera. El no apto se motiva.",
          ca: "Es parteix de sis punts, un per criteri: socialització, comunicació, orientació cap a les metes, característiques de la personalitat, observacions clíniques i competències professionals. Cal mantenir-ne els sis. Si un criteri es valora en negatiu, es resta. Per sota de sis la qualificació és no apte i la persona queda fora. El no apte es motiva.",
        },
      },
      {
        title: { es: "La entrevista manda", ca: "L'entrevista mana" },
        body: {
          es: "La evaluación sale de lo que ocurre en la entrevista. En ningún caso puede quedar condicionada de modo exclusivo a las pruebas de personalidad.",
          ca: "L'avaluació surt del que passa a l'entrevista. En cap cas pot quedar condicionada de manera exclusiva a les proves de personalitat.",
        },
      },
    ],
    sources: [
      {
        title:
          "Resolución de 7 de julio de 2026 (BOE-A-2026-15055), entrevista profesional y personal",
        url: "https://www.boe.es/buscar/doc.php?id=BOE-A-2026-15055",
      },
    ],
  },
  {
    slug: "mossos-esquadra",
    name: { es: "Mossos d'Esquadra", ca: "Mossos d'Esquadra" },
    interview: true,
    personality: true,
    biodata: false,
    interviewDependsOnCall: false,
    summary: {
      es: "En la descripción oficial del acceso al cuerpo, la tercera prueba es un test de competencias y una entrevista. Las bases que mandan en la 46/26 son la Resolució ISP/1763/2026.",
      ca: "En la descripció oficial de l'accés al cos, la tercera prova és un test de competències i una entrevista. Les bases que manen a la 46/26 són la Resolució ISP/1763/2026.",
    },
    points: [
      {
        title: { es: "Tercera prueba", ca: "Tercera prova" },
        body: {
          es: "La web oficial de acceso la describe así: un test de competencias y una entrevista para valorar el grado de adecuación a las competencias de la categoría de mosso/a. Va después de la prueba física. No es el psicotécnico de aptitudes de la primera prueba.",
          ca: "El web oficial d'accés la descriu així: un test de competències i una entrevista per valorar el grau d'adequació a les competències de la categoria de mosso/a. Va després de la prova física. No és el psicotècnic d'aptituds de la primera prova.",
        },
      },
      {
        title: { es: "Qué no afirmamos", ca: "Què no afirmem" },
        body: {
          es: "La página oficial que resume las fases se actualizó el 8 de mayo de 2025, antes de publicarse las bases de la 46/26. No copiamos de aquí ni el número de preguntas, ni una nota de corte, ni el nombre de un test comercial. Eso hay que leerlo en la resolución.",
          ca: "La pàgina oficial que resumeix les fases es va actualitzar el 8 de maig de 2025, abans de publicar-se les bases de la 46/26. No copiem d'aquí ni el nombre de preguntes, ni una nota de tall, ni el nom d'un test comercial. Això s'ha de llegir a la resolució.",
        },
      },
    ],
    sources: [
      {
        title: "Mossos d'Esquadra · Vols ser mosso/a? (fases, actualización 08/05/2025)",
        url: "https://mossos.gencat.cat/ca/els_mossos_desquadra/nova-convocatoria-acces/",
      },
      {
        title: "Resolució ISP/1763/2026 (DOGC, bases de la 46/26)",
        url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=CVE-DOGC-B-26028043-2026",
      },
    ],
  },
  {
    slug: "guardia-urbana-barcelona",
    name: { es: "Guardia Urbana de Barcelona", ca: "Guàrdia Urbana de Barcelona" },
    interview: true,
    personality: true,
    biodata: false,
    interviewDependsOnCall: false,
    summary: {
      es: "Las bases de agente de la convocatoria 29/2025 incluyen, además de las pruebas de conocimientos, aptitudes, idioma y físicas, una fase de personalidad y entrevista.",
      ca: "Les bases d'agent de la convocatòria 29/2025 inclouen, a més de les proves de coneixements, aptituds, idioma i físiques, una fase de personalitat i entrevista.",
    },
    points: [
      {
        title: { es: "Dónde encaja", ca: "On encaixa" },
        body: {
          es: "Después de la prueba cultural y teórica, los tests aptitudinales, el idioma y las pruebas físicas, las bases prevén personalidad y entrevista, y el reconocimiento médico. El detalle de cómo se puntúa esa fase está en el PDF de las bases, no en un banco de preguntas comercial.",
          ca: "Després de la prova cultural i teòrica, els tests aptitudinals, l'idioma i les proves físiques, les bases preveuen personalitat i entrevista, i el reconeixement mèdic. El detall de com es puntua aquesta fase és al PDF de les bases, no en un banc de preguntes comercial.",
        },
      },
    ],
    sources: [
      {
        title: "Bases de la convocatoria 29/2025 de agente de la Guardia Urbana",
        url: "https://ajuntament.barcelona.cat/seuelectronica/estatics/files/convocatories/29_2025_Bases_agent_GUB_enllacos.pdf",
      },
    ],
  },
  {
    slug: "policia-local",
    name: {
      es: "Policías locales de Cataluña",
      ca: "Policies locals de Catalunya",
    },
    interview: true,
    personality: true,
    biodata: false,
    interviewDependsOnCall: true,
    summary: {
      es: "El Decreto 233/2002 exige pruebas de aptitud y de personalidad para agente. La entrevista no es igual en todos los ayuntamientos: hay que leer las bases de la plaza.",
      ca: "El Decret 233/2002 exigeix proves d'aptitud i de personalitat per a agent. L'entrevista no és igual a tots els ajuntaments: cal llegir les bases de la plaça.",
    },
    points: [
      {
        title: { es: "Lo común", ca: "El que és comú" },
        body: {
          es: "Para la categoría de agente, el reglamento de acceso prevé pruebas aptitudinales y de personalidad (artículos 14.a y 18.1.a). Eso no fija el número de preguntas ni el nombre del test.",
          ca: "Per a la categoria d'agent, el reglament d'accés preveu proves aptitudinals i de personalitat (articles 14.a i 18.1.a). Això no fixa el nombre de preguntes ni el nom del test.",
        },
      },
      {
        title: { es: "Lo que cambia", ca: "El que canvia" },
        body: {
          es: "La entrevista y la prueba competencial las añade cada convocatoria. En Terrassa 2026 constan; otro ayuntamiento puede no copiarlas. Esta página no describe «la» entrevista de todas las policías locales.",
          ca: "L'entrevista i la prova competencial les afegeix cada convocatòria. A Terrassa 2026 hi consten; un altre ajuntament pot no copiar-les. Aquesta pàgina no descriu «l'»entrevista de totes les policies locals.",
        },
      },
    ],
    sources: [
      {
        title: "Decret 233/2002, d'accés, promoció i mobilitat de les policies locals",
        url: "https://portaljuridic.gencat.cat/eli/es-ct/d/2002/09/25/233",
      },
      {
        title: "Ajuntament de Terrassa · Agent de policia municipal 2026",
        url: "https://aoberta.terrassa.cat/ocupacio/detallOferta.jsp?id=5266",
      },
    ],
  },
];

export function getInterviewCorps(slug: string): InterviewCorps | undefined {
  return INTERVIEW_CORPS.find((corps) => corps.slug === slug);
}
