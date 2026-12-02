import type { L } from "./exam-guides";

/**
 * Tests por ley (ADR-076): páginas «test <ley>» que reutilizan las preguntas YA gratuitas
 * de una oposición (su pack de temas gratis), nunca preguntas Premium. La estructura de
 * la norma sale del texto consolidado del BOE.
 */
export type LawTest = {
  slug: string;
  /** «law»: norma del BOE (artículos); «office»: programa ofimático de la convocatoria (ADR-078). */
  kind: "law" | "office";
  /** Oposición cuyos temas gratis son de esta ley (las preguntas y la corrección salen de ahí). */
  sourceExam: string;
  /**
   * Pack gratis propio de la ley (ADR-077). Si no hay, salen preguntas de todos los
   * temas gratis de `sourceExam`.
   */
  packSlug?: string;
  /** Otras oposiciones con esta ley en sus temas gratis (enlaces a su test). */
  alsoIn: string[];
  name: L;
  /** Nombre corto para el título SEO y las migas. */
  shortName: L;
  boe: { id: string; url: string };
  /** Resumen de la estructura (texto visible y respuesta de la FAQ). */
  summary: L;
  /** Partes de la norma (título y artículos) o del tema ofimático (qué se pregunta). */
  structure: { part: L; articles: string | L }[];
  verifiedOn: string;
};

