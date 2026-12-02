import type { L } from "./exam-guides";

/**
 * Tests por ley (ADR-076): páginas «test <ley>» que reutilizan las preguntas YA gratuitas
 * de una oposición (su pack de temas gratis), nunca preguntas Premium. La estructura de
 * la norma sale del texto consolidado del BOE.
 */
export type LawTest = {
  slug: string;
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
  /** Partes de la norma: título y artículos. */
  structure: { part: L; articles: string }[];
  verifiedOn: string;
};

const LAW_TESTS: LawTest[] = [
  {
    slug: "constitucion-espanola",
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
];

export const lawTests = () => LAW_TESTS;
export const getLawTest = (slug: string) => LAW_TESTS.find((l) => l.slug === slug);
