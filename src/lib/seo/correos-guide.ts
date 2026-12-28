import type { ExamGuide } from "./exam-guides";

const BASES = "https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf";

/** Guía de Correos · Personal laboral. Datos de las bases de 14/10/2022 y de correos.com a 28/12/2026. */
export const correosPersonalLaboral: ExamGuide = {
  slug: "correos-personal-laboral",
  verifiedOn: "2026-12-28",
  h1: {
    es: "Oposiciones a Correos · Personal laboral",
    ca: "Oposicions a Correus · Personal laboral",
  },
  seoTitle: {
    es: "Oposiciones Correos: temario, test y psicotécnicos",
    ca: "Oposicions Correus: temari, test i psicotècnics",
  },
  seoDescription: {
    es: "Personal laboral fijo de Correos: 12 temas, test de 100 preguntas y 10 psicotécnicas. A 28/12/2026 no hay convocatoria nueva publicada.",
    ca: "Personal laboral fix de Correus: 12 temes, test de 100 preguntes i 10 psicotècniques. A 28/12/2026 no hi ha convocatòria nova publicada.",
  },
  intro: {
    es: "Resumen del ingreso de personal laboral fijo del Grupo IV de Correos (reparto, clasificación y atención al cliente) con los datos del primer desarrollo de las bases de 14/10/2022. Aquella convocatoria ofreció 7.757 puestos y el examen fue el 7/05/2023. A 28/12/2026 Correos no ha publicado bases, plazas ni fecha de una convocatoria nueva: lo que practiques aquí sigue el último formato oficial y se actualizará cuando salgan las bases siguientes.",
    ca: "Resum de l'ingrés de personal laboral fix del grup IV de Correus (repartiment, classificació i atenció al client) amb les dades del primer desenvolupament de les bases de 14/10/2022. Aquella convocatòria va oferir 7.757 llocs i l'examen va ser el 7/05/2023. A 28/12/2026 Correus no ha publicat bases, places ni data d'una convocatòria nova: el que practiquis aquí segueix l'últim format oficial i s'actualitzarà quan surtin les bases següents.",
  },
  facts: [
    {
      label: { es: "Última convocatoria", ca: "Última convocatòria" },
      value: {
        es: "Bases generales 27/05/2022 y primer desarrollo 14/10/2022 (web de Correos)",
        ca: "Bases generals 27/05/2022 i primer desenvolupament 14/10/2022 (web de Correus)",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "7.757 puestos de personal laboral fijo del Grupo IV en la última convocatoria. No hay cifra oficial de una convocatoria nueva a 28/12/2026",
        ca: "7.757 llocs de personal laboral fix del grup IV a l'última convocatòria. No hi ha xifra oficial d'una convocatòria nova a 28/12/2026",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: {
        es: "ESO, Graduado Escolar o equivalente, o conocimientos y experiencia equivalentes según el convenio",
        ca: "ESO, Graduat Escolar o equivalent, o coneixements i experiència equivalents segons el conveni",
      },
    },
    {
      label: { es: "Temario", ca: "Temari" },
      value: {
        es: "12 temas del Anexo III del primer desarrollo de 14/10/2022",
        ca: "12 temes de l'annex III del primer desenvolupament de 14/10/2022",
      },
    },
  ],
  parts: [
    {
      name: { es: "Test de la última convocatoria", ca: "Test de l'última convocatòria" },
      detail: {
        es: "100 preguntas con 4 opciones y una correcta, más 10 de reserva, en 110 minutos. 90 de temario y 10 psicotécnicas. Cada acierto valía 0,60 puntos (máximo 60). Los errores no restaban. Mínimo: 55 aciertos en Reparto/Agente y 60 en Atención al Cliente.",
        ca: "100 preguntes amb 4 opcions i una de correcta, més 10 de reserva, en 110 minuts. 90 de temari i 10 psicotècniques. Cada encert valia 0,60 punts (màxim 60). Els errors no restaven. Mínim: 55 encerts a Repartiment/Agent i 60 a Atenció al Client.",
      },
    },
    {
      name: { es: "Concurso de méritos", ca: "Concurs de mèrits" },
      detail: {
        es: "Hasta 40 puntos, solo para quien superaba el test: antigüedad en Correos, puesto en la provincia, bolsa de empleo, cursos, titulación, permiso de conducir e idiomas, según el puesto.",
        ca: "Fins a 40 punts, només per a qui superava el test: antiguitat a Correus, lloc a la província, borsa d'ocupació, cursos, titulació, permís de conduir i idiomes, segons el lloc.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Último examen", ca: "Últim examen" },
      value: { es: "7/05/2023", ca: "7/05/2023" },
    },
    {
      label: { es: "Mínimo Reparto/Agente", ca: "Mínim Repartiment/Agent" },
      value: { es: "55,00 aciertos", ca: "55,00 encerts" },
    },
    {
      label: { es: "Mínimo Atención al Cliente", ca: "Mínim Atenció al Client" },
      value: { es: "60,00 aciertos", ca: "60,00 encerts" },
    },
    {
      label: { es: "Siguiente convocatoria", ca: "Convocatòria següent" },
      value: {
        es: "Sin bases, plazas ni fecha publicadas a 28/12/2026",
        ca: "Sense bases, places ni data publicades a 28/12/2026",
      },
    },
  ],
  calendarNote: {
    es: "Correos publica sus convocatorias en correos.com y en administracion.gob.es, no en el BOE. A 28/12/2026 Personas y talento y el portal de empleo no muestran una convocatoria de ingreso de personal fijo abierta.",
    ca: "Correus publica les convocatòries a correos.com i a administracion.gob.es, no al BOE. A 28/12/2026 Persones i talent i el portal d'ocupació no mostren una convocatòria d'ingrés de personal fix oberta.",
  },
  psychoTypes: [
    "series",
    "numeric",
    "analogies",
    "attention",
    "letters",
    "synonyms",
    "antonyms",
    "spelling",
  ],
  psychoNote: {
    es: "La última convocatoria incluía 10 preguntas psicotécnicas dentro del mismo test de 110 minutos. Las bases no detallan los tipos: aquí se practican series, cálculo, analogías, atención, letras, sinónimos, antónimos y ortografía.",
    ca: "L'última convocatòria incloïa 10 preguntes psicotècniques dins del mateix test de 110 minuts. Les bases no detallen els tipus: aquí es practiquen sèries, càlcul, analogies, atenció, lletres, sinònims, antònims i ortografia.",
  },
  faq: [
    {
      q: {
        es: "¿Hay convocatoria de Correos abierta ahora?",
        ca: "Hi ha convocatòria de Correus oberta ara?",
      },
      a: {
        es: "No. A 28/12/2026 no hay bases, plazas ni fecha de examen de una convocatoria nueva de personal laboral fijo. La última fue la de 7.757 puestos, con examen el 7/05/2023.",
        ca: "No. A 28/12/2026 no hi ha bases, places ni data d'examen d'una convocatòria nova de personal laboral fix. L'última va ser la de 7.757 llocs, amb examen el 7/05/2023.",
      },
    },
    {
      q: { es: "¿Cómo era el examen de Correos?", ca: "Com era l'examen de Correus?" },
      a: {
        es: "Un test presencial de 100 preguntas (90 de temario y 10 psicotécnicas) en 110 minutos, sin penalización. Había dos pruebas: Reparto/Agente (mínimo 55 aciertos) y Atención al Cliente (mínimo 60).",
        ca: "Un test presencial de 100 preguntes (90 de temari i 10 psicotècniques) en 110 minuts, sense penalització. Hi havia dues proves: Repartiment/Agent (mínim 55 encerts) i Atenció al Client (mínim 60).",
      },
    },
    {
      q: { es: "¿Qué temario entra en Correos?", ca: "Quin temari entra a Correus?" },
      a: {
        es: "12 temas: marco postal y Grupo Correos; personas, igualdad y prevención; productos de comunicación y paquetería; oficinas y servicios financieros; nuevas líneas de negocio; herramientas; admisión; tratamiento y transporte; distribución y entrega; cliente y calidad; internacional y aduanas; y cumplimiento normativo.",
        ca: "12 temes: marc postal i Grup Correus; persones, igualtat i prevenció; productes de comunicació i paqueteria; oficines i serveis financers; noves línies de negoci; eines; admissió; tractament i transport; distribució i lliurament; client i qualitat; internacional i duanes; i compliment normatiu.",
      },
    },
    {
      q: {
        es: "¿Dónde se publican las bases de Correos?",
        ca: "On es publiquen les bases de Correus?",
      },
      a: {
        es: "En la web de Correos y en administracion.gob.es. No salen en el BOE. La inscripción de la última convocatoria se gestionó en la plataforma de procesos masivos de Correos.",
        ca: "Al web de Correus i a administracion.gob.es. No surten al BOE. La inscripció de l'última convocatòria es va gestionar a la plataforma de processos massius de Correus.",
      },
    },
  ],
  sources: [
    {
      title: "Primer desarrollo de las bases de ingreso, Grupo IV (Correos, 14/10/2022)",
      url: BASES,
    },
    {
      title: "Correos · Personas y talento",
      url: "https://www.correos.com/personas-y-talento/",
    },
    {
      title: "Ley 43/2010, del servicio postal universal (BOE)",
      url: "https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139",
    },
    {
      title: "Correos · Sala de prensa, empleo",
      url: "https://www.correos.com/press-release-category/empleo/",
    },
  ],
};
