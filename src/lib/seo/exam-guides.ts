import type { PsychoType } from "@/lib/learning/psycho/types";
import { correosPersonalLaboral } from "./correos-guide";

/**
 * Guías públicas de cada oposición (ADR-025). Solo datos de fuentes oficiales ya
 * verificadas en docs/research/ (fecha en `verifiedOn`). Si cambia la convocatoria,
 * se actualiza aquí y en el documento de investigación. No incluir cifras de
 * terceros, testimonios ni resultados de alumnos.
 */
export type L = { es: string; ca: string };

export type ExamFact = { label: L; value: L };
export type ExamPart = { name: L; detail: L };
export type ExamFaq = { q: L; a: L };
export type ExamGuide = {
  slug: string;
  verifiedOn: string;
  seoTitle: L;
  /** Título visible (h1) de la ficha. */
  h1: L;
  seoDescription: L;
  intro: L;
  facts: ExamFact[];
  parts: ExamPart[];
  /** Fechas del calendario oficial (previsión) o hitos ya celebrados. */
  calendar: ExamFact[];
  calendarNote: L;
  /** Tipos de psicotécnico de OPOSAPRUEBA relacionados con el examen. */
  psychoTypes: PsychoType[];
  psychoNote: L;
  faq: ExamFaq[];
  sources: { title: string; url: string }[];
};

const mossos: ExamGuide = {
  slug: "mossos-esquadra",
  verifiedOn: "2026-12-27",
  h1: {
    es: "Oposiciones a Mossos d'Esquadra 2026-2027",
    ca: "Oposicions a Mossos d'Esquadra 2026-2027",
  },
  seoTitle: {
    es: "Oposiciones Mossos d'Esquadra 2026-2027: examen, temario y test",
    ca: "Oposicions Mossos d'Esquadra 2026-2027: examen, temari i tests",
  },
  seoDescription: {
    es: "Mossos 2026-2027: la convocatoria 46/26 (1.587 plazas) sigue en curso. Primera prueba, temario de la Guia d'estudi y fuentes oficiales.",
    ca: "Mossos 2026-2027: la convocatòria 46/26 (1.587 places) continua. Primera prova, temari de la Guia d'estudi i fonts oficials.",
  },
  intro: {
    es: "Resumen de las oposiciones a Mossos d'Esquadra en el tránsito 2026-2027. La convocatoria 46/26 (Resolució ISP/1763/2026) sigue en curso: la primera prueba se hizo el 17 de octubre de 2026 y el 17 de noviembre se publicaron sus resultados y la convocatoria a la prueba física. La convocatoria de 2027 aún no está publicada en el DOGC: no hay bases, plazas ni fechas oficiales. El examen de conocimientos es en catalán y sale de la Guia d'estudi de junio de 2026. Lo que practiques aquí sirve para la 46/26 y para cuando se publique la siguiente.",
    ca: "Resum de les oposicions a Mossos d'Esquadra en el trànsit 2026-2027. La convocatòria 46/26 (Resolució ISP/1763/2026) continua: la primera prova es va fer el 17 d'octubre de 2026 i el 17 de novembre se'n van publicar els resultats i la convocatòria a la prova física. La convocatòria del 2027 encara no és publicada al DOGC: no hi ha bases, places ni dates oficials. L'examen de coneixements és en català i surt de la Guia d'estudi de juny de 2026. El que practiquis aquí serveix per a la 46/26 i per quan es publiqui la següent.",
  },
  facts: [
    {
      label: { es: "Bases", ca: "Bases" },
      value: {
        es: "Resolució ISP/1763/2026, de 3 de junio (DOGC 08/06/2026)",
        ca: "Resolució ISP/1763/2026, de 3 de juny (DOGC 08/06/2026)",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "1.587, de las cuales 634 reservadas a mujeres",
        ca: "1.587, de les quals 634 reservades a dones",
      },
    },
    {
      label: { es: "Puntuación de la 1.ª prueba", ca: "Puntuació de la 1a prova" },
      value: { es: "De 0 a 23 puntos", ca: "De 0 a 23 punts" },
    },
    {
      label: { es: "Temario", ca: "Temari" },
      value: {
        es: "Guia d'estudi, 1.ª edición, junio de 2026: 20 temas en los àmbits A, B y C, más actualidad (àmbit D)",
        ca: "Guia d'estudi, 1a edició, juny de 2026: 20 temes als àmbits A, B i C, més actualitat (àmbit D)",
      },
    },
  ],
  parts: [
    {
      name: { es: "Conocimientos", ca: "Coneixements" },
      detail: {
        es: "30 preguntas con 4 opciones y una correcta, 35 minutos. Cada error resta 1/4 y en blanco no resta. Nota de 0 a 10, mínimo 4.",
        ca: "30 preguntes amb 4 opcions i una de correcta, 35 minuts. Cada error resta 1/4 i en blanc no resta. Nota de 0 a 10, mínim 4.",
      },
    },
    {
      name: { es: "Aptitudes (psicotécnico)", ca: "Aptituds (psicotècnic)" },
      detail: {
        es: "80 preguntas en 35 minutos, sin penalización. Evalúa razonamiento abstracto y espacial y aptitud verbal, numérica y perceptiva. Nota de 0 a 10, mínimo 5.",
        ca: "80 preguntes en 35 minuts, sense penalització. Avalua raonament abstracte i espacial i aptitud verbal, numèrica i perceptiva. Nota de 0 a 10, mínim 5.",
      },
    },
    {
      name: { es: "Idiomas (voluntaria)", ca: "Idiomes (voluntària)" },
      detail: {
        es: "6 preguntas por idioma; cada error resta 1/4. 0,25 puntos por acierto, hasta 3 puntos.",
        ca: "6 preguntes per idioma; cada error resta 1/4. 0,25 punts per encert, fins a 3 punts.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Solicitudes", ca: "Sol·licituds" },
      value: { es: "Del 9 al 22 de junio de 2026", ca: "Del 9 al 22 de juny de 2026" },
    },
    {
      label: { es: "Primera prueba", ca: "Primera prova" },
      value: { es: "17 de octubre de 2026", ca: "17 d'octubre de 2026" },
    },
    {
      label: { es: "Resultados de la 1.ª prueba", ca: "Resultats de la 1a prova" },
      value: {
        es: "Publicados el 17 de noviembre de 2026",
        ca: "Publicats el 17 de novembre de 2026",
      },
    },
    {
      label: { es: "Prueba física", ca: "Prova física" },
      value: {
        es: "Se hizo del 23 de noviembre al 21 de diciembre de 2026",
        ca: "Es va fer del 23 de novembre al 21 de desembre de 2026",
      },
    },
    {
      label: { es: "Convocatoria 2027", ca: "Convocatòria 2027" },
      value: {
        es: "Pendiente de publicación en el DOGC",
        ca: "Pendent de publicació al DOGC",
      },
    },
  ],
  calendarNote: {
    es: "La web oficial de la 46/26 (actualizada el 17/11/2026) recoge los resultados de la primera prueba y la convocatoria a la física. La convocatoria de 2027 no figura aún en esa web ni en el DOGC.",
    ca: "El web oficial de la 46/26 (actualitzat el 17/11/2026) recull els resultats de la primera prova i la convocatòria a la física. La convocatòria del 2027 encara no surt en aquell web ni al DOGC.",
  },
  psychoTypes: ["series", "letters", "numeric", "analogies", "matrices", "spatial", "attention"],
  psychoNote: {
    es: "Nuestro simulacro de aptitudes para Mossos combina estos siete tipos, que entrenan las aptitudes que evalúan las bases: abstracta, espacial, verbal, numérica y perceptiva.",
    ca: "El nostre simulacre d'aptituds per a Mossos combina aquests set tipus, que entrenen les aptituds que avaluen les bases: abstracta, espacial, verbal, numèrica i perceptiva.",
  },
  faq: [
    {
      q: {
        es: "¿Cuántas plazas tiene la convocatoria 46/26 de Mossos d'Esquadra?",
        ca: "Quantes places té la convocatòria 46/26 de Mossos d'Esquadra?",
      },
      a: {
        es: "1.587 plazas, de las cuales 634 están reservadas a mujeres, según la Resolució ISP/1763/2026.",
        ca: "1.587 places, de les quals 634 estan reservades a dones, segons la Resolució ISP/1763/2026.",
      },
    },
    {
      q: {
        es: "¿Cómo es el examen de conocimientos de Mossos?",
        ca: "Com és l'examen de coneixements de Mossos?",
      },
      a: {
        es: "Son 30 preguntas en catalán con 4 opciones y una correcta, en 35 minutos. Cada error resta 1/4 y hay que sacar al menos un 4 sobre 10. Las preguntas salen de la Guia d'estudi de junio de 2026.",
        ca: "Són 30 preguntes en català amb 4 opcions i una de correcta, en 35 minuts. Cada error resta 1/4 i cal treure com a mínim un 4 sobre 10. Les preguntes surten de la Guia d'estudi de juny de 2026.",
      },
    },
    {
      q: {
        es: "¿Qué evalúa el psicotécnico de Mossos?",
        ca: "Què avalua el psicotècnic de Mossos?",
      },
      a: {
        es: "La subprueba de aptitudes tiene 80 preguntas en 35 minutos, sin penalización, y evalúa razonamiento abstracto y espacial y aptitud verbal, numérica y perceptiva. Hay que sacar al menos un 5 sobre 10.",
        ca: "La subprova d'aptituds té 80 preguntes en 35 minuts, sense penalització, i avalua raonament abstracte i espacial i aptitud verbal, numèrica i perceptiva. Cal treure com a mínim un 5 sobre 10.",
      },
    },
    {
      q: {
        es: "¿Cuándo fue la prueba física de Mossos 2026?",
        ca: "Quan va ser la prova física de Mossos 2026?",
      },
      a: {
        es: "La prueba física de la convocatoria 46/26 se hizo del 23 de noviembre al 21 de diciembre de 2026, según el calendario oficial. El 17 de noviembre se publicaron los resultados de la primera prueba y la convocatoria a esta prueba.",
        ca: "La prova física de la convocatòria 46/26 es va fer del 23 de novembre al 21 de desembre de 2026, segons el calendari oficial. El 17 de novembre es van publicar els resultats de la primera prova i la convocatòria a aquesta prova.",
      },
    },
    {
      q: {
        es: "¿Ha salido ya la convocatoria 2027 de Mossos d'Esquadra?",
        ca: "Ha sortit ja la convocatòria 2027 de Mossos d'Esquadra?",
      },
      a: {
        es: "No. A 27 de diciembre de 2026 la web oficial de acceso al cuerpo solo lista hasta la 46/26. La convocatoria de 2027 está pendiente de publicación en el DOGC: no hay bases, plazas ni fechas oficiales.",
        ca: "No. A 27 de desembre de 2026 el web oficial d'accés al cos només llista fins a la 46/26. La convocatòria del 2027 és pendent de publicació al DOGC: no hi ha bases, places ni dates oficials.",
      },
    },
  ],
  sources: [
    {
      title: "Web oficial de la convocatòria 46/26 (Mossos d'Esquadra)",
      url: "https://mossos.gencat.cat/ca/els_mossos_desquadra/acces_al_cos/Mosso_a/mosso-a-convocatoria-46-26/",
    },
    {
      title: "Resolució ISP/1763/2026, de 3 de juny (DOGC)",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1046460",
    },
    {
      title: "Guia d'estudi, 1a edició, juny de 2026",
      url: "https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf",
    },
    {
      title: "Resolució INT/1219/2017 (temari, DOGC 7382)",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=788502",
    },
  ],
};

const auxiliar: ExamGuide = {
  slug: "auxiliar-administrativo-estado",
  verifiedOn: "2026-12-02",
  h1: {
    es: "Oposiciones a Auxiliar Administrativo del Estado",
    ca: "Oposicions a Auxiliar Administratiu de l'Estat",
  },
  seoTitle: {
    es: "Oposiciones Auxiliar Administrativo del Estado 2026: examen y temario",
    ca: "Oposicions Auxiliar Administratiu de l'Estat 2026: examen i temari",
  },
  seoDescription: {
    es: "Auxiliar Administrativo del Estado 2026: 1.450 plazas, examen de 110 minutos y temario. Convocatoria BOE-A-2026-24839.",
    ca: "Auxiliar Administratiu de l'Estat 2026: 1.450 places, examen de 110 minuts i temari. Convocatòria BOE-A-2026-24839.",
  },
  intro: {
    es: "Resumen de la convocatoria de 2026 de ingreso libre en el Cuerpo General Auxiliar de la Administración del Estado (Resolución de 24 de noviembre de 2026, BOE de 26/11/2026) y de los datos publicados por el INAP del examen anterior, del 23 de mayo de 2026.",
    ca: "Resum de la convocatòria del 2026 d'ingrés lliure al Cos General Auxiliar de l'Administració de l'Estat (Resolució de 24 de novembre de 2026, BOE del 26/11/2026) i de les dades publicades per l'INAP de l'examen anterior, del 23 de maig de 2026.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "BOE-A-2026-24839 (BOE núm. 294, 26/11/2026), Anexo I",
        ca: "BOE-A-2026-24839 (BOE núm. 294, 26/11/2026), Annex I",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "1.450 (141 reservadas a personas con discapacidad)",
        ca: "1.450 (141 reservades a persones amb discapacitat)",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: { es: "Graduado en ESO", ca: "Graduat en ESO" },
    },
    {
      label: { es: "Tasa", ca: "Taxa" },
      value: { es: "11,66 €", ca: "11,66 €" },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "Bloque I (16 temas, organización pública) y Bloque II (12 temas, actividad administrativa y ofimática)",
        ca: "Bloc I (16 temes, organització pública) i Bloc II (12 temes, activitat administrativa i ofimàtica)",
      },
    },
  ],
  parts: [
    {
      name: { es: "Parte 1", ca: "Part 1" },
      detail: {
        es: "30 preguntas del Bloque I y 30 psicotécnicas (aptitudes administrativas, numéricas o verbales), más 5 de reserva. Se califica de 0 a 50.",
        ca: "30 preguntes del Bloc I i 30 psicotècniques (aptituds administratives, numèriques o verbals), més 5 de reserva. Es qualifica de 0 a 50.",
      },
    },
    {
      name: { es: "Parte 2", ca: "Part 2" },
      detail: {
        es: "50 preguntas del Bloque II (Windows 11 y Microsoft 365 de escritorio, entre otros temas), más 5 de reserva. Se califica de 0 a 50.",
        ca: "50 preguntes del Bloc II (Windows 11 i Microsoft 365 d'escriptori, entre altres temes), més 5 de reserva. Es qualifica de 0 a 50.",
      },
    },
    {
      name: { es: "Formato común", ca: "Format comú" },
      detail: {
        es: "Ejercicio único de 110 minutos con las dos partes a la vez, obligatorias y eliminatorias. 4 respuestas y una correcta; cada error resta 1/3 y en blanco no resta.",
        ca: "Exercici únic de 110 minuts amb les dues parts alhora, obligatòries i eliminatòries. 4 respostes i una de correcta; cada error resta 1/3 i en blanc no resta.",
      },
    },
  ],
  calendar: [
    {
      label: {
        es: "Solicitudes de la convocatoria 2026",
        ca: "Sol·licituds de la convocatòria 2026",
      },
      value: {
        es: "20 días hábiles desde el 27/11/2026 (fecha de examen aún sin publicar)",
        ca: "20 dies hàbils des del 27/11/2026 (data d'examen encara sense publicar)",
      },
    },
    {
      label: { es: "Examen de la convocatoria 2025", ca: "Examen de la convocatòria 2025" },
      value: { es: "23 de mayo de 2026", ca: "23 de maig de 2026" },
    },
    {
      label: { es: "Nota de corte 2025, parte 1", ca: "Nota de tall 2025, part 1" },
      value: {
        es: "29,00 de 60 (sistema general)",
        ca: "29,00 de 60 (sistema general)",
      },
    },
    {
      label: { es: "Nota de corte 2025, parte 2", ca: "Nota de tall 2025, part 2" },
      value: {
        es: "21,33 de 50 (sistema general)",
        ca: "21,33 de 50 (sistema general)",
      },
    },
  ],
  calendarNote: {
    es: "Puntuaciones directas mínimas publicadas por el INAP el 15/10/2026. Cambian en cada convocatoria.",
    ca: "Puntuacions directes mínimes publicades per l'INAP el 15/10/2026. Canvien a cada convocatòria.",
  },
  psychoTypes: ["tables", "percentages", "equations", "series", "probability", "codes"],
  psychoNote: {
    es: "En los exámenes de 2024 y 2025 salieron tablas (12 preguntas cada año), porcentajes y fracciones, series numéricas, ecuaciones, probabilidad y codificación, además de ortografía y sinónimos.",
    ca: "Als exàmens del 2024 i el 2025 van sortir taules (12 preguntes cada any), percentatges i fraccions, sèries numèriques, equacions, probabilitat i codificació, a més d'ortografia i sinònims.",
  },
  faq: [
    {
      q: {
        es: "¿Cuántas plazas tiene la última convocatoria de Auxiliar Administrativo del Estado?",
        ca: "Quantes places té l'última convocatòria d'Auxiliar Administratiu de l'Estat?",
      },
      a: {
        es: "1.450 plazas de ingreso libre, de las cuales 141 están reservadas a personas con discapacidad (BOE-A-2026-24839).",
        ca: "1.450 places d'ingrés lliure, de les quals 141 estan reservades a persones amb discapacitat (BOE-A-2026-24839).",
      },
    },
    {
      q: {
        es: "¿Cómo es el examen de Auxiliar Administrativo del Estado?",
        ca: "Com és l'examen d'Auxiliar Administratiu de l'Estat?",
      },
      a: {
        es: "Es un ejercicio único de 110 minutos con dos partes: la primera tiene 30 preguntas del Bloque I y 30 psicotécnicas, y la segunda 50 preguntas del Bloque II. Cada pregunta tiene 4 opciones y cada error resta 1/3.",
        ca: "És un exercici únic de 110 minuts amb dues parts: la primera té 30 preguntes del Bloc I i 30 psicotècniques, i la segona 50 preguntes del Bloc II. Cada pregunta té 4 opcions i cada error resta 1/3.",
      },
    },
    {
      q: {
        es: "¿Qué nota de corte hubo en Auxiliar Administrativo del Estado en 2025?",
        ca: "Quina nota de tall hi va haver a Auxiliar Administratiu de l'Estat el 2025?",
      },
      a: {
        es: "En el sistema general, 29,00 puntos directos de 60 en la parte 1 y 21,33 de 50 en la parte 2, según la nota del INAP de 15/10/2026.",
        ca: "Al sistema general, 29,00 punts directes de 60 a la part 1 i 21,33 de 50 a la part 2, segons la nota de l'INAP de 15/10/2026.",
      },
    },
    {
      q: {
        es: "¿Qué psicotécnicos salen en Auxiliar Administrativo del Estado?",
        ca: "Quins psicotècnics surten a Auxiliar Administratiu de l'Estat?",
      },
      a: {
        es: "En 2024 y 2025: interpretación de tablas (12 preguntas), porcentajes y fracciones, series numéricas, ecuaciones de primer grado, probabilidad, codificación, ortografía y sinónimos y antónimos.",
        ca: "El 2024 i el 2025: interpretació de taules (12 preguntes), percentatges i fraccions, sèries numèriques, equacions de primer grau, probabilitat, codificació, ortografia i sinònims i antònims.",
      },
    },
  ],
  sources: [
    {
      title: "Resolución de 24 de noviembre de 2026 (BOE-A-2026-24839)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-24839",
    },
    {
      title: "Resolución de 18 de diciembre de 2025 (BOE-A-2025-26262)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2025-26262",
    },
    {
      title: "Sede electrónica del INAP · procesos selectivos",
      url: "https://sede.inap.gob.es/",
    },
  ],
};

