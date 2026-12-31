import { examShortName, getExamGuide, tr, type L } from "@/lib/seo/exam-guides";
import { getPhysicalGuide } from "@/lib/seo/physical-tests";
import { getScoreCalculator } from "@/lib/seo/score-calculators";

/**
 * Comparativas públicas entre oposiciones (Fase 2 SEO).
 * Titulación, pruebas, psicotécnicos, físicas y temario salen de exam-guides.ts
 * o de docs/research/ ya citados en esas guías. Si un dato no está, se dice.
 */

export const COMPARE_PATH = "/comparar";
export const COMPARE_REVIEWED_ON = "2026-12-27";

export const COMPARE_SLUGS = [
  "administrativo-vs-auxiliar-estado",
  "mossos-vs-guardia-urbana-vs-policia-local",
  "policia-nacional-vs-guardia-civil",
  "prisiones-catalunya-vs-instituciones-penitenciarias",
  "auxilio-judicial-vs-tramitacion-procesal",
] as const;

export type CompareSlug = (typeof COMPARE_SLUGS)[number];

export type CompareExam = {
  slug: string;
  group?: L;
  degree: L;
  physical: L;
};

export type ComparePage = {
  slug: CompareSlug;
  examSlugs: string[];
  title: L;
  h1: L;
  description: L;
  intro: L;
  answer: L;
  firstTest: L;
  exams: CompareExam[];
  faq: { q: L; a: L }[];
};

const missing: L = {
  es: "No consta en la guía publicada de OPOSAPRUEBA",
  ca: "No consta a la guia publicada d'OPOSAPRUEBA",
};

export const compareIndexCopy = {
  title: {
    es: "Comparar oposiciones: diferencias de examen y requisitos",
    ca: "Comparar oposicions: diferències d'examen i requisits",
  },
  h1: { es: "Comparar oposiciones", ca: "Comparar oposicions" },
  description: {
    es: "Comparativas de oposiciones: Administrativo vs Auxiliar, Mossos vs Guardia Urbana, Policía Nacional vs Guardia Civil y más. Datos oficiales.",
    ca: "Comparatives d'oposicions: Administratiu vs Auxiliar, Mossos vs Guàrdia Urbana, Policia Nacional vs Guàrdia Civil i més. Dades oficials.",
  },
  crumb: { es: "Comparar oposiciones", ca: "Comparar oposicions" },
  intro: {
    es: "Cinco comparativas de alta demanda. Cada tabla usa la titulación, el subgrupo, las pruebas, los psicotécnicos, las físicas y el temario que ya constan en la ficha de cada oposición. No hay valoraciones ni consejos genéricos.",
    ca: "Cinc comparatives d'alta demanda. Cada taula fa servir la titulació, el subgrup, les proves, els psicotècnics, les físiques i el temari que ja consten a la fitxa de cada oposició. No hi ha valoracions ni consells genèrics.",
  },
  reviewed: {
    es: "Revisado el 27/12/2026. Si cambia una convocatoria, se actualiza primero la ficha.",
    ca: "Revisat el 27/12/2026. Si canvia una convocatòria, s'actualitza primer la fitxa.",
  },
  open: { es: "Ver la comparativa", ca: "Veure la comparativa" },
  calendarLink: { es: "Calendario de convocatorias", ca: "Calendari de convocatòries" },
  faqTitle: { es: "Preguntas frecuentes", ca: "Preguntes freqüents" },
} as const;

export const comparePageCopy = {
  answerTitle: { es: "Respuesta directa", ca: "Resposta directa" },
  tableTitle: { es: "Tabla comparativa", ca: "Taula comparativa" },
  colItem: { es: "Dato", ca: "Dada" },
  rowGroup: { es: "Subgrupo", ca: "Subgrup" },
  rowDegree: { es: "Titulación", ca: "Titulació" },
  rowSeats: {
    es: "Plazas (última convocatoria de la ficha)",
    ca: "Places (última convocatòria de la fitxa)",
  },
  rowExam: { es: "Tipo de pruebas", ca: "Tipus de proves" },
  rowPsycho: { es: "Psicotécnicos", ca: "Psicotècnics" },
  rowPhysical: { es: "Pruebas físicas", ca: "Proves físiques" },
  rowSyllabus: { es: "Temario", ca: "Temari" },
  firstTestTitle: {
    es: "Qué test gratis conviene probar primero",
    ca: "Quin test gratuït convé provar primer",
  },
  linksTitle: { es: "Fichas, tests y calculadoras", ca: "Fitxes, tests i calculadores" },
  linkGuide: { es: "Ficha", ca: "Fitxa" },
  linkTest: { es: "Test gratis", ca: "Test gratuït" },
  linkCalc: { es: "Calcular nota", ca: "Calcular nota" },
  linkPhysical: { es: "Prueba física", ca: "Prova física" },
  faqTitle: { es: "Preguntas frecuentes", ca: "Preguntes freqüents" },
  otherTitle: { es: "Otras comparativas", ca: "Altres comparatives" },
  calendarLink: { es: "Calendario de convocatorias", ca: "Calendari de convocatòries" },
  missing,
} as const;

