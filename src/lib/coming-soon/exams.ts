/**
 * Fichas «próximamente» con datos de la convocatoria oficial (ADR-103).
 * Los textos viven aquí, en es y ca, para no tocar messages/es.json ni messages/ca.json.
 * Nada de plazas, fechas o requisitos que no esté en la fuente citada.
 */

export const COMING_SOON_SLUGS = [
  "auxiliar-administratiu-generalitat",
  "administratiu-generalitat",
  "gestion-procesal",
] as const;

export type ComingSoonSlug = (typeof COMING_SOON_SLUGS)[number];

export type L = { es: string; ca: string };

export type ComingSoonFact = { label: L; value: L };
export type ComingSoonPart = { name: L; detail: L };
export type ComingSoonFaq = { q: L; a: L };
export type ComingSoonLink = { slug: string; name: L; hint: L };

export type ComingSoonSheet = {
  slug: ComingSoonSlug;
  verifiedOn: string;
  category: "administracion" | "justicia";
  seoTitle: L;
  h1: L;
  seoDescription: L;
  intro: L;
  notice: L;
  facts: ComingSoonFact[];
  requirements: L[];
  parts: ComingSoonPart[];
  calendar: ComingSoonFact[];
  calendarNote: L;
  related: ComingSoonLink[];
  faq: ComingSoonFaq[];
  sources: { title: string; url: string }[];
};

const DOGC_870 = "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1035641";
const GENCAT_870 =
  "https://web.gencat.cat/ca/generalitat/treballar-generalitat/oposicions/funcionari/convocatoria-870";
const GENCAT_TEMARIS =
  "https://web.gencat.cat/ca/generalitat/treballar-generalitat/oposicions/dubtes-oposicions/suport-preparacio-oposicions";
const BOE_LIBRE = "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2025-27053";
const BOE_INTERNA = "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-85";
const JUSTICIA_GESTION =
  "https://www.mjusticia.gob.es/es/ciudadania/empleo-publico/acceso-libre/gesti%C3%B3n-pa-pjc15492025";

const openHint: L = {
  es: "Ya se puede practicar: test gratis y temas de muestra. El temario completo y los simulacros son Premium.",
  ca: "Ja es pot practicar: test gratuït i temes de mostra. El temari complet i els simulacres són Premium.",
};

const soonHint: L = {
  es: "Tampoco está en el catálogo activo. Puedes dejar el correo en su ficha.",
  ca: "Tampoc no és al catàleg actiu. Pots deixar el correu a la seva fitxa.",
};