const administrativo: ExamGuide = {
  slug: "administrativo-estado",
  verifiedOn: "2026-12-02",
  h1: {
    es: "Oposiciones a Administrativo del Estado",
    ca: "Oposicions a Administratiu de l'Estat",
  },
  seoTitle: {
    es: "Oposiciones Administrativo del Estado 2026: temario y nota de corte",
    ca: "Oposicions Administratiu de l'Estat 2026: temari i nota de tall",
  },
  seoDescription: {
    es: "Administrativo del Estado 2026: 2.300 plazas, examen de 100 minutos y notas de corte. Convocatoria BOE-A-2026-24839.",
    ca: "Administratiu de l'Estat 2026: 2.300 places, examen de 100 minuts i notes de tall. Convocatòria BOE-A-2026-24839.",
  },
  intro: {
    es: "Resumen de la convocatoria de ingreso libre de 2026 en el Cuerpo General Administrativo de la Administración del Estado (Resolución de 24/11/2026, BOE de 26/11/2026) y de los exámenes publicados por el INAP. Nuestros simulacros siguen el reparto por temas de los exámenes de 2020 a 2025 y repiten pregunta a pregunta los de 2025 y 2024.",
    ca: "Resum de la convocatòria d'ingrés lliure del 2026 al Cos General Administratiu de l'Administració de l'Estat (Resolució de 24/11/2026, BOE de 26/11/2026) i dels exàmens publicats per l'INAP. Els nostres simulacres segueixen el repartiment per temes dels exàmens del 2020 al 2025 i repeteixen pregunta a pregunta els del 2025 i el 2024.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "BOE-A-2026-24839 (BOE núm. 294, 26/11/2026), Anexo III",
        ca: "BOE-A-2026-24839 (BOE núm. 294, 26/11/2026), Annex III",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "2.300 (223 reservadas a personas con discapacidad)",
        ca: "2.300 (223 reservades a persones amb discapacitat)",
      },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "Seis bloques: organización del Estado, organización de oficinas, derecho administrativo, gestión de personal, gestión financiera e informática y ofimática",
        ca: "Sis blocs: organització de l'Estat, organització d'oficines, dret administratiu, gestió de personal, gestió financera i informàtica i ofimàtica",
      },
    },
  ],
  parts: [
    {
      name: { es: "Primera parte", ca: "Primera part" },
      detail: {
        es: "70 preguntas: 40 de los bloques I a V y 30 de informática y ofimática (bloque VI), más 5 de reserva. Se califica de 0 a 50 y hay que llegar a 25.",
        ca: "70 preguntes: 40 dels blocs I a V i 30 d'informàtica i ofimàtica (bloc VI), més 5 de reserva. Es qualifica de 0 a 50 i cal arribar a 25.",
      },
    },
    {
      name: { es: "Segunda parte (supuesto práctico)", ca: "Segona part (supòsit pràctic)" },
      detail: {
        es: "Un supuesto a elegir entre dos, con 20 preguntas (más 5 de reserva) sobre los bloques II, III, IV y V. Se califica de 0 a 50 y hay que llegar a 25.",
        ca: "Un supòsit a triar entre dos, amb 20 preguntes (més 5 de reserva) sobre els blocs II, III, IV i V. Es qualifica de 0 a 50 i cal arribar a 25.",
      },
    },
    {
      name: { es: "Formato común", ca: "Format comú" },
      detail: {
        es: "Ejercicio único de 100 minutos con las dos partes. 4 respuestas y una correcta; cada error resta 1/3 y en blanco no resta.",
        ca: "Exercici únic de 100 minuts amb les dues parts. 4 respostes i una de correcta; cada error resta 1/3 i en blanc no resta.",
      },
    },
  ],
  calendar: [
    {
      label: {
        es: "Solicitudes de la convocatoria 2026",
        ca: "Sol·licituds de la convocatòria 2026",
      },
      value: {
        es: "20 días hábiles desde el 27/11/2026 (fecha de examen aún sin publicar)",
        ca: "20 dies hàbils des del 27/11/2026 (data d'examen encara sense publicar)",
      },
    },
    {
      label: { es: "Examen de la convocatoria 2025", ca: "Examen de la convocatòria 2025" },
      value: { es: "Mayo de 2026", ca: "Maig de 2026" },
    },
    {
      label: { es: "Nota de corte 2025, primera parte", ca: "Nota de tall 2025, primera part" },
      value: {
        es: "31,67 netas de 70 (sistema general)",
        ca: "31,67 netes de 70 (sistema general)",
      },
    },
    {
      label: { es: "Nota de corte 2025, segunda parte", ca: "Nota de tall 2025, segona part" },
      value: {
        es: "12,67 netas de 20 (sistema general)",
        ca: "12,67 netes de 20 (sistema general)",
      },
    },
  ],
  calendarNote: {
    es: "Puntuaciones mínimas publicadas por el INAP. En 2021-2025 el corte de la primera parte estuvo entre 31,3 y 33,3 netas; cambia en cada convocatoria.",
    ca: "Puntuacions mínimes publicades per l'INAP. Del 2021 al 2025 el tall de la primera part va estar entre 31,3 i 33,3 netes; canvia a cada convocatòria.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Cómo es el examen de Administrativo del Estado?",
        ca: "Com és l'examen d'Administratiu de l'Estat?",
      },
      a: {
        es: "Un ejercicio único de 100 minutos: 70 preguntas de test (40 de los bloques I a V y 30 de ofimática) y un supuesto práctico de 20 preguntas. Cada error resta 1/3 y cada parte se califica de 0 a 50, con un mínimo de 25.",
        ca: "Un exercici únic de 100 minuts: 70 preguntes de test (40 dels blocs I a V i 30 d'ofimàtica) i un supòsit pràctic de 20 preguntes. Cada error resta 1/3 i cada part es qualifica de 0 a 50, amb un mínim de 25.",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos en Administrativo del Estado?",
        ca: "Hi ha psicotècnics a Administratiu de l'Estat?",
      },
      a: {
        es: "No. A diferencia de Auxiliar, la convocatoria de Administrativo no tiene preguntas psicotécnicas.",
        ca: "No. A diferència d'Auxiliar, la convocatòria d'Administratiu no té preguntes psicotècniques.",
      },
    },
    {
      q: {
        es: "¿Qué nota de corte hubo en Administrativo del Estado en 2025?",
        ca: "Quina nota de tall hi va haver a Administratiu de l'Estat el 2025?",
      },
      a: {
        es: "En el sistema general, 31,67 netas en la primera parte y 12,67 en la segunda, según la nota de puntuaciones mínimas del INAP.",
        ca: "Al sistema general, 31,67 netes a la primera part i 12,67 a la segona, segons la nota de puntuacions mínimes de l'INAP.",
      },
    },
    {
      q: {
        es: "¿Cuántas plazas hay en Administrativo del Estado?",
        ca: "Quantes places hi ha a Administratiu de l'Estat?",
      },
      a: {
        es: "La convocatoria de 2026 (BOE-A-2026-24839) ofrece 2.300 plazas de ingreso libre en el Cuerpo General Administrativo de la Administración del Estado, de las que 223 están reservadas a personas con discapacidad.",
        ca: "La convocatòria del 2026 (BOE-A-2026-24839) ofereix 2.300 places d'ingrés lliure al Cos General Administratiu de l'Administració de l'Estat, de les quals 223 estan reservades a persones amb discapacitat.",
      },
    },
    {
      q: {
        es: "¿Qué temario entra en Administrativo del Estado?",
        ca: "Quin temari entra a Administratiu de l'Estat?",
      },
      a: {
        es: "Seis bloques: organización del Estado, organización de oficinas, derecho administrativo, gestión de personal, gestión financiera e informática y ofimática. El supuesto práctico es de los bloques II, III, IV y V.",
        ca: "Sis blocs: organització de l'Estat, organització d'oficines, dret administratiu, gestió de personal, gestió financera i informàtica i ofimàtica. El supòsit pràctic és dels blocs II, III, IV i V.",
      },
    },
  ],
  sources: [
    {
      title: "Resolución de 24 de noviembre de 2026 (BOE-A-2026-24839)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-24839",
    },
    {
      title: "Resolución de 18 de diciembre de 2025 (BOE-A-2025-26262)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2025-26262",
    },
    {
      title: "Sede del INAP · Cuerpo General Administrativo",
      url: "https://sede.inap.gob.es/es/procedimientos-y-servicios/seleccion/procesos-selectivos-de-cuerpos-y-escalas-generales/cuerpo-general-administrativo-de-la-administracion-del-estado",
    },
  ],
};

const auxilio: ExamGuide = {
  slug: "auxilio-judicial",
  verifiedOn: "2026-12-31",
  h1: { es: "Oposiciones a Auxilio Judicial", ca: "Oposicions a Auxili Judicial" },
  seoTitle: {
    es: "Oposiciones Auxilio Judicial: examen, temario y casos prácticos",
    ca: "Oposicions Auxili Judicial: examen, temari i casos pràctics",
  },
  seoDescription: {
    es: "Auxilio Judicial: test de 100 preguntas y dos casos prácticos. Temario, puntuación oficial y fuentes de la Orden PJC/1411/2026.",
    ca: "Auxili Judicial: test de 100 preguntes i dos casos pràctics. Temari, puntuació oficial i fonts de l'Ordre PJC/1411/2026.",
  },
  intro: {
    es: "La convocatoria de 2026 del Cuerpo de Auxilio Judicial salió en el BOE del 30 de diciembre de 2026 (Orden PJC/1411/2026): 335 plazas de acceso libre y solicitudes durante 20 días hábiles. El examen tiene la misma estructura que el del 3 de octubre de 2026 (Orden PJC/1549/2025), con 110 minutos para el test. Nuestros simulacros repiten pregunta a pregunta los dos ejercicios de 2026.",
    ca: "La convocatòria del 2026 del Cos d'Auxili Judicial va sortir al BOE del 30 de desembre de 2026 (Ordre PJC/1411/2026): 335 places d'accés lliure i sol·licituds durant 20 dies hàbils. L'examen té la mateixa estructura que el del 3 d'octubre de 2026 (Ordre PJC/1549/2025), amb 110 minuts per al test. Els nostres simulacres repeteixen pregunta a pregunta els dos exercicis del 2026.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "Orden PJC/1411/2026 (BOE-A-2026-27553), oferta de 2026",
        ca: "Ordre PJC/1411/2026 (BOE-A-2026-27553), oferta del 2026",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: { es: "335 (34 para discapacidad)", ca: "335 (34 per a discapacitat)" },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "26 temas: organización del Estado y de la Justicia, cuerpos de funcionarios, procedimientos, actos de comunicación, Registro Civil y archivo",
        ca: "26 temes: organització de l'Estat i de la Justícia, cossos de funcionaris, procediments, actes de comunicació, Registre Civil i arxiu",
      },
    },
  ],
  parts: [
    {
      name: { es: "Primer ejercicio (test)", ca: "Primer exercici (test)" },
      detail: {
        es: "100 preguntas de 4 opciones (más 4 de reserva) en 110 minutos. Cada acierto vale 0,60 y cada error resta 0,15. Nota de 0 a 60; mínimo 30.",
        ca: "100 preguntes de 4 opcions (més 4 de reserva) en 110 minuts. Cada encert val 0,60 i cada error resta 0,15. Nota de 0 a 60; mínim 30.",
      },
    },
    {
      name: { es: "Segundo ejercicio (casos prácticos)", ca: "Segon exercici (casos pràctics)" },
      detail: {
        es: "Dos casos con 40 preguntas en total (más 2 de reserva) en 60 minutos. Cada acierto vale 1 y cada error resta 0,25. Nota de 0 a 40; mínimo 20.",
        ca: "Dos casos amb 40 preguntes en total (més 2 de reserva) en 60 minuts. Cada encert val 1 i cada error resta 0,25. Nota de 0 a 40; mínim 20.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Convocatoria publicada", ca: "Convocatòria publicada" },
      value: { es: "BOE del 30 de diciembre de 2026", ca: "BOE del 30 de desembre de 2026" },
    },
    {
      label: { es: "Solicitudes", ca: "Sol·licituds" },
      value: {
        es: "20 días hábiles desde el 31 de diciembre de 2026, en el Punto de Acceso General (modelo 790)",
        ca: "20 dies hàbils des del 31 de desembre de 2026, al Punto de Acceso General (model 790)",
      },
    },
    {
      label: { es: "Examen", ca: "Examen" },
      value: {
        es: "Dentro de los cinco meses siguientes a la convocatoria; el lugar y la fecha saldrán con la lista provisional de admitidos",
        ca: "Dins dels cinc mesos següents a la convocatòria; el lloc i la data sortiran amb la llista provisional d'admesos",
      },
    },
    {
      label: { es: "Examen de la convocatoria anterior", ca: "Examen de la convocatòria anterior" },
      value: { es: "3 de octubre de 2026", ca: "3 d'octubre de 2026" },
    },
  ],
  calendarNote: {
    es: "Datos de la Orden PJC/1411/2026 (BOE del 30/12/2026, bases 4.7, 5.1 y 7.2). El examen anterior y sus plantillas son de la Orden PJC/1549/2025.",
    ca: "Dades de l'Ordre PJC/1411/2026 (BOE del 30/12/2026, bases 4.7, 5.1 i 7.2). L'examen anterior i les plantilles són de l'Ordre PJC/1549/2025.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Cómo es el examen de Auxilio Judicial?",
        ca: "Com és l'examen d'Auxili Judicial?",
      },
      a: {
        es: "Dos ejercicios el mismo día: un test de 100 preguntas en 110 minutos (0,60 por acierto, −0,15 por error, mínimo 30 de 60) y dos casos prácticos con 40 preguntas en 60 minutos (1 por acierto, −0,25 por error, mínimo 20 de 40).",
        ca: "Dos exercicis el mateix dia: un test de 100 preguntes en 110 minuts (0,60 per encert, −0,15 per error, mínim 30 de 60) i dos casos pràctics amb 40 preguntes en 60 minuts (1 per encert, −0,25 per error, mínim 20 de 40).",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos en Auxilio Judicial?",
        ca: "Hi ha psicotècnics a Auxili Judicial?",
      },
      a: {
        es: "No. La convocatoria no incluye ninguna prueba psicotécnica.",
        ca: "No. La convocatòria no inclou cap prova psicotècnica.",
      },
    },
  ],
  sources: [
    {
      title: "Orden PJC/1411/2026 (BOE-A-2026-27553), convocatoria de 2026",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27553",
    },
    {
      title: "Orden PJC/1549/2025 (BOE-A-2025-27053)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2025-27053",
    },
    {
      title: "Ministerio de Justicia · Auxilio Judicial (PJC/1549/2025)",
      url: "https://www.mjusticia.gob.es/es/ciudadania/empleo-publico/acceso-libre/Auxilio-Judicial-PJC15492025",
    },
  ],
};