const PAGES: Record<CompareSlug, ComparePage> = {
  "administrativo-vs-auxiliar-estado": {
    slug: "administrativo-vs-auxiliar-estado",
    examSlugs: ["administrativo-estado", "auxiliar-administrativo-estado"],
    title: {
      es: "Administrativo vs Auxiliar del Estado: diferencias C1 y C2",
      ca: "Administratiu vs Auxiliar de l'Estat: diferències C1 i C2",
    },
    h1: {
      es: "Administrativo del Estado (C1) vs Auxiliar Administrativo (C2)",
      ca: "Administratiu de l'Estat (C1) vs Auxiliar Administratiu (C2)",
    },
    description: {
      es: "Administrativo (C1) vs Auxiliar (C2): titulación, 2.300 y 1.450 plazas en 2026, examen de 100 o 110 minutos y psicotécnicos solo en Auxiliar.",
      ca: "Administratiu (C1) vs Auxiliar (C2): titulació, 2.300 i 1.450 places el 2026, examen de 100 o 110 minuts i psicotècnics només a Auxiliar.",
    },
    intro: {
      es: "Las dos convocatorias de 2026 salieron juntas en el BOE-A-2026-24839. Administrativo es el Cuerpo General Administrativo (C1). Auxiliar es el Cuerpo General Auxiliar (C2). El temario se solapa en organización pública, pero el examen no es el mismo.",
      ca: "Les dues convocatòries del 2026 van sortir juntes al BOE-A-2026-24839. Administratiu és el Cos General Administratiu (C1). Auxiliar és el Cos General Auxiliar (C2). El temari se solapa en organització pública, però l'examen no és el mateix.",
    },
    answer: {
      es: "Si tienes ESO, la vía de estas dos es Auxiliar (C2). Si tienes Bachiller o Técnico, puedes optar a Administrativo (C1). Auxiliar incluye 30 psicotécnicas; Administrativo no. En 2026 hay 2.300 plazas de Administrativo y 1.450 de Auxiliar, con solicitudes de 20 días hábiles desde el 27/11/2026.",
      ca: "Si tens l'ESO, la via d'aquestes dues és Auxiliar (C2). Si tens Batxillerat o Tècnic, pots optar a Administratiu (C1). Auxiliar inclou 30 psicotècniques; Administratiu no. El 2026 hi ha 2.300 places d'Administratiu i 1.450 d'Auxiliar, amb sol·licituds de 20 dies hàbils des del 27/11/2026.",
    },
    firstTest: {
      es: "Si dudas entre las dos, empieza por el test gratis de Auxiliar: en un solo ejercicio ves Bloque I, psicotécnicos y Bloque II. Si ya sabes que vas a Administrativo, haz su test gratis: 70 preguntas y supuesto, sin psicotécnicos. Después usa las calculadoras de nota de cada ficha, con el corte de 2025.",
      ca: "Si dubtes entre les dues, comença pel test gratuït d'Auxiliar: en un sol exercici veus Bloc I, psicotècnics i Bloc II. Si ja saps que vas a Administratiu, fes-ne el test gratuït: 70 preguntes i supòsit, sense psicotècnics. Després fes servir les calculadores de nota de cada fitxa, amb el tall del 2025.",
    },
    exams: [
      {
        slug: "administrativo-estado",
        group: { es: "C1", ca: "C1" },
        degree: { es: "Bachiller o Técnico", ca: "Batxillerat o Tècnic" },
        physical: {
          es: "No hay pruebas físicas en la convocatoria",
          ca: "No hi ha proves físiques a la convocatòria",
        },
      },
      {
        slug: "auxiliar-administrativo-estado",
        group: { es: "C2", ca: "C2" },
        degree: { es: "Graduado en ESO", ca: "Graduat en ESO" },
        physical: {
          es: "No hay pruebas físicas en la convocatoria",
          ca: "No hi ha proves físiques a la convocatòria",
        },
      },
    ],
    faq: [
      {
        q: {
          es: "¿Administrativo del Estado tiene psicotécnicos?",
          ca: "Administratiu de l'Estat té psicotècnics?",
        },
        a: {
          es: "No. La guía de Administrativo dice que, a diferencia de Auxiliar, su convocatoria no tiene preguntas psicotécnicas. Auxiliar incluye 30 psicotécnicas en la parte 1.",
          ca: "No. La guia d'Administratiu diu que, a diferència d'Auxiliar, la seva convocatòria no té preguntes psicotècniques. Auxiliar inclou 30 psicotècniques a la part 1.",
        },
      },
      {
        q: {
          es: "¿Cuánto dura cada examen en 2026?",
          ca: "Quant dura cada examen el 2026?",
        },
        a: {
          es: "Administrativo: ejercicio único de 100 minutos (70 preguntas y un supuesto de 20). Auxiliar: ejercicio único de 110 minutos (30 del Bloque I, 30 psicotécnicas y 50 del Bloque II). En ambos cada error resta 1/3.",
          ca: "Administratiu: exercici únic de 100 minuts (70 preguntes i un supòsit de 20). Auxiliar: exercici únic de 110 minuts (30 del Bloc I, 30 psicotècniques i 50 del Bloc II). En tots dos cada error resta 1/3.",
        },
      },
      {
        q: {
          es: "¿Puedo preparar las dos a la vez?",
          ca: "Puc preparar les dues alhora?",
        },
        a: {
          es: "Parte del temario de organización pública se parece, pero Auxiliar añade el Bloque II de actividad administrativa y ofimática, y Administrativo tiene seis bloques y un supuesto práctico. Los tests gratis de cada ficha sirven para ver el formato real.",
          ca: "Una part del temari d'organització pública s'assembla, però Auxiliar hi afegeix el Bloc II d'activitat administrativa i ofimàtica, i Administratiu té sis blocs i un supòsit pràctic. Els tests gratuïts de cada fitxa serveixen per veure el format real.",
        },
      },
    ],
  },

  "mossos-vs-guardia-urbana-vs-policia-local": {
    slug: "mossos-vs-guardia-urbana-vs-policia-local",
    examSlugs: ["mossos-esquadra", "guardia-urbana-barcelona", "policia-local"],
    title: {
      es: "Mossos vs Guardia Urbana vs policía local: diferencias",
      ca: "Mossos vs Guàrdia Urbana vs policia local: diferències",
    },
    h1: {
      es: "Mossos d'Esquadra vs Guardia Urbana vs policía local",
      ca: "Mossos d'Esquadra vs Guàrdia Urbana vs policia local",
    },
    description: {
      es: "Mossos, Guardia Urbana y policía local: plazas, examen en catalán, psicotécnicos y físicas. Datos de las bases 46/26, 29/2025 y el Decreto 233/2002.",
      ca: "Mossos, Guàrdia Urbana i policia local: places, examen en català, psicotècnics i físiques. Dades de les bases 46/26, 29/2025 i el Decret 233/2002.",
    },
    intro: {
      es: "Son tres oposiciones distintas. Mossos es la policía de la Generalitat. La Guardia Urbana es el cuerpo del Ajuntament de Barcelona, con temario y ordenanzas propios. La policía local depende de cada ayuntamiento, dentro de la Ley 16/1991 y el Decreto 233/2002.",
      ca: "Són tres oposicions diferents. Mossos és la policia de la Generalitat. La Guàrdia Urbana és el cos de l'Ajuntament de Barcelona, amb temari i ordenances propis. La policia local depèn de cada ajuntament, dins de la Llei 16/1991 i el Decret 233/2002.",
    },
    answer: {
      es: "Mossos 46/26: 1.587 plazas, 30 preguntas de conocimientos y 80 de aptitudes, más prueba física. Guardia Urbana 29/2025: 134 plazas, hasta 90 preguntas en catalán, tests aptitudinales y físicas. Policía local: el examen lo fija cada ayuntamiento; el Decreto 233/2002 exige conocimientos, psicotécnico, físicas y médicas.",
      ca: "Mossos 46/26: 1.587 places, 30 preguntes de coneixements i 80 d'aptituds, més prova física. Guàrdia Urbana 29/2025: 134 places, fins a 90 preguntes en català, tests aptitudinals i físiques. Policia local: l'examen el fixa cada ajuntament; el Decret 233/2002 exigeix coneixements, psicotècnic, físiques i mèdiques.",
    },
    firstTest: {
      es: "Si tu objetivo es Mossos, empieza por su test gratis: el examen de conocimientos sale de la Guia d'estudi y se hace en catalán. Si apuntas a Barcelona, haz el de Guardia Urbana (temario, cultura general y actualidad). Si es un municipio concreto, usa el test de policía local y revisa después las bases de ese ayuntamiento.",
      ca: "Si el teu objectiu és Mossos, comença pel seu test gratuït: l'examen de coneixements surt de la Guia d'estudi i es fa en català. Si apuntes a Barcelona, fes el de la Guàrdia Urbana (temari, cultura general i actualitat). Si és un municipi concret, fes servir el test de policia local i revisa després les bases d'aquell ajuntament.",
    },
    exams: [
      {
        slug: "mossos-esquadra",
        degree: missing,
        physical: {
          es: "Sí. En la 46/26, del 23 de noviembre al 21 de diciembre de 2026",
          ca: "Sí. A la 46/26, del 23 de novembre al 21 de desembre de 2026",
        },
      },
      {
        slug: "guardia-urbana-barcelona",
        degree: {
          es: "Bachillerato (o equivalente) o superior, según la web oficial de la Guardia Urbana",
          ca: "Batxillerat (o equivalent) o superior, segons el web oficial de la Guàrdia Urbana",
        },
        physical: {
          es: "Sí. Puntúan de 0 a 12, con mínimo 8",
          ca: "Sí. Puntuen de 0 a 12, amb un mínim de 8",
        },
      },
      {
        slug: "policia-local",
        degree: missing,
        physical: {
          es: "Sí. El Decreto 233/2002 las incluye; el detalle lo fijan las bases de cada ayuntamiento",
          ca: "Sí. El Decret 233/2002 les inclou; el detall el fixen les bases de cada ajuntament",
        },
      },
    ],
    faq: [
      {
        q: {
          es: "¿La Guardia Urbana es policía local?",
          ca: "La Guàrdia Urbana és policia local?",
        },
        a: {
          es: "No. La guía de policía local dice que la Guardia Urbana de Barcelona tiene su propia oposición, con su temario y sus ordenanzas, y se prepara por separado.",
          ca: "No. La guia de policia local diu que la Guàrdia Urbana de Barcelona té la seva pròpia oposició, amb el seu temari i les seves ordenances, i es prepara per separat.",
        },
      },
      {
        q: {
          es: "¿El examen de Mossos y el de Guardia Urbana son en catalán?",
          ca: "L'examen de Mossos i el de la Guàrdia Urbana són en català?",
        },
        a: {
          es: "Sí. En Mossos el examen de conocimientos se hace en catalán y sale de la Guia d'estudi. En Guardia Urbana la primera prueba es en catalán. En policía local el test de conocimientos también se plantea en catalán, según las bases de referencia de la ficha.",
          ca: "Sí. A Mossos l'examen de coneixements es fa en català i surt de la Guia d'estudi. A la Guàrdia Urbana la primera prova és en català. A la policia local el test de coneixements també es planteja en català, segons les bases de referència de la fitxa.",
        },
      },
      {
        q: {
          es: "¿Todas tienen psicotécnico y prueba física?",
          ca: "Totes tenen psicotècnic i prova física?",
        },
        a: {
          es: "Sí, según las fichas: Mossos tiene 80 preguntas de aptitudes y prueba física; Guardia Urbana, tests aptitudinales y físicas de 0 a 12; policía local, psicotécnico obligatorio y físicas según el Decreto 233/2002.",
          ca: "Sí, segons les fitxes: Mossos té 80 preguntes d'aptituds i prova física; la Guàrdia Urbana, tests aptitudinals i físiques de 0 a 12; la policia local, psicotècnic obligatori i físiques segons el Decret 233/2002.",
        },
      },
    ],
  },

  "policia-nacional-vs-guardia-civil": {
    slug: "policia-nacional-vs-guardia-civil",
    examSlugs: ["policia-nacional-basica", "guardia-civil-cabos-guardias"],
    title: {
      es: "Policía Nacional vs Guardia Civil: examen y diferencias",
      ca: "Policia Nacional vs Guàrdia Civil: examen i diferències",
    },
    h1: {
      es: "Policía Nacional (Escala Básica) vs Guardia Civil (Cabos y Guardias)",
      ca: "Policia Nacional (Escala Bàsica) vs Guàrdia Civil (Caporals i Guàrdies)",
    },
    description: {
      es: "Policía Nacional vs Guardia Civil: 2.704 y 3.240 plazas, test de 3 o 4 opciones, inglés, psicotécnico y físicas. Convocatorias 2026 del BOE.",
      ca: "Policia Nacional vs Guàrdia Civil: 2.704 i 3.240 places, test de 3 o 4 opcions, anglès, psicotècnic i físiques. Convocatòries 2026 del BOE.",
    },
    intro: {
      es: "Las dos son Fuerzas y Cuerpos de Seguridad del Estado, con convocatorias distintas en 2026. Policía Nacional: BOE-A-2026-15055, 2.704 plazas. Guardia Civil: BOE-A-2026-9982, 3.240 plazas. El formato del primer día no es el mismo.",
      ca: "Totes dues són Forces i Cossos de Seguretat de l'Estat, amb convocatòries diferents el 2026. Policia Nacional: BOE-A-2026-15055, 2.704 places. Guàrdia Civil: BOE-A-2026-9982, 3.240 places. El format del primer dia no és el mateix.",
    },
    answer: {
      es: "Policía Nacional: 100 preguntas de 3 alternativas en 50 minutos; cada error resta medio acierto; corte 2026 de 7,05. El mismo día hay psicotécnico, personalidad y biográfico; después, físicas, entrevista y médico. Guardia Civil: sesión de 140 minutos con ortografía, 100 de conocimientos e inglés, más 80 de aptitudes en 55 minutos.",
      ca: "Policia Nacional: 100 preguntes de 3 alternatives en 50 minuts; cada error resta mig encert; tall 2026 de 7,05. El mateix dia hi ha psicotècnic, personalitat i biogràfic; després, físiques, entrevista i mèdic. Guàrdia Civil: sessió de 140 minuts amb ortografia, 100 de coneixements i anglès, més 80 d'aptituds en 55 minuts.",
    },
    firstTest: {
      es: "Empieza por el test gratis del cuerpo al que quieras presentarte: el de Policía Nacional entrena el formato de 3 opciones; el de Guardia Civil, conocimientos de 4 opciones. Si aún no lo tienes claro, haz los dos el mismo día y compara cómo te encaja cada formato. Los psicotécnicos de cada ficha van aparte.",
      ca: "Comença pel test gratuït del cos al qual et vulguis presentar: el de Policia Nacional entrena el format de 3 opcions; el de Guàrdia Civil, coneixements de 4 opcions. Si encara no ho tens clar, fes els dos el mateix dia i compara com t'encaixa cada format. Els psicotècnics de cada fitxa van a part.",
    },
    exams: [
      {
        slug: "policia-nacional-basica",
        degree: { es: "Bachiller", ca: "Batxillerat" },
        physical: {
          es: "Sí. Después del primer día: pruebas físicas, entrevista y reconocimiento médico",
          ca: "Sí. Després del primer dia: proves físiques, entrevista i reconeixement mèdic",
        },
      },
      {
        slug: "guardia-civil-cabos-guardias",
        degree: missing,
        physical: missing,
      },
    ],
    faq: [
      {
        q: {
          es: "¿El test de Policía Nacional y el de Guardia Civil tienen las mismas opciones?",
          ca: "El test de Policia Nacional i el de Guàrdia Civil tenen les mateixes opcions?",
        },
        a: {
          es: "No. Policía Nacional: 100 preguntas con 3 alternativas. Guardia Civil: 100 preguntas de conocimientos con 4 opciones, más ortografía e inglés en la misma sesión.",
          ca: "No. Policia Nacional: 100 preguntes amb 3 alternatives. Guàrdia Civil: 100 preguntes de coneixements amb 4 opcions, més ortografia i anglès a la mateixa sessió.",
        },
      },
      {
        q: {
          es: "¿Las dos tienen psicotécnico?",
          ca: "Totes dues tenen psicotècnic?",
        },
        a: {
          es: "Sí. Policía Nacional pide un test psicotécnico de aptitudes el mismo día que conocimientos; la Policía no publica el formato. Guardia Civil fija 80 preguntas de aptitudes intelectuales en 55 minutos, de 0 a 30 y mínimo 12.",
          ca: "Sí. Policia Nacional demana un test psicotècnic d'aptituds el mateix dia que coneixements; la Policia no en publica el format. Guàrdia Civil fixa 80 preguntes d'aptituds intel·lectuals en 55 minuts, de 0 a 30 i mínim 12.",
        },
      },
      {
        q: {
          es: "¿Cuándo fueron las pruebas escritas de 2026?",
          ca: "Quan van ser les proves escrites del 2026?",
        },
        a: {
          es: "Guardia Civil: 11 de julio de 2026. Policía Nacional: prueba de conocimientos el 26 de septiembre de 2026, con nota de corte 7,05 sobre 10.",
          ca: "Guàrdia Civil: 11 de juliol de 2026. Policia Nacional: prova de coneixements el 26 de setembre de 2026, amb nota de tall 7,05 sobre 10.",
        },
      },
    ],
  },

  "prisiones-catalunya-vs-instituciones-penitenciarias": {
    slug: "prisiones-catalunya-vs-instituciones-penitenciarias",
    examSlugs: ["serveis-penitenciaris-catalunya", "ayudantes-instituciones-penitenciarias"],
    title: {
      es: "Prisiones Cataluña vs Ayudantes IIPP: diferencias",
      ca: "Presons Catalunya vs Ajudants IIPP: diferències",
    },
    h1: {
      es: "Prisiones de Cataluña vs Ayudantes de Instituciones Penitenciarias",
      ca: "Serveis Penitenciaris de Catalunya vs Ajudants d'IIPP",
    },
    description: {
      es: "Prisiones de Cataluña (C1) vs Ayudantes de IIPP (C1): 133 plazas pendientes y 1.050 en 2026, examen en catalán o en castellano, físicas solo en Cataluña.",
      ca: "Presons de Catalunya (C1) vs Ajudants d'IIPP (C1): 133 places pendents i 1.050 el 2026, examen en català o en castellà, físiques només a Catalunya.",
    },
    intro: {
      es: "No es la misma oposición. En Cataluña las prisiones están transferidas a la Generalitat: el cuerpo es el técnico de especialistas, escala de servicios penitenciarios (C1). En el resto del Estado el ingreso es al Cuerpo de Ayudantes de Instituciones Penitenciarias (C1).",
      ca: "No és la mateixa oposició. A Catalunya les presons estan transferides a la Generalitat: el cos és el tècnic d'especialistes, escala de serveis penitenciaris (C1). A la resta de l'Estat l'ingrés és al Cos d'Ajudants d'Institucions Penitenciàries (C1).",
    },
    answer: {
      es: "Cataluña: última convocatoria JU033; la oferta de 2026 tiene 133 plazas pendientes de convocar; examen en catalán, test de 60, supuesto tipo test de 25 y pruebas físicas. Estado: BOE-A-2026-13226, 1.050 plazas; test de 120 y 8 supuestos; no hay psicotécnico ni físicas en la ficha; el primer ejercicio fue el 25 de octubre de 2026.",
      ca: "Catalunya: última convocatòria JU033; l'oferta del 2026 té 133 places pendents de convocar; examen en català, test de 60, supòsit tipus test de 25 i proves físiques. Estat: BOE-A-2026-13226, 1.050 places; test de 120 i 8 supòsits; no hi ha psicotècnic ni físiques a la fitxa; el primer exercici va ser el 25 d'octubre de 2026.",
    },
    firstTest: {
      es: "Si quieres trabajar en prisiones de Cataluña, empieza por el test gratis de Serveis Penitenciaris: las preguntas están en catalán, como el examen. Si tu ámbito es el Estado, haz el test de Ayudantes de IIPP. No mezcles temarios: las fichas lo dicen expresamente.",
      ca: "Si vols treballar a les presons de Catalunya, comença pel test gratuït de Serveis Penitenciaris: les preguntes són en català, com l'examen. Si el teu àmbit és l'Estat, fes el test d'Ajudants d'IIPP. No barregis temaris: les fitxes ho diuen expressament.",
    },
    exams: [
      {
        slug: "serveis-penitenciaris-catalunya",
        group: { es: "C1", ca: "C1" },
        degree: {
          es: "Bachillerato o título de técnico, catalán B2 (o prueba) y sin antecedentes penales",
          ca: "Batxillerat o títol de tècnic, català B2 (o prova) i sense antecedents penals",
        },
        physical: {
          es: "Sí. Circuito de agilidad, press de banca y course navette",
          ca: "Sí. Circuit d'agilitat, pressió sobre banc i course navette",
        },
      },
      {
        slug: "ayudantes-instituciones-penitenciarias",
        group: { es: "C1", ca: "C1" },
        degree: missing,
        physical: {
          es: "La ficha no incluye pruebas físicas: reconocimiento médico y prácticas",
          ca: "La fitxa no inclou proves físiques: reconeixement mèdic i pràctiques",
        },
      },
    ],
    faq: [
      {
        q: {
          es: "¿Es la misma oposición en Cataluña y en el Estado?",
          ca: "És la mateixa oposició a Catalunya i a l'Estat?",
        },
        a: {
          es: "No. La guía de prisiones de Cataluña dice que las prisiones catalanas están transferidas (RD 3482/1983) y tienen temario, examen y convocatorias distintos de los de Ayudantes de IIPP.",
          ca: "No. La guia de presons de Catalunya diu que les presons catalanes estan transferides (RD 3482/1983) i tenen temari, examen i convocatòries diferents dels d'Ajudants d'IIPP.",
        },
      },
      {
        q: {
          es: "¿Hay psicotécnicos o pruebas físicas?",
          ca: "Hi ha psicotècnics o proves físiques?",
        },
        a: {
          es: "En Cataluña no hay psicotécnico puntuable; sí hay capacidad física (agilidad, press de banca y course navette). En Ayudantes de IIPP la ficha dice que no hay psicotécnico; después vienen el reconocimiento médico y las prácticas.",
          ca: "A Catalunya no hi ha psicotècnic puntuable; sí que hi ha capacitat física (agilitat, pressió sobre banc i course navette). A Ajudants d'IIPP la fitxa diu que no hi ha psicotècnic; després vénen el reconeixement mèdic i les pràctiques.",
        },
      },
      {
        q: {
          es: "¿Está abierta la convocatoria de prisiones de Cataluña?",
          ca: "Està oberta la convocatòria de presons de Catalunya?",
        },
        a: {
          es: "La guía indica que, a 27 de diciembre de 2026, la siguiente convocatoria no estaba publicada. La oferta de 2026 recoge 133 plazas (73 de turno libre y 60 de promoción interna).",
          ca: "La guia indica que, a 27 de desembre de 2026, la convocatòria següent no estava publicada. L'oferta del 2026 recull 133 places (73 de torn lliure i 60 de promoció interna).",
        },
      },
    ],
  },

  "auxilio-judicial-vs-tramitacion-procesal": {
    slug: "auxilio-judicial-vs-tramitacion-procesal",
    examSlugs: ["auxilio-judicial", "tramitacion-procesal"],
    title: {
      es: "Auxilio Judicial vs Tramitación Procesal: diferencias",
      ca: "Auxili Judicial vs Tramitació Processal: diferències",
    },
    h1: {
      es: "Auxilio Judicial vs Tramitación Procesal y Administrativa",
      ca: "Auxili Judicial vs Tramitació Processal i Administrativa",
    },
    description: {
      es: "Auxilio Judicial vs Tramitación Procesal: 425 y 1.155 plazas, ESO o Bachillerato, casos prácticos u ofimática. Examen el 3 de octubre de 2026.",
      ca: "Auxili Judicial vs Tramitació Processal: 425 i 1.155 places, ESO o Batxillerat, casos pràctics o ofimàtica. Examen el 3 d'octubre de 2026.",
    },
    intro: {
      es: "Las dos pertenecen a la Administración de Justicia y se convocaron con la Orden PJC/1549/2025. El examen de ambas fue el 3 de octubre de 2026. Cambian la titulación, el número de ejercicios y el temario.",
      ca: "Totes dues pertanyen a l'Administració de justícia i es van convocar amb l'Ordre PJC/1549/2025. L'examen de totes dues va ser el 3 d'octubre de 2026. Canvien la titulació, el nombre d'exercicis i el temari.",
    },
    answer: {
      es: "Auxilio Judicial: 425 plazas, titulación ESO, dos ejercicios (test de 100 y dos casos con 40 preguntas). Tramitación Procesal: 1.155 plazas, Bachillerato, tres ejercicios (test de 100, caso de 10 y ofimática de 20). Ninguna de las dos tiene psicotécnicos en la ficha.",
      ca: "Auxili Judicial: 425 places, titulació ESO, dos exercicis (test de 100 i dos casos amb 40 preguntes). Tramitació Processal: 1.155 places, Batxillerat, tres exercicis (test de 100, cas de 10 i ofimàtica de 20). Cap de les dues no té psicotècnics a la fitxa.",
    },
    firstTest: {
      es: "Si tienes ESO y no Bachillerato, el test gratis a probar primero es el de Auxilio Judicial. Si tienes Bachillerato, prueba Tramitación: el formato añade caso práctico y ofimática. Los dos tests son gratis y sin registro.",
      ca: "Si tens l'ESO i no el Batxillerat, el test gratuït a provar primer és el d'Auxili Judicial. Si tens el Batxillerat, prova Tramitació: el format hi afegeix cas pràctic i ofimàtica. Els dos tests són gratuïts i sense registre.",
    },
    exams: [
      {
        slug: "auxilio-judicial",
        degree: { es: "ESO", ca: "ESO" },
        physical: {
          es: "No hay pruebas físicas en la ficha",
          ca: "No hi ha proves físiques a la fitxa",
        },
      },
      {
        slug: "tramitacion-procesal",
        degree: { es: "Bachillerato", ca: "Batxillerat" },
        physical: {
          es: "No hay pruebas físicas en la ficha",
          ca: "No hi ha proves físiques a la fitxa",
        },
      },
    ],
    faq: [
      {
        q: {
          es: "¿Auxilio Judicial y Tramitación tienen el mismo examen?",
          ca: "Auxili Judicial i Tramitació tenen el mateix examen?",
        },
        a: {
          es: "No. Auxilio: test de 100 preguntas en 110 minutos y dos casos con 40 preguntas en 60 minutos. Tramitación: test de 100 en 110 minutos, un caso de 10 preguntas en 30 minutos y ofimática de 20 preguntas en 40 minutos.",
          ca: "No. Auxili: test de 100 preguntes en 110 minuts i dos casos amb 40 preguntes en 60 minuts. Tramitació: test de 100 en 110 minuts, un cas de 10 preguntes en 30 minuts i ofimàtica de 20 preguntes en 40 minuts.",
        },
      },
      {
        q: {
          es: "¿Hay psicotécnicos en estas oposiciones?",
          ca: "Hi ha psicotècnics en aquestes oposicions?",
        },
        a: {
          es: "No. Las dos guías dejan vacía la lista de psicotécnicos: la convocatoria no incluye esa prueba.",
          ca: "No. Les dues guies deixen buida la llista de psicotècnics: la convocatòria no inclou aquesta prova.",
        },
      },
      {
        q: {
          es: "¿Qué titulación pide cada una?",
          ca: "Quina titulació demana cadascuna?",
        },
        a: {
          es: "Según las cifras de cada ficha: Auxilio Judicial pide ESO y Tramitación Procesal pide Bachillerato.",
          ca: "Segons les xifres de cada fitxa: Auxili Judicial demana l'ESO i Tramitació Processal demana el Batxillerat.",
        },
      },
    ],
  },
};

