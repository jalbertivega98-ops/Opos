import type { L } from "@/lib/seo/exam-guides";

/**
 * Cabecera visual de cada ficha (ADR-122): franja de datos y cifras con pestañas.
 * Solo datos oficiales ya verificados en la guía de la oposición (`exam-guides.ts`) o
 * en sus bases. Si un dato no es oficial, no se pone: el hueco se queda vacío.
 * Al cambiar una convocatoria, actualizar aquí y en su guía a la vez.
 */
export type HighlightIcon = "seats" | "questions" | "time" | "degree" | "age" | "score";

export type CompareRow = {
  slug: string;
  name: L;
  /** Subgrupo, solo si las bases lo dicen. */
  group?: string;
  degree?: L;
  seats?: L;
  exam?: L;
};

export type ExamHighlights = {
  /** Franja bajo el título: hasta 4 datos con icono. */
  strip: { icon: HighlightIcon; value: L; label: L }[];
  /** Aviso con el texto oficial del plazo (nunca una fecha calculada por nosotros). */
  notice?: L;
  /** Pestaña «Plazas»: cifras grandes con su explicación. */
  figures: { value: L; label: L; detail: L }[];
  /** Pestaña «Compara»: oposiciones parecidas con ficha en OPOSAPRUEBA. */
  compare?: CompareRow[];
};

const l = (es: string, ca: string = es): L => ({ es, ca });

/** Error que resta: mismo texto en todas las fichas. */
const penalty = (value: string, es: string, ca: string) => ({
  value: l(value),
  label: l("Por error", "Per error"),
  detail: l(es, ca),
});

const AGE_COMPARE: CompareRow[] = [
  {
    slug: "auxiliar-administrativo-estado",
    name: l("Auxiliar Administrativo", "Auxiliar Administratiu"),
    group: "C2",
    degree: l("ESO"),
    seats: l("1.450"),
    exam: l("110 preguntas en 110 minutos", "110 preguntes en 110 minuts"),
  },
  {
    slug: "administrativo-estado",
    name: l("Administrativo", "Administratiu"),
    group: "C1",
    degree: l("Bachiller o Técnico", "Batxillerat o Tècnic"),
    seats: l("2.300"),
    exam: l(
      "70 preguntas y un supuesto de 20 en 100 minutos",
      "70 preguntes i un supòsit de 20 en 100 minuts",
    ),
  },
  {
    slug: "agentes-hacienda",
    name: l("Agentes de Hacienda", "Agents d'Hisenda"),
    degree: l("Bachiller o Técnico", "Batxillerat o Tècnic"),
    seats: l("1.065"),
    exam: l(
      "Test de 80 preguntas en 90 minutos y 10 supuestos escritos",
      "Test de 80 preguntes en 90 minuts i 10 supòsits escrits",
    ),
  },
  {
    slug: "administrativo-seguridad-social",
    name: l("Administrativo de la Seguridad Social", "Administratiu de la Seguretat Social"),
    group: "C1",
    degree: l("Bachiller o Técnico", "Batxillerat o Tècnic"),
    seats: l("1.100"),
    exam: l(
      "70 preguntas y un supuesto de 20 en 120 minutos",
      "70 preguntes i un supòsit de 20 en 120 minuts",
    ),
  },
];

const JUSTICE_COMPARE: CompareRow[] = [
  {
    slug: "auxilio-judicial",
    name: l("Auxilio Judicial", "Auxili Judicial"),
    degree: l("ESO"),
    seats: l("425"),
    exam: l("Test de 100 preguntas y casos prácticos", "Test de 100 preguntes i casos pràctics"),
  },
  {
    slug: "tramitacion-procesal",
    name: l("Tramitación Procesal", "Tramitació Processal"),
    degree: l("Bachillerato", "Batxillerat"),
    seats: l("1.155"),
    exam: l(
      "Test de 100 preguntas, caso práctico y ofimática",
      "Test de 100 preguntes, cas pràctic i ofimàtica",
    ),
  },
];