const tramitacion: ExamGuide = {
  slug: "tramitacion-procesal",
  verifiedOn: "2026-12-31",
  h1: {
    es: "Oposiciones a Tramitación Procesal y Administrativa",
    ca: "Oposicions a Tramitació Processal i Administrativa",
  },
  seoTitle: {
    es: "Oposiciones Tramitación Procesal: examen, temario y ofimática",
    ca: "Oposicions Tramitació Processal: examen, temari i ofimàtica",
  },
  seoDescription: {
    es: "Tramitación Procesal: test de 100 preguntas, caso práctico de 10 y ofimática de 20. Puntuación oficial y temario.",
    ca: "Tramitació Processal: test de 100 preguntes, cas pràctic de 10 i ofimàtica de 20. Puntuació oficial i temari.",
  },
  intro: {
    es: "La convocatoria de 2026 del Cuerpo de Tramitación Procesal y Administrativa salió en el BOE del 30 de diciembre de 2026 (Orden PJC/1411/2026): 1.010 plazas de acceso libre y solicitudes durante 20 días hábiles. El examen mantiene los tres ejercicios del 3 de octubre de 2026 (Orden PJC/1549/2025), con 110 minutos para el test. Nuestros simulacros siguen el reparto por temas de ese examen y repiten pregunta a pregunta sus tres ejercicios.",
    ca: "La convocatòria del 2026 del Cos de Tramitació Processal i Administrativa va sortir al BOE del 30 de desembre de 2026 (Ordre PJC/1411/2026): 1.010 places d'accés lliure i sol·licituds durant 20 dies hàbils. L'examen manté els tres exercicis del 3 d'octubre de 2026 (Ordre PJC/1549/2025), amb 110 minuts per al test. Els nostres simulacres segueixen el repartiment per temes d'aquell examen i en repeteixen pregunta a pregunta els tres exercicis.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "Orden PJC/1411/2026 (BOE-A-2026-27553), oferta de 2026",
        ca: "Ordre PJC/1411/2026 (BOE-A-2026-27553), oferta del 2026",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: { es: "1.010 (101 para discapacidad)", ca: "1.010 (101 per a discapacitat)" },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "37 temas: 31 de organización y derecho procesal y 6 de ofimática (Windows y Microsoft 365)",
        ca: "37 temes: 31 d'organització i dret processal i 6 d'ofimàtica (Windows i Microsoft 365)",
      },
    },
  ],
  parts: [
    {
      name: { es: "Primer ejercicio (test)", ca: "Primer exercici (test)" },
      detail: {
        es: "100 preguntas de 4 opciones sobre los temas 1 a 31 (más 4 de reserva) en 110 minutos. Cada acierto vale 0,60 y cada error resta 0,15. Nota de 0 a 60; mínimo 30.",
        ca: "100 preguntes de 4 opcions sobre els temes 1 a 31 (més 4 de reserva) en 110 minuts. Cada encert val 0,60 i cada error resta 0,15. Nota de 0 a 60; mínim 30.",
      },
    },
    {
      name: { es: "Segundo ejercicio (caso práctico)", ca: "Segon exercici (cas pràctic)" },
      detail: {
        es: "Un caso con 10 preguntas (más 2 de reserva) en 30 minutos. Cada acierto vale 2 y cada error resta 0,50. Nota de 0 a 20; mínimo 10.",
        ca: "Un cas amb 10 preguntes (més 2 de reserva) en 30 minuts. Cada encert val 2 i cada error resta 0,50. Nota de 0 a 20; mínim 10.",
      },
    },
    {
      name: { es: "Tercer ejercicio (ofimática)", ca: "Tercer exercici (ofimàtica)" },
      detail: {
        es: "20 preguntas tipo test (más 4 de reserva) sobre Windows y Microsoft 365 en 40 minutos. Cada acierto vale 1 y cada error resta 0,25. Nota de 0 a 20; mínimo 10.",
        ca: "20 preguntes tipus test (més 4 de reserva) sobre Windows i Microsoft 365 en 40 minuts. Cada encert val 1 i cada error resta 0,25. Nota de 0 a 20; mínim 10.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Convocatoria publicada", ca: "Convocatòria publicada" },
      value: { es: "BOE del 30 de diciembre de 2026", ca: "BOE del 30 de desembre de 2026" },
    },
    {
      label: { es: "Solicitudes", ca: "Sol·licituds" },
      value: {
        es: "20 días hábiles desde el 31 de diciembre de 2026, en el Punto de Acceso General (modelo 790)",
        ca: "20 dies hàbils des del 31 de desembre de 2026, al Punto de Acceso General (model 790)",
      },
    },
    {
      label: { es: "Examen", ca: "Examen" },
      value: {
        es: "Dentro de los cinco meses siguientes a la convocatoria; el lugar y la fecha saldrán con la lista provisional de admitidos",
        ca: "Dins dels cinc mesos següents a la convocatòria; el lloc i la data sortiran amb la llista provisional d'admesos",
      },
    },
    {
      label: { es: "Examen de la convocatoria anterior", ca: "Examen de la convocatòria anterior" },
      value: { es: "3 de octubre de 2026", ca: "3 d'octubre de 2026" },
    },
  ],
  calendarNote: {
    es: "Datos de la Orden PJC/1411/2026 (BOE del 30/12/2026, bases 4.7, 5.1 y 7.2). El examen anterior y sus plantillas son de la Orden PJC/1549/2025.",
    ca: "Dades de l'Ordre PJC/1411/2026 (BOE del 30/12/2026, bases 4.7, 5.1 i 7.2). L'examen anterior i les plantilles són de l'Ordre PJC/1549/2025.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Cómo es el examen de Tramitación Procesal?",
        ca: "Com és l'examen de Tramitació Processal?",
      },
      a: {
        es: "Tres ejercicios: un test de 100 preguntas en 110 minutos (mínimo 30 de 60), un caso práctico de 10 preguntas en 30 minutos (mínimo 10 de 20) y un test de ofimática de 20 preguntas en 40 minutos (mínimo 10 de 20).",
        ca: "Tres exercicis: un test de 100 preguntes en 110 minuts (mínim 30 de 60), un cas pràctic de 10 preguntes en 30 minuts (mínim 10 de 20) i un test d'ofimàtica de 20 preguntes en 40 minuts (mínim 10 de 20).",
      },
    },
    {
      q: {
        es: "¿La ofimática de Tramitación es práctica con ordenador?",
        ca: "L'ofimàtica de Tramitació és pràctica amb ordinador?",
      },
      a: {
        es: "No. En 2026 fue un test de 20 preguntas sobre Windows y Microsoft 365, sobre todo Word (atajos de teclado y rutas de menús).",
        ca: "No. El 2026 va ser un test de 20 preguntes sobre Windows i Microsoft 365, sobretot Word (dreceres de teclat i rutes de menús).",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos en Tramitación Procesal?",
        ca: "Hi ha psicotècnics a Tramitació Processal?",
      },
      a: {
        es: "No. La convocatoria no incluye ninguna prueba psicotécnica.",
        ca: "No. La convocatòria no inclou cap prova psicotècnica.",
      },
    },
    {
      q: {
        es: "¿Cuántas plazas hay en Tramitación Procesal?",
        ca: "Quantes places hi ha a Tramitació Processal?",
      },
      a: {
        es: "La Orden PJC/1411/2026 (BOE del 30/12/2026) convoca 1.010 plazas de acceso libre del Cuerpo de Tramitación Procesal y Administrativa, 101 de ellas para personas con discapacidad. En la convocatoria anterior fueron 1.155.",
        ca: "L'Ordre PJC/1411/2026 (BOE del 30/12/2026) convoca 1.010 places d'accés lliure del Cos de Tramitació Processal i Administrativa, 101 de les quals per a persones amb discapacitat. A la convocatòria anterior van ser 1.155.",
      },
    },
    {
      q: {
        es: "¿Cuántos temas tiene Tramitación Procesal?",
        ca: "Quants temes té Tramitació Processal?",
      },
      a: {
        es: "37 temas: 31 de organización y derecho procesal y 6 de ofimática (Windows y Microsoft 365).",
        ca: "37 temes: 31 d'organització i dret processal i 6 d'ofimàtica (Windows i Microsoft 365).",
      },
    },
    {
      q: {
        es: "¿Cuándo fue el examen de Tramitación Procesal?",
        ca: "Quan va ser l'examen de Tramitació Processal?",
      },
      a: {
        es: "El de la Orden PJC/1549/2025 fue el 3 de octubre de 2026. El de la convocatoria de 2026 (Orden PJC/1411/2026) será dentro de los cinco meses siguientes al 30/12/2026; la fecha saldrá con la lista provisional de admitidos.",
        ca: "El de l'Ordre PJC/1549/2025 va ser el 3 d'octubre de 2026. El de la convocatòria del 2026 (Ordre PJC/1411/2026) serà dins dels cinc mesos següents al 30/12/2026; la data sortirà amb la llista provisional d'admesos.",
      },
    },
  ],
  sources: [
    {
      title: "Orden PJC/1411/2026 (BOE-A-2026-27553), convocatoria de 2026",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27553",
    },
    {
      title: "Orden PJC/1549/2025 (BOE-A-2025-27053)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2025-27053",
    },
    {
      title: "Ministerio de Justicia · Tramitación Procesal (PJC/1549/2025)",
      url: "https://www.mjusticia.gob.es/es/ciudadania/empleo-publico/acceso-libre/Tramitaci%C3%B3n-PA-PJC15492025",
    },
  ],
};

const policiaNacional: ExamGuide = {
  slug: "policia-nacional-basica",
  verifiedOn: "2026-11-05",
  h1: {
    es: "Oposiciones a Policía Nacional (Escala Básica)",
    ca: "Oposicions a Policia Nacional (Escala Bàsica)",
  },
  seoTitle: {
    es: "Oposiciones Policía Nacional Escala Básica: examen y temario",
    ca: "Oposicions Policia Nacional Escala Bàsica: examen i temari",
  },
  seoDescription: {
    es: "Policía Nacional 2026: 100 preguntas en 50 minutos, cada error resta medio acierto. Nota de corte: 7,05. BOE-A-2026-15055.",
    ca: "Policia Nacional 2026: 100 preguntes en 50 minuts, cada error resta mig encert. Nota de tall: 7,05. BOE-A-2026-15055.",
  },
  intro: {
    es: "Resumen de la convocatoria de la Escala Básica de Policía Nacional (Resolución de 7 de julio de 2026, BOE-A-2026-15055). La Policía no publica los cuestionarios, así que nuestros simulacros siguen el reparto por temas del programa oficial y la nota de corte real.",
    ca: "Resum de la convocatòria de l'Escala Bàsica de Policia Nacional (Resolució de 7 de juliol de 2026, BOE-A-2026-15055). La Policia no publica els qüestionaris, de manera que els nostres simulacres segueixen el repartiment per temes del programa oficial i la nota de tall real.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: { es: "BOE-A-2026-15055 (10/07/2026)", ca: "BOE-A-2026-15055 (10/07/2026)" },
    },
    { label: { es: "Plazas", ca: "Places" }, value: { es: "2.704", ca: "2.704" } },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "45 temas: Ciencias Jurídicas (1-26), Ciencias Sociales (27-37) y Materias Técnico-Científicas (38-45)",
        ca: "45 temes: Ciències Jurídiques (1-26), Ciències Socials (27-37) i Matèries Tècnico-Científiques (38-45)",
      },
    },
  ],
  parts: [
    {
      name: { es: "Conocimientos", ca: "Coneixements" },
      detail: {
        es: "100 preguntas con 3 alternativas en 50 minutos. Cada error resta medio acierto (fórmula de la convocatoria). Nota de 0 a 10; el mínimo de las bases es 3, pero pasa quien supera la nota de corte (7,05 en 2026).",
        ca: "100 preguntes amb 3 alternatives en 50 minuts. Cada error resta mig encert (fórmula de la convocatòria). Nota de 0 a 10; el mínim de les bases és 3, però passa qui supera la nota de tall (7,05 el 2026).",
      },
    },
    {
      name: { es: "El mismo día", ca: "El mateix dia" },
      detail: {
        es: "Test psicotécnico de aptitudes, perfil de personalidad y cuestionario biográfico, que cuentan en la tercera prueba. Después, pruebas físicas, entrevista y reconocimiento médico.",
        ca: "Test psicotècnic d'aptituds, perfil de personalitat i qüestionari biogràfic, que compten a la tercera prova. Després, proves físiques, entrevista i reconeixement mèdic.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Prueba de conocimientos (EB43)", ca: "Prova de coneixements (EB43)" },
      value: { es: "26 de septiembre de 2026", ca: "26 de setembre de 2026" },
    },
    {
      label: { es: "Nota de corte 2026", ca: "Nota de tall 2026" },
      value: { es: "7,05 sobre 10", ca: "7,05 sobre 10" },
    },
    {
      label: { es: "Nota de corte 2025 (aproximada)", ca: "Nota de tall 2025 (aproximada)" },
      value: { es: "7,17 sobre 10", ca: "7,17 sobre 10" },
    },
  ],
  calendarNote: {
    es: "Acuerdos del Tribunal publicados en el Portal del Aspirante. El corte depende de las plazas y del número de aspirantes.",
    ca: "Acords del Tribunal publicats al Portal de l'Aspirant. El tall depèn de les places i del nombre d'aspirants.",
  },
  psychoTypes: ["series", "letters", "numeric", "analogies", "matrices", "spatial", "attention"],
  psychoNote: {
    es: "Las bases piden un test psicotécnico de aptitudes el mismo día que la prueba de conocimientos, pero la Policía no publica sus preguntas ni su formato. Estos ejercicios entrenan el razonamiento verbal, numérico, abstracto y espacial y la atención.",
    ca: "Les bases demanen un test psicotècnic d'aptituds el mateix dia que la prova de coneixements, però la Policia no en publica les preguntes ni el format. Aquests exercicis entrenen el raonament verbal, numèric, abstracte i espacial i l'atenció.",
  },
  faq: [
    {
      q: {
        es: "¿Cómo es el examen de Policía Nacional?",
        ca: "Com és l'examen de Policia Nacional?",
      },
      a: {
        es: "La prueba de conocimientos tiene 100 preguntas con 3 alternativas en 50 minutos y cada error resta medio acierto. En 2026 pasó a la siguiente fase quien sacó al menos un 7,05 sobre 10.",
        ca: "La prova de coneixements té 100 preguntes amb 3 alternatives en 50 minuts i cada error resta mig encert. El 2026 va passar a la fase següent qui va treure com a mínim un 7,05 sobre 10.",
      },
    },
    {
      q: {
        es: "¿Se publican los exámenes de Policía Nacional?",
        ca: "Es publiquen els exàmens de Policia Nacional?",
      },
      a: {
        es: "No. La hoja de respuestas es individual y el cuestionario no se publica en la web oficial, por eso practicamos con el reparto por temas del programa.",
        ca: "No. El full de respostes és individual i el qüestionari no es publica al web oficial; per això practiquem amb el repartiment per temes del programa.",
      },
    },
  ],
  sources: [
    {
      title: "Resolución de 7 de julio de 2026 (BOE-A-2026-15055)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-15055",
    },
    {
      title: "Portal del Aspirante · Acuerdo del Tribunal BAS43",
      url: "https://www.policia.es/portalaspirantes/web/escala-basica-ejecutiva/-/bas43-acuerdo-del-tribunal-calificador",
    },
  ],
};