const auxiliar: ComingSoonSheet = {
  slug: "auxiliar-administratiu-generalitat",
  verifiedOn: "2026-12-21",
  category: "administracion",
  seoTitle: {
    es: "Oposiciones Auxiliar Administrativo Generalitat 2026",
    ca: "Oposicions Auxiliar Administratiu Generalitat 2026",
  },
  h1: {
    es: "Oposiciones a Auxiliar Administrativo de la Generalitat (C2)",
    ca: "Oposicions a auxiliar administratiu/va de la Generalitat (C2)",
  },
  seoDescription: {
    es: "Convocatoria 870 de Auxiliar Administrativo de la Generalitat (C2): 114 plazas, ESO, catalán C1 y test de 75 preguntas. Aún no se practica aquí: deja tu correo y te avisamos.",
    ca: "Convocatòria 870 d'auxiliar administratiu/va de la Generalitat (C2): 114 places, ESO, català C1 i test de 75 preguntes. Encara no es practica aquí: deixa el correu i t'avisem.",
  },
  intro: {
    es: "Resumen del proceso 878 de la convocatoria 870 (Resolución PRE/212/2026, de 28 de enero, DOGC núm. 9595, de 2 de febrero de 2026): escala auxiliar administrativa del cuerpo auxiliar de administración de la Generalitat de Catalunya, grupo C, subgrupo C2. En OPOSAPRUEBA todavía no hay temario ni test de esta oposición.",
    ca: "Resum del procés 878 de la convocatòria 870 (Resolució PRE/212/2026, de 28 de gener, DOGC núm. 9595, de 2 de febrer de 2026): escala auxiliar administrativa del cos auxiliar d'administració de la Generalitat de Catalunya, grup C, subgrup C2. A OPOSAPRUEBA encara no hi ha temari ni tests d'aquesta oposició.",
  },
  notice: {
    es: "Esta ficha es informativa y el aviso por correo es gratis. No hay preparación de pago de esta oposición porque el contenido aún no está publicado.",
    ca: "Aquesta fitxa és informativa i l'avís per correu és gratuït. No hi ha preparació de pagament d'aquesta oposició perquè el contingut encara no està publicat.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "870, código de trámite 878 · Resolución PRE/212/2026",
        ca: "870, codi de tràmit 878 · Resolució PRE/212/2026",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "114: 63 de acceso libre (9 reservadas a discapacidad y 3 a discapacidad intelectual) y 51 de promoción interna (7 y 3 con esas reservas)",
        ca: "114: 63 de lliure accés (9 reservades a discapacitat i 3 a discapacitat intel·lectual) i 51 de promoció interna (7 i 3 amb aquestes reserves)",
      },
    },
    {
      label: { es: "Sistema", ca: "Sistema" },
      value: {
        es: "Concurso-oposición. La oposición vale hasta 60 puntos y el concurso hasta 40",
        ca: "Concurs-oposició. L'oposició val fins a 60 punts i el concurs fins a 40",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: {
        es: "Graduado en ESO, con las equivalencias de la Orden EDU/1603/2009",
        ca: "Graduat en ESO, amb les equivalències de l'Ordre EDU/1603/2009",
      },
    },
    {
      label: { es: "Idiomas", ca: "Llengües" },
      value: {
        es: "Catalán nivel de suficiencia (C1) y castellano C1",
        ca: "Català nivell de suficiència (C1) i castellà C1",
      },
    },
    {
      label: { es: "Temario", ca: "Temari" },
      value: {
        es: "El aprobado por la Resolución PRE/2423/2022, de 27 de julio (DOGC 8720). Rige la normativa vigente el día de la prueba",
        ca: "L'aprovat per la Resolució PRE/2423/2022, de 27 de juliol (DOGC 8720). Regeix la normativa vigent el dia de la prova",
      },
    },
  ],
  requirements: [
    {
      es: "Nacionalidad española o de otro Estado miembro de la Unión Europea, y los supuestos de familiares que recoge la base común 2.1.",
      ca: "Nacionalitat espanyola o d'un altre Estat membre de la Unió Europea, i els supòsits de familiars que recull la base comuna 2.1.",
    },
    {
      es: "Tener 16 años y no pasar de la edad de jubilación forzosa.",
      ca: "Tenir 16 anys i no passar de l'edat de jubilació forçosa.",
    },
    {
      es: "Título de graduado en educación secundaria obligatoria, o una equivalencia de la Orden EDU/1603/2009.",
      ca: "Títol de graduat en educació secundària obligatòria, o una equivalència de l'Ordre EDU/1603/2009.",
    },
    {
      es: "Catalán C1 y castellano C1. Quien no esté exento hace una prueba solo para acreditar el requisito, después de superar la oposición.",
      ca: "Català C1 i castellà C1. Qui no estigui exempt fa una prova només per acreditar el requisit, després de superar l'oposició.",
    },
    {
      es: "Capacidad funcional, no estar separado del servicio ni inhabilitado, y no ser ya funcionario de carrera de esta escala.",
      ca: "Capacitat funcional, no estar separat del servei ni inhabilitat, i no ser ja funcionari de carrera d'aquesta escala.",
    },
    {
      es: "La promoción interna de funcionarios exige ser del cuerpo subalterno y llevar al menos dos años de servicio activo en esa escala.",
      ca: "La promoció interna de funcionaris exigeix ser del cos subaltern i portar almenys dos anys de servei actiu en aquesta escala.",
    },
  ],
  parts: [
    {
      name: { es: "Acceso libre: un solo ejercicio", ca: "Lliure accés: un sol exercici" },
      detail: {
        es: "Test de 75 preguntas (más 7 de reserva) con 4 respuestas y una correcta: 35 de todo el temario y 40 prácticas, más las reservas. En blanco o con más de una marca no cuenta. Cada error resta un cuarto del valor de un acierto. 2 horas y 45 minutos. De 0 a 60 puntos (25 el bloque teórico y 35 el práctico). Para aprobar hacen falta 30, con al menos 12,5 y 17,5 en cada bloque.",
        ca: "Test de 75 preguntes (més 7 de reserva) amb 4 respostes i una de correcta: 35 de tot el temari i 40 de pràctiques, més les reserves. En blanc o amb més d'una marca no compta. Cada error resta un quart del valor d'un encert. 2 hores i 45 minuts. De 0 a 60 punts (25 el bloc teòric i 35 el pràctic). Per aprovar calen 30, amb almenys 12,5 i 17,5 a cada bloc.",
      },
    },
    {
      name: { es: "Promoción interna", ca: "Promoció interna" },
      detail: {
        es: "55 preguntas (más 5 de reserva) solo de los temas 4, 5, 9, 10, 11, 12, 13 y 14 del temario de la Resolución PRE/2423/2022: 25 teóricas y 30 prácticas. Misma penalización. 2 horas. De 0 a 60 (24 y 36). Mínimo 30, con al menos 12 y 18 en cada bloque.",
        ca: "55 preguntes (més 5 de reserva) només dels temes 4, 5, 9, 10, 11, 12, 13 i 14 del temari de la Resolució PRE/2423/2022: 25 de teòriques i 30 de pràctiques. Mateixa penalització. 2 hores. De 0 a 60 (24 i 36). Mínim 30, amb almenys 12 i 18 a cada bloc.",
      },
    },
    {
      name: { es: "Concurso", ca: "Concurs" },
      detail: {
        es: "Hasta 40 puntos, y solo si se ha superado la oposición. La convocatoria valora méritos conseguidos hasta el fin del plazo de solicitudes.",
        ca: "Fins a 40 punts, i només si s'ha superat l'oposició. La convocatòria valora mèrits aconseguits fins al final del termini de sol·licituds.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Publicación", ca: "Publicació" },
      value: {
        es: "DOGC núm. 9595, 2 de febrero de 2026",
        ca: "DOGC núm. 9595, 2 de febrer de 2026",
      },
    },
    {
      label: { es: "Solicitudes", ca: "Sol·licituds" },
      value: {
        es: "De las 9:00 del 3 de febrero a las 8:59 del 17 de febrero de 2026",
        ca: "De les 9:00 del 3 de febrer a les 8:59 del 17 de febrer de 2026",
      },
    },
  ],
  calendarNote: {
    es: "La fecha del ejercicio se publica después en el DOGC, con la lista definitiva de admitidos. No la damos aquí hasta citar ese anuncio. El plazo de instancias de esta convocatoria ya está cerrado.",
    ca: "La data de l'exercici es publica després al DOGC, amb la llista definitiva d'admesos. No la donem aquí fins a citar aquell anunci. El termini d'instàncies d'aquesta convocatòria ja està tancat.",
  },
  related: [
    {
      slug: "auxiliar-administrativo-estado",
      name: { es: "Auxiliar Administrativo del Estado", ca: "Auxiliar administratiu de l'Estat" },
      hint: openHint,
    },
    {
      slug: "auxilio-judicial",
      name: { es: "Auxilio Judicial", ca: "Auxili Judicial" },
      hint: openHint,
    },
    {
      slug: "administratiu-generalitat",
      name: {
        es: "Administrativo de la Generalitat (C1)",
        ca: "Administratiu/va de la Generalitat (C1)",
      },
      hint: soonHint,
    },
  ],
  faq: [
    {
      q: {
        es: "¿Cuántas plazas hay de Auxiliar Administrativo de la Generalitat?",
        ca: "Quantes places hi ha d'auxiliar administratiu de la Generalitat?",
      },
      a: {
        es: "La convocatoria 870, proceso 878, convoca 114 plazas: 63 de acceso libre y 51 de promoción interna. Las reservas de discapacidad van dentro de cada turno.",
        ca: "La convocatòria 870, procés 878, convoca 114 places: 63 de lliure accés i 51 de promoció interna. Les reserves de discapacitat van dins de cada torn.",
      },
    },
    {
      q: {
        es: "¿Qué titulación piden para el C2?",
        ca: "Quina titulació demanen per al C2?",
      },
      a: {
        es: "Graduado en ESO, o una titulación equivalente según la Orden EDU/1603/2009. También hace falta catalán C1 y castellano C1.",
        ca: "Graduat en ESO, o una titulació equivalent segons l'Ordre EDU/1603/2009. També cal català C1 i castellà C1.",
      },
    },
    {
      q: {
        es: "¿Cómo es el examen de acceso libre?",
        ca: "Com és l'examen de lliure accés?",
      },
      a: {
        es: "Un test de 75 preguntas más 7 de reserva, en 2 horas y 45 minutos. Cada error resta un cuarto de acierto. Hay que sacar 30 de 60, con mínimo en el bloque teórico y en el práctico.",
        ca: "Un test de 75 preguntes més 7 de reserva, en 2 hores i 45 minuts. Cada error resta un quart d'encert. Cal treure 30 de 60, amb mínim al bloc teòric i al pràctic.",
      },
    },
    {
      q: {
        es: "¿Ya se puede practicar en OPOSAPRUEBA?",
        ca: "Ja es pot practicar a OPOSAPRUEBA?",
      },
      a: {
        es: "No. Esta ficha es gratuita y solo resume la convocatoria. Cuando haya temario revisado, avisamos a quien deje el correo. Mientras, puedes hacer el test gratis de Auxiliar del Estado o de Auxilio Judicial.",
        ca: "No. Aquesta fitxa és gratuïta i només resumeix la convocatòria. Quan hi hagi temari revisat, avisem qui deixi el correu. Mentrestant, pots fer el test gratuït d'Auxiliar de l'Estat o d'Auxili Judicial.",
      },
    },
  ],
  sources: [
    { title: "Resolución PRE/212/2026 (DOGC núm. 9595)", url: DOGC_870 },
    { title: "Generalitat · convocatoria 870", url: GENCAT_870 },
    { title: "Generalitat · temarios de las pruebas", url: GENCAT_TEMARIS },
  ],
};