const STATE_POLICE_COMPARE: CompareRow[] = [
  {
    slug: "policia-nacional-basica",
    name: l("Policía Nacional", "Policia Nacional"),
    seats: l("2.704"),
    exam: l("100 preguntas de 3 opciones en 50 minutos", "100 preguntes de 3 opcions en 50 minuts"),
  },
  {
    slug: "guardia-civil-cabos-guardias",
    name: l("Guardia Civil", "Guàrdia Civil"),
    seats: l("3.240"),
    exam: l(
      "100 preguntas de conocimientos, ortografía, inglés y aptitudes",
      "100 preguntes de coneixements, ortografia, anglès i aptituds",
    ),
  },
];

const CAT_POLICE_COMPARE: CompareRow[] = [
  {
    slug: "mossos-esquadra",
    name: l("Mossos d'Esquadra"),
    seats: l("1.587"),
    exam: l(
      "30 preguntas de conocimientos y 80 de aptitudes",
      "30 preguntes de coneixements i 80 d'aptituds",
    ),
  },
  {
    slug: "guardia-urbana-barcelona",
    name: l("Guardia Urbana de Barcelona", "Guàrdia Urbana de Barcelona"),
    seats: l("134"),
    exam: l(
      "Hasta 90 preguntas en catalán y tests aptitudinales",
      "Fins a 90 preguntes en català i tests aptitudinals",
    ),
  },
  {
    slug: "policia-local",
    name: l("Policía local de Cataluña", "Policia local de Catalunya"),
    exam: l(
      "Según cada ayuntamiento (modelo Terrassa: 50 + 50 preguntas)",
      "Segons cada ajuntament (model Terrassa: 50 + 50 preguntes)",
    ),
  },
];

const PRISON_COMPARE: CompareRow[] = [
  {
    slug: "ayudantes-instituciones-penitenciarias",
    name: l("Ayudantes de IIPP (Estado)", "Ajudants d'IIPP (Estat)"),
    group: "C1",
    seats: l("1.050"),
    exam: l(
      "Test de 120 preguntas y 8 supuestos prácticos",
      "Test de 120 preguntes i 8 supòsits pràctics",
    ),
  },
  {
    slug: "serveis-penitenciaris-catalunya",
    name: l("Serveis penitenciaris (Cataluña)", "Serveis penitenciaris (Catalunya)"),
    degree: l("Bachillerato o técnico", "Batxillerat o tècnic"),
    seats: l("133 (oferta 2026)", "133 (oferta 2026)"),
    exam: l(
      "Test de 60 preguntas, supuesto tipo test de 25 y pruebas físicas",
      "Test de 60 preguntes, supòsit tipus test de 25 i proves físiques",
    ),
  },
];

const AGE_NOTICE = l(
  "Convocatoria 2026 publicada en el BOE del 26/11/2026. Solicitudes: 20 días hábiles desde el 27/11/2026.",
  "Convocatòria 2026 publicada al BOE del 26/11/2026. Sol·licituds: 20 dies hàbils des del 27/11/2026.",
);