const guardiaCivil: ExamGuide = {
  slug: "guardia-civil-cabos-guardias",
  verifiedOn: "2026-11-11",
  h1: {
    es: "Oposiciones a Guardia Civil (Cabos y Guardias)",
    ca: "Oposicions a Guàrdia Civil (Caporals i Guàrdies)",
  },
  seoTitle: {
    es: "Oposiciones Guardia Civil Cabos y Guardias: examen y temario",
    ca: "Oposicions Guàrdia Civil Caporals i Guàrdies: examen i temari",
  },
  seoDescription: {
    es: "Guardia Civil 2026: 3.240 plazas. Conocimientos, inglés y aptitudes intelectuales. Convocatoria BOE-A-2026-9982.",
    ca: "Guàrdia Civil 2026: 3.240 places. Coneixements, anglès i aptituds intel·lectuals. Convocatòria BOE-A-2026-9982.",
  },
  intro: {
    es: "Resumen de la convocatoria de ingreso en la Escala de Cabos y Guardias de la Guardia Civil (Resolución 160/38243/2026, BOE-A-2026-9982) y de los exámenes de 2026 y 2022. Además del simulacro con el reparto por temas del programa, puedes hacer las réplicas de los cuadernillos oficiales publicados por la Guardia Civil.",
    ca: "Resum de la convocatòria d'ingrés a l'Escala de Caporals i Guàrdies de la Guàrdia Civil (Resolució 160/38243/2026, BOE-A-2026-9982) i dels exàmens del 2026 i del 2022. A més del simulacre amb el repartiment per temes del programa, pots fer les rèpliques dels quaderns oficials publicats per la Guàrdia Civil.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "Resolución 160/38243/2026 (BOE-A-2026-9982, 08/05/2026)",
        ca: "Resolució 160/38243/2026 (BOE-A-2026-9982, 08/05/2026)",
      },
    },
    { label: { es: "Plazas", ca: "Places" }, value: { es: "3.240", ca: "3.240" } },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "25 temas: 23 de conocimientos, más lengua española e inglés",
        ca: "25 temes: 23 de coneixements, més llengua castellana i anglès",
      },
    },
  ],
  parts: [
    {
      name: { es: "Conocimientos", ca: "Coneixements" },
      detail: {
        es: "100 preguntas de 4 opciones (más 5 de reserva); cada error resta 1/3. Nota de 0 a 100 y mínimo 50 (en 2026, la mediana de quienes pasaron fue 60).",
        ca: "100 preguntes de 4 opcions (més 5 de reserva); cada error resta 1/3. Nota de 0 a 100 i mínim 50 (el 2026, la mediana de qui va passar va ser 60).",
      },
    },
    {
      name: { es: "Ortografía y gramática", ca: "Ortografia i gramàtica" },
      detail: {
        es: "Dos rejillas de 20 casillas en las que se marcan las palabras o frases incorrectas. Apto o no apto: 6 o más errores es no apto. En 2026 solo el 56 % superó la gramática.",
        ca: "Dues graelles de 20 caselles on es marquen les paraules o frases incorrectes. Apte o no apte: 6 errors o més és no apte. El 2026 només el 56 % va superar la gramàtica.",
      },
    },
    {
      name: { es: "Inglés", ca: "Anglès" },
      detail: {
        es: "20 preguntas de 4 opciones; mínimo 8 de 20.",
        ca: "20 preguntes de 4 opcions; mínim 8 de 20.",
      },
    },
    {
      name: { es: "Aptitudes intelectuales", ca: "Aptituds intel·lectuals" },
      detail: {
        es: "80 preguntas en 55 minutos, el mismo día y por separado. Nota de 0 a 30; mínimo 12.",
        ca: "80 preguntes en 55 minuts, el mateix dia i per separat. Nota de 0 a 30; mínim 12.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Pruebas escritas de 2026", ca: "Proves escrites del 2026" },
      value: { es: "11 de julio de 2026", ca: "11 de juliol de 2026" },
    },
  ],
  calendarNote: {
    es: "Ortografía, gramática, conocimientos e inglés se hacen en una sola sesión de 140 minutos.",
    ca: "Ortografia, gramàtica, coneixements i anglès es fan en una sola sessió de 140 minuts.",
  },
  psychoTypes: ["series", "letters", "numeric", "analogies", "matrices", "spatial", "attention"],
  psychoNote: {
    es: "Las bases fijan la prueba de aptitudes intelectuales (80 preguntas de 4 opciones en 55 minutos), pero no publican los tipos de pregunta. Estos ejercicios entrenan el razonamiento verbal, numérico, abstracto y espacial y la atención.",
    ca: "Les bases fixen la prova d'aptituds intel·lectuals (80 preguntes de 4 opcions en 55 minuts), però no publiquen els tipus de pregunta. Aquests exercicis entrenen el raonament verbal, numèric, abstracte i espacial i l'atenció.",
  },
  faq: [
    {
      q: { es: "¿Cómo es el examen de Guardia Civil?", ca: "Com és l'examen de Guàrdia Civil?" },
      a: {
        es: "Una sesión de 140 minutos con ortografía y gramática (apto o no apto), 100 preguntas de conocimientos (mínimo 50 de 100, cada error resta 1/3) e inglés (20 preguntas, mínimo 8). La prueba de aptitudes intelectuales va aparte.",
        ca: "Una sessió de 140 minuts amb ortografia i gramàtica (apte o no apte), 100 preguntes de coneixements (mínim 50 de 100, cada error resta 1/3) i anglès (20 preguntes, mínim 8). La prova d'aptituds intel·lectuals va a part.",
      },
    },
    {
      q: {
        es: "¿Qué nota hace falta en conocimientos de Guardia Civil?",
        ca: "Quina nota cal a coneixements de Guàrdia Civil?",
      },
      a: {
        es: "El mínimo es 50 de 100, pero en 2026 la mediana de las personas convocadas a las pruebas siguientes fue 60.",
        ca: "El mínim és 50 de 100, però el 2026 la mediana de les persones convocades a les proves següents va ser 60.",
      },
    },
  ],
  sources: [
    {
      title: "Resolución 160/38243/2026 (BOE-A-2026-9982)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-9982",
    },
    {
      title: "Guardia Civil · Plantillas de las pruebas de 2026",
      url: "https://web.guardiacivil.es/export/sites/guardiaCivil/documentos/pdfs/2026/PLANTILLAS-INGRESO_CABOS_-Y_GUARDIAS.-2026-2.pdf",
    },
    {
      title: "Guardia Civil · Cuadernillo de las pruebas de 2026 (tipo A)",
      url: "https://web.guardiacivil.es/export/sites/guardiaCivil/documentos/pdfs/2026/Procesos_Selectivos_2026/INGRESO-GC-2026-TIPO-A.pdf",
    },
  ],
};

const guardiaUrbana: ExamGuide = {
  slug: "guardia-urbana-barcelona",
  verifiedOn: "2026-11-06",
  h1: {
    es: "Oposiciones a Guardia Urbana de Barcelona (agente)",
    ca: "Oposicions a la Guàrdia Urbana de Barcelona (agent)",
  },
  seoTitle: {
    es: "Oposiciones Guardia Urbana Barcelona: requisitos, examen y temario",
    ca: "Oposicions Guàrdia Urbana Barcelona: requisits, examen i temari",
  },
  seoDescription: {
    es: "Guardia Urbana de Barcelona: 134 plazas, test de hasta 90 preguntas, aptitudinales, físicas y entrevista. Convocatoria 29/2025.",
    ca: "Guàrdia Urbana de Barcelona: 134 places, test de fins a 90 preguntes, aptitudinals, físiques i entrevista. Convocatòria 29/2025.",
  },
  intro: {
    es: "Resumen de la última convocatoria de agente de la Guardia Urbana de Barcelona (29/2025) y de los exámenes que publica el Ajuntament. Nuestro temario en test sigue los 38 temas oficiales, con cultura general, actualidad y conocimiento de Barcelona aparte, y los exámenes réplica repiten pregunta a pregunta los de 2022, 2023 y 2025.",
    ca: "Resum de l'última convocatòria d'agent de la Guàrdia Urbana de Barcelona (29/2025) i dels exàmens que publica l'Ajuntament. El nostre temari en test segueix els 38 temes oficials, amb cultura general, actualitat i coneixement de Barcelona a part, i els exàmens rèplica repeteixen pregunta a pregunta els del 2022, 2023 i 2025.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: { es: "29/2025 (DOGC 9374, 19/03/2025)", ca: "29/2025 (DOGC 9374, 19/03/2025)" },
    },
    { label: { es: "Plazas", ca: "Places" }, value: { es: "134", ca: "134" } },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "38 temas: derecho constitucional y administrativo, Barcelona y sus ordenanzas, policía y seguridad, derecho penal y procesal, tráfico y primeros auxilios",
        ca: "38 temes: dret constitucional i administratiu, Barcelona i les seves ordenances, policia i seguretat, dret penal i processal, trànsit i primers auxilis",
      },
    },
  ],
  parts: [
    {
      name: { es: "1.ª prueba: cultural y teórica", ca: "1a prova: cultural i teòrica" },
      detail: {
        es: "Hasta 90 preguntas tipo test en catalán: 60 % del temario, 20 % de cultura general y 20 % de actualidad. 4 opciones, cada error resta 1/4, 105 minutos. Nota de 0 a 21 y mínimo 10.",
        ca: "Fins a 90 preguntes tipus test: 60 % del temari, 20 % de cultura general i 20 % d'actualitat. 4 opcions, cada error resta 1/4, 105 minuts. Nota de 0 a 21 i mínim 10.",
      },
    },
    {
      name: { es: "2.ª prueba: tests aptitudinales", ca: "2a prova: tests aptitudinals" },
      detail: {
        es: "Tests de capacidades intelectuales y de razonamiento. Nota de 0 a 21 y mínimo 10,50.",
        ca: "Tests de capacitats intel·lectuals i de raonament. Nota de 0 a 21 i mínim 10,50.",
      },
    },
    {
      name: { es: "Resto del proceso", ca: "Resta del procés" },
      detail: {
        es: "Idioma (50 preguntas en 60 minutos, 0-6), pruebas físicas (0-12, mínimo 8), catalán B2, personalidad y entrevista, y reconocimiento médico. Después, curso en el ISPC y prácticas.",
        ca: "Idioma (50 preguntes en 60 minuts, 0-6), proves físiques (0-12, mínim 8), català B2, personalitat i entrevista, i reconeixement mèdic. Després, curs a l'ISPC i pràctiques.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "1.ª prueba de la 29/2025", ca: "1a prova de la 29/2025" },
      value: {
        es: "4 de octubre de 2025 (la superaron 809 personas)",
        ca: "4 d'octubre de 2025 (la van superar 809 persones)",
      },
    },
    {
      label: {
        es: "Última plaza en la clasificación final",
        ca: "Última plaça a la classificació final",
      },
      value: { es: "37,57 sobre 60 (8/07/2026)", ca: "37,57 sobre 60 (8/07/2026)" },
    },
  ],
  calendarNote: {
    es: "Datos de la sede electrónica del Ajuntament de Barcelona. La próxima convocatoria puede cambiar el temario o las pruebas.",
    ca: "Dades de la seu electrònica de l'Ajuntament de Barcelona. La propera convocatòria pot canviar el temari o les proves.",
  },
  psychoTypes: ["series", "letters", "numeric", "analogies", "matrices", "spatial"],
  psychoNote: {
    es: "Las bases piden tests de capacidades intelectuales y razonamiento. Estos tipos de psicotécnico entrenan el razonamiento abstracto, numérico, verbal y espacial.",
    ca: "Les bases demanen tests de capacitats intel·lectuals i raonament. Aquests tipus de psicotècnic entrenen el raonament abstracte, numèric, verbal i espacial.",
  },
  faq: [
    {
      q: {
        es: "¿En qué idioma es el examen de la Guardia Urbana?",
        ca: "En quina llengua és l'examen de la Guàrdia Urbana?",
      },
      a: {
        es: "En catalán. Por eso nuestras preguntas están en catalán, con la cita de la norma en su idioma original.",
        ca: "En català. Per això les nostres preguntes són en català, amb la cita de la norma en la seva llengua original.",
      },
    },
    {
      q: {
        es: "¿Qué parte del examen se practica aquí?",
        ca: "Quina part de l'examen es practica aquí?",
      },
      a: {
        es: "La primera prueba entera: temario, cultura general y actualidad (de los últimos 12 meses, con notas de prensa oficiales), además de los psicotécnicos. Idioma, físicas y entrevista no se preparan aquí.",
        ca: "La primera prova sencera: temari, cultura general i actualitat (dels últims 12 mesos, amb notes de premsa oficials), a més dels psicotècnics. Idioma, físiques i entrevista no es preparen aquí.",
      },
    },
    {
      q: {
        es: "¿Cuántas plazas tiene la convocatoria de la Guardia Urbana?",
        ca: "Quantes places té la convocatòria de la Guàrdia Urbana?",
      },
      a: {
        es: "La convocatoria 29/2025 de agente de la Guardia Urbana de Barcelona tiene 134 plazas.",
        ca: "La convocatòria 29/2025 d'agent de la Guàrdia Urbana de Barcelona té 134 places.",
      },
    },
    {
      q: {
        es: "¿Qué pruebas tiene la oposición a la Guardia Urbana?",
        ca: "Quines proves té l'oposició a la Guàrdia Urbana?",
      },
      a: {
        es: "Prueba cultural y teórica (hasta 90 preguntas en catalán), tests aptitudinales, idioma, pruebas físicas, catalán B2, personalidad y entrevista, y reconocimiento médico. Después, curso en el ISPC y prácticas.",
        ca: "Prova cultural i teòrica (fins a 90 preguntes en català), tests aptitudinals, idioma, proves físiques, català B2, personalitat i entrevista, i reconeixement mèdic. Després, curs a l'ISPC i pràctiques.",
      },
    },
    {
      q: {
        es: "¿Qué nota tuvo la última plaza de la Guardia Urbana?",
        ca: "Quina nota va tenir l'última plaça de la Guàrdia Urbana?",
      },
      a: {
        es: "En la clasificación final de la convocatoria 29/2025 (8 de julio de 2026), la última plaza quedó con 37,57 sobre 60.",
        ca: "A la classificació final de la convocatòria 29/2025 (8 de juliol de 2026), l'última plaça va quedar amb 37,57 sobre 60.",
      },
    },
    {
      q: {
        es: "¿Qué requisitos hay para ser Guardia Urbana de Barcelona?",
        ca: "Quins requisits cal per ser Guàrdia Urbana de Barcelona?",
      },
      a: {
        es: "Según la web oficial de la Guardia Urbana, el último día de solicitudes hay que tener la nacionalidad española, 18 años cumplidos y no superar la edad de jubilación forzosa, el título de bachillerato (o equivalente) o superior, los permisos de conducir B y A2 (el A2 se puede presentar más tarde, hasta el primer día de compulsa de documentos) y no tener antecedentes penales sin cancelar. Hay reserva de plazas para mujeres.",
        ca: "Segons el web oficial de la Guàrdia Urbana, l'últim dia de sol·licituds cal tenir la nacionalitat espanyola, 18 anys complerts i no superar l'edat de jubilació forçosa, el títol de batxillerat (o equivalent) o superior, els permisos de conduir B i A2 (l'A2 es pot presentar més tard, fins al primer dia de compulsa de documents) i no tenir antecedents penals sense cancel·lar. Hi ha reserva de places per a dones.",
      },
    },
  ],
  sources: [
    {
      title: "Bases de la convocatoria 29/2025 de agente de la Guardia Urbana",
      url: "https://ajuntament.barcelona.cat/seuelectronica/estatics/files/convocatories/29_2025_Bases_agent_GUB_enllacos.pdf",
    },
    {
      title: "Sede electrónica · Agente de la Guardia Urbana 2025",
      url: "https://seuelectronica.ajuntament.barcelona.cat/processosselectius/ca/convocatories/agent-de-la-guardia-urbana-2025",
    },
    {
      title: "Guardia Urbana · Cómo se accede al cuerpo (requisitos)",
      url: "https://ajuntament.barcelona.cat/guardiaurbana/es/quienes-somos/como-se-accede-al-cuerpo",
    },
  ],
};