export const compareIndexFaq: { q: L; a: L }[] = [
  {
    q: {
      es: "¿Qué comparativas hay ahora mismo?",
      ca: "Quines comparatives hi ha ara mateix?",
    },
    a: {
      es: "Administrativo vs Auxiliar del Estado; Mossos vs Guardia Urbana vs policía local; Policía Nacional vs Guardia Civil; prisiones de Cataluña vs Ayudantes de IIPP; Auxilio Judicial vs Tramitación Procesal.",
      ca: "Administratiu vs Auxiliar de l'Estat; Mossos vs Guàrdia Urbana vs policia local; Policia Nacional vs Guàrdia Civil; presons de Catalunya vs Ajudants d'IIPP; Auxili Judicial vs Tramitació Processal.",
    },
  },
  {
    q: {
      es: "¿Los datos de las tablas están contrastados?",
      ca: "Les dades de les taules estan contrastades?",
    },
    a: {
      es: "Sí. Cada cifra y cada prueba sale de la guía pública de esa oposición, que cita el BOE, el DOGC u otra fuente oficial. Si un requisito no está en la guía, la tabla lo dice.",
      ca: "Sí. Cada xifra i cada prova surt de la guia pública d'aquella oposició, que cita el BOE, el DOGC o una altra font oficial. Si un requisit no és a la guia, la taula ho diu.",
    },
  },
];