export const EXAM_HIGHLIGHTS: Record<string, ExamHighlights> = {
  "auxiliar-administrativo-estado": {
    strip: [
      {
        icon: "seats",
        value: l("1.450"),
        label: l("plazas en la convocatoria 2026", "places a la convocatòria 2026"),
      },
      {
        icon: "questions",
        value: l("60 + 50"),
        label: l("preguntas en dos partes", "preguntes en dues parts"),
      },
      { icon: "time", value: l("110 min"), label: l("ejercicio único", "exercici únic") },
      { icon: "degree", value: l("ESO"), label: l("titulación exigida", "titulació exigida") },
    ],
    notice: AGE_NOTICE,
    figures: [
      {
        value: l("1.450"),
        label: l("Plazas", "Places"),
        detail: l(
          "1.309 de acceso general y 141 reservadas a personas con discapacidad.",
          "1.309 d'accés general i 141 reservades a persones amb discapacitat.",
        ),
      },
      {
        value: l("28"),
        label: l("Temas", "Temes"),
        detail: l(
          "16 del Bloque I (organización pública) y 12 del Bloque II (actividad administrativa y ofimática).",
          "16 del Bloc I (organització pública) i 12 del Bloc II (activitat administrativa i ofimàtica).",
        ),
      },
      penalty(
        "−1/3",
        "Cada respuesta mal resta un tercio de acierto. En blanco no resta.",
        "Cada resposta errònia resta un terç d'encert. En blanc no resta.",
      ),
      {
        value: l("11,66 €"),
        label: l("Tasa", "Taxa"),
        detail: l(
          "Derechos de examen, que se pagan dentro del plazo de solicitudes.",
          "Drets d'examen, que es paguen dins del termini de sol·licituds.",
        ),
      },
    ],
    compare: AGE_COMPARE,
  },

  "administrativo-estado": {
    strip: [
      {
        icon: "seats",
        value: l("2.300"),
        label: l("plazas en la convocatoria 2026", "places a la convocatòria 2026"),
      },
      {
        icon: "questions",
        value: l("70 + 20"),
        label: l("test y supuesto práctico", "test i supòsit pràctic"),
      },
      { icon: "time", value: l("100 min"), label: l("ejercicio único", "exercici únic") },
      {
        icon: "degree",
        value: l("Bachiller o Técnico", "Batxillerat o Tècnic"),
        label: l("titulación exigida", "titulació exigida"),
      },
    ],
    notice: AGE_NOTICE,
    figures: [
      {
        value: l("2.300"),
        label: l("Plazas", "Places"),
        detail: l(
          "2.077 de acceso general y 223 reservadas a personas con discapacidad.",
          "2.077 d'accés general i 223 reservades a persones amb discapacitat.",
        ),
      },
      {
        value: l("6"),
        label: l("Bloques", "Blocs"),
        detail: l(
          "Organización del Estado, de oficinas, derecho administrativo, personal, gestión financiera e informática.",
          "Organització de l'Estat, d'oficines, dret administratiu, personal, gestió financera i informàtica.",
        ),
      },
      penalty(
        "−1/3",
        "Cada respuesta mal resta un tercio de acierto. En blanco no resta.",
        "Cada resposta errònia resta un terç d'encert. En blanc no resta.",
      ),
      {
        value: l("31,67"),
        label: l("Corte 2025, 1.ª parte", "Tall 2025, 1a part"),
        detail: l(
          "Netas de 70 en el sistema general, según el INAP.",
          "Netes de 70 al sistema general, segons l'INAP.",
        ),
      },
    ],
    compare: AGE_COMPARE,
  },

  "agentes-hacienda": {
    strip: [
      {
        icon: "seats",
        value: l("1.065"),
        label: l("plazas de acceso libre", "places d'accés lliure"),
      },
      {
        icon: "questions",
        value: l("80"),
        label: l("preguntas en el primer ejercicio", "preguntes al primer exercici"),
      },
      { icon: "time", value: l("90 min"), label: l("para el test", "per al test") },
      {
        icon: "degree",
        value: l("Bachiller o Técnico", "Batxillerat o Tècnic"),
        label: l("titulación exigida", "titulació exigida"),
      },
    ],
    notice: l(
      "Convocatoria publicada en el BOE del 23/12/2026. Solicitudes: 20 días hábiles desde el 24/12/2026.",
      "Convocatòria publicada al BOE del 23/12/2026. Sol·licituds: 20 dies hàbils des del 24/12/2026.",
    ),
    figures: [
      {
        value: l("1.065"),
        label: l("Plazas libres", "Places lliures"),
        detail: l(
          "144 reservadas a personas con discapacidad. Además, 500 de promoción interna.",
          "144 reservades a persones amb discapacitat. A més, 500 de promoció interna.",
        ),
      },
      {
        value: l("32"),
        label: l("Temas", "Temes"),
        detail: l(
          "7 de organización del Estado, 5 de derecho administrativo y 20 de Hacienda Pública y Derecho Tributario.",
          "7 d'organització de l'Estat, 5 de dret administratiu i 20 d'Hisenda Pública i Dret Tributari.",
        ),
      },
      penalty(
        "−1/4",
        "En el test, cada error resta un cuarto de acierto. En blanco no resta.",
        "Al test, cada error resta un quart d'encert. En blanc no resta.",
      ),
      {
        value: l("15,57 €"),
        label: l("Tasa", "Taxa"),
        detail: l(
          "En acceso libre; 7,79 € para familias numerosas y hay exenciones.",
          "En accés lliure; 7,79 € per a famílies nombroses i hi ha exempcions.",
        ),
      },
    ],
    compare: AGE_COMPARE,
  },

  "administrativo-seguridad-social": {
    strip: [
      {
        icon: "seats",
        value: l("1.100"),
        label: l("plazas de acceso libre", "places d'accés lliure"),
      },
      {
        icon: "questions",
        value: l("70 + 20"),
        label: l("test y supuesto práctico", "test i supòsit pràctic"),
      },
      { icon: "time", value: l("120 min"), label: l("ejercicio único", "exercici únic") },
      {
        icon: "degree",
        value: l("Bachiller o Técnico", "Batxillerat o Tècnic"),
        label: l("titulación exigida", "titulació exigida"),
      },
    ],
    notice: l(
      "Convocatoria publicada en el BOE del 24/12/2026. Solicitudes: 20 días hábiles desde el día siguiente a la publicación.",
      "Convocatòria publicada al BOE del 24/12/2026. Sol·licituds: 20 dies hàbils des de l'endemà de la publicació.",
    ),
    figures: [
      {
        value: l("1.100"),
        label: l("Plazas libres", "Places lliures"),
        detail: l(
          "88 reservadas a personas con discapacidad. Además, 340 de promoción interna.",
          "88 reservades a persones amb discapacitat. A més, 340 de promoció interna.",
        ),
      },
      {
        value: l("36"),
        label: l("Temas", "Temes"),
        detail: l(
          "23 de temario general y 13 de Seguridad Social.",
          "23 de temari general i 13 de Seguretat Social.",
        ),
      },
      penalty(
        "−1/4",
        "En las dos partes, cada error resta un cuarto de acierto. En blanco no resta.",
        "A les dues parts, cada error resta un quart d'encert. En blanc no resta.",
      ),
      {
        value: l("25 de 50"),
        label: l("Mínimo por parte", "Mínim per part"),
        detail: l(
          "En la primera parte, para que corrijan el supuesto; en el supuesto, para aprobar.",
          "A la primera part, perquè corregeixin el supòsit; al supòsit, per aprovar.",
        ),
      },
    ],
    compare: AGE_COMPARE,
  },

  "auxilio-judicial": {
    strip: [
      { icon: "seats", value: l("425"), label: l("plazas convocadas", "places convocades") },
      {
        icon: "questions",
        value: l("100 + 40"),
        label: l("test y casos prácticos", "test i casos pràctics"),
      },
      { icon: "time", value: l("100 + 60 min"), label: l("por ejercicio", "per exercici") },
      { icon: "degree", value: l("ESO"), label: l("titulación exigida", "titulació exigida") },
    ],
    figures: [
      {
        value: l("425"),
        label: l("Plazas", "Places"),
        detail: l(
          "Orden PJC/1549/2025 (BOE-A-2025-27053).",
          "Ordre PJC/1549/2025 (BOE-A-2025-27053).",
        ),
      },
      {
        value: l("26"),
        label: l("Temas", "Temes"),
        detail: l(
          "Organización del Estado y de la Justicia, procedimientos, actos de comunicación, Registro Civil y archivo.",
          "Organització de l'Estat i de la Justícia, procediments, actes de comunicació, Registre Civil i arxiu.",
        ),
      },
      penalty(
        "−0,15",
        "En el test cada acierto vale 0,60 y cada error resta 0,15.",
        "Al test cada encert val 0,60 i cada error resta 0,15.",
      ),
      {
        value: l("30/60"),
        label: l("Mínimo del test", "Mínim del test"),
        detail: l("Para pasar al segundo ejercicio.", "Per passar al segon exercici."),
      },
    ],
    compare: JUSTICE_COMPARE,
  },

  "tramitacion-procesal": {
    strip: [
      { icon: "seats", value: l("1.155"), label: l("plazas convocadas", "places convocades") },
      {
        icon: "questions",
        value: l("100 + 10 + 20"),
        label: l("preguntas en tres ejercicios", "preguntes en tres exercicis"),
      },
      {
        icon: "time",
        value: l("100 + 30 + 40 min"),
        label: l("por ejercicio", "per exercici"),
      },
      {
        icon: "degree",
        value: l("Bachillerato", "Batxillerat"),
        label: l("titulación exigida", "titulació exigida"),
      },
    ],
    figures: [
      {
        value: l("1.155"),
        label: l("Plazas", "Places"),
        detail: l(
          "Orden PJC/1549/2025 (BOE-A-2025-27053).",
          "Ordre PJC/1549/2025 (BOE-A-2025-27053).",
        ),
      },
      {
        value: l("37"),
        label: l("Temas", "Temes"),
        detail: l(
          "31 de organización y derecho procesal y 6 de ofimática (Windows y Microsoft 365).",
          "31 d'organització i dret processal i 6 d'ofimàtica (Windows i Microsoft 365).",
        ),
      },
      penalty(
        "−0,15",
        "En el test cada acierto vale 0,60 y cada error resta 0,15.",
        "Al test cada encert val 0,60 i cada error resta 0,15.",
      ),
      {
        value: l("30/60"),
        label: l("Mínimo del test", "Mínim del test"),
        detail: l("Para pasar al segundo ejercicio.", "Per passar al segon exercici."),
      },
    ],
    compare: JUSTICE_COMPARE,
  },

  "policia-nacional-basica": {
    strip: [
      { icon: "seats", value: l("2.704"), label: l("plazas convocadas", "places convocades") },
      {
        icon: "questions",
        value: l("100"),
        label: l("preguntas de 3 opciones", "preguntes de 3 opcions"),
      },
      {
        icon: "time",
        value: l("50 min"),
        label: l("prueba de conocimientos", "prova de coneixements"),
      },
      { icon: "score", value: l("7,05"), label: l("nota de corte 2026", "nota de tall 2026") },
    ],
    figures: [
      {
        value: l("2.704"),
        label: l("Plazas", "Places"),
        detail: l("Convocatoria BOE-A-2026-15055.", "Convocatòria BOE-A-2026-15055."),
      },
      {
        value: l("45"),
        label: l("Temas", "Temes"),
        detail: l(
          "Ciencias Jurídicas (1-26), Ciencias Sociales (27-37) y Materias Técnico-Científicas (38-45).",
          "Ciències Jurídiques (1-26), Ciències Socials (27-37) i Matèries Tecnicocientífiques (38-45).",
        ),
      },
      penalty(
        "−1/2",
        "Cada error resta medio acierto (fórmula de la convocatoria).",
        "Cada error resta mig encert (fórmula de la convocatòria).",
      ),
      {
        value: l("7,05"),
        label: l("Corte 2026", "Tall 2026"),
        detail: l(
          "Sobre 10 en la prueba de conocimientos.",
          "Sobre 10 a la prova de coneixements.",
        ),
      },
    ],
    compare: STATE_POLICE_COMPARE,
  },

  "guardia-civil-cabos-guardias": {
    strip: [
      { icon: "seats", value: l("3.240"), label: l("plazas convocadas", "places convocades") },
      {
        icon: "questions",
        value: l("100"),
        label: l("preguntas de conocimientos", "preguntes de coneixements"),
      },
      {
        icon: "time",
        value: l("55 min"),
        label: l("80 preguntas de aptitudes", "80 preguntes d'aptituds"),
      },
    ],
    figures: [
      {
        value: l("3.240"),
        label: l("Plazas", "Places"),
        detail: l(
          "Resolución 160/38243/2026 (BOE-A-2026-9982).",
          "Resolució 160/38243/2026 (BOE-A-2026-9982).",
        ),
      },
      {
        value: l("25"),
        label: l("Temas", "Temes"),
        detail: l(
          "23 de conocimientos, más lengua española e inglés.",
          "23 de coneixements, més llengua espanyola i anglès.",
        ),
      },
      penalty(
        "−1/3",
        "En conocimientos, cada error resta un tercio de acierto.",
        "A coneixements, cada error resta un terç d'encert.",
      ),
      {
        value: l("50/100"),
        label: l("Mínimo en conocimientos", "Mínim a coneixements"),
        detail: l(
          "Además: ortografía apto, 8 de 20 en inglés y 12 de 30 en aptitudes.",
          "A més: ortografia apte, 8 de 20 en anglès i 12 de 30 en aptituds.",
        ),
      },
    ],
    compare: STATE_POLICE_COMPARE,
  },

  "mossos-esquadra": {
    strip: [
      { icon: "seats", value: l("1.587"), label: l("plazas de la 46/26", "places de la 46/26") },
      {
        icon: "questions",
        value: l("30 + 80"),
        label: l("conocimientos y aptitudes", "coneixements i aptituds"),
      },
      { icon: "time", value: l("35 + 35 min"), label: l("por prueba", "per prova") },
    ],
    figures: [
      {
        value: l("1.587"),
        label: l("Plazas", "Places"),
        detail: l("634 reservadas a mujeres.", "634 reservades a dones."),
      },
      {
        value: l("20"),
        label: l("Temas", "Temes"),
        detail: l(
          "Guia d'estudi de junio de 2026, àmbits A, B y C, más actualidad.",
          "Guia d'estudi de juny de 2026, àmbits A, B i C, més actualitat.",
        ),
      },
      penalty(
        "−1/4",
        "En conocimientos cada error resta 1/4; en aptitudes no resta.",
        "A coneixements cada error resta 1/4; a aptituds no resta.",
      ),
      {
        value: l("0-23"),
        label: l("Puntos de la 1.ª prueba", "Punts de la 1a prova"),
        detail: l(
          "Mínimo 4 en conocimientos y 5 en aptitudes, sobre 10.",
          "Mínim 4 a coneixements i 5 a aptituds, sobre 10.",
        ),
      },
    ],
    compare: CAT_POLICE_COMPARE,
  },

  "guardia-urbana-barcelona": {
    strip: [
      { icon: "seats", value: l("134"), label: l("plazas de la 29/2025", "places de la 29/2025") },
      {
        icon: "questions",
        value: l("90"),
        label: l("preguntas como máximo, en catalán", "preguntes com a màxim, en català"),
      },
      { icon: "time", value: l("105 min"), label: l("1.ª prueba", "1a prova") },
    ],
    figures: [
      {
        value: l("134"),
        label: l("Plazas", "Places"),
        detail: l("Convocatoria 29/2025 (DOGC 9374).", "Convocatòria 29/2025 (DOGC 9374)."),
      },
      {
        value: l("38"),
        label: l("Temas", "Temes"),
        detail: l(
          "Derecho, Barcelona y sus ordenanzas, policía, penal y procesal, tráfico y primeros auxilios.",
          "Dret, Barcelona i les seves ordenances, policia, penal i processal, trànsit i primers auxilis.",
        ),
      },
      penalty(
        "−1/4",
        "En la 1.ª prueba cada error resta un cuarto de acierto.",
        "A la 1a prova cada error resta un quart d'encert.",
      ),
      {
        value: l("37,57"),
        label: l("Última plaza", "Última plaça"),
        detail: l(
          "Sobre 60 en la clasificación final (8/07/2026).",
          "Sobre 60 a la classificació final (8/07/2026).",
        ),
      },
    ],
    compare: CAT_POLICE_COMPARE,
  },

  "policia-local": {
    strip: [
      {
        icon: "questions",
        value: l("50 + 50"),
        label: l("preguntas (modelo Terrassa)", "preguntes (model Terrassa)"),
      },
      {
        icon: "time",
        value: l("120 min"),
        label: l("ejercicio de conocimientos", "exercici de coneixements"),
      },
      {
        icon: "seats",
        value: l("67"),
        label: l("plazas en Badalona 2026", "places a Badalona 2026"),
      },
    ],
    figures: [
      {
        value: l("23"),
        label: l("Temas", "Temes"),
        detail: l(
          "Temario tipo común a los ayuntamientos (Ley 16/1991 y Decreto 233/2002).",
          "Temari tipus comú als ajuntaments (Llei 16/1991 i Decret 233/2002).",
        ),
      },
      {
        value: l("67"),
        label: l("Plazas en Badalona", "Places a Badalona"),
        detail: l("Convocatoria en curso de 2026.", "Convocatòria en curs del 2026."),
      },
      penalty(
        "−1/4",
        "En el modelo Terrassa cada error resta un cuarto. Otras bases cambian.",
        "Al model Terrassa cada error resta un quart. Altres bases canvien.",
      ),
    ],
    compare: CAT_POLICE_COMPARE,
  },

  "bombers-generalitat": {
    strip: [
      { icon: "seats", value: l("300"), label: l("plazas de la 81/26", "places de la 81/26") },
      {
        icon: "questions",
        value: l("70"),
        label: l("preguntas de conocimientos", "preguntes de coneixements"),
      },
      { icon: "time", value: l("80 min"), label: l("para el test", "per al test") },
    ],
    figures: [
      {
        value: l("300"),
        label: l("Plazas", "Places"),
        detail: l("120 reservadas a mujeres.", "120 reservades a dones."),
      },
      {
        value: l("34"),
        label: l("Temas", "Temes"),
        detail: l(
          "Legislación, fuego, física, química, electricidad, hidráulica, construcción, rescate y riesgos.",
          "Legislació, foc, física, química, electricitat, hidràulica, construcció, rescat i riscos.",
        ),
      },
      penalty(
        "−1/4",
        "Cada error resta un cuarto de acierto. En blanco no cuenta.",
        "Cada error resta un quart d'encert. En blanc no compta.",
      ),
      {
        value: l("4/8"),
        label: l("Mínimo del test", "Mínim del test"),
        detail: l(
          "La prueba de conocimientos se puntúa de 0 a 8.",
          "La prova de coneixements es puntua de 0 a 8.",
        ),
      },
    ],
  },

  "ayudantes-instituciones-penitenciarias": {
    strip: [
      { icon: "seats", value: l("1.050"), label: l("plazas convocadas", "places convocades") },
      {
        icon: "questions",
        value: l("120 + 40"),
        label: l("test y 8 supuestos", "test i 8 supòsits"),
      },
      { icon: "time", value: l("1 h 45 + 1 h 20"), label: l("por parte", "per part") },
    ],
    figures: [
      {
        value: l("1.050"),
        label: l("Plazas", "Places"),
        detail: l("Subgrupo C1, BOE-A-2026-13226.", "Subgrup C1, BOE-A-2026-13226."),
      },
      {
        value: l("50"),
        label: l("Temas", "Temes"),
        detail: l(
          "17 de organización y derecho administrativo, 10 de penal, 20 de penitenciario y 3 de conducta humana.",
          "17 d'organització i dret administratiu, 10 de penal, 20 de penitenciari i 3 de conducta humana.",
        ),
      },
      penalty(
        "−1/3",
        "Cada error resta un tercio de acierto, en el test y en los supuestos.",
        "Cada error resta un terç d'encert, al test i als supòsits.",
      ),
      {
        value: l("67"),
        label: l("Corte 2026 del test", "Tall 2026 del test"),
        detail: l(
          "Puntos directos; 26,67 en los supuestos.",
          "Punts directes; 26,67 als supòsits.",
        ),
      },
    ],
    compare: PRISON_COMPARE,
  },

  "serveis-penitenciaris-catalunya": {
    strip: [
      {
        icon: "seats",
        value: l("133"),
        label: l("plazas en la oferta de 2026", "places a l'oferta del 2026"),
      },
      { icon: "questions", value: l("60 + 25"), label: l("test y supuesto", "test i supòsit") },
      { icon: "time", value: l("1 h 30 + 1 h 30"), label: l("por parte", "per part") },
      {
        icon: "degree",
        value: l("Bachillerato o técnico", "Batxillerat o tècnic"),
        label: l("y catalán B2", "i català B2"),
      },
    ],
    notice: l(
      "Las 133 plazas de la oferta de 2026 (Acord GOV/61/2026) están pendientes de convocar.",
      "Les 133 places de l'oferta del 2026 (Acord GOV/61/2026) estan pendents de convocar.",
    ),
    figures: [
      {
        value: l("517"),
        label: l("Plazas de la JU033", "Places de la JU033"),
        detail: l(
          "284 de turno libre y 233 de promoción interna.",
          "284 de torn lliure i 233 de promoció interna.",
        ),
      },
      {
        value: l("25"),
        label: l("Temas", "Temes"),
        detail: l("5 generales y 20 específicos.", "5 generals i 20 específics."),
      },
      penalty(
        "−1/4",
        "Cada error resta un cuarto de acierto, en el test y en el supuesto.",
        "Cada error resta un quart d'encert, al test i al supòsit.",
      ),
      {
        value: l("7,5/15"),
        label: l("Mínimo del test", "Mínim del test"),
        detail: l("Y 10 de 20 en el supuesto práctico.", "I 10 de 20 al supòsit pràctic."),
      },
    ],
    compare: PRISON_COMPARE,
  },

  "correos-personal-laboral": {
    strip: [
      {
        icon: "seats",
        value: l("7.757"),
        label: l("puestos en la última convocatoria", "llocs a l'última convocatòria"),
      },
      {
        icon: "questions",
        value: l("100"),
        label: l("preguntas, 10 psicotécnicas", "preguntes, 10 psicotècniques"),
      },
      { icon: "time", value: l("110 min"), label: l("duración del test", "durada del test") },
      { icon: "degree", value: l("ESO"), label: l("titulación exigida", "titulació exigida") },
    ],
    notice: l(
      "A 28/12/2026 no hay bases ni fecha de una convocatoria nueva. Los datos son de la última, con examen el 7/05/2023.",
      "A 28/12/2026 no hi ha bases ni data d'una convocatòria nova. Les dades són de l'última, amb examen el 7/05/2023.",
    ),
    figures: [
      {
        value: l("7.757"),
        label: l("Puestos, última convocatoria", "Llocs, última convocatòria"),
        detail: l(
          "Personal laboral fijo del Grupo IV. No hay cifra oficial nueva a 28/12/2026.",
          "Personal laboral fix del grup IV. No hi ha xifra oficial nova a 28/12/2026.",
        ),
      },
      {
        value: l("12"),
        label: l("Temas", "Temes"),
        detail: l(
          "Anexo III del primer desarrollo de 14/10/2022.",
          "Annex III del primer desenvolupament de 14/10/2022.",
        ),
      },
      {
        value: l("0"),
        label: l("Por error", "Per error"),
        detail: l(
          "En la última convocatoria los errores no restaban.",
          "A l'última convocatòria els errors no restaven.",
        ),
      },
      {
        value: l("55 / 60"),
        label: l("Aciertos mínimos", "Encerts mínims"),
        detail: l(
          "55 en Reparto/Agente y 60 en Atención al Cliente.",
          "55 a Repartiment/Agent i 60 a Atenció al Client.",
        ),
      },
    ],
  },

  "tropa-marineria": {
    strip: [
      {
        icon: "seats",
        value: l("4.527"),
        label: l("plazas en el 1.er ciclo de 2026", "places al 1r cicle del 2026"),
      },
      { icon: "age", value: l("18-29"), label: l("años para entrar", "anys per entrar") },
      { icon: "degree", value: l("ESO"), label: l("titulación exigida", "titulació exigida") },
      {
        icon: "score",
        value: l("70 / 30"),
        label: l("aptitudes / méritos", "aptituds / mèrits"),
      },
    ],
    figures: [
      {
        value: l("4.527"),
        label: l("Plazas, 1.er ciclo", "Places, 1r cicle"),
        detail: l(
          "320 abiertas también a extranjeros. 4.523 en el segundo ciclo.",
          "320 obertes també a estrangers. 4.523 al segon cicle.",
        ),
      },
      {
        value: l("7"),
        label: l("Factores de aptitud", "Factors d'aptitud"),
        detail: l(
          "Verbal, numérico, espacial, mecánico, perceptivo, memoria y razonamiento abstracto.",
          "Verbal, numèric, espacial, mecànic, perceptiu, memòria i raonament abstracte.",
        ),
      },
      {
        value: l("70 %"),
        label: l("Peso de las aptitudes", "Pes de les aptituds"),
        detail: l(
          "Nota final = (7 × aptitudes + 3 × méritos) / 10.",
          "Nota final = (7 × aptituds + 3 × mèrits) / 10.",
        ),
      },
      {
        value: l("40"),
        label: l("Puntos de méritos", "Punts de mèrits"),
        detail: l(
          "Permiso de conducir, inglés, titulación y tiempo de servicio.",
          "Permís de conduir, anglès, titulació i temps de servei.",
        ),
      },
    ],
  },
};

export function getExamHighlights(slug: string): ExamHighlights | null {
  return EXAM_HIGHLIGHTS[slug] ?? null;
}