const policiaLocal: ExamGuide = {
  slug: "policia-local",
  verifiedOn: "2026-11-06",
  h1: {
    es: "Oposiciones a policía local en Cataluña (agente)",
    ca: "Oposicions a policia local a Catalunya (agent)",
  },
  seoTitle: {
    es: "Oposiciones policía local Cataluña: examen, temario y pruebas",
    ca: "Oposicions policia local Catalunya: examen, temari i proves",
  },
  seoDescription: {
    es: "Policía local en Cataluña: Decreto 233/2002, test de conocimientos, psicotécnico, físicas y entrevista. Cada ayuntamiento fija sus bases.",
    ca: "Policia local a Catalunya: Decret 233/2002, test de coneixements, psicotècnic, físiques i entrevista. Cada ajuntament fixa les bases.",
  },
  intro: {
    es: "Cada ayuntamiento convoca sus plazas con sus propias bases, dentro del marco común de la Ley 16/1991 de las policías locales y el Decreto 233/2002. Nuestro temario tipo (23 temas) recoge lo que se repite en las bases de Terrassa, Mataró, Sabadell y Badalona, con la parte cultural (cultura general y actualidad) aparte, y los exámenes réplica repiten pregunta a pregunta los publicados por Terrassa (2025 y 2026, las dos partes) y Badalona (2022). Revisa siempre las bases de tu convocatoria.",
    ca: "Cada ajuntament convoca les places amb les seves bases, dins del marc comú de la Llei 16/1991 de les policies locals i el Decret 233/2002. El nostre temari tipus (23 temes) recull el que es repeteix a les bases de Terrassa, Mataró, Sabadell i Badalona, amb la part cultural (cultura general i actualitat) a part, i els exàmens rèplica repeteixen pregunta a pregunta els publicats per Terrassa (2025 i 2026, les dues parts) i Badalona (2022). Revisa sempre les bases de la teva convocatòria.",
  },
  facts: [
    {
      label: { es: "Marco común", ca: "Marc comú" },
      value: { es: "Ley 16/1991 y Decreto 233/2002", ca: "Llei 16/1991 i Decret 233/2002" },
    },
    {
      label: { es: "Convocatorias de referencia", ca: "Convocatòries de referència" },
      value: {
        es: "Terrassa 2026 (9 plazas), Terrassa 2025 (18), Mataró 2026 (15), Sabadell 2026 (5)",
        ca: "Terrassa 2026 (9 places), Terrassa 2025 (18), Mataró 2026 (15), Sabadell 2026 (5)",
      },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "Temario tipo de 23 temas: Constitución, Estatut, régimen local, policías locales y seguridad, derecho penal y procesal, menores, violencia machista, tráfico y ética policial",
        ca: "Temari tipus de 23 temes: Constitució, Estatut, règim local, policies locals i seguretat, dret penal i processal, menors, violència masclista, trànsit i ètica policial",
      },
    },
  ],
  parts: [
    {
      name: { es: "Conocimientos (modelo Terrassa)", ca: "Coneixements (model Terrassa)" },
      detail: {
        es: "Un ejercicio de 120 minutos con una parte cultural de 50 preguntas y una teórica de 50. 4 opciones, cada error resta 1/4. Cada parte puntúa de 0 a 12 con mínimo 4, y la suma debe llegar a 12. Otras bases cambian: Sabadell, 50 preguntas de 3 opciones de 0 a 10; Mataró añade una prueba práctica.",
        ca: "Un exercici de 120 minuts amb una part cultural de 50 preguntes i una de teòrica de 50. 4 opcions, cada error resta 1/4. Cada part puntua de 0 a 12 amb mínim 4, i la suma ha d'arribar a 12. Altres bases canvien: Sabadell, 50 preguntes de 3 opcions de 0 a 10; Mataró hi afegeix una prova pràctica.",
      },
    },
    {
      name: { es: "Psicotécnico", ca: "Psicotècnic" },
      detail: {
        es: "Obligatorio para agente (Decreto 233/2002, arts. 14.a y 18.1.a): pruebas aptitudinales y de personalidad. En Terrassa, razonamiento verbal, espacial, numérico y abstracto, más una prueba competencial y entrevista.",
        ca: "Obligatori per a agent (Decret 233/2002, arts. 14.a i 18.1.a): proves aptitudinals i de personalitat. A Terrassa, raonament verbal, espacial, numèric i abstracte, més una prova competencial i entrevista.",
      },
    },
    {
      name: { es: "Resto del proceso", ca: "Resta del procés" },
      detail: {
        es: "Pruebas físicas, catalán, reconocimiento médico y curso selectivo en el ISPC, según las bases de cada ayuntamiento.",
        ca: "Proves físiques, català, reconeixement mèdic i curs selectiu a l'ISPC, segons les bases de cada ajuntament.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Convocatoria en curso", ca: "Convocatòria en curs" },
      value: { es: "Badalona 2026 (67 plazas)", ca: "Badalona 2026 (67 places)" },
    },
  ],
  calendarNote: {
    es: "Cada ayuntamiento publica sus fechas en su sede electrónica y en el boletín de la provincia. No hay nota de corte común.",
    ca: "Cada ajuntament publica les dates a la seva seu electrònica i al butlletí de la província. No hi ha nota de tall comuna.",
  },
  psychoTypes: ["series", "numeric", "analogies", "matrices", "spatial"],
  psychoNote: {
    es: "Las bases piden razonamiento verbal, espacial, numérico y abstracto. Estos tipos de psicotécnico entrenan esas aptitudes.",
    ca: "Les bases demanen raonament verbal, espacial, numèric i abstracte. Aquests tipus de psicotècnic entrenen aquestes aptituds.",
  },
  faq: [
    {
      q: {
        es: "¿Todas las policías locales tienen el mismo examen?",
        ca: "Totes les policies locals tenen el mateix examen?",
      },
      a: {
        es: "No. El Decreto 233/2002 fija las pruebas mínimas (conocimientos, psicotécnico, físicas, médicas), pero el temario, el número de preguntas y la puntuación los decide cada ayuntamiento en sus bases.",
        ca: "No. El Decret 233/2002 fixa les proves mínimes (coneixements, psicotècnic, físiques, mèdiques), però el temari, el nombre de preguntes i la puntuació els decideix cada ajuntament a les seves bases.",
      },
    },
    {
      q: {
        es: "¿La Guardia Urbana de Barcelona entra aquí?",
        ca: "La Guàrdia Urbana de Barcelona entra aquí?",
      },
      a: {
        es: "No: tiene su propia oposición, con su temario y sus ordenanzas, y la preparamos por separado.",
        ca: "No: té la seva pròpia oposició, amb el seu temari i les seves ordenances, i la preparem per separat.",
      },
    },
  ],
  sources: [
    {
      title: "Decret 233/2002, reglament d'accés, promoció i mobilitat de les policies locals",
      url: "https://portaljuridic.gencat.cat/eli/es-ct/d/2002/09/25/233",
    },
    {
      title: "Ajuntament de Terrassa · Agent de policia municipal 2026",
      url: "https://aoberta.terrassa.cat/ocupacio/detallOferta.jsp?id=5266",
    },
    {
      title: "BOPB · Bases de Mataró 2026",
      url: "https://bop.diba.cat/anunci/3908891",
    },
  ],
};

const bombers: ExamGuide = {
  slug: "bombers-generalitat",
  verifiedOn: "2026-12-28",
  h1: {
    es: "Oposiciones a Bombers de la Generalitat (bombero/a de primera)",
    ca: "Oposicions a Bombers de la Generalitat (bomber/a de primera)",
  },
  seoTitle: {
    es: "Oposiciones Bombers Generalitat 81/26: examen, temario y pruebas",
    ca: "Oposicions Bombers Generalitat 81/26: examen, temari i proves",
  },
  seoDescription: {
    es: "Bombers de la Generalitat 81/26: 300 plazas, 70 preguntas en 80 minutos, físicas y temario de 34 temas.",
    ca: "Bombers de la Generalitat 81/26: 300 places, 70 preguntes en 80 minuts, físiques i temari de 34 temes.",
  },
  intro: {
    es: "Desde la convocatoria 81/23 se entra como bombero/a de primera de la escala técnica (C1). La 81/26 estrena temario (Resolució ISP/2428/2026, 34 temas). Nuestras preguntas citan la ley o el manual oficial de Bombers de la guía de estudio de la convocatoria.",
    ca: "Des de la convocatòria 81/23 s'hi entra com a bomber/a de primera de l'escala tècnica (C1). La 81/26 estrena temari (Resolució ISP/2428/2026, 34 temes). Les nostres preguntes citen la llei o el manual oficial de Bombers de la guia d'estudi de la convocatòria.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: { es: "81/26 (Resolució ISP/3218/2026)", ca: "81/26 (Resolució ISP/3218/2026)" },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: { es: "300 (120 reservadas a mujeres)", ca: "300 (120 reservades a dones)" },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "34 temas: legislación, teoría del fuego, física, química, electricidad, instalaciones, hidráulica, construcción, vehículos, rescate, incendios y riesgos",
        ca: "34 temes: legislació, teoria del foc, física, química, electricitat, instal·lacions, hidràulica, construcció, vehicles, rescat, incendis i riscos",
      },
    },
  ],
  parts: [
    {
      name: { es: "Conocimientos", ca: "Coneixements" },
      detail: {
        es: "70 preguntas (más 7 de reserva) de 4 opciones en 80 minutos. Cada error resta 1/4 y en blanco no cuenta. Nota de 0 a 8 y mínimo 4.",
        ca: "70 preguntes (més 7 de reserva) de 4 opcions en 80 minuts. Cada error resta 1/4 i en blanc no compta. Nota de 0 a 8 i mínim 4.",
      },
    },
    {
      name: { es: "Resto del proceso", ca: "Resta del procés" },
      detail: {
        es: "Pruebas físicas (0-10, mínimo 5), oficios (0-12; conducción con mínimo 6), evaluación psicológica de competencias (0-10, mínimo 5), reconocimiento médico, catalán y castellano si no se acreditan, y concurso de méritos (hasta 20 puntos).",
        ca: "Proves físiques (0-10, mínim 5), oficis (0-12; conducció amb mínim 6), avaluació psicològica de competències (0-10, mínim 5), reconeixement mèdic, català i castellà si no s'acrediten, i concurs de mèrits (fins a 20 punts).",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Solicitudes de la 81/26", ca: "Sol·licituds de la 81/26" },
      value: { es: "16 a 29 de septiembre de 2026", ca: "16 a 29 de setembre de 2026" },
    },
    {
      label: { es: "Lista provisional de admitidos", ca: "Llista provisional d'admesos" },
      value: { es: "29 de octubre de 2026", ca: "29 d'octubre de 2026" },
    },
    {
      label: { es: "Lista definitiva de admitidos", ca: "Llista definitiva d'admesos" },
      value: {
        es: "22 de diciembre de 2026 (DOGC 9820)",
        ca: "22 de desembre de 2026 (DOGC 9820)",
      },
    },
    {
      label: { es: "Prueba de conocimientos", ca: "Prova de coneixements" },
      value: {
        es: "30 de enero de 2027, 9:30 h, campus de la UAB (Bellaterra)",
        ca: "30 de gener de 2027, 9.30 h, campus de la UAB (Bellaterra)",
      },
    },
  ],
  calendarNote: {
    es: "La fecha de la prueba de conocimientos la fija la Resolució ISP/4751/2026. La facultad concreta saldrá en la lista de distribución por aulas. No se publica nota de corte: solo la calificación de cada participante.",
    ca: "La data de la prova de coneixements la fixa la Resolució ISP/4751/2026. La facultat concreta sortirà a la llista de distribució per aules. No es publica nota de tall: només la qualificació de cada participant.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Hay psicotécnicos en Bombers de la Generalitat?",
        ca: "Hi ha psicotècnics a Bombers de la Generalitat?",
      },
      a: {
        es: "No de razonamiento. La base 6.1.4 prevé una evaluación psicológica de competencias, que no es un test de aptitudes, así que no la preparamos con psicotécnicos.",
        ca: "No de raonament. La base 6.1.4 preveu una avaluació psicològica de competències, que no és un test d'aptituds, de manera que no la preparem amb psicotècnics.",
      },
    },
    {
      q: { es: "¿Sirven los exámenes antiguos?", ca: "Serveixen els exàmens antics?" },
      a: {
        es: "En parte. Hasta la 81/25 el temario era otro, con geografía, vegetación y meteorología. Nuestra réplica de la 81/25 solo repite las preguntas de materias que siguen en el temario de 2026.",
        ca: "En part. Fins a la 81/25 el temari era un altre, amb geografia, vegetació i meteorologia. La nostra rèplica de la 81/25 només repeteix les preguntes de matèries que continuen al temari del 2026.",
      },
    },
  ],
  sources: [
    {
      title: "Convocatoria 81/26 · Bombero/a de primera de la escala técnica",
      url: "https://interior.gencat.cat/ca/arees_dactuacio/bombers/convocatories/bombers-funcionaris/acces-a-bomber-a-de-1a-de-lescala-tecnica-81-26/",
    },
    {
      title: "DOGC · Resolució ISP/3218/2026",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1054245",
    },
    {
      title: "DOGC · Resolució ISP/4751/2026 (lista definitiva y fecha de la 1.ª prueba)",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1062219",
    },
  ],
};