const LAW_TESTS: LawTest[] = [
  {
    slug: "constitucion-espanola",
    kind: "law",
    sourceExam: "auxiliar-administrativo-estado",
    alsoIn: ["administrativo-estado", "policia-nacional-basica", "auxilio-judicial"],
    name: { es: "Constitución Española", ca: "Constitució Espanyola" },
    shortName: { es: "Constitución Española", ca: "Constitució Espanyola" },
    boe: { id: "BOE-A-1978-31229", url: "https://www.boe.es/buscar/act.php?id=BOE-A-1978-31229" },
    verifiedOn: "2026-12-02",
    summary: {
      es: "169 artículos repartidos en un título preliminar y diez títulos, más 4 disposiciones adicionales, 9 transitorias, una derogatoria y una final.",
      ca: "169 articles repartits en un títol preliminar i deu títols, més 4 disposicions addicionals, 9 transitòries, una derogatòria i una final.",
    },
    structure: [
      { part: { es: "Título preliminar", ca: "Títol preliminar" }, articles: "1-9" },
      {
        part: {
          es: "Título I. Derechos y deberes fundamentales",
          ca: "Títol I. Drets i deures fonamentals",
        },
        articles: "10-55",
      },
      { part: { es: "Título II. La Corona", ca: "Títol II. La Corona" }, articles: "56-65" },
      {
        part: { es: "Título III. Las Cortes Generales", ca: "Títol III. Les Corts Generals" },
        articles: "66-96",
      },
      {
        part: {
          es: "Título IV. Gobierno y Administración",
          ca: "Títol IV. Govern i Administració",
        },
        articles: "97-107",
      },
      {
        part: {
          es: "Título V. Relaciones entre el Gobierno y las Cortes",
          ca: "Títol V. Relacions entre el Govern i les Corts",
        },
        articles: "108-116",
      },
      {
        part: { es: "Título VI. Poder Judicial", ca: "Títol VI. Poder Judicial" },
        articles: "117-127",
      },
      {
        part: { es: "Título VII. Economía y Hacienda", ca: "Títol VII. Economia i Hisenda" },
        articles: "128-136",
      },
      {
        part: {
          es: "Título VIII. Organización territorial del Estado",
          ca: "Títol VIII. Organització territorial de l'Estat",
        },
        articles: "137-158",
      },
      {
        part: { es: "Título IX. Tribunal Constitucional", ca: "Títol IX. Tribunal Constitucional" },
        articles: "159-165",
      },
      {
        part: { es: "Título X. Reforma constitucional", ca: "Títol X. Reforma constitucional" },
        articles: "166-169",
      },
    ],
  },
  {
    slug: "ley-39-2015",
    kind: "law",
    sourceExam: "auxiliar-administrativo-estado",
    packSlug: "age-aux-ley-39-2015-gratis",
    alsoIn: ["administrativo-estado"],
    name: {
      es: "Ley 39/2015 del Procedimiento Administrativo Común",
      ca: "Llei 39/2015 del Procediment Administratiu Comú",
    },
    shortName: { es: "Ley 39/2015", ca: "Llei 39/2015" },
    boe: { id: "BOE-A-2015-10565", url: "https://www.boe.es/buscar/act.php?id=BOE-A-2015-10565" },
    verifiedOn: "2026-12-02",
    summary: {
      es: "133 artículos repartidos en un título preliminar y seis títulos. En los exámenes de Auxiliar y Administrativo del Estado pesan sobre todo los interesados, los plazos, la eficacia y la nulidad de los actos, las fases del procedimiento y los recursos.",
      ca: "133 articles repartits en un títol preliminar i sis títols. Als exàmens d'Auxiliar i Administratiu de l'Estat pesen sobretot els interessats, els terminis, l'eficàcia i la nul·litat dels actes, les fases del procediment i els recursos.",
    },
    structure: [
      {
        part: {
          es: "Título preliminar. Disposiciones generales",
          ca: "Títol preliminar. Disposicions generals",
        },
        articles: "1-2",
      },
      {
        part: {
          es: "Título I. De los interesados en el procedimiento",
          ca: "Títol I. Dels interessats en el procediment",
        },
        articles: "3-12",
      },
      {
        part: {
          es: "Título II. De la actividad de las Administraciones Públicas",
          ca: "Títol II. De l'activitat de les administracions públiques",
        },
        articles: "13-33",
      },
      {
        part: {
          es: "Título III. De los actos administrativos",
          ca: "Títol III. Dels actes administratius",
        },
        articles: "34-52",
      },
      {
        part: {
          es: "Título IV. Del procedimiento administrativo común",
          ca: "Títol IV. Del procediment administratiu comú",
        },
        articles: "53-105",
      },
      {
        part: {
          es: "Título V. De la revisión de los actos en vía administrativa",
          ca: "Títol V. De la revisió dels actes en via administrativa",
        },
        articles: "106-126",
      },
      {
        part: {
          es: "Título VI. Iniciativa legislativa y potestad reglamentaria",
          ca: "Títol VI. Iniciativa legislativa i potestat reglamentària",
        },
        articles: "127-133",
      },
    ],
  },
  {
    slug: "ley-40-2015",
    kind: "law",
    sourceExam: "auxiliar-administrativo-estado",
    packSlug: "age-aux-ley-40-2015-gratis",
    alsoIn: ["administrativo-estado"],
    name: {
      es: "Ley 40/2015 de Régimen Jurídico del Sector Público",
      ca: "Llei 40/2015 de Règim Jurídic del Sector Públic",
    },
    shortName: { es: "Ley 40/2015", ca: "Llei 40/2015" },
    boe: { id: "BOE-A-2015-10566", url: "https://www.boe.es/buscar/act.php?id=BOE-A-2015-10566" },
    verifiedOn: "2026-12-02",
    summary: {
      es: "158 artículos repartidos en un título preliminar y tres títulos. En Auxiliar del Estado sale sobre todo en el tema de la Administración General del Estado: órganos administrativos, órganos colegiados, ministerios, órganos superiores y directivos, y delegaciones y subdelegaciones del Gobierno.",
      ca: "158 articles repartits en un títol preliminar i tres títols. A Auxiliar de l'Estat surt sobretot al tema de l'Administració General de l'Estat: òrgans administratius, òrgans col·legiats, ministeris, òrgans superiors i directius, i delegacions i subdelegacions del Govern.",
    },
    structure: [
      {
        part: {
          es: "Título preliminar. Disposiciones generales, principios de actuación y funcionamiento del sector público",
          ca: "Títol preliminar. Disposicions generals, principis d'actuació i funcionament del sector públic",
        },
        articles: "1-53",
      },
      {
        part: { es: "Título I. Administración General del Estado", ca: "Títol I. Administració General de l'Estat" },
        articles: "54-80",
      },
      {
        part: {
          es: "Título II. Organización y funcionamiento del sector público institucional",
          ca: "Títol II. Organització i funcionament del sector públic institucional",
        },
        articles: "81-139",
      },
      {
        part: { es: "Título III. Relaciones interadministrativas", ca: "Títol III. Relacions interadministratives" },
        articles: "140-158",
      },
    ],
  },
  {
    slug: "word",
    kind: "office",
    sourceExam: "auxiliar-administrativo-estado",
    packSlug: "age-aux-word-gratis",
    alsoIn: ["administrativo-estado"],
    name: { es: "Word (Microsoft 365)", ca: "Word (Microsoft 365)" },
    shortName: { es: "Word", ca: "Word" },
    boe: { id: "BOE-A-2026-24839", url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-24839" },
    verifiedOn: "2026-12-02",
    summary: {
      es: "En Auxiliar Administrativo del Estado, Word es uno de los temas del Bloque II, que suma 50 de las 110 preguntas del examen. La convocatoria 2026 pide la versión de Microsoft 365. Se pregunta por las funciones del programa, la creación y la estructura del documento, guardar, recuperar e imprimir, y la personalización del entorno.",
      ca: "A Auxiliar Administratiu de l'Estat, Word és un dels temes del Bloc II, que suma 50 de les 110 preguntes de l'examen. La convocatòria 2026 demana la versió de Microsoft 365. Es pregunta per les funcions del programa, la creació i l'estructura del document, desar, recuperar i imprimir, i la personalització de l'entorn.",
    },
    structure: [
      {
        part: { es: "Funciones y utilidades", ca: "Funcions i utilitats" },
        articles: {
          es: "Cinta de opciones, atajos de teclado, revisión y control de cambios",
          ca: "Cinta d'opcions, dreceres de teclat, revisió i control de canvis",
        },
      },
      {
        part: { es: "Estructura del documento", ca: "Estructura del document" },
        articles: {
          es: "Estilos, encabezados y pies, tablas de contenido, índices y combinar correspondencia",
          ca: "Estils, capçaleres i peus, taules de contingut, índexs i combinar correspondència",
        },
      },
      {
        part: { es: "Archivos", ca: "Fitxers" },
        articles: {
          es: "Guardar, formatos, recuperar versiones e imprimir",
          ca: "Desar, formats, recuperar versions i imprimir",
        },
      },
      {
        part: { es: "Entorno y accesibilidad", ca: "Entorn i accessibilitat" },
        articles: {
          es: "Personalizar la cinta y comprobar la accesibilidad",
          ca: "Personalitzar la cinta i comprovar l'accessibilitat",
        },
      },
    ],
  },
  {
    slug: "excel",
    kind: "office",
    sourceExam: "auxiliar-administrativo-estado",
    packSlug: "age-aux-excel-gratis",
    alsoIn: ["administrativo-estado"],
    name: { es: "Excel (Microsoft 365)", ca: "Excel (Microsoft 365)" },
    shortName: { es: "Excel", ca: "Excel" },
    boe: { id: "BOE-A-2026-24839", url: "https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-24839" },
    verifiedOn: "2026-12-02",
    summary: {
      es: "En Auxiliar Administrativo del Estado, Excel es uno de los temas del Bloque II, que suma 50 de las 110 preguntas del examen. La convocatoria 2026 pide la versión de Microsoft 365. Se pregunta por libros, hojas y celdas, fórmulas y funciones, gráficos, gestión de datos y personalización del entorno.",
      ca: "A Auxiliar Administratiu de l'Estat, Excel és un dels temes del Bloc II, que suma 50 de les 110 preguntes de l'examen. La convocatòria 2026 demana la versió de Microsoft 365. Es pregunta per llibres, fulls i cel·les, fórmules i funcions, gràfics, gestió de dades i personalització de l'entorn.",
    },
    structure: [
      {
        part: { es: "Libros, hojas y celdas", ca: "Llibres, fulls i cel·les" },
        articles: {
          es: "Referencias relativas y absolutas, inmovilizar paneles, límites de la hoja",
          ca: "Referències relatives i absolutes, immobilitzar panells, límits del full",
        },
      },
      {
        part: { es: "Fórmulas y funciones", ca: "Fórmules i funcions" },
        articles: {
          es: "SI, CONTAR.SI, BUSCARX y errores habituales",
          ca: "SI, CONTAR.SI, BUSCARX (noms de la versió en castellà) i errors habituals",
        },
      },
      {
        part: { es: "Datos y gráficos", ca: "Dades i gràfics" },
        articles: {
          es: "Filtros, validación de datos, formato condicional, tablas dinámicas y gráficos",
          ca: "Filtres, validació de dades, format condicional, taules dinàmiques i gràfics",
        },
      },
      {
        part: { es: "Entorno", ca: "Entorn" },
        articles: { es: "Atajos de teclado y personalización", ca: "Dreceres de teclat i personalització" },
      },
    ],
  },
];

export const lawTests = () => LAW_TESTS;
export const getLawTest = (slug: string) => LAW_TESTS.find((l) => l.slug === slug);

/** Textos de la página según el tipo: norma del BOE o programa ofimático (ADR-078). */
export const lawNamespace = (l: LawTest) =>
  l.kind === "office" ? ("seo.officeTest" as const) : ("seo.lawTest" as const);