export function isCompareSlug(slug: string): slug is CompareSlug {
  return (COMPARE_SLUGS as readonly string[]).includes(slug);
}

export function comparePages(): ComparePage[] {
  return COMPARE_SLUGS.map((slug) => PAGES[slug]);
}

export function getComparePage(slug: string): ComparePage | undefined {
  return isCompareSlug(slug) ? PAGES[slug] : undefined;
}

export function examFactsForCompare(slug: string, locale: string) {
  const g = getExamGuide(slug);
  if (!g) return null;
  const seats =
    g.facts.find((f) => /plaza|plaça|oferta/i.test(f.label.es))?.value ??
    ({ es: "No consta en la ficha", ca: "No consta a la fitxa" } satisfies L);
  const syllabus =
    g.facts.find((f) => /programa|temario|temari/i.test(f.label.es))?.value ??
    ({ es: "No consta en la ficha", ca: "No consta a la fitxa" } satisfies L);
  const exam = g.parts.map((p) => `${tr(p.name, locale)}: ${tr(p.detail, locale)}`).join(" ");
  const psycho =
    g.psychoTypes.length > 0
      ? tr(g.psychoNote, locale) ||
        (locale === "ca"
          ? "La convocatòria inclou psicotècnics."
          : "La convocatoria incluye psicotécnicos.")
      : locale === "ca"
        ? "La guia no recull una prova psicotècnica puntuable."
        : "La guía no recoge una prueba psicotécnica puntuable.";
  return {
    slug,
    name: examShortName(g, locale),
    seats: tr(seats, locale),
    syllabus: tr(syllabus, locale),
    exam,
    psycho,
    hasCalc: !!getScoreCalculator(slug),
    hasPhysical: !!getPhysicalGuide(slug),
    verifiedOn: g.verifiedOn,
  };
}

export function compareSourceCorpus(): string {
  const chunks: string[] = [COMPARE_REVIEWED_ON, "27/12/2026"];
  for (const page of comparePages()) {
    for (const slug of page.examSlugs) {
      const g = getExamGuide(slug);
      if (!g) continue;
      chunks.push(g.intro.es, g.intro.ca, g.calendarNote.es, g.calendarNote.ca);
      for (const f of [...g.facts, ...g.calendar]) {
        chunks.push(f.label.es, f.label.ca, f.value.es, f.value.ca);
      }
      for (const p of g.parts) chunks.push(p.name.es, p.name.ca, p.detail.es, p.detail.ca);
      for (const faq of g.faq) chunks.push(faq.q.es, faq.a.es, faq.q.ca, faq.a.ca);
    }
  }
  return chunks.join("\n");
}