const ayudantesIipp: ExamGuide = {
  slug: "ayudantes-instituciones-penitenciarias",
  verifiedOn: "2026-11-06",
  h1: {
    es: "Oposiciones a Ayudantes de Instituciones Penitenciarias",
    ca: "Oposicions a Ajudants d'Institucions Penitenciàries",
  },
  seoTitle: {
    es: "Oposiciones Ayudantes Instituciones Penitenciarias: examen y cortes",
    ca: "Oposicions Ajudants Institucions Penitenciàries: examen i talls",
  },
  seoDescription: {
    es: "Ayudantes de IIPP 2026: 1.050 plazas, 120 preguntas y 8 supuestos. Cortes: 67 y 26,67. BOE-A-2026-13226.",
    ca: "Ajudants d'IIPP 2026: 1.050 places, 120 preguntes i 8 supòsits. Talls: 67 i 26,67. BOE-A-2026-13226.",
  },
  intro: {
    es: "Resumen de la convocatoria del Cuerpo de Ayudantes de Instituciones Penitenciarias de la Administración del Estado (Resolución de 14 de junio de 2026). Es distinta de la de prisiones de Cataluña. Los simulacros siguen el reparto por bloques del examen de 2026 y la réplica lo repite pregunta a pregunta.",
    ca: "Resum de la convocatòria del Cos d'Ajudants d'Institucions Penitenciàries de l'Administració de l'Estat (Resolució de 14 de juny de 2026). És diferent de la de presons de Catalunya. Els simulacres segueixen el repartiment per blocs de l'examen del 2026 i la rèplica el repeteix pregunta a pregunta.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: { es: "BOE-A-2026-13226", ca: "BOE-A-2026-13226" },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: { es: "1.050 (subgrupo C1)", ca: "1.050 (subgrup C1)" },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "Organización del Estado y derecho administrativo (A1-A17), derecho penal (B1-B10), derecho penitenciario (C1-C20) y conducta humana (D1-D3)",
        ca: "Organització de l'Estat i dret administratiu (A1-A17), dret penal (B1-B10), dret penitenciari (C1-C20) i conducta humana (D1-D3)",
      },
    },
  ],
  parts: [
    {
      name: { es: "1.ª parte: test", ca: "1a part: test" },
      detail: {
        es: "120 preguntas (más 3 de reserva) de 4 opciones en 1 h 45 min. Cada error resta 1/3. En 2026 cayeron 37 de los bloques A, 31 del B, 48 del C y 4 del D.",
        ca: "120 preguntes (més 3 de reserva) de 4 opcions en 1 h 45 min. Cada error resta 1/3. El 2026 en van caure 37 dels blocs A, 31 del B, 48 del C i 4 del D.",
      },
    },
    {
      name: { es: "2.ª parte: supuestos prácticos", ca: "2a part: supòsits pràctics" },
      detail: {
        es: "8 supuestos con 5 preguntas cada uno, en 1 h 20 min, misma penalización.",
        ca: "8 supòsits amb 5 preguntes cadascun, en 1 h 20 min, mateixa penalització.",
      },
    },
    {
      name: { es: "Después", ca: "Després" },
      detail: {
        es: "Reconocimiento médico y prácticas de hasta 12 meses. No hay psicotécnico.",
        ca: "Reconeixement mèdic i pràctiques de fins a 12 mesos. No hi ha psicotècnic.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Primer ejercicio", ca: "Primer exercici" },
      value: { es: "25 de octubre de 2026", ca: "25 d'octubre de 2026" },
    },
    {
      label: { es: "Corte de 2026 (puntos directos)", ca: "Tall del 2026 (punts directes)" },
      value: {
        es: "67 en el test y 26,67 en los supuestos",
        ca: "67 al test i 26,67 als supòsits",
      },
    },
    {
      label: { es: "Reconocimiento médico", ca: "Reconeixement mèdic" },
      value: { es: "Desde el 13 de noviembre de 2026", ca: "Des del 13 de novembre de 2026" },
    },
  ],
  calendarNote: {
    es: "Datos del Tribunal publicados por la Secretaría General de Instituciones Penitenciarias. Los puntos directos son aciertos menos un tercio de los errores.",
    ca: "Dades del Tribunal publicades per la Secretaria General d'Institucions Penitenciàries. Els punts directes són encerts menys un terç dels errors.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Hay psicotécnicos en Ayudantes de Instituciones Penitenciarias?",
        ca: "Hi ha psicotècnics a Ajudants d'Institucions Penitenciàries?",
      },
      a: {
        es: "No. La base 6.3 solo prevé el examen de conocimientos (test y supuestos) y el reconocimiento médico.",
        ca: "No. La base 6.3 només preveu l'examen de coneixements (test i supòsits) i el reconeixement mèdic.",
      },
    },
    {
      q: { es: "¿Se publican los exámenes?", ca: "Es publiquen els exàmens?" },
      a: {
        es: "Sí: Instituciones Penitenciarias publica los cuadernillos y las plantillas. Nuestra réplica de 2026 repite cada pregunta con redacción propia sobre la misma norma.",
        ca: "Sí: Institucions Penitenciàries publica els quaderns i les plantilles. La nostra rèplica del 2026 repeteix cada pregunta amb redacció pròpia sobre la mateixa norma.",
      },
    },
  ],
  sources: [
    {
      title: "Resolución de 14 de junio de 2026 (BOE-A-2026-13226)",
      url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-13226",
    },
    {
      title: "Instituciones Penitenciarias · Exámenes realizados en procesos selectivos",
      url: "https://www.institucionpenitenciaria.es/es/fondo-documental/",
    },
  ],
};

const prisionesCatalunya: ExamGuide = {
  slug: "serveis-penitenciaris-catalunya",
  verifiedOn: "2026-12-27",
  h1: {
    es: "Oposiciones a prisiones de Cataluña",
    ca: "Oposicions a presons de Catalunya",
  },
  seoTitle: {
    es: "Oposiciones prisiones Cataluña 2026: 133 plazas y test gratis",
    ca: "Oposicions presons Catalunya 2026: 133 places i test gratis",
  },
  seoDescription: {
    es: "Prisiones de Cataluña: 133 plazas en la oferta de 2026, aún sin convocar. Test de 60 preguntas y supuesto práctico. Fuentes oficiales.",
    ca: "Presons de Catalunya: 133 places a l'oferta del 2026, encara sense convocar. Test de 60 preguntes i supòsit pràctic. Fonts oficials.",
  },
  intro: {
    es: "En Cataluña las prisiones dependen de la Generalitat, así que el personal de vigilancia no es el Cuerpo de Ayudantes de Instituciones Penitenciarias del Estado: es el cuerpo técnico de especialistas, escala de servicios penitenciarios (grupo C1). Este resumen sigue las bases de la última convocatoria, la JU033 (Resolució JUS/2335/2025), y la oferta de empleo de 2026. Las pruebas se hacen en catalán, y por eso nuestras preguntas y apuntes de los 25 temas oficiales también están en catalán.",
    ca: "A Catalunya les presons depenen de la Generalitat, de manera que el personal de vigilància no és el Cos d'Ajudants d'Institucions Penitenciàries de l'Estat: és el cos tècnic d'especialistes, escala de serveis penitenciaris (grup C1). Aquest resum segueix les bases de l'última convocatòria, la JU033 (Resolució JUS/2335/2025), i l'oferta d'ocupació del 2026. Les proves es fan en català, i per això les nostres preguntes i apunts dels 25 temes oficials també són en català.",
  },
  facts: [
    {
      label: { es: "Última convocatoria", ca: "Última convocatòria" },
      value: {
        es: "JU033 · Resolució JUS/2335/2025 (DOGC 9439, 23/06/2025): 517 plazas, 284 de turno libre y 233 de promoción interna",
        ca: "JU033 · Resolució JUS/2335/2025 (DOGC 9439, 23/06/2025): 517 places, 284 de torn lliure i 233 de promoció interna",
      },
    },
    {
      label: { es: "Oferta de 2026", ca: "Oferta del 2026" },
      value: {
        es: "133 plazas (73 de turno libre y 60 de promoción interna), Acord GOV/61/2026, pendientes de convocar",
        ca: "133 places (73 de torn lliure i 60 de promoció interna), Acord GOV/61/2026, pendents de convocar",
      },
    },
    {
      label: { es: "Requisitos", ca: "Requisits" },
      value: {
        es: "Bachillerato o título de técnico, catalán nivel B2 (o hacer la prueba) y no tener antecedentes penales",
        ca: "Batxillerat o títol de tècnic, català nivell B2 (o fer-ne la prova) i no tenir antecedents penals",
      },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "5 temas generales (Resolució PRE/2423/2022) y 20 específicos (Resolució JUS/4591/2024): derecho penal y procesal, derecho penitenciario, criminología y psicología",
        ca: "5 temes generals (Resolució PRE/2423/2022) i 20 d'específics (Resolució JUS/4591/2024): dret penal i processal, dret penitenciari, criminologia i psicologia",
      },
    },
  ],
  parts: [
    {
      name: { es: "1.ª prueba: test de conocimientos", ca: "1a prova: test de coneixements" },
      detail: {
        es: "60 preguntas (más 7 de reserva) de 4 opciones en 1 h 30 min: 15 de la parte general y 45 de la específica. Cada error resta 1/4. Se puntúa de 0 a 15 y hay que sacar un 7,5.",
        ca: "60 preguntes (més 7 de reserva) de 4 opcions en 1 h 30 min: 15 de la part general i 45 de l'específica. Cada error resta 1/4. Es puntua de 0 a 15 i cal treure un 7,5.",
      },
    },
    {
      name: {
        es: "1.ª prueba: supuesto práctico tipo test",
        ca: "1a prova: supòsit pràctic tipus test",
      },
      detail: {
        es: "25 preguntas (más 5 de reserva) sobre los temas 5, 6 y 8 a 18 de la parte específica, en 1 h 30 min. Misma penalización. Se puntúa de 0 a 20 y hay que sacar un 10.",
        ca: "25 preguntes (més 5 de reserva) sobre els temes 5, 6 i del 8 al 18 de la part específica, en 1 h 30 min. Mateixa penalització. Es puntua de 0 a 20 i cal treure un 10.",
      },
    },
    {
      name: { es: "2.ª prueba: capacidad física", ca: "2a prova: capacitat física" },
      detail: {
        es: "Circuito de agilidad, press de banca (35 kg hombres, 25 kg mujeres, máximo de repeticiones en 45 s) y course navette. Nota media de 0 a 10, mínimo 5 y al menos 0,5 en cada ejercicio.",
        ca: "Circuit d'agilitat, pressió sobre banc (35 kg homes, 25 kg dones, màxim de repeticions en 45 s) i course navette. Nota mitjana de 0 a 10, mínim 5 i com a mínim 0,5 a cada exercici.",
      },
    },
    {
      name: { es: "Resto del proceso", ca: "Resta del procés" },
      detail: {
        es: "Prueba de catalán si no se acredita el B2, reconocimiento médico, valoración de méritos (hasta 40 puntos), curso selectivo de 4 semanas en el CEJFE y 2 meses de prácticas.",
        ca: "Prova de català si no s'acredita el B2, reconeixement mèdic, valoració de mèrits (fins a 40 punts), curs selectiu de 4 setmanes al CEJFE i 2 mesos de pràctiques.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "1.ª prueba de la JU033", ca: "1a prova de la JU033" },
      value: { es: "22 de noviembre de 2025", ca: "22 de novembre de 2025" },
    },
    {
      label: { es: "Pruebas físicas de la JU033", ca: "Proves físiques de la JU033" },
      value: { es: "17, 18 y 19 de febrero de 2026", ca: "17, 18 i 19 de febrer de 2026" },
    },
    {
      label: { es: "Próxima convocatoria", ca: "Propera convocatòria" },
      value: {
        es: "Sin publicar a 27 de diciembre de 2026 (133 plazas de la oferta de 2026)",
        ca: "Sense publicar a 27 de desembre de 2026 (133 places de l'oferta del 2026)",
      },
    },
  ],
  calendarNote: {
    es: "Las convocatorias salen en el DOGC y en la web de oposiciones de ejecución penal del Departament de Justícia. Actualizaremos esta ficha cuando se publique la siguiente.",
    ca: "Les convocatòries surten al DOGC i al web d'oposicions d'execució penal del Departament de Justícia. Actualitzarem aquesta fitxa quan es publiqui la següent.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Es lo mismo que Ayudantes de Instituciones Penitenciarias?",
        ca: "És el mateix que Ajudants d'Institucions Penitenciàries?",
      },
      a: {
        es: "No. Las prisiones de Cataluña están transferidas a la Generalitat (RD 3482/1983) y tienen su propia oposición, con temario, examen y convocatorias distintos de los del Estado.",
        ca: "No. Les presons de Catalunya estan transferides a la Generalitat (RD 3482/1983) i tenen la seva pròpia oposició, amb temari, examen i convocatòries diferents dels de l'Estat.",
      },
    },
    {
      q: {
        es: "¿En qué idioma es el examen?",
        ca: "En quina llengua és l'examen?",
      },
      a: {
        es: "En catalán: las bases dicen que las pruebas de la fase de oposición se plantean en catalán. Además, hay que acreditar el nivel B2 o aprobar la prueba de catalán.",
        ca: "En català: les bases diuen que les proves de la fase d'oposició es plantegen en català. A més, cal acreditar el nivell B2 o aprovar la prova de català.",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos?",
        ca: "Hi ha psicotècnics?",
      },
      a: {
        es: "No hay una prueba psicotécnica puntuable. Las bases solo permiten pruebas médicas o psicotécnicas para comprobar las exclusiones médicas.",
        ca: "No hi ha cap prova psicotècnica puntuable. Les bases només permeten proves mèdiques o psicotècniques per comprovar les exclusions mèdiques.",
      },
    },
  ],
  sources: [
    {
      title: "Resolució JUS/2335/2025, convocatòria JU033 (DOGC 9439)",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1017522",
    },
    {
      title: "Acord GOV/61/2026, oferta d'ocupació pública 2026 (DOGC 9633)",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1040427",
    },
    {
      title: "Resolució JUS/4591/2024, temari de la part específica (DOGC 9318)",
      url: "https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1002936",
    },
    {
      title: "Departament de Justícia · Procés JU033",
      url: "https://justicia.gencat.cat/ca/serveis/treballar/oposicions/funcionaris/execuciopenal/encurs/ju033/",
    },
  ],
};

const TROPA_BOE = "https://www.boe.es/boe/dias/2026/01/08/pdfs/BOE-A-2026-436.pdf";