const administratiu: ComingSoonSheet = {
  slug: "administratiu-generalitat",
  verifiedOn: "2026-12-21",
  category: "administracion",
  seoTitle: {
    es: "Oposiciones Administrativo Generalitat C1 2026",
    ca: "Oposicions Administratiu Generalitat C1 2026",
  },
  h1: {
    es: "Oposiciones a Administrativo de la Generalitat (C1)",
    ca: "Oposicions a administratiu/va de la Generalitat (C1)",
  },
  seoDescription: {
    es: "Convocatoria 870 de Administrativo de la Generalitat (C1): 366 plazas, bachillerato o técnico, catalán C1 y test de 75 preguntas. Deja tu correo y te avisamos al abrirla.",
    ca: "Convocatòria 870 d'administratiu/va de la Generalitat (C1): 366 places, batxillerat o tècnic, català C1 i test de 75 preguntes. Deixa el correu i t'avisem en obrir-la.",
  },
  intro: {
    es: "Resumen del proceso 877 de la convocatoria 870 (Resolución PRE/212/2026, de 28 de enero, DOGC núm. 9595, de 2 de febrero de 2026): escala administrativa del cuerpo administrativo de la Generalitat de Catalunya, grupo C, subgrupo C1. En OPOSAPRUEBA todavía no hay temario ni test de esta oposición.",
    ca: "Resum del procés 877 de la convocatòria 870 (Resolució PRE/212/2026, de 28 de gener, DOGC núm. 9595, de 2 de febrer de 2026): escala administrativa del cos administratiu de la Generalitat de Catalunya, grup C, subgrup C1. A OPOSAPRUEBA encara no hi ha temari ni tests d'aquesta oposició.",
  },
  notice: {
    es: "Esta ficha es informativa y el aviso por correo es gratis. No hay preparación de pago de esta oposición porque el contenido aún no está publicado.",
    ca: "Aquesta fitxa és informativa i l'avís per correu és gratuït. No hi ha preparació de pagament d'aquesta oposició perquè el contingut encara no està publicat.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "870, código de trámite 877 · Resolución PRE/212/2026",
        ca: "870, codi de tràmit 877 · Resolució PRE/212/2026",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "366: 201 de acceso libre (22 reservadas a discapacidad y 11 a discapacidad intelectual) y 165 de promoción interna (19 y 10 con esas reservas)",
        ca: "366: 201 de lliure accés (22 reservades a discapacitat i 11 a discapacitat intel·lectual) i 165 de promoció interna (19 i 10 amb aquestes reserves)",
      },
    },
    {
      label: { es: "Sistema", ca: "Sistema" },
      value: {
        es: "Concurso-oposición. La oposición vale hasta 60 puntos y el concurso hasta 40",
        ca: "Concurs-oposició. L'oposició val fins a 60 punts i el concurs fins a 40",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: {
        es: "Bachiller o técnico, con las equivalencias de la Orden EDU/1603/2009",
        ca: "Batxiller o tècnic, amb les equivalències de l'Ordre EDU/1603/2009",
      },
    },
    {
      label: { es: "Idiomas", ca: "Llengües" },
      value: {
        es: "Catalán nivel de suficiencia (C1) y castellano C1",
        ca: "Català nivell de suficiència (C1) i castellà C1",
      },
    },
    {
      label: { es: "Temario", ca: "Temari" },
      value: {
        es: "El aprobado por la Resolución PRE/2423/2022, de 27 de julio (DOGC 8720). Rige la normativa vigente el día de la prueba",
        ca: "L'aprovat per la Resolució PRE/2423/2022, de 27 de juliol (DOGC 8720). Regeix la normativa vigent el dia de la prova",
      },
    },
  ],
  requirements: [
    {
      es: "Nacionalidad española o de otro Estado miembro de la Unión Europea, y los supuestos de familiares que recoge la base común 2.1.",
      ca: "Nacionalitat espanyola o d'un altre Estat membre de la Unió Europea, i els supòsits de familiars que recull la base comuna 2.1.",
    },
    {
      es: "Tener 16 años y no pasar de la edad de jubilación forzosa.",
      ca: "Tenir 16 anys i no passar de l'edat de jubilació forçosa.",
    },
    {
      es: "Titulación oficial de bachiller o de técnico. También se aplica la Orden EDU/1603/2009.",
      ca: "Titulació oficial de batxiller o de tècnic. També s'aplica l'Ordre EDU/1603/2009.",
    },
    {
      es: "Catalán C1 y castellano C1. Quien no esté exento hace una prueba solo para acreditar el requisito, después de superar la oposición.",
      ca: "Català C1 i castellà C1. Qui no estigui exempt fa una prova només per acreditar el requisit, després de superar l'oposició.",
    },
    {
      es: "Capacidad funcional, no estar separado del servicio ni inhabilitado, y no ser ya funcionario de carrera de esta escala.",
      ca: "Capacitat funcional, no estar separat del servei ni inhabilitat, i no ser ja funcionari de carrera d'aquesta escala.",
    },
    {
      es: "La promoción interna de funcionarios exige ser de la escala auxiliar administrativa (C2) y llevar al menos dos años de servicio activo. Hay una excepción de titulación para quien lleve diez años en el C2.",
      ca: "La promoció interna de funcionaris exigeix ser de l'escala auxiliar administrativa (C2) i portar almenys dos anys de servei actiu. Hi ha una excepció de titulació per a qui porti deu anys al C2.",
    },
  ],
  parts: [
    {
      name: { es: "Acceso libre: un solo ejercicio", ca: "Lliure accés: un sol exercici" },
      detail: {
        es: "El mismo formato que el C2: 75 preguntas (más 7 de reserva), 35 de todo el temario y 40 prácticas. Cada error resta un cuarto de acierto. 2 horas y 45 minutos. De 0 a 60. Mínimo 30, con 12,5 en la parte teórica y 17,5 en la práctica.",
        ca: "El mateix format que el C2: 75 preguntes (més 7 de reserva), 35 de tot el temari i 40 de pràctiques. Cada error resta un quart d'encert. 2 hores i 45 minuts. De 0 a 60. Mínim 30, amb 12,5 a la part teòrica i 17,5 a la pràctica.",
      },
    },
    {
      name: { es: "Promoción interna", ca: "Promoció interna" },
      detail: {
        es: "55 preguntas (más 5 de reserva) de los temas 5, 7, 9, 12, 13, 14, 15, 16, 21, 22, 23, 24 y 25 del temario de la Resolución PRE/2423/2022. 2 horas. De 0 a 60 (24 teóricas y 36 prácticas). Mínimo 30, con al menos 12 y 18.",
        ca: "55 preguntes (més 5 de reserva) dels temes 5, 7, 9, 12, 13, 14, 15, 16, 21, 22, 23, 24 i 25 del temari de la Resolució PRE/2423/2022. 2 hores. De 0 a 60 (24 de teòriques i 36 de pràctiques). Mínim 30, amb almenys 12 i 18.",
      },
    },
    {
      name: { es: "Concurso", ca: "Concurs" },
      detail: {
        es: "Hasta 40 puntos, y solo si se ha superado la oposición. Los méritos son los conseguidos hasta el fin del plazo de solicitudes.",
        ca: "Fins a 40 punts, i només si s'ha superat l'oposició. Els mèrits són els aconseguits fins al final del termini de sol·licituds.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Publicación", ca: "Publicació" },
      value: {
        es: "DOGC núm. 9595, 2 de febrero de 2026",
        ca: "DOGC núm. 9595, 2 de febrer de 2026",
      },
    },
    {
      label: { es: "Solicitudes", ca: "Sol·licituds" },
      value: {
        es: "De las 9:00 del 3 de febrero a las 8:59 del 17 de febrero de 2026",
        ca: "De les 9:00 del 3 de febrer a les 8:59 del 17 de febrer de 2026",
      },
    },
  ],
  calendarNote: {
    es: "La fecha del ejercicio se publica después en el DOGC, con la lista definitiva de admitidos. No la damos aquí hasta citar ese anuncio. El plazo de instancias de esta convocatoria ya está cerrado.",
    ca: "La data de l'exercici es publica després al DOGC, amb la llista definitiva d'admesos. No la donem aquí fins a citar aquell anunci. El termini d'instàncies d'aquesta convocatòria ja està tancat.",
  },
  related: [
    {
      slug: "administrativo-estado",
      name: { es: "Administrativo del Estado", ca: "Administratiu de l'Estat" },
      hint: openHint,
    },
    {
      slug: "tramitacion-procesal",
      name: {
        es: "Tramitación Procesal y Administrativa",
        ca: "Tramitació Processal i Administrativa",
      },
      hint: openHint,
    },
    {
      slug: "auxiliar-administratiu-generalitat",
      name: {
        es: "Auxiliar Administrativo de la Generalitat (C2)",
        ca: "Auxiliar administratiu/va de la Generalitat (C2)",
      },
      hint: soonHint,
    },
  ],
  faq: [
    {
      q: {
        es: "¿Cuántas plazas hay de Administrativo de la Generalitat?",
        ca: "Quantes places hi ha d'administratiu de la Generalitat?",
      },
      a: {
        es: "El proceso 877 de la convocatoria 870 convoca 366 plazas: 201 de acceso libre y 165 de promoción interna.",
        ca: "El procés 877 de la convocatòria 870 convoca 366 places: 201 de lliure accés i 165 de promoció interna.",
      },
    },
    {
      q: {
        es: "¿Qué titulación piden para el C1?",
        ca: "Quina titulació demanen per al C1?",
      },
      a: {
        es: "Bachiller o técnico, con las equivalencias de la Orden EDU/1603/2009. También catalán C1 y castellano C1.",
        ca: "Batxiller o tècnic, amb les equivalències de l'Ordre EDU/1603/2009. També català C1 i castellà C1.",
      },
    },
    {
      q: {
        es: "¿El examen del C1 es distinto del de Auxiliar?",
        ca: "L'examen del C1 és diferent del d'auxiliar?",
      },
      a: {
        es: "El acceso libre tiene el mismo formato (75 preguntas, 2 horas y 45 minutos, mínimo 30 de 60), pero el temario es el de la escala administrativa. En promoción interna entran otros temas, los que lista la convocatoria.",
        ca: "El lliure accés té el mateix format (75 preguntes, 2 hores i 45 minuts, mínim 30 de 60), però el temari és el de l'escala administrativa. En promoció interna entren altres temes, els que llista la convocatòria.",
      },
    },
    {
      q: {
        es: "¿Ya se puede practicar en OPOSAPRUEBA?",
        ca: "Ja es pot practicar a OPOSAPRUEBA?",
      },
      a: {
        es: "No. La ficha y el aviso son gratis. Cuando publiquemos temario revisado, escribimos a quien lo haya pedido. Mientras, puedes preparar Administrativo del Estado o Tramitación Procesal, que sí tienen test gratis.",
        ca: "No. La fitxa i l'avís són gratuïts. Quan publiquem temari revisat, escrivim a qui ho hagi demanat. Mentrestant, pots preparar Administratiu de l'Estat o Tramitació Processal, que sí que tenen test gratuït.",
      },
    },
  ],
  sources: [
    { title: "Resolución PRE/212/2026 (DOGC núm. 9595)", url: DOGC_870 },
    { title: "Generalitat · convocatoria 870", url: GENCAT_870 },
    { title: "Generalitat · temarios de las pruebas", url: GENCAT_TEMARIS },
  ],
};