const tropa: ExamGuide = {
  slug: "tropa-marineria",
  verifiedOn: "2026-12-18",
  h1: {
    es: "Oposiciones a Tropa y Marinería (Fuerzas Armadas)",
    ca: "Oposicions a Tropa i Marineria (Forces Armades)",
  },
  seoTitle: {
    es: "Tropa y Marinería 2027: requisitos, psicotécnico y baremo",
    ca: "Tropa i Marineria 2027: requisits, psicotècnic i barem",
  },
  seoDescription: {
    es: "Tropa y Marinería: requisitos, prueba de aptitudes, baremo de méritos y pruebas físicas. Simulacros y fuentes oficiales.",
    ca: "Tropa i Marineria: requisits, prova d'aptituds, barem de mèrits i proves físiques. Simulacres i fonts oficials.",
  },
  intro: {
    es: "Resumen del proceso de selección para militar de tropa y marinería con los datos de las bases del primer ciclo de 2026 (Resolución 452/38557/2025, BOE de 8 de enero de 2026). No hay temario: la nota sale de una prueba de aptitudes (70 %) y de los méritos (30 %). Cada año hay dos ciclos; cuando se publique la convocatoria de 2027 actualizaremos plazas y fechas.",
    ca: "Resum del procés de selecció per a militar de tropa i marineria amb les dades de les bases del primer cicle del 2026 (Resolució 452/38557/2025, BOE de 8 de gener de 2026). No hi ha temari: la nota surt d'una prova d'aptituds (70 %) i dels mèrits (30 %). Cada any hi ha dos cicles; quan es publiqui la convocatòria del 2027 actualitzarem places i dates.",
  },
  facts: [
    {
      label: { es: "Bases", ca: "Bases" },
      value: {
        es: "Resolución 452/38557/2025, de 29 de diciembre (BOE 08/01/2026)",
        ca: "Resolució 452/38557/2025, de 29 de desembre (BOE 08/01/2026)",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "4.527 en el primer ciclo de 2026 (320 abiertas también a extranjeros) y 4.523 en el segundo",
        ca: "4.527 al primer cicle del 2026 (320 obertes també a estrangers) i 4.523 al segon",
      },
    },
    {
      label: { es: "Requisitos", ca: "Requisits" },
      value: {
        es: "De 18 a 29 años (sin haber cumplido 29 al ingresar), título de ESO o equivalente, sin antecedentes penales, y nacionalidad española o de uno de los países del apéndice 2 con residencia legal",
        ca: "De 18 a 29 anys (sense haver-ne fet 29 en ingressar), títol d'ESO o equivalent, sense antecedents penals, i nacionalitat espanyola o d'un dels països de l'apèndix 2 amb residència legal",
      },
    },
    {
      label: { es: "Nota final", ca: "Nota final" },
      value: {
        es: "(7 × aptitudes + 3 × méritos) / 10, cada parte de 0 a 10",
        ca: "(7 × aptituds + 3 × mèrits) / 10, cada part de 0 a 10",
      },
    },
  ],
  parts: [
    {
      name: { es: "Prueba de aptitudes (psicotécnico)", ca: "Prova d'aptituds (psicotècnic)" },
      detail: {
        es: "Mide siete factores: verbal, numérico, espacial, mecánico, perceptivo, memoria y razonamiento abstracto. Se hace preferentemente en ordenador, sin lápiz, papel, calculadora ni móvil. La puntuación son los aciertos pasados a una nota de 0 a 10, que cuenta un 70 % y no tiene mínimo. Las bases no dicen cuántas preguntas ni cuánto tiempo; las academias describen 7 bloques de 15 preguntas de 4 opciones, 7 minutos por bloque y sin penalización.",
        ca: "Mesura set factors: verbal, numèric, espacial, mecànic, perceptiu, memòria i raonament abstracte. Es fa preferentment a l'ordinador, sense llapis, paper, calculadora ni mòbil. La puntuació són els encerts passats a una nota de 0 a 10, que compta un 70 % i no té mínim. Les bases no diuen quantes preguntes ni quant de temps; les acadèmies descriuen 7 blocs de 15 preguntes de 4 opcions, 7 minuts per bloc i sense penalització.",
      },
    },
    {
      name: { es: "Concurso de méritos", ca: "Concurs de mèrits" },
      detail: {
        es: "Hasta 40 puntos que se pasan a una nota de 0 a 10 (cuenta un 30 %). Puntúan el permiso de conducir (de 3 puntos el B a 9 el D), el inglés (de 3 a 8 puntos según el nivel), la titulación (6 la ESO, 16 Bachiller o grado medio, 30 un grado medio en ciertas plazas) y el tiempo de servicio y las recompensas militares (hasta 4).",
        ca: "Fins a 40 punts que es passen a una nota de 0 a 10 (compta un 30 %). Puntuen el permís de conduir (de 3 punts el B a 9 el D), l'anglès (de 3 a 8 punts segons el nivell), la titulació (6 l'ESO, 16 Batxillerat o grau mitjà, 30 un grau mitjà en certes places) i el temps de servei i les recompenses militars (fins a 4).",
      },
    },
    {
      name: { es: "Segunda fase", ca: "Segona fase" },
      detail: {
        es: "Pruebas psicológicas, reconocimiento médico y pruebas físicas, todas de apto o no apto. Marcas físicas de ingreso: 9 flexiones de brazos los hombres y 5 las mujeres, 40 segundos de plancha abdominal, circuito de agilidad en 15,4 s (hombres) o 17,1 s (mujeres) y 2.000 metros en 11'54\" (hombres) o 12'58\" (mujeres).",
        ca: "Proves psicològiques, reconeixement mèdic i proves físiques, totes d'apte o no apte. Marques físiques d'ingrés: 9 flexions de braços els homes i 5 les dones, 40 segons de planxa abdominal, circuit d'agilitat en 15,4 s (homes) o 17,1 s (dones) i 2.000 metres en 11'54\" (homes) o 12'58\" (dones).",
      },
    },
  ],
  calendar: [
    {
      label: { es: "1.er ciclo de 2026", ca: "1r cicle del 2026" },
      value: {
        es: "Cita previa del 9 de enero al 22 de febrero; ingreso el 4 de mayo de 2026",
        ca: "Cita prèvia del 9 de gener al 22 de febrer; ingrés el 4 de maig del 2026",
      },
    },
    {
      label: { es: "2.º ciclo de 2026", ca: "2n cicle del 2026" },
      value: {
        es: "Cita previa del 5 de junio al 12 de julio; ingreso el 3 de noviembre de 2026",
        ca: "Cita prèvia del 5 de juny al 12 de juliol; ingrés el 3 de novembre del 2026",
      },
    },
    {
      label: { es: "Convocatoria de 2027", ca: "Convocatòria del 2027" },
      value: {
        es: "Pendiente de publicar (la de 2026 salió el 8 de enero)",
        ca: "Pendent de publicar (la del 2026 va sortir el 8 de gener)",
      },
    },
  ],
  calendarNote: {
    es: "Las pruebas no tienen una fecha común: el centro de selección da la fecha al pedir la cita previa. Consulta siempre la convocatoria oficial.",
    ca: "Les proves no tenen una data comuna: el centre de selecció dona la data en demanar la cita prèvia. Consulta sempre la convocatòria oficial.",
  },
  psychoTypes: [
    "analogies",
    "synonyms",
    "antonyms",
    "spelling",
    "numeric",
    "percentages",
    "equations",
    "spatial",
    "mechanical",
    "attention",
    "memory",
    "series",
    "letters",
    "matrices",
  ],
  psychoNote: {
    es: "Nuestro simulacro tiene 15 ejercicios de cada factor de las bases: verbal (analogías, sinónimos, antónimos y ortografía), numérico, espacial, mecánico, perceptivo (atención), memoria y razonamiento abstracto (series y matrices).",
    ca: "El nostre simulacre té 15 exercicis de cada factor de les bases: verbal (analogies, sinònims, antònims i ortografia), numèric, espacial, mecànic, perceptiu (atenció), memòria i raonament abstracte (sèries i matrius).",
  },
  faq: [
    {
      q: {
        es: "¿Hay temario en Tropa y Marinería?",
        ca: "Hi ha temari a Tropa i Marineria?",
      },
      a: {
        es: "No. La primera fase es un concurso de méritos y una prueba de aptitudes. Lo que más pesa es el psicotécnico (un 70 % de la nota), así que la preparación es practicar los siete tipos de ejercicio.",
        ca: "No. La primera fase és un concurs de mèrits i una prova d'aptituds. El que pesa més és el psicotècnic (un 70 % de la nota), així que la preparació és practicar els set tipus d'exercici.",
      },
    },
    {
      q: {
        es: "¿Restan los errores en el psicotécnico de Tropa y Marinería?",
        ca: "Resten els errors al psicotècnic de Tropa i Marineria?",
      },
      a: {
        es: "Las bases dicen que la puntuación directa es el número de aciertos, que luego se pasa a una nota de 0 a 10. No hablan de restar errores.",
        ca: "Les bases diuen que la puntuació directa és el nombre d'encerts, que després es passa a una nota de 0 a 10. No parlen de restar errors.",
      },
    },
    {
      q: {
        es: "¿Qué edad hay que tener para entrar en Tropa y Marinería?",
        ca: "Quina edat cal tenir per entrar a Tropa i Marineria?",
      },
      a: {
        es: "Tener 18 años cumplidos (o cumplirlos antes de la incorporación) y no haber cumplido 29 antes de esa fecha.",
        ca: "Tenir 18 anys fets (o fer-los abans de la incorporació) i no haver-ne fet 29 abans d'aquesta data.",
      },
    },
    {
      q: {
        es: "¿Cuánto cuentan el carné de conducir y el inglés?",
        ca: "Quant compten el carnet de conduir i l'anglès?",
      },
      a: {
        es: "Entre los dos pueden sumar hasta 17 de los 40 puntos de méritos: el permiso B da 3 puntos y el D, 9; el inglés, de 3 (nivel SLP 1.1.1.1) a 8 (3.3.3.3), contando la destreza más baja.",
        ca: "Entre tots dos poden sumar fins a 17 dels 40 punts de mèrits: el permís B dona 3 punts i el D, 9; l'anglès, de 3 (nivell SLP 1.1.1.1) a 8 (3.3.3.3), comptant la destresa més baixa.",
      },
    },
  ],
  sources: [
    {
      title: "Resolución 452/38557/2025 (BOE-A-2026-436): convocatoria de tropa y marinería 2026",
      url: TROPA_BOE,
    },
    {
      title: "La Moncloa: segunda convocatoria de tropa y marinería de 2026",
      url: "https://www.lamoncloa.gob.es/serviciosdeprensa/notasprensa/defensa/Paginas/2026/010626-segunda-convocatoria-tropa-marineria.aspx",
    },
  ],
};

const AEAT_BOE = "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-26950";

const agentesHacienda: ExamGuide = {
  slug: "agentes-hacienda",
  verifiedOn: "2026-12-26",
  h1: {
    es: "Oposiciones a Agentes de la Hacienda Pública",
    ca: "Oposicions a Agents de la Hisenda Pública",
  },
  seoTitle: {
    es: "Oposiciones Agentes de Hacienda 2026: 1.065 plazas, examen y temario",
    ca: "Oposicions Agents d'Hisenda 2026: 1.065 places, examen i temari",
  },
  seoDescription: {
    es: "Agentes de Hacienda 2026: 1.065 plazas, test de 80 preguntas y 10 supuestos. Solicitudes desde el 24/12/2026. BOE-A-2026-26950.",
    ca: "Agents d'Hisenda 2026: 1.065 places, test de 80 preguntes i 10 supòsits. Sol·licituds des del 24/12/2026. BOE-A-2026-26950.",
  },
  intro: {
    es: "Resumen de la convocatoria de 2026 del Cuerpo General Administrativo de la Administración del Estado, especialidad de Agentes de la Hacienda Pública (Resolución de 3 de diciembre de 2026 de la Presidencia de la Agencia Tributaria, BOE de 23/12/2026). Todos los datos salen de las bases oficiales. La parte común del temario coincide con Auxiliar y Administrativo del Estado; la específica es Hacienda Pública y Derecho Tributario.",
    ca: "Resum de la convocatòria del 2026 del Cos General Administratiu de l'Administració de l'Estat, especialitat d'Agents de la Hisenda Pública (Resolució de 3 de desembre de 2026 de la Presidència de l'Agència Tributària, BOE de 23/12/2026). Totes les dades surten de les bases oficials. La part comuna del temari coincideix amb Auxiliar i Administratiu de l'Estat; l'específica és Hisenda Pública i Dret Tributari.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "BOE-A-2026-26950 (BOE núm. 317, 23/12/2026), código 1135H",
        ca: "BOE-A-2026-26950 (BOE núm. 317, 23/12/2026), codi 1135H",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "1.065 de acceso libre (144 reservadas a personas con discapacidad) y 500 de promoción interna",
        ca: "1.065 d'accés lliure (144 reservades a persones amb discapacitat) i 500 de promoció interna",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: {
        es: "Bachiller o Técnico (o estar en condiciones de obtenerlo al acabar el plazo de solicitudes)",
        ca: "Batxillerat o Tècnic (o estar en condicions d'obtenir-lo en acabar el termini de sol·licituds)",
      },
    },
    {
      label: { es: "Tasa", ca: "Taxa" },
      value: {
        es: "15,57 € en acceso libre (importe reducido de 7,79 € para familias numerosas); hay exenciones",
        ca: "15,57 € en accés lliure (import reduït de 7,79 € per a famílies nombroses); hi ha exempcions",
      },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "32 temas: 7 de organización del Estado, 5 de derecho administrativo y 20 de Hacienda Pública y Derecho Tributario",
        ca: "32 temes: 7 d'organització de l'Estat, 5 de dret administratiu i 20 d'Hisenda Pública i Dret Tributari",
      },
    },
    {
      label: { es: "Sedes de examen", ca: "Seus d'examen" },
      value: {
        es: "A Coruña, Barcelona, Madrid, Málaga, Palma, Santa Cruz de Tenerife, Sevilla, Valencia y Valladolid",
        ca: "A Coruña, Barcelona, Madrid, Màlaga, Palma, Santa Cruz de Tenerife, Sevilla, València i Valladolid",
      },
    },
  ],
  parts: [
    {
      name: { es: "Primer ejercicio (test)", ca: "Primer exercici (test)" },
      detail: {
        es: "80 preguntas de 4 respuestas, una correcta, sobre todo el programa. 90 minutos. Cada error resta un cuarto de acierto y en blanco no resta. Se califica de 0 a 10 y hay que llegar a 5.",
        ca: "80 preguntes de 4 respostes, una de correcta, sobre tot el programa. 90 minuts. Cada error resta un quart d'encert i en blanc no resta. Es qualifica de 0 a 10 i cal arribar a 5.",
      },
    },
    {
      name: {
        es: "Segundo ejercicio (supuestos prácticos)",
        ca: "Segon exercici (supòsits pràctics)",
      },
      detail: {
        es: "10 supuestos prácticos de las materias específicas (Hacienda Pública y Derecho Tributario), con respuestas breves y razonadas por escrito. 2 horas y 30 minutos. Se califica de 0 a 30 y hay que llegar a 15.",
        ca: "10 supòsits pràctics de les matèries específiques (Hisenda Pública i Dret Tributari), amb respostes breus i raonades per escrit. 2 hores i 30 minuts. Es qualifica de 0 a 30 i cal arribar a 15.",
      },
    },
    {
      name: { es: "Nota final", ca: "Nota final" },
      detail: {
        es: "Suma de los dos ejercicios, que son eliminatorios y pueden hacerse el mismo día. Si superas el primero pero no apruebas, te guardan esa nota para la convocatoria siguiente.",
        ca: "Suma dels dos exercicis, que són eliminatoris i es poden fer el mateix dia. Si superes el primer però no aproves, et guarden aquesta nota per a la convocatòria següent.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Publicación de la convocatoria", ca: "Publicació de la convocatòria" },
      value: { es: "23/12/2026", ca: "23/12/2026" },
    },
    {
      label: {
        es: "Solicitudes de la convocatoria 2026",
        ca: "Sol·licituds de la convocatòria 2026",
      },
      value: {
        es: "20 días hábiles desde el 24/12/2026",
        ca: "20 dies hàbils des del 24/12/2026",
      },
    },
    {
      label: { es: "Primer ejercicio", ca: "Primer exercici" },
      value: {
        es: "Sin fecha: se publicará con la lista de admitidos",
        ca: "Sense data: es publicarà amb la llista d'admesos",
      },
    },
  ],
  calendarNote: {
    es: "Las solicitudes se presentan por internet en la sede de la Agencia Tributaria (modelo 791). La lista provisional de admitidos sale como máximo un mes después del fin del plazo y trae el lugar, la fecha y la hora del primer ejercicio.",
    ca: "Les sol·licituds es presenten per internet a la seu de l'Agència Tributària (model 791). La llista provisional d'admesos surt com a màxim un mes després del final del termini i porta el lloc, la data i l'hora del primer exercici.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Cómo es el examen de Agentes de Hacienda?",
        ca: "Com és l'examen d'Agents d'Hisenda?",
      },
      a: {
        es: "Dos ejercicios eliminatorios: un test de 80 preguntas en 90 minutos (cada error resta 1/4, de 0 a 10 y mínimo 5) y 10 supuestos prácticos de las materias específicas en 2 horas y 30 minutos (de 0 a 30 y mínimo 15).",
        ca: "Dos exercicis eliminatoris: un test de 80 preguntes en 90 minuts (cada error resta 1/4, de 0 a 10 i mínim 5) i 10 supòsits pràctics de les matèries específiques en 2 hores i 30 minuts (de 0 a 30 i mínim 15).",
      },
    },
    {
      q: {
        es: "¿Cuántas plazas hay de Agentes de Hacienda en 2026?",
        ca: "Quantes places hi ha d'Agents d'Hisenda el 2026?",
      },
      a: {
        es: "1.065 de acceso libre, de las que 144 están reservadas a personas con discapacidad, y 500 de promoción interna (BOE-A-2026-26950).",
        ca: "1.065 d'accés lliure, de les quals 144 estan reservades a persones amb discapacitat, i 500 de promoció interna (BOE-A-2026-26950).",
      },
    },
    {
      q: {
        es: "¿Hasta cuándo puedo apuntarme?",
        ca: "Fins quan em puc apuntar?",
      },
      a: {
        es: "El plazo es de 20 días hábiles desde el día siguiente a la publicación en el BOE (23/12/2026). Consulta el último día en la sede de la Agencia Tributaria antes de presentar la solicitud.",
        ca: "El termini és de 20 dies hàbils des de l'endemà de la publicació al BOE (23/12/2026). Consulta l'últim dia a la seu de l'Agència Tributària abans de presentar la sol·licitud.",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos en Agentes de Hacienda?",
        ca: "Hi ha psicotècnics a Agents d'Hisenda?",
      },
      a: {
        es: "No. La convocatoria solo tiene el test de conocimientos y los supuestos prácticos.",
        ca: "No. La convocatòria només té el test de coneixements i els supòsits pràctics.",
      },
    },
    {
      q: {
        es: "¿Qué temario entra en Agentes de Hacienda?",
        ca: "Quin temari entra a Agents d'Hisenda?",
      },
      a: {
        es: "32 temas: 7 de organización del Estado y 5 de derecho administrativo (los mismos que en Auxiliar y Administrativo del Estado) y 20 de Hacienda Pública y Derecho Tributario: sistema fiscal, Agencia Tributaria, Ley General Tributaria, gestión, inspección, recaudación, sanciones, revisión, IRPF, Sociedades, IVA y Aduanas. Los supuestos prácticos son solo de estos 20.",
        ca: "32 temes: 7 d'organització de l'Estat i 5 de dret administratiu (els mateixos que a Auxiliar i Administratiu de l'Estat) i 20 d'Hisenda Pública i Dret Tributari: sistema fiscal, Agència Tributària, Llei general tributària, gestió, inspecció, recaptació, sancions, revisió, IRPF, Societats, IVA i Duanes. Els supòsits pràctics són només d'aquests 20.",
      },
    },
  ],
  sources: [
    {
      title:
        "Resolución de 3 de diciembre de 2026, de la Presidencia de la AEAT (BOE-A-2026-26950)",
      url: AEAT_BOE,
    },
    {
      title: "Agencia Tributaria · Trabajar en la Agencia Tributaria",
      url: "https://sede.agenciatributaria.gob.es/Sede/trabajar-agencia-tributaria.html",
    },
  ],
};

const SEGSOC_BOE = "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27055";

const administrativoSeguridadSocial: ExamGuide = {
  slug: "administrativo-seguridad-social",
  verifiedOn: "2026-12-28",
  h1: {
    es: "Oposiciones a Administrativo de la Seguridad Social",
    ca: "Oposicions a Administratiu de la Seguretat Social",
  },
  seoTitle: {
    es: "Administrativo Seguridad Social 2026: 1.100 plazas, examen y temario",
    ca: "Administratiu Seguretat Social 2026: 1.100 places, examen i temari",
  },
  seoDescription: {
    es: "Administrativo de la Seguridad Social (BOE-A-2026-27055): 1.100 plazas libres. Ejercicio único de 120 minutos: test de 70 preguntas y supuesto de 20.",
    ca: "Administratiu de la Seguretat Social (BOE-A-2026-27055): 1.100 places lliures. Exercici únic de 120 minuts: test de 70 preguntes i supòsit pràctic de 20.",
  },
  intro: {
    es: "Resumen de la convocatoria de 2026 del Cuerpo Administrativo de la Administración de la Seguridad Social (Resolución de 16 de diciembre de 2026 de la Subsecretaría de Inclusión, Seguridad Social y Migraciones, BOE de 24/12/2026). Todos los datos salen de las bases oficiales. Casi todo el temario general coincide con Auxiliar y Administrativo del Estado; el específico son 13 temas de Seguridad Social.",
    ca: "Resum de la convocatòria del 2026 del Cos Administratiu de l'Administració de la Seguretat Social (Resolució de 16 de desembre de 2026 de la Sotssecretaria d'Inclusió, Seguretat Social i Migracions, BOE de 24/12/2026). Totes les dades surten de les bases oficials. Gairebé tot el temari general coincideix amb Auxiliar i Administratiu de l'Estat; l'específic són 13 temes de Seguretat Social.",
  },
  facts: [
    {
      label: { es: "Convocatoria", ca: "Convocatòria" },
      value: {
        es: "BOE-A-2026-27055 (BOE núm. 318, 24/12/2026), código 1616",
        ca: "BOE-A-2026-27055 (BOE núm. 318, 24/12/2026), codi 1616",
      },
    },
    {
      label: { es: "Plazas", ca: "Places" },
      value: {
        es: "1.100 de acceso libre (88 reservadas a personas con discapacidad) y 340 de promoción interna",
        ca: "1.100 d'accés lliure (88 reservades a persones amb discapacitat) i 340 de promoció interna",
      },
    },
    {
      label: { es: "Titulación", ca: "Titulació" },
      value: {
        es: "Bachiller o Técnico (o estar en condiciones de obtenerlo al acabar el plazo de solicitudes)",
        ca: "Batxillerat o Tècnic (o estar en condicions d'obtenir-lo en acabar el termini de sol·licituds)",
      },
    },
    {
      label: { es: "Tasa", ca: "Taxa" },
      value: {
        es: "15,57 € en acceso libre (7,79 € para familias numerosas de categoría general); hay exenciones",
        ca: "15,57 € en accés lliure (7,79 € per a famílies nombroses de categoria general); hi ha exempcions",
      },
    },
    {
      label: { es: "Programa", ca: "Programa" },
      value: {
        es: "36 temas: 23 de temario general y 13 de temario específico de Seguridad Social",
        ca: "36 temes: 23 de temari general i 13 de temari específic de Seguretat Social",
      },
    },
    {
      label: { es: "Sedes de examen", ca: "Seus d'examen" },
      value: {
        es: "A Coruña, Barcelona, Madrid, Málaga, Pamplona, Palma de Mallorca, Santa Cruz de Tenerife, Sevilla, Valencia y Valladolid",
        ca: "A Coruña, Barcelona, Madrid, Màlaga, Pamplona, Palma de Mallorca, Santa Cruz de Tenerife, Sevilla, València i Valladolid",
      },
    },
  ],
  parts: [
    {
      name: { es: "Primera parte (test)", ca: "Primera part (test)" },
      detail: {
        es: "70 preguntas de 4 respuestas, una correcta, sobre el temario general y el de Seguridad Social (más 3 de reserva). Cada error resta un cuarto de acierto y en blanco no resta. Se califica de 0 a 50 y hacen falta 25 para que corrijan la segunda parte.",
        ca: "70 preguntes de 4 respostes, una de correcta, sobre el temari general i el de Seguretat Social (més 3 de reserva). Cada error resta un quart d'encert i en blanc no resta. Es qualifica de 0 a 50 i en calen 25 perquè corregeixin la segona part.",
      },
    },
    {
      name: { es: "Segunda parte (supuesto práctico)", ca: "Segona part (supòsit pràctic)" },
      detail: {
        es: "Un supuesto práctico de Seguridad Social desglosado en 20 preguntas de 4 respuestas (más 3 de reserva), con la misma penalización. Se califica de 0 a 50 y hay que llegar a 25.",
        ca: "Un supòsit pràctic de Seguretat Social desglossat en 20 preguntes de 4 respostes (més 3 de reserva), amb la mateixa penalització. Es qualifica de 0 a 50 i cal arribar a 25.",
      },
    },
    {
      name: { es: "Tiempo y nota final", ca: "Temps i nota final" },
      detail: {
        es: "Las dos partes forman un ejercicio único de 120 minutos y las dos son eliminatorias. La nota es la suma de ambas, con las puntuaciones transformadas según los baremos que fije el tribunal.",
        ca: "Les dues parts formen un exercici únic de 120 minuts i totes dues són eliminatòries. La nota és la suma de les dues, amb les puntuacions transformades segons els barems que fixi el tribunal.",
      },
    },
  ],
  calendar: [
    {
      label: { es: "Publicación de la convocatoria", ca: "Publicació de la convocatòria" },
      value: { es: "24/12/2026", ca: "24/12/2026" },
    },
    {
      label: {
        es: "Solicitudes de la convocatoria 2026",
        ca: "Sol·licituds de la convocatòria 2026",
      },
      value: {
        es: "20 días hábiles desde el día siguiente a la publicación en el BOE (24/12/2026)",
        ca: "20 dies hàbils des de l'endemà de la publicació al BOE (24/12/2026)",
      },
    },
    {
      label: { es: "Ejercicio único", ca: "Exercici únic" },
      value: {
        es: "Sin fecha: se publicará con la lista de admitidos",
        ca: "Sense data: es publicarà amb la llista d'admesos",
      },
    },
  ],
  calendarNote: {
    es: "La solicitud (modelo 790) se presenta por internet en el servicio de Inscripción en Pruebas Selectivas (IPS) del Punto de Acceso General. La lista provisional de admitidos sale como máximo un mes después del fin del plazo y trae el lugar, la fecha y la hora del ejercicio.",
    ca: "La sol·licitud (model 790) es presenta per internet al servei d'Inscripció en Proves Selectives (IPS) del Punt d'Accés General. La llista provisional d'admesos surt com a màxim un mes després del final del termini i porta el lloc, la data i l'hora de l'exercici.",
  },
  psychoTypes: [],
  psychoNote: { es: "", ca: "" },
  faq: [
    {
      q: {
        es: "¿Cómo es el examen de Administrativo de la Seguridad Social?",
        ca: "Com és l'examen d'Administratiu de la Seguretat Social?",
      },
      a: {
        es: "Un ejercicio único de 120 minutos con dos partes eliminatorias: 70 preguntas tipo test del temario general y del de Seguridad Social (de 0 a 50, 25 para pasar a la segunda) y un supuesto práctico de 20 preguntas de Seguridad Social (de 0 a 50 y mínimo 25). Cada error resta 1/4.",
        ca: "Un exercici únic de 120 minuts amb dues parts eliminatòries: 70 preguntes tipus test del temari general i del de Seguretat Social (de 0 a 50, 25 per passar a la segona) i un supòsit pràctic de 20 preguntes de Seguretat Social (de 0 a 50 i mínim 25). Cada error resta 1/4.",
      },
    },
    {
      q: {
        es: "¿Cuántas plazas hay de Administrativo de la Seguridad Social en 2026?",
        ca: "Quantes places hi ha d'Administratiu de la Seguretat Social el 2026?",
      },
      a: {
        es: "1.100 de acceso libre, de las que 88 están reservadas a personas con discapacidad, y 340 de promoción interna (BOE-A-2026-27055).",
        ca: "1.100 d'accés lliure, de les quals 88 estan reservades a persones amb discapacitat, i 340 de promoció interna (BOE-A-2026-27055).",
      },
    },
    {
      q: {
        es: "¿Hasta cuándo puedo apuntarme?",
        ca: "Fins quan em puc apuntar?",
      },
      a: {
        es: "Las bases dan 20 días hábiles contados desde el día siguiente a la publicación en el BOE (24/12/2026). Comprueba el último día en el Punto de Acceso General antes de presentar la solicitud.",
        ca: "Les bases donen 20 dies hàbils comptats des de l'endemà de la publicació al BOE (24/12/2026). Comprova l'últim dia al Punt d'Accés General abans de presentar la sol·licitud.",
      },
    },
    {
      q: {
        es: "¿Hay psicotécnicos en Administrativo de la Seguridad Social?",
        ca: "Hi ha psicotècnics a Administratiu de la Seguretat Social?",
      },
      a: {
        es: "No. El ejercicio solo tiene el test de conocimientos y el supuesto práctico. Tampoco hay ofimática, a diferencia de Administrativo del Estado.",
        ca: "No. L'exercici només té el test de coneixements i el supòsit pràctic. Tampoc hi ha ofimàtica, a diferència d'Administratiu de l'Estat.",
      },
    },
    {
      q: {
        es: "¿Qué temario entra en Administrativo de la Seguridad Social?",
        ca: "Quin temari entra a Administratiu de la Seguretat Social?",
      },
      a: {
        es: "36 temas. 23 de temario general (Constitución, organización del Estado, Unión Europea, Ministerio de Inclusión, derecho administrativo, personal, atención al público, igualdad, protección de datos y administración electrónica) y 13 de Seguridad Social: campo de aplicación, afiliación, cotización, recaudación, acción protectora, incapacidades, nacimiento y cuidado de menor, jubilación, muerte y supervivencia, no contributivas e ingreso mínimo vital, y patrimonio. El supuesto práctico es solo de estos 13.",
        ca: "36 temes. 23 de temari general (Constitució, organització de l'Estat, Unió Europea, Ministeri d'Inclusió, dret administratiu, personal, atenció al públic, igualtat, protecció de dades i administració electrònica) i 13 de Seguretat Social: camp d'aplicació, afiliació, cotització, recaptació, acció protectora, incapacitats, naixement i cura de menor, jubilació, mort i supervivència, no contributives i ingrés mínim vital, i patrimoni. El supòsit pràctic és només d'aquests 13.",
      },
    },
  ],
  sources: [
    {
      title:
        "Resolución de 16 de diciembre de 2026, de la Subsecretaría de Inclusión, Seguridad Social y Migraciones (BOE-A-2026-27055)",
      url: SEGSOC_BOE,
    },
    {
      title: "Seguridad Social · Oferta pública de empleo",
      url: "https://www.seg-social.es/",
    },
  ],
};

const GUIDES: Record<string, ExamGuide> = {
  [mossos.slug]: mossos,
  [auxiliar.slug]: auxiliar,
  [administrativo.slug]: administrativo,
  [auxilio.slug]: auxilio,
  [tramitacion.slug]: tramitacion,
  [policiaNacional.slug]: policiaNacional,
  [guardiaCivil.slug]: guardiaCivil,
  [guardiaUrbana.slug]: guardiaUrbana,
  [policiaLocal.slug]: policiaLocal,
  [bombers.slug]: bombers,
  [ayudantesIipp.slug]: ayudantesIipp,
  [prisionesCatalunya.slug]: prisionesCatalunya,
  [tropa.slug]: tropa,
  [agentesHacienda.slug]: agentesHacienda,
  [correosPersonalLaboral.slug]: correosPersonalLaboral,
  [administrativoSeguridadSocial.slug]: administrativoSeguridadSocial,
};

export const getExamGuide = (slug: string): ExamGuide | undefined => GUIDES[slug];
export const examGuides = (): ExamGuide[] => Object.values(GUIDES);
export { tr } from "./psycho-guides";

/** Nombre corto de la oposición (para enlaces): el h1 sin «Oposiciones a» ni la convocatoria. */
export function examShortName(g: ExamGuide, locale: string): string {
  const name = (locale === "ca" ? g.h1.ca : g.h1.es)
    .replace(/^Oposici(?:ones|ons) (?:a la |a |d')/i, "")
    .replace(/\s*\((?:convocatoria|convocatòria) [^)]*\)$/i, "")
    .replace(/\s+20\d{2}(?:[-–]20\d{2})?$/, "");
  return name.charAt(0).toUpperCase() + name.slice(1);
}

/**
 * Oposiciones parecidas (mismo ámbito o temario que se solapa), para enlazar
 * entre fichas (ADR-071). Solo slugs con guía.
 */
const RELATED: Record<string, string[]> = {
  "mossos-esquadra": ["guardia-urbana-barcelona", "policia-local", "bombers-generalitat"],
  "auxiliar-administrativo-estado": [
    "administrativo-estado",
    "auxilio-judicial",
    "tramitacion-procesal",
  ],
  "administrativo-estado": [
    "auxiliar-administrativo-estado",
    "tramitacion-procesal",
    "auxilio-judicial",
  ],
  "auxilio-judicial": [
    "tramitacion-procesal",
    "auxiliar-administrativo-estado",
    "administrativo-estado",
  ],
  "tramitacion-procesal": [
    "auxilio-judicial",
    "administrativo-estado",
    "auxiliar-administrativo-estado",
  ],
  "policia-nacional-basica": [
    "guardia-civil-cabos-guardias",
    "ayudantes-instituciones-penitenciarias",
    "policia-local",
  ],
  "guardia-civil-cabos-guardias": [
    "policia-nacional-basica",
    "ayudantes-instituciones-penitenciarias",
    "mossos-esquadra",
  ],
  "guardia-urbana-barcelona": ["mossos-esquadra", "policia-local", "bombers-generalitat"],
  "policia-local": ["guardia-urbana-barcelona", "mossos-esquadra", "policia-nacional-basica"],
  "bombers-generalitat": ["mossos-esquadra", "guardia-urbana-barcelona", "policia-local"],
  "tropa-marineria": [
    "guardia-civil-cabos-guardias",
    "policia-nacional-basica",
    "ayudantes-instituciones-penitenciarias",
  ],
  "ayudantes-instituciones-penitenciarias": [
    "serveis-penitenciaris-catalunya",
    "policia-nacional-basica",
    "guardia-civil-cabos-guardias",
  ],
  "serveis-penitenciaris-catalunya": [
    "ayudantes-instituciones-penitenciarias",
    "mossos-esquadra",
    "guardia-urbana-barcelona",
  ],
  "administrativo-seguridad-social": [
    "administrativo-estado",
    "auxiliar-administrativo-estado",
    "agentes-hacienda",
  ],
  "agentes-hacienda": [
    "administrativo-estado",
    "auxiliar-administrativo-estado",
    "tramitacion-procesal",
  ],
  "correos-personal-laboral": [
    "auxiliar-administrativo-estado",
    "administrativo-estado",
    "agentes-hacienda",
  ],
};

export function relatedExamGuides(slug: string): ExamGuide[] {
  return (RELATED[slug] ?? []).map((s) => GUIDES[s]).filter((g): g is ExamGuide => !!g);
}