const gestion: ComingSoonSheet = {
  slug: "gestion-procesal",
  verifiedOn: "2026-12-21",
  category: "justicia",
  seoTitle: {
    es: "Oposiciones Gestión Procesal 2026: 725 plazas",
    ca: "Oposicions Gestió Processal 2026: 725 places",
  },
  h1: {
    es: "Oposiciones a Gestión Procesal y Administrativa",
    ca: "Oposicions a Gestió Processal i Administrativa",
  },
  seoDescription: {
    es: "Turno libre de Gestión Procesal (Orden PJC/1549/2025): 725 plazas, tres ejercicios y 68 temas. Aún no se practica aquí. Deja tu correo y te avisamos al abrirla.",
    ca: "Torn lliure de Gestió Processal (Ordre PJC/1549/2025): 725 places, tres exercicis i 68 temes. Encara no es practica aquí. Deixa el correu i t'avisem en obrir-la.",
  },
  intro: {
    es: "Resumen del turno libre del Cuerpo de Gestión Procesal y Administrativa de la Administración de Justicia (Orden PJC/1549/2025, de 22 de diciembre, BOE-A-2025-27053). Es el mismo proceso que convoca Tramitación Procesal y Auxilio Judicial, con ejercicios y temario propios. En OPOSAPRUEBA todavía no hay temario ni test de Gestión.",
    ca: "Resum del torn lliure del Cos de Gestió Processal i Administrativa de l'Administració de Justícia (Ordre PJC/1549/2025, de 22 de desembre, BOE-A-2025-27053). És el mateix procés que convoca Tramitació Processal i Auxili Judicial, amb exercicis i temari propis. A OPOSAPRUEBA encara no hi ha temari ni tests de Gestió.",
  },
  notice: {
    es: "Esta ficha es informativa y el aviso por correo es gratis. No hay preparación de pago de Gestión Procesal porque el contenido aún no está publicado.",
    ca: "Aquesta fitxa és informativa i l'avís per correu és gratuït. No hi ha preparació de pagament de Gestió Processal perquè el contingut encara no està publicat.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "Orden PJC/1549/2025, de 22 de diciembre (BOE de 30 de diciembre)",
        ca: "Ordre PJC/1549/2025, de 22 de desembre (BOE de 30 de desembre)",
      },
    },
    {
      label: { es: "Plazas de turno libre", ca: "Places de torn lliure" },
      value: {
        es: "725 (652 de cupo general y 73 reservadas a discapacidad). En Cataluña, 124 (112 y 12)",
        ca: "725 (652 de cupó general i 73 reservades a discapacitat). A Catalunya, 124 (112 i 12)",
      },
    },
    {
      label: { es: "Promoción interna", ca: "Promoció interna" },
      value: {
        es: "Proceso aparte: Orden PJC/1572/2025 (BOE-A-2026-85), 363 plazas por concurso-oposición",
        ca: "Procés a part: Ordre PJC/1572/2025 (BOE-A-2026-85), 363 places per concurs-oposició",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: {
        es: "Grado, licenciatura, diplomatura, ingeniería técnica, arquitectura técnica o equivalente",
        ca: "Grau, llicenciatura, diplomatura, enginyeria tècnica, arquitectura tècnica o equivalent",
      },
    },
    {
      label: { es: "Nacionalidad", ca: "Nacionalitat" },
      value: { es: "Española", ca: "Espanyola" },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "68 temas del anexo VI.a: organización, derecho procesal civil, penal, contencioso, laboral y concursal",
        ca: "68 temes de l'annex VI.a: organització, dret processal civil, penal, contenciós, laboral i concursal",
      },
    },
  ],
  requirements: [
    {
      es: "Nacionalidad española.",
      ca: "Nacionalitat espanyola.",
    },
    {
      es: "Tener 16 años y no haber llegado a la edad de jubilación forzosa.",
      ca: "Tenir 16 anys i no haver arribat a l'edat de jubilació forçosa.",
    },
    {
      es: "Título de Grado, licenciado, diplomado universitario, ingeniero técnico, arquitecto técnico o equivalente. Si es extranjero, hace falta homologación o equivalencia.",
      ca: "Títol de grau, llicenciat, diplomat universitari, enginyer tècnic, arquitecte tècnic o equivalent. Si és estranger, cal homologació o equivalència.",
    },
    {
      es: "Capacidad funcional para el cuerpo. No estar condenado por delito doloso a pena de prisión, salvo cancelación o rehabilitación. No estar separado del servicio ni inhabilitado.",
      ca: "Capacitat funcional per al cos. No estar condemnat per delicte dolós a pena de presó, llevat de cancel·lació o rehabilitació. No estar separat del servei ni inhabilitat.",
    },
    {
      es: "No ser ya funcionario de carrera de este cuerpo. Solo se puede participar por un ámbito territorial.",
      ca: "No ser ja funcionari de carrera d'aquest cos. Només es pot participar per un àmbit territorial.",
    },
  ],
  parts: [
    {
      name: { es: "Primer ejercicio (test)", ca: "Primer exercici (test)" },
      detail: {
        es: "100 preguntas de 4 opciones sobre el programa (más 4 de reserva), 100 minutos. Cada acierto vale 0,60. El error y la respuesta múltiple restan 0,15. En blanco no puntúa. De 0 a 60. Mínimo 30. Eliminatorio.",
        ca: "100 preguntes de 4 opcions sobre el programa (més 4 de reserva), 100 minuts. Cada encert val 0,60. L'error i la resposta múltiple resten 0,15. En blanc no puntua. De 0 a 60. Mínim 30. Eliminatori.",
      },
    },
    {
      name: { es: "Segundo ejercicio (caso práctico)", ca: "Segon exercici (cas pràctic)" },
      detail: {
        es: "10 preguntas tipo test de un caso (más 2 de reserva), 30 minutos. Cada acierto vale 1,5 y el error o la respuesta múltiple restan 0,30. De 0 a 15. Mínimo 7,5. Eliminatorio.",
        ca: "10 preguntes tipus test d'un cas (més 2 de reserva), 30 minuts. Cada encert val 1,5 i l'error o la resposta múltiple resten 0,30. De 0 a 15. Mínim 7,5. Eliminatori.",
      },
    },
    {
      name: { es: "Tercer ejercicio (desarrollo)", ca: "Tercer exercici (desenvolupament)" },
      detail: {
        es: "Cinco preguntas escritas, sin textos, de los temas 17 a 39 y 43 a 67. 45 minutos. De 0 a 25, con un máximo de 5 por pregunta. Mínimo 12,5. La nota del tribunal descarta la puntuación más alta y la más baja de sus miembros y promedia el resto. Los tres ejercicios son el mismo día, uno detrás de otro.",
        ca: "Cinc preguntes escrites, sense textos, dels temes 17 a 39 i 43 a 67. 45 minuts. De 0 a 25, amb un màxim de 5 per pregunta. Mínim 12,5. La nota del tribunal descarta la puntuació més alta i la més baixa dels seus membres i en fa la mitjana de la resta. Els tres exercicis són el mateix dia, l'un darrere l'altre.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Publicación", ca: "Publicació" },
      value: {
        es: "BOE núm. 314, 30 de diciembre de 2025",
        ca: "BOE núm. 314, 30 de desembre de 2025",
      },
    },
    {
      label: { es: "Solicitudes", ca: "Sol·licituds" },
      value: {
        es: "Veinte días hábiles desde el día siguiente al de la publicación en el BOE",
        ca: "Vint dies hàbils des de l'endemà de la publicació al BOE",
      },
    },
  ],
  calendarNote: {
    es: "La orden dice que los ejercicios de cada cuerpo se hacen el mismo día en todas las sedes, y que la fecha se publica en el BOE. No fijamos aquí el día del examen de Gestión hasta citar esa resolución. La lengua oficial autonómica, si se valora, es una prueba aparte y solo sirve para el destino.",
    ca: "L'ordre diu que els exercicis de cada cos es fan el mateix dia a totes les seus, i que la data es publica al BOE. No fixem aquí el dia de l'examen de Gestió fins a citar aquesta resolució. La llengua oficial autonòmica, si es valora, és una prova a part i només serveix per a la destinació.",
  },
  related: [
    {
      slug: "tramitacion-procesal",
      name: {
        es: "Tramitación Procesal y Administrativa",
        ca: "Tramitació Processal i Administrativa",
      },
      hint: openHint,
    },
    {
      slug: "auxilio-judicial",
      name: { es: "Auxilio Judicial", ca: "Auxili Judicial" },
      hint: openHint,
    },
    {
      slug: "administrativo-estado",
      name: { es: "Administrativo del Estado", ca: "Administratiu de l'Estat" },
      hint: openHint,
    },
  ],
  faq: [
    {
      q: {
        es: "¿Cuántas plazas hay de Gestión Procesal en el turno libre?",
        ca: "Quantes places hi ha de Gestió Processal al torn lliure?",
      },
      a: {
        es: "725 plazas en la Orden PJC/1549/2025, de las que 73 son de reserva por discapacidad. En el ámbito de Cataluña hay 124. La promoción interna es otra orden y suma 363 plazas.",
        ca: "725 places a l'Ordre PJC/1549/2025, de les quals 73 són de reserva per discapacitat. A l'àmbit de Catalunya n'hi ha 124. La promoció interna és una altra ordre i suma 363 places.",
      },
    },
    {
      q: {
        es: "¿Cómo es el examen de Gestión Procesal?",
        ca: "Com és l'examen de Gestió Processal?",
      },
      a: {
        es: "Tres ejercicios el mismo día: un test de 100 preguntas en 100 minutos (mínimo 30 de 60), un caso de 10 preguntas en 30 minutos (mínimo 7,5 de 15) y cinco preguntas de desarrollo en 45 minutos (mínimo 12,5 de 25).",
        ca: "Tres exercicis el mateix dia: un test de 100 preguntes en 100 minuts (mínim 30 de 60), un cas de 10 preguntes en 30 minuts (mínim 7,5 de 15) i cinc preguntes de desenvolupament en 45 minuts (mínim 12,5 de 25).",
      },
    },
    {
      q: {
        es: "¿Cuántos temas tiene Gestión Procesal?",
        ca: "Quants temes té Gestió Processal?",
      },
      a: {
        es: "68 temas, en el anexo VI.a de la Orden PJC/1549/2025. El tercer ejercicio se limita a los temas 17 a 39 y 43 a 67.",
        ca: "68 temes, a l'annex VI.a de l'Ordre PJC/1549/2025. El tercer exercici es limita als temes 17 a 39 i 43 a 67.",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos en Gestión Procesal?",
        ca: "Hi ha psicotècnics a Gestió Processal?",
      },
      a: {
        es: "No. El turno libre de esta orden no incluye prueba psicotécnica.",
        ca: "No. El torn lliure d'aquesta ordre no inclou cap prova psicotècnica.",
      },
    },
    {
      q: {
        es: "¿Ya se puede practicar en OPOSAPRUEBA?",
        ca: "Ja es pot practicar a OPOSAPRUEBA?",
      },
      a: {
        es: "No. La ficha y el aviso son gratis. Tramitación Procesal y Auxilio Judicial, de la misma orden, sí se pueden practicar: tienen test gratis y el resto del temario es Premium.",
        ca: "No. La fitxa i l'avís són gratuïts. Tramitació Processal i Auxili Judicial, de la mateixa ordre, sí que es poden practicar: tenen test gratuït i la resta del temari és Premium.",
      },
    },
  ],
  sources: [
    { title: "Orden PJC/1549/2025 (BOE-A-2025-27053)", url: BOE_LIBRE },
    { title: "Orden PJC/1572/2025, promoción interna (BOE-A-2026-85)", url: BOE_INTERNA },
    { title: "Ministerio de Justicia · Gestión Procesal (PJC/1549/2025)", url: JUSTICIA_GESTION },
  ],
};

const SHEETS = {
  "auxiliar-administratiu-generalitat": auxiliar,
  "administratiu-generalitat": administratiu,
  "gestion-procesal": gestion,
} satisfies Record<ComingSoonSlug, ComingSoonSheet>;

export function isComingSoonSheet(slug: string): slug is ComingSoonSlug {
  return (COMING_SOON_SLUGS as readonly string[]).includes(slug);
}

export function getComingSoonSheet(slug: string): ComingSoonSheet | undefined {
  return isComingSoonSheet(slug) ? SHEETS[slug] : undefined;
}

export function comingSoonSheets(): ComingSoonSheet[] {
  return COMING_SOON_SLUGS.map((slug) => SHEETS[slug]);
}

export function pick(locale: string, text: L): string {
  return locale === "ca" ? text.ca : text.es;
}
