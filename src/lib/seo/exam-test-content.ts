import type { L } from "@/lib/seo/exam-guides";

/**
 * Contenido SEO de los tests gratis por oposición (resumen, ejemplos resueltos y FAQ).
 * Textos en es y ca, sin tocar messages/*.json. Los datos de examen salen de las
 * guías ya verificadas en exam-guides.ts. Las preguntas de ejemplo son originales
 * de práctica: no son enunciados de exámenes oficiales.
 */

export type ExamTestExample = {
  stem: L;
  options: L[];
  /** Índice de la opción correcta (0 = A). */
  correct: number;
  explanation: L;
};

export type ExamTestFaq = { q: L; a: L };

export type ExamTestRelated = { slug: string; label: L };

export type ExamTestContent = {
  slug: string;
  /** Nombre corto para listados y enlaces. */
  name: L;
  summary: L;
  practice: L;
  examples: ExamTestExample[];
  faq: ExamTestFaq[];
  related?: ExamTestRelated[];
};

const l = (es: string, ca: string): L => ({ es, ca });

const LETTERS = ["A", "B", "C", "D"] as const;

export const examTestUi = {
  summaryTitle: l("Cómo es el examen tipo test", "Com és l'examen tipus test"),
  practiceTitle: l("Cómo practicar con este test gratis", "Com practicar amb aquest test gratuït"),
  examplesTitle: l("Preguntas de ejemplo resueltas", "Preguntes d'exemple resoltes"),
  examplesNote: l(
    "Son preguntas originales de práctica de OPOSAPRUEBA, con respuesta y explicación. No son enunciados de un examen oficial ni de una convocatoria concreta.",
    "Són preguntes originals de pràctica d'OPOSAPRUEBA, amb resposta i explicació. No són enunciats d'un examen oficial ni d'una convocatòria concreta.",
  ),
  correctLabel: l("Respuesta correcta", "Resposta correcta"),
  faqTitle: l(
    "Preguntas frecuentes de este test gratis",
    "Preguntes freqüents d'aquest test gratuït",
  ),
  relatedTitle: l("Si buscabas otra oposición", "Si cercaves una altra oposició"),
  resourceLink: l("Test gratis {exam}", "Test gratuït {exam}"),
  indexTitle: l("Tests gratis por oposición", "Tests gratuïts per oposició"),
  indexIntro: l(
    "Cada oposición con temario publicado tiene su propio test de muestra, sin registro. Elige la tuya: el formato del examen, ejemplos resueltos y las preguntas frecuentes están debajo del test.",
    "Cada oposició amb temari publicat té el seu propi test de mostra, sense registre. Tria la teva: el format de l'examen, exemples resolts i les preguntes freqüents són sota el test.",
  ),
  indexCta: l("Hacer el test gratis", "Fer el test gratuït"),
} as const;

export function examTestLetter(index: number): string {
  return LETTERS[index] ?? String(index + 1);
}

const mossos: ExamTestContent = {
  slug: "mossos-esquadra",
  name: l("Mossos d'Esquadra", "Mossos d'Esquadra"),
  summary: l(
    "La primera prueba de Mossos d'Esquadra (escala básica) combina un test de conocimientos y un psicotécnico. El de conocimientos son 30 preguntas en catalán, con 4 opciones y una correcta, en 35 minutos: cada error resta 1/4, en blanco no resta, la nota va de 0 a 10 y hay que llegar a 4. Las preguntas salen de la Guia d'estudi de junio de 2026 (ámbitos A, B y C, más actualidad). El mismo día hay 80 preguntas de aptitudes en 35 minutos, sin penalización y con mínimo 5. Este test gratis practica conocimientos de los temas de muestra; el psicotécnico tiene su propia página.",
    "La primera prova de Mossos d'Esquadra (escala bàsica) combina un test de coneixements i un psicotècnic. El de coneixements són 30 preguntes en català, amb 4 opcions i una de correcta, en 35 minuts: cada error resta 1/4, en blanc no resta, la nota va de 0 a 10 i cal arribar a 4. Les preguntes surten de la Guia d'estudi de juny de 2026 (àmbits A, B i C, més actualitat). El mateix dia hi ha 80 preguntes d'aptituds en 35 minuts, sense penalització i amb mínim 5. Aquest test gratuït practica coneixements dels temes de mostra; el psicotècnic té la seva pròpia pàgina.",
  ),
  practice: l(
    "Haz las 5 preguntas de este test gratis de hoy sin cuenta, por ámbitos y temas de la Guia d'estudi. Fíjate en el tiempo (en el examen real son poco más de un minuto por pregunta) y en no arriesgar si dudas, porque el error resta. Cuando quieras el temario completo, el simulacro con el formato de 30 preguntas o el de aptitudes, hace falta la cuenta y, para el banco entero, Premium de Mossos.",
    "Fes les 5 preguntes d'aquest test gratuït d'avui sense compte, per àmbits i temes de la Guia d'estudi. Fixa't en el temps (a l'examen real són poc més d'un minut per pregunta) i a no arriscar si dubtes, perquè l'error resta. Quan vulguis el temari complet, el simulacre amb el format de 30 preguntes o el d'aptituds, cal el compte i, per al banc sencer, Premium de Mossos.",
  ),
  examples: [
    {
      stem: l(
        "Segons l'Estatut d'autonomia de Catalunya (LO 6/2006), Catalunya es defineix com:",
        "Segons l'Estatut d'autonomia de Catalunya (LO 6/2006), Catalunya es defineix com:",
      ),
      options: [
        l(
          "Una comunitat autònoma sense personalitat històrica",
          "Una comunitat autònoma sense personalitat històrica",
        ),
        l("Una nacionalitat", "Una nacionalitat"),
        l("Un estat independent dins la Unió Europea", "Un estat independent dins la Unió Europea"),
        l("Una província de règim especial", "Una província de règim especial"),
      ],
      correct: 1,
      explanation: l(
        "L'article 1 de l'Estatut diu que Catalunya, com a nacionalitat, exerceix el seu autogovern constituïda en comunitat autònoma. No és un estat independent ni una província.",
        "L'article 1 de l'Estatut diu que Catalunya, com a nacionalitat, exerceix el seu autogovern constituïda en comunitat autònoma. No és un estat independent ni una província.",
      ),
    },
    {
      stem: l(
        "En la prova de coneixements de Mossos, si deixes una pregunta en blanc:",
        "A la prova de coneixements de Mossos, si deixes una pregunta en blanc:",
      ),
      options: [
        l("Resta 1/4, igual que un error", "Resta 1/4, igual que un error"),
        l("Resta 1/3", "Resta 1/3"),
        l("No resta ni suma", "No resta ni suma"),
        l("Suma 0,25 punts", "Suma 0,25 punts"),
      ],
      correct: 2,
      explanation: l(
        "Les bases de la 46/26: cada error resta 1/4 i en blanc no resta. Per això, si no saps la resposta, deixar-la en blanc evita la penalització.",
        "Les bases de la 46/26: cada error resta 1/4 i en blanc no resta. Per això, si no saps la resposta, deixar-la en blanc evita la penalització.",
      ),
    },
    {
      stem: l(
        "La prova de coneixements de l'escala bàsica de Mossos es fa:",
        "La prova de coneixements de l'escala bàsica de Mossos es fa:",
      ),
      options: [
        l("En castellà, amb temari del BOE", "En castellà, amb temari del BOE"),
        l(
          "En català, amb preguntes de la Guia d'estudi",
          "En català, amb preguntes de la Guia d'estudi",
        ),
        l("Només amb un psicotècnic, sense temari", "Només amb un psicotècnic, sense temari"),
        l("En anglès i català a parts iguals", "En anglès i català a parts iguals"),
      ],
      correct: 1,
      explanation: l(
        "L'examen de coneixements és en català i les preguntes surten de la Guia d'estudi. Per això les preguntes de pràctica d'aquesta oposició també són en català.",
        "L'examen de coneixements és en català i les preguntes surten de la Guia d'estudi. Per això les preguntes de pràctica d'aquesta oposició també són en català.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test gratis es el examen oficial de Mossos?",
        "Aquest test gratuït és l'examen oficial de Mossos?",
      ),
      a: l(
        "No. Son 5 preguntas de muestra de los temas gratis, corregidas al momento y sin registro. El examen oficial de conocimientos son 30 preguntas en 35 minutos, en catalán, y no se publica aquí el cuestionario de una convocatoria.",
        "No. Són 5 preguntes de mostra dels temes gratuïts, corregides a l'instant i sense registre. L'examen oficial de coneixements són 30 preguntes en 35 minuts, en català, i aquí no es publica el qüestionari d'una convocatòria.",
      ),
    },
    {
      q: l(
        "¿El test gratis de Mossos incluye el psicotécnico?",
        "El test gratuït de Mossos inclou el psicotècnic?",
      ),
      a: l(
        "No. Esta página practica conocimientos. Las aptitudes (80 preguntas en 35 minutos) se entrenan en la página de psicotécnicos de Mossos.",
        "No. Aquesta pàgina practica coneixements. Les aptituds (80 preguntes en 35 minuts) s'entrenen a la pàgina de psicotècnics de Mossos.",
      ),
    },
    {
      q: l(
        "¿Hace falta registrarse para hacer el test de Mossos?",
        "Cal registrar-se per fer el test de Mossos?",
      ),
      a: l(
        "No. Puedes hacerlo sin cuenta. El resultado no se guarda. Si creas una cuenta gratis, puedes seguir con más práctica y el primer simulacro.",
        "No. El pots fer sense compte. El resultat no es desa. Si et crees un compte gratuït, pots continuar amb més pràctica i el primer simulacre.",
      ),
    },
    {
      q: l(
        "¿En qué idioma están las preguntas de este test?",
        "En quina llengua són les preguntes d'aquest test?",
      ),
      a: l(
        "En catalán, como el examen de conocimientos de Mossos. Si abres la página en castellano, el test puede avisarte de que las preguntas están en catalán.",
        "En català, com l'examen de coneixements de Mossos. Si obres la pàgina en castellà, el test et pot avisar que les preguntes són en català.",
      ),
    },
  ],
};

const auxiliar: ExamTestContent = {
  slug: "auxiliar-administrativo-estado",
  name: l("Auxiliar Administrativo del Estado", "Auxiliar Administratiu de l'Estat"),
  summary: l(
    "Auxiliar Administrativo del Estado es el Cuerpo General Auxiliar (subgrupo C2, titulación de ESO). No es Administrativo del Estado (C1). El examen de la convocatoria 2026 es un ejercicio único de 110 minutos con dos partes: la primera tiene 30 preguntas del Bloque I (organización pública) y 30 psicotécnicas; la segunda, 50 preguntas del Bloque II (actividad administrativa y ofimática, Windows 11 y Microsoft 365). Cada pregunta tiene 4 opciones, cada error resta 1/3 y en blanco no resta. Este test gratis practica conocimientos de los temas de muestra de Auxiliar, no el examen de Administrativo.",
    "Auxiliar Administratiu de l'Estat és el Cos General Auxiliar (subgrup C2, titulació d'ESO). No és Administratiu de l'Estat (C1). L'examen de la convocatòria 2026 és un exercici únic de 110 minuts amb dues parts: la primera té 30 preguntes del Bloc I (organització pública) i 30 psicotècniques; la segona, 50 preguntes del Bloc II (activitat administrativa i ofimàtica, Windows 11 i Microsoft 365). Cada pregunta té 4 opcions, cada error resta 1/3 i en blanc no resta. Aquest test gratuït practica coneixements dels temes de mostra d'Auxiliar, no l'examen d'Administratiu.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. Distingue siempre Auxiliar (C2, con psicotécnicos y Bloque II de ofimática) de Administrativo (C1, 70 preguntas y un supuesto de 20, sin psicotécnicos). Si tu oposición es Administrativo, usa su propio test. Con cuenta puedes seguir por temas y hacer el simulacro de Auxiliar.",
    "Fes les 5 preguntes d'avui. Distingeix sempre Auxiliar (C2, amb psicotècnics i Bloc II d'ofimàtica) d'Administratiu (C1, 70 preguntes i un supòsit de 20, sense psicotècnics). Si la teva oposició és Administratiu, fes servir el seu propi test. Amb compte pots continuar per temes i fer el simulacre d'Auxiliar.",
  ),
  examples: [
    {
      stem: l(
        "El Cuerpo General Auxiliar de la Administración del Estado pertenece al:",
        "El Cos General Auxiliar de l'Administració de l'Estat pertany al:",
      ),
      options: [
        l("Subgrupo C1, con Bachiller o Técnico", "Subgrup C1, amb Batxillerat o Tècnic"),
        l("Subgrupo C2, con Graduado en ESO", "Subgrup C2, amb Graduat en ESO"),
        l("Grupo A2, con grado universitario", "Grup A2, amb grau universitari"),
        l(
          "Subgrupo C1, igual que Administrativo del Estado",
          "Subgrup C1, igual que Administratiu de l'Estat",
        ),
      ],
      correct: 1,
      explanation: l(
        "Auxiliar es C2 y pide ESO. Administrativo del Estado es C1 y pide Bachiller o Técnico. Son cuerpos y exámenes distintos.",
        "Auxiliar és C2 i demana ESO. Administratiu de l'Estat és C1 i demana Batxillerat o Tècnic. Són cossos i exàmens diferents.",
      ),
    },
    {
      stem: l(
        "En el examen de Auxiliar Administrativo del Estado, la parte 1 incluye:",
        "A l'examen d'Auxiliar Administratiu de l'Estat, la part 1 inclou:",
      ),
      options: [
        l(
          "70 preguntas de temario y un supuesto práctico de 20",
          "70 preguntes de temari i un supòsit pràctic de 20",
        ),
        l(
          "30 preguntas del Bloque I y 30 psicotécnicas",
          "30 preguntes del Bloc I i 30 psicotècniques",
        ),
        l("Solo un test de ofimática de 50 preguntas", "Només un test d'ofimàtica de 50 preguntes"),
        l("Un desarrollo escrito de tres temas", "Un desenvolupament escrit de tres temes"),
      ],
      correct: 1,
      explanation: l(
        "La convocatoria 2026: parte 1 = 30 del Bloque I + 30 psicotécnicas; parte 2 = 50 del Bloque II. El formato de 70 + supuesto es el de Administrativo del Estado, no el de Auxiliar.",
        "La convocatòria 2026: part 1 = 30 del Bloc I + 30 psicotècniques; part 2 = 50 del Bloc II. El format de 70 + supòsit és el d'Administratiu de l'Estat, no el d'Auxiliar.",
      ),
    },
    {
      stem: l(
        "Según el artículo 1.1 de la Constitución, España se constituye en un Estado:",
        "Segons l'article 1.1 de la Constitució, Espanya es constitueix en un Estat:",
      ),
      options: [
        l("Federal y monárquico", "Federal i monàrquic"),
        l("Social y democrático de Derecho", "Social i democràtic de Dret"),
        l("Confederal de nacionalidades", "Confederal de nacionalitats"),
        l("Autoritario de Derecho", "Autoritari de Dret"),
      ],
      correct: 1,
      explanation: l(
        "El artículo 1.1 CE dice: «España se constituye en un Estado social y democrático de Derecho». Es temario común de organización pública del Bloque I de Auxiliar.",
        "L'article 1.1 CE diu: «Espanya es constitueix en un Estat social i democràtic de Dret». És temari comú d'organització pública del Bloc I d'Auxiliar.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test es de Auxiliar o de Administrativo del Estado?",
        "Aquest test és d'Auxiliar o d'Administratiu de l'Estat?",
      ),
      a: l(
        "De Auxiliar Administrativo del Estado (Cuerpo General Auxiliar, C2). Administrativo del Estado (C1) tiene otra página, otro temario de ofimática más amplio y un supuesto práctico. Si buscabas Administrativo, entra en su test gratis.",
        "D'Auxiliar Administratiu de l'Estat (Cos General Auxiliar, C2). Administratiu de l'Estat (C1) té una altra pàgina, un temari d'ofimàtica més ampli i un supòsit pràctic. Si cercaves Administratiu, entra al seu test gratuït.",
      ),
    },
    {
      q: l(
        "¿El test gratis de Auxiliar incluye psicotécnicos?",
        "El test gratuït d'Auxiliar inclou psicotècnics?",
      ),
      a: l(
        "Esta página practica preguntas de conocimientos de los temas gratis. Los psicotécnicos de Auxiliar (tablas, porcentajes, series, ortografía…) se entrenan en su página de psicotécnicos.",
        "Aquesta pàgina practica preguntes de coneixements dels temes gratuïts. Els psicotècnics d'Auxiliar (taules, percentatges, sèries, ortografia…) s'entrenen a la seva pàgina de psicotècnics.",
      ),
    },
    {
      q: l(
        "¿Cuánto dura el examen real de Auxiliar Administrativo del Estado?",
        "Quant dura l'examen real d'Auxiliar Administratiu de l'Estat?",
      ),
      a: l(
        "La convocatoria 2026 fija un ejercicio único de 110 minutos con las dos partes a la vez. Este test de muestra no cronometra el examen oficial: son 5 preguntas para probar el formato.",
        "La convocatòria 2026 fixa un exercici únic de 110 minuts amb les dues parts alhora. Aquest test de mostra no cronometra l'examen oficial: són 5 preguntes per provar el format.",
      ),
    },
    {
      q: l("¿Hace falta cuenta para el test de Auxiliar?", "Cal compte per al test d'Auxiliar?"),
      a: l(
        "No. El test de muestra es gratis y sin registro. El resultado no se guarda. La cuenta gratis abre más práctica; el temario completo es Premium de esta oposición.",
        "No. El test de mostra és gratuït i sense registre. El resultat no es desa. El compte gratuït obre més pràctica; el temari complet és Premium d'aquesta oposició.",
      ),
    },
  ],
  related: [
    {
      slug: "administrativo-estado",
      label: l(
        "Test gratis de Administrativo del Estado (C1)",
        "Test gratuït d'Administratiu de l'Estat (C1)",
      ),
    },
  ],
};

const administrativo: ExamTestContent = {
  slug: "administrativo-estado",
  name: l("Administrativo del Estado", "Administratiu de l'Estat"),
  summary: l(
    "Administrativo del Estado es el Cuerpo General Administrativo (subgrupo C1, Bachiller o Técnico). No es Auxiliar Administrativo del Estado (C2). El examen de la convocatoria 2026 es un ejercicio único de 100 minutos: 70 preguntas de test (40 de los bloques I a V y 30 de informática y ofimática) y un supuesto práctico de 20 preguntas a elegir entre dos. No hay psicotécnicos. Cada error resta 1/3, en blanco no resta, cada parte se califica de 0 a 50 y hay que llegar a 25. Este test gratis practica conocimientos de Administrativo, no el examen de Auxiliar.",
    "Administratiu de l'Estat és el Cos General Administratiu (subgrup C1, Batxillerat o Tècnic). No és Auxiliar Administratiu de l'Estat (C2). L'examen de la convocatòria 2026 és un exercici únic de 100 minuts: 70 preguntes de test (40 dels blocs I a V i 30 d'informàtica i ofimàtica) i un supòsit pràctic de 20 preguntes a triar entre dos. No hi ha psicotècnics. Cada error resta 1/3, en blanc no resta, cada part es qualifica de 0 a 50 i cal arribar a 25. Aquest test gratuït practica coneixements d'Administratiu, no l'examen d'Auxiliar.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. El temario de Administrativo tiene seis bloques: organización del Estado, oficinas, derecho administrativo, personal, gestión financiera e informática. El supuesto práctico sale de los bloques II a V. Si tu oposición es Auxiliar (C2, con psicotécnicos), usa el test de Auxiliar. Con cuenta puedes seguir por temas y calcular la nota con el formato oficial.",
    "Fes les 5 preguntes d'avui. El temari d'Administratiu té sis blocs: organització de l'Estat, oficines, dret administratiu, personal, gestió financera i informàtica. El supòsit pràctic surt dels blocs II a V. Si la teva oposició és Auxiliar (C2, amb psicotècnics), fes servir el test d'Auxiliar. Amb compte pots continuar per temes i calcular la nota amb el format oficial.",
  ),
  examples: [
    {
      stem: l(
        "El Cuerpo General Administrativo de la Administración del Estado es:",
        "El Cos General Administratiu de l'Administració de l'Estat és:",
      ),
      options: [
        l("Subgrupo C2, igual que Auxiliar", "Subgrup C2, igual que Auxiliar"),
        l("Subgrupo C1, con Bachiller o Técnico", "Subgrup C1, amb Batxillerat o Tècnic"),
        l("Grupo B, con técnico superior", "Grup B, amb tècnic superior"),
        l("Grupo A1, con grado y máster", "Grup A1, amb grau i màster"),
      ],
      correct: 1,
      explanation: l(
        "Administrativo del Estado es C1 y pide Bachiller o Técnico. Auxiliar es C2 y pide ESO. El examen de Administrativo no tiene psicotécnicos; el de Auxiliar sí.",
        "Administratiu de l'Estat és C1 i demana Batxillerat o Tècnic. Auxiliar és C2 i demana ESO. L'examen d'Administratiu no té psicotècnics; el d'Auxiliar sí.",
      ),
    },
    {
      stem: l(
        "El examen de Administrativo del Estado (convocatoria 2026) consiste en:",
        "L'examen d'Administratiu de l'Estat (convocatòria 2026) consisteix en:",
      ),
      options: [
        l(
          "110 minutos: 30 preguntas de temario, 30 psicotécnicas y 50 de ofimática",
          "110 minuts: 30 preguntes de temari, 30 psicotècniques i 50 d'ofimàtica",
        ),
        l(
          "100 minutos: 70 preguntas de test y un supuesto práctico de 20",
          "100 minuts: 70 preguntes de test i un supòsit pràctic de 20",
        ),
        l(
          "Un único test de 100 preguntas en 50 minutos",
          "Un únic test de 100 preguntes en 50 minuts",
        ),
        l("Dos casos prácticos escritos a mano", "Dos casos pràctics escrits a mà"),
      ],
      correct: 1,
      explanation: l(
        "Administrativo: 100 minutos, 70 preguntas (40 de los bloques I-V y 30 de ofimática) y un supuesto de 20. El formato de 110 minutos con psicotécnicos es el de Auxiliar.",
        "Administratiu: 100 minuts, 70 preguntes (40 dels blocs I-V i 30 d'ofimàtica) i un supòsit de 20. El format de 110 minuts amb psicotècnics és el d'Auxiliar.",
      ),
    },
    {
      stem: l(
        "Según la Ley 39/2015, si la norma del procedimiento no fija un plazo máximo, el plazo para resolver y notificar es de:",
        "Segons la Llei 39/2015, si la norma del procediment no fixa un termini màxim, el termini per resoldre i notificar és de:",
      ),
      options: [
        l("Un mes", "Un mes"),
        l("Tres meses", "Tres mesos"),
        l("Seis meses", "Sis mesos"),
        l("Diez días hábiles", "Deu dies hàbils"),
      ],
      correct: 1,
      explanation: l(
        "El artículo 21.3 de la Ley 39/2015: cuando la norma no fija plazo máximo, este será de tres meses. El derecho administrativo es uno de los bloques del supuesto práctico de Administrativo.",
        "L'article 21.3 de la Llei 39/2015: quan la norma no fixa termini màxim, aquest és de tres mesos. El dret administratiu és un dels blocs del supòsit pràctic d'Administratiu.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test es de Administrativo o de Auxiliar del Estado?",
        "Aquest test és d'Administratiu o d'Auxiliar de l'Estat?",
      ),
      a: l(
        "De Administrativo del Estado (Cuerpo General Administrativo, C1). Auxiliar (C2) tiene su propia página, con psicotécnicos y otro formato de examen. Si buscabas Auxiliar, entra en su test gratis.",
        "D'Administratiu de l'Estat (Cos General Administratiu, C1). Auxiliar (C2) té la seva pròpia pàgina, amb psicotècnics i un altre format d'examen. Si cercaves Auxiliar, entra al seu test gratuït.",
      ),
    },
    {
      q: l(
        "¿Hay psicotécnicos en el test de Administrativo del Estado?",
        "Hi ha psicotècnics al test d'Administratiu de l'Estat?",
      ),
      a: l(
        "No. La convocatoria de Administrativo no tiene preguntas psicotécnicas. El test gratis practica conocimientos de los temas de muestra, incluida la parte de ofimática cuando entra en esos temas.",
        "No. La convocatòria d'Administratiu no té preguntes psicotècniques. El test gratuït practica coneixements dels temes de mostra, inclosa la part d'ofimàtica quan entra en aquests temes.",
      ),
    },
    {
      q: l(
        "¿El test gratis incluye el supuesto práctico de Administrativo?",
        "El test gratuït inclou el supòsit pràctic d'Administratiu?",
      ),
      a: l(
        "La muestra son 5 preguntas tipo test de los temas gratis. El supuesto práctico de 20 preguntas se practica en los simulacros de Administrativo, con cuenta.",
        "La mostra són 5 preguntes tipus test dels temes gratuïts. El supòsit pràctic de 20 preguntes es practica als simulacres d'Administratiu, amb compte.",
      ),
    },
    {
      q: l(
        "¿Hace falta registrarse para el test de Administrativo del Estado?",
        "Cal registrar-se per al test d'Administratiu de l'Estat?",
      ),
      a: l(
        "No. Puedes hacerlo sin cuenta y el resultado no se guarda. También hay una calculadora de nota de Administrativo si quieres comparar aciertos netos con el último corte publicado.",
        "No. El pots fer sense compte i el resultat no es desa. També hi ha una calculadora de nota d'Administratiu si vols comparar encerts nets amb l'últim tall publicat.",
      ),
    },
  ],
  related: [
    {
      slug: "auxiliar-administrativo-estado",
      label: l(
        "Test gratis de Auxiliar Administrativo del Estado (C2)",
        "Test gratuït d'Auxiliar Administratiu de l'Estat (C2)",
      ),
    },
  ],
};

const auxilio: ExamTestContent = {
  slug: "auxilio-judicial",
  name: l("Auxilio Judicial", "Auxili Judicial"),
  summary: l(
    "El examen de Auxilio Judicial (Orden PJC/1411/2026, BOE del 30/12/2026) tiene dos ejercicios el mismo día. El primero es un test de 100 preguntas de 4 opciones en 110 minutos: cada acierto vale 0,60, cada error resta 0,15, la nota va de 0 a 60 y hay que llegar a 30. El segundo son dos casos prácticos con 40 preguntas en 60 minutos (1 punto por acierto, −0,25 por error, mínimo 20 de 40). El programa tiene 26 temas: organización del Estado y de la Justicia, cuerpos, procedimientos, actos de comunicación, Registro Civil y archivo. No hay psicotécnicos. Este test gratis practica conocimientos de los temas de muestra.",
    "L'examen d'Auxili Judicial (Ordre PJC/1411/2026, BOE del 30/12/2026) té dos exercicis el mateix dia. El primer és un test de 100 preguntes de 4 opcions en 110 minuts: cada encert val 0,60, cada error resta 0,15, la nota va de 0 a 60 i cal arribar a 30. El segon són dos casos pràctics amb 40 preguntes en 60 minuts (1 punt per encert, −0,25 per error, mínim 20 de 40). El programa té 26 temes: organització de l'Estat i de la Justícia, cossos, procediments, actes de comunicació, Registre Civil i arxiu. No hi ha psicotècnics. Aquest test gratuït practica coneixements dels temes de mostra.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy y revisa la explicación. En el examen real el error resta un cuarto del valor del acierto (0,15 sobre 0,60). Auxilio Judicial no es Tramitación Procesal: Tramitación tiene 37 temas, un caso de 10 preguntas y un test de ofimática. Con cuenta puedes seguir el temario y los simulacros que repiten el formato de 2026.",
    "Fes les 5 preguntes d'avui i revisa l'explicació. A l'examen real l'error resta un quart del valor de l'encert (0,15 sobre 0,60). Auxili Judicial no és Tramitació Processal: Tramitació té 37 temes, un cas de 10 preguntes i un test d'ofimàtica. Amb compte pots seguir el temari i els simulacres que repeteixen el format del 2026.",
  ),
  examples: [
    {
      stem: l(
        "En el primer ejercicio de Auxilio Judicial, cada error resta:",
        "Al primer exercici d'Auxili Judicial, cada error resta:",
      ),
      options: [
        l("0,60 puntos", "0,60 punts"),
        l("0,15 puntos", "0,15 punts"),
        l("1/3 de acierto, como en la AGE", "1/3 d'encert, com a l'AGE"),
        l("Nada: solo cuentan los aciertos", "Res: només compten els encerts"),
      ],
      correct: 1,
      explanation: l(
        "La convocatoria: cada acierto vale 0,60 y cada error resta 0,15 (un cuarto de 0,60). En blanco no puntúa.",
        "La convocatòria: cada encert val 0,60 i cada error resta 0,15 (un quart de 0,60). En blanc no puntua.",
      ),
    },
    {
      stem: l(
        "El programa de Auxilio Judicial incluye, entre otros bloques:",
        "El programa d'Auxili Judicial inclou, entre altres blocs:",
      ),
      options: [
        l(
          "Ofimática de Windows y Microsoft 365 como bloque propio de 6 temas",
          "Ofimàtica de Windows i Microsoft 365 com a bloc propi de 6 temes",
        ),
        l(
          "Actos de comunicación, Registro Civil y archivo",
          "Actes de comunicació, Registre Civil i arxiu",
        ),
        l("Hacienda Pública y Ley General Tributaria", "Hisenda Pública i Llei general tributària"),
        l("Teoría del fuego y hidráulica", "Teoria del foc i hidràulica"),
      ],
      correct: 1,
      explanation: l(
        "Los 26 temas de Auxilio cubren organización de la Justicia, procedimientos, actos de comunicación, Registro Civil y archivo. La ofimática como ejercicio propio es de Tramitación Procesal.",
        "Els 26 temes d'Auxili cobreixen organització de la Justícia, procediments, actes de comunicació, Registre Civil i arxiu. L'ofimàtica com a exercici propi és de Tramitació Processal.",
      ),
    },
    {
      stem: l(
        "Para aprobar el test de 100 preguntas de Auxilio Judicial hace falta, como mínimo:",
        "Per aprovar el test de 100 preguntes d'Auxili Judicial cal, com a mínim:",
      ),
      options: [
        l("25 de 50", "25 de 50"),
        l("30 de 60", "30 de 60"),
        l("50 de 100, sin penalización", "50 de 100, sense penalització"),
        l("Un 5 sobre 10, sin mínimo por ejercicio", "Un 5 sobre 10, sense mínim per exercici"),
      ],
      correct: 1,
      explanation: l(
        "El primer ejercicio se califica de 0 a 60 y el mínimo es 30. El segundo (casos) va de 0 a 40 con mínimo 20.",
        "El primer exercici es qualifica de 0 a 60 i el mínim és 30. El segon (casos) va de 0 a 40 amb mínim 20.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test gratis es el examen oficial de Auxilio Judicial?",
        "Aquest test gratuït és l'examen oficial d'Auxili Judicial?",
      ),
      a: l(
        "No. Son 5 preguntas de muestra. El examen oficial tiene un test de 100 preguntas y dos casos prácticos. Los simulacros con cuenta siguen ese formato.",
        "No. Són 5 preguntes de mostra. L'examen oficial té un test de 100 preguntes i dos casos pràctics. Els simulacres amb compte segueixen aquest format.",
      ),
    },
    {
      q: l(
        "¿Auxilio Judicial y Tramitación Procesal tienen el mismo test?",
        "Auxili Judicial i Tramitació Processal tenen el mateix test?",
      ),
      a: l(
        "No. Comparten parte del temario de Justicia, pero el examen, el número de temas y los ejercicios son distintos. Cada oposición tiene su propio test gratis.",
        "No. Comparteixen part del temari de Justícia, però l'examen, el nombre de temes i els exercicis són diferents. Cada oposició té el seu propi test gratuït.",
      ),
    },
    {
      q: l("¿Hay psicotécnicos en Auxilio Judicial?", "Hi ha psicotècnics a Auxili Judicial?"),
      a: l(
        "No. La convocatoria no incluye ninguna prueba psicotécnica.",
        "No. La convocatòria no inclou cap prova psicotècnica.",
      ),
    },
    {
      q: l(
        "¿Puedo hacer el test de Auxilio sin registrarme?",
        "Puc fer el test d'Auxili sense registrar-me?",
      ),
      a: l(
        "Sí. Es gratis, sin cuenta, y no se guarda el resultado.",
        "Sí. És gratuït, sense compte, i no es desa el resultat.",
      ),
    },
  ],
  related: [
    {
      slug: "tramitacion-procesal",
      label: l("Test gratis de Tramitación Procesal", "Test gratuït de Tramitació Processal"),
    },
  ],
};

const tramitacion: ExamTestContent = {
  slug: "tramitacion-procesal",
  name: l("Tramitación Procesal y Administrativa", "Tramitació Processal i Administrativa"),
  summary: l(
    "Tramitación Procesal y Administrativa (Orden PJC/1411/2026, BOE del 30/12/2026) tiene tres ejercicios. El primero es un test de 100 preguntas de 4 opciones sobre los temas 1 a 31, en 110 minutos (0,60 por acierto, −0,15 por error, mínimo 30 de 60). El segundo es un caso práctico de 10 preguntas en 30 minutos (mínimo 10 de 20). El tercero es un test de ofimática de 20 preguntas sobre Windows y Microsoft 365 en 40 minutos (mínimo 10 de 20). El programa tiene 37 temas: 31 de organización y derecho procesal y 6 de ofimática. No hay psicotécnicos. En catalán, el cuerpo se llama Tramitació Processal i Administrativa.",
    "Tramitació Processal i Administrativa (Ordre PJC/1411/2026, BOE del 30/12/2026) té tres exercicis. El primer és un test de 100 preguntes de 4 opcions sobre els temes 1 a 31, en 110 minuts (0,60 per encert, −0,15 per error, mínim 30 de 60). El segon és un cas pràctic de 10 preguntes en 30 minuts (mínim 10 de 20). El tercer és un test d'ofimàtica de 20 preguntes sobre Windows i Microsoft 365 en 40 minuts (mínim 10 de 20). El programa té 37 temes: 31 d'organització i dret processal i 6 d'ofimàtica. No hi ha psicotècnics. Aquest test gratuït practica coneixements dels temes de mostra de Tramitació, no els d'Auxili Judicial.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. Revisa si fallas en organización judicial, en procedimiento o en ofimática: en el examen real son ejercicios distintos y cada uno tiene su mínimo. Tramitación no es Auxilio Judicial (este último no tiene el test de ofimática ni el mismo programa). Con cuenta puedes seguir los 37 temas y los simulacros de 2026.",
    "Fes les 5 preguntes d'avui. Revisa si falles en organització judicial, en procediment o en ofimàtica: a l'examen real són exercicis diferents i cadascun té el seu mínim. Tramitació no és Auxili Judicial (aquest darrer no té el test d'ofimàtica ni el mateix programa). Amb compte pots seguir els 37 temes i els simulacres del 2026.",
  ),
  examples: [
    {
      stem: l(
        "El tercer ejercicio de Tramitación Procesal en 2026 fue:",
        "El tercer exercici de Tramitació Processal el 2026 va ser:",
      ),
      options: [
        l(
          "Una prueba práctica con ordenador, copiando un documento",
          "Una prova pràctica amb ordinador, copiant un document",
        ),
        l(
          "Un test de 20 preguntas sobre Windows y Microsoft 365",
          "Un test de 20 preguntes sobre Windows i Microsoft 365",
        ),
        l("Un psicotécnico de 80 ítems", "Un psicotècnic de 80 ítems"),
        l("Un dictado y un resumen", "Un dictat i un resum"),
      ],
      correct: 1,
      explanation: l(
        "En 2026 la ofimática fue un test de 20 preguntas sobre Windows y Microsoft 365, sobre todo Word (atajos y rutas de menús), no una prueba práctica con el ordenador.",
        "El 2026 l'ofimàtica va ser un test de 20 preguntes sobre Windows i Microsoft 365, sobretot Word (dreceres i rutes de menús), no una prova pràctica amb l'ordinador.",
      ),
    },
    {
      stem: l(
        "El programa de Tramitación Procesal tiene:",
        "El programa de Tramitació Processal té:",
      ),
      options: [
        l("26 temas, sin ofimática", "26 temes, sense ofimàtica"),
        l(
          "37 temas: 31 de organización y derecho procesal y 6 de ofimática",
          "37 temes: 31 d'organització i dret processal i 6 d'ofimàtica",
        ),
        l("16 temas del Bloque I de Auxiliar", "16 temes del Bloc I d'Auxiliar"),
        l("45 temas de Policía Nacional", "45 temes de Policia Nacional"),
      ],
      correct: 1,
      explanation: l(
        "La convocatoria fija 37 temas. Auxilio Judicial tiene 26 y no incluye el bloque de ofimática como ejercicio propio.",
        "La convocatòria fixa 37 temes. Auxili Judicial en té 26 i no inclou el bloc d'ofimàtica com a exercici propi.",
      ),
    },
    {
      stem: l(
        "En el primer ejercicio de Tramitación, el mínimo para aprobar es:",
        "Al primer exercici de Tramitació, el mínim per aprovar és:",
      ),
      options: [
        l("10 de 20", "10 de 20"),
        l("30 de 60", "30 de 60"),
        l("25 de 50", "25 de 50"),
        l("4 sobre 10", "4 sobre 10"),
      ],
      correct: 1,
      explanation: l(
        "El test de 100 preguntas se califica de 0 a 60 y hay que llegar a 30. El caso y la ofimática van de 0 a 20, con mínimo 10 cada uno.",
        "El test de 100 preguntes es qualifica de 0 a 60 i cal arribar a 30. El cas i l'ofimàtica van de 0 a 20, amb mínim 10 cadascun.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test gratis es de Tramitación Procesal o de Auxilio Judicial?",
        "Aquest test gratuït és de Tramitació Processal o d'Auxili Judicial?",
      ),
      a: l(
        "De Tramitación Procesal y Administrativa. Auxilio Judicial tiene su propia página. El examen de Tramitación añade un caso de 10 preguntas y un test de ofimática.",
        "De Tramitació Processal i Administrativa. Auxili Judicial té la seva pròpia pàgina. L'examen de Tramitació afegeix un cas de 10 preguntes i un test d'ofimàtica.",
      ),
    },
    {
      q: l(
        "¿La ofimática de Tramitación se practica en este test?",
        "L'ofimàtica de Tramitació es practica en aquest test?",
      ),
      a: l(
        "La muestra sale de los temas gratis de esta oposición. El test de ofimática de 20 preguntas se practica también en las páginas de Word y Excel y en los simulacros de Tramitación.",
        "La mostra surt dels temes gratuïts d'aquesta oposició. El test d'ofimàtica de 20 preguntes es practica també a les pàgines de Word i Excel i als simulacres de Tramitació.",
      ),
    },
    {
      q: l(
        "¿Hay psicotécnicos en Tramitación Procesal?",
        "Hi ha psicotècnics a Tramitació Processal?",
      ),
      a: l(
        "No. La convocatoria no incluye ninguna prueba psicotécnica.",
        "No. La convocatòria no inclou cap prova psicotècnica.",
      ),
    },
    {
      q: l(
        "¿Hace falta registrarse para el test de Tramitación?",
        "Cal registrar-se per al test de Tramitació?",
      ),
      a: l(
        "No. El test de muestra es gratis y sin cuenta. El resultado no se guarda.",
        "No. El test de mostra és gratuït i sense compte. El resultat no es desa.",
      ),
    },
  ],
  related: [
    {
      slug: "auxilio-judicial",
      label: l("Test gratis de Auxilio Judicial", "Test gratuït d'Auxili Judicial"),
    },
  ],
};

const policiaNacional: ExamTestContent = {
  slug: "policia-nacional-basica",
  name: l("Policía Nacional", "Policia Nacional"),
  summary: l(
    "La prueba de conocimientos de Policía Nacional (Escala Básica) tiene 100 preguntas con 3 alternativas en 50 minutos. Cada error resta medio acierto, según la fórmula de la convocatoria. La nota va de 0 a 10; el mínimo de las bases es 3, pero pasa quien supera la nota de corte (7,05 en 2026). El programa tiene 45 temas: Ciencias Jurídicas, Ciencias Sociales y materias técnico-científicas. El mismo día hay psicotécnico, personalidad y cuestionario biográfico. La Policía no publica los cuestionarios. Este test gratis practica conocimientos de los temas de muestra, con el formato de opciones de nuestro banco.",
    "La prova de coneixements de Policia Nacional (Escala Bàsica) té 100 preguntes amb 3 alternatives en 50 minuts. Cada error resta mig encert, segons la fórmula de la convocatòria. La nota va de 0 a 10; el mínim de les bases és 3, però passa qui supera la nota de tall (7,05 el 2026). El programa té 45 temes: Ciències Jurídiques, Ciències Socials i matèries tècnico-científiques. El mateix dia hi ha psicotècnic, personalitat i qüestionari biogràfic. La Policia no publica els qüestionaris. Aquest test gratuït practica coneixements dels temes de mostra.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. En el examen real el ritmo es de 100 preguntas en 50 minutos, con 3 opciones. Practica a no dejar pasar un error, porque resta medio acierto. El psicotécnico se entrena en la página de psicotécnicos de Policía Nacional. Con cuenta puedes seguir el temario publicado (temas 1-26 con ficha) y los simulacros tipo.",
    "Fes les 5 preguntes d'avui. A l'examen real el ritme és de 100 preguntes en 50 minuts, amb 3 opcions. Practica a no deixar passar un error, perquè resta mig encert. El psicotècnic s'entrena a la pàgina de psicotècnics de Policia Nacional. Amb compte pots seguir el temari publicat i els simulacres tipus.",
  ),
  examples: [
    {
      stem: l(
        "En la prueba de conocimientos de Policía Nacional, cada pregunta tiene:",
        "A la prova de coneixements de Policia Nacional, cada pregunta té:",
      ),
      options: [
        l("4 alternativas", "4 alternatives"),
        l("3 alternativas", "3 alternatives"),
        l("2 alternativas (verdadero o falso)", "2 alternatives (vertader o fals)"),
        l("5 alternativas", "5 alternatives"),
      ],
      correct: 1,
      explanation: l(
        "La convocatoria de la Escala Básica fija 100 preguntas con 3 alternativas. La mayoría de oposiciones de este catálogo usan 4 opciones; aquí no.",
        "La convocatòria de l'Escala Bàsica fixa 100 preguntes amb 3 alternatives. La majoria d'oposicions d'aquest catàleg fan servir 4 opcions; aquí no.",
      ),
    },
    {
      stem: l(
        "En Policía Nacional, un error en conocimientos:",
        "A Policia Nacional, un error en coneixements:",
      ),
      options: [
        l("No resta", "No resta"),
        l("Resta medio acierto", "Resta mig encert"),
        l("Resta 1/4 de acierto", "Resta 1/4 d'encert"),
        l("Anula toda la pregunta y la siguiente", "Anul·la tota la pregunta i la següent"),
      ],
      correct: 1,
      explanation: l(
        "La fórmula de la convocatoria: cada error resta medio acierto. En blanco no suma ni aplica esa resta de error.",
        "La fórmula de la convocatòria: cada error resta mig encert. En blanc no suma ni aplica aquesta resta d'error.",
      ),
    },
    {
      stem: l(
        "El programa oficial de Policía Nacional (Escala Básica) tiene:",
        "El programa oficial de Policia Nacional (Escala Bàsica) té:",
      ),
      options: [
        l("20 temas de la Guia d'estudi de Mossos", "20 temes de la Guia d'estudi de Mossos"),
        l(
          "45 temas: jurídicas, sociales y técnico-científicas",
          "45 temes: jurídiques, socials i tècnico-científiques",
        ),
        l("25 temas de Guardia Civil", "25 temes de Guàrdia Civil"),
        l("Solo psicotécnicos, sin temario", "Només psicotècnics, sense temari"),
      ],
      correct: 1,
      explanation: l(
        "Son 45 temas: Ciencias Jurídicas (1-26), Ciencias Sociales (27-37) y materias técnico-científicas (38-45).",
        "Són 45 temes: Ciències Jurídiques (1-26), Ciències Socials (27-37) i matèries tècnico-científiques (38-45).",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test gratis reproduce un examen oficial de Policía Nacional?",
        "Aquest test gratuït reprodueix un examen oficial de Policia Nacional?",
      ),
      a: l(
        "No. La Policía no publica los cuestionarios. Esta página ofrece 5 preguntas de muestra de los temas gratis, con redacción propia sobre el programa.",
        "No. La Policia no publica els qüestionaris. Aquesta pàgina ofereix 5 preguntes de mostra dels temes gratuïts, amb redacció pròpia sobre el programa.",
      ),
    },
    {
      q: l(
        "¿El test de Policía Nacional incluye el psicotécnico?",
        "El test de Policia Nacional inclou el psicotècnic?",
      ),
      a: l(
        "No. Aquí se practican conocimientos. El psicotécnico, la entrevista y el test de personalidad tienen sus propias páginas.",
        "No. Aquí es practiquen coneixements. El psicotècnic, l'entrevista i el test de personalitat tenen les seves pròpies pàgines.",
      ),
    },
    {
      q: l(
        "¿Cuál fue la nota de corte de conocimientos en 2026?",
        "Quina va ser la nota de tall de coneixements el 2026?",
      ),
      a: l(
        "7,05 sobre 10, según el acuerdo del Tribunal publicado en el Portal del Aspirante. El corte cambia en cada convocatoria.",
        "7,05 sobre 10, segons l'acord del Tribunal publicat al Portal de l'Aspirant. El tall canvia a cada convocatòria.",
      ),
    },
    {
      q: l(
        "¿Hace falta cuenta para el test de Policía Nacional?",
        "Cal compte per al test de Policia Nacional?",
      ),
      a: l(
        "No. Es gratis y sin registro. El resultado no se guarda.",
        "No. És gratuït i sense registre. El resultat no es desa.",
      ),
    },
  ],
};

const guardiaCivil: ExamTestContent = {
  slug: "guardia-civil-cabos-guardias",
  name: l("Guardia Civil", "Guàrdia Civil"),
  summary: l(
    "El ingreso en Cabos y Guardias de la Guardia Civil (BOE-A-2026-9982) tiene una sesión de 140 minutos con ortografía y gramática (apto o no apto), 100 preguntas de conocimientos de 4 opciones (cada error resta 1/3, nota de 0 a 100, mínimo 50) e inglés (20 preguntas, mínimo 8). Aparte, el mismo día, está la prueba de aptitudes intelectuales: 80 preguntas en 55 minutos, mínimo 12 de 30. El programa tiene 25 temas: 23 de conocimientos, más lengua española e inglés. Este test gratis practica conocimientos de los temas de muestra. La Guardia Civil publica los cuadernillos; nuestros simulacros réplica siguen esas pruebas con redacción propia sobre la misma norma.",
    "L'ingrés a Caporals i Guàrdies de la Guàrdia Civil (BOE-A-2026-9982) té una sessió de 140 minuts amb ortografia i gramàtica (apte o no apte), 100 preguntes de coneixements de 4 opcions (cada error resta 1/3, nota de 0 a 100, mínim 50) i anglès (20 preguntes, mínim 8). A part, el mateix dia, hi ha la prova d'aptituds intel·lectuals: 80 preguntes en 55 minuts, mínim 12 de 30. El programa té 25 temes: 23 de coneixements, més llengua castellana i anglès. Aquest test gratuït practica coneixements dels temes de mostra.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. En conocimientos el mínimo es 50 de 100, pero en 2026 la mediana de quienes pasaron fue 60: no basta con rozar el mínimo. Ortografía, gramática e inglés no salen en esta muestra; el psicotécnico está en su página. Con cuenta puedes hacer las réplicas de los cuadernillos publicados.",
    "Fes les 5 preguntes d'avui. En coneixements el mínim és 50 de 100, però el 2026 la mediana de qui va passar va ser 60: no n'hi ha prou de fregar el mínim. Ortografia, gramàtica i anglès no surten en aquesta mostra; el psicotècnic és a la seva pàgina. Amb compte pots fer les rèpliques dels quaderns publicats.",
  ),
  examples: [
    {
      stem: l(
        "En conocimientos de Guardia Civil, cada error resta:",
        "En coneixements de Guàrdia Civil, cada error resta:",
      ),
      options: [
        l("1/4 de acierto", "1/4 d'encert"),
        l("1/3 de acierto", "1/3 d'encert"),
        l("Medio acierto", "Mig encert"),
        l("Nada", "Res"),
      ],
      correct: 1,
      explanation: l(
        "Las bases: 100 preguntas de 4 opciones y cada error resta 1/3. El mínimo es 50 de 100.",
        "Les bases: 100 preguntes de 4 opcions i cada error resta 1/3. El mínim és 50 de 100.",
      ),
    },
    {
      stem: l(
        "La prueba de ortografía y gramática de Guardia Civil se califica como:",
        "La prova d'ortografia i gramàtica de Guàrdia Civil es qualifica com:",
      ),
      options: [
        l("De 0 a 100, igual que conocimientos", "De 0 a 100, igual que coneixements"),
        l("Apto o no apto", "Apte o no apte"),
        l("Hasta 3 puntos, como idiomas en Mossos", "Fins a 3 punts, com idiomes a Mossos"),
        l(
          "No existe: solo hay test de conocimientos",
          "No existeix: només hi ha test de coneixements",
        ),
      ],
      correct: 1,
      explanation: l(
        "Son dos rejillas de 20 casillas. Con 6 o más errores el resultado es no apto. En 2026 solo el 56 % superó la gramática.",
        "Són dues graelles de 20 caselles. Amb 6 errors o més el resultat és no apte. El 2026 només el 56 % va superar la gramàtica.",
      ),
    },
    {
      stem: l(
        "El mínimo de inglés en Guardia Civil (Cabos y Guardias) es:",
        "El mínim d'anglès a Guàrdia Civil (Caporals i Guàrdies) és:",
      ),
      options: [
        l("8 de 20", "8 de 20"),
        l("10 de 20", "10 de 20"),
        l("50 de 100", "50 de 100"),
        l("No hay mínimo", "No hi ha mínim"),
      ],
      correct: 0,
      explanation: l(
        "Las bases fijan 20 preguntas de inglés de 4 opciones y un mínimo de 8.",
        "Les bases fixen 20 preguntes d'anglès de 4 opcions i un mínim de 8.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test gratis incluye ortografía, inglés y psicotécnico de Guardia Civil?",
        "Aquest test gratuït inclou ortografia, anglès i psicotècnic de Guàrdia Civil?",
      ),
      a: l(
        "No. Esta página practica conocimientos de los temas de muestra. El psicotécnico y la entrevista tienen páginas propias. Ortografía, gramática e inglés forman parte de la sesión oficial de 140 minutos.",
        "No. Aquesta pàgina practica coneixements dels temes de mostra. El psicotècnic i l'entrevista tenen pàgines pròpies. Ortografia, gramàtica i anglès formen part de la sessió oficial de 140 minuts.",
      ),
    },
    {
      q: l(
        "¿Se publican los exámenes de Guardia Civil?",
        "Es publiquen els exàmens de Guàrdia Civil?",
      ),
      a: l(
        "Sí: la Guardia Civil publica los cuadernillos y las plantillas. Esta muestra no copia esos enunciados: son preguntas de práctica de los temas gratis.",
        "Sí: la Guàrdia Civil publica els quaderns i les plantilles. Aquesta mostra no copia aquests enunciats: són preguntes de pràctica dels temes gratuïts.",
      ),
    },
    {
      q: l(
        "¿Qué nota hace falta en conocimientos de Guardia Civil?",
        "Quina nota cal en coneixements de Guàrdia Civil?",
      ),
      a: l(
        "El mínimo es 50 de 100. En 2026, la mediana de las personas convocadas a las pruebas siguientes fue 60.",
        "El mínim és 50 de 100. El 2026, la mediana de les persones convocades a les proves següents va ser 60.",
      ),
    },
    {
      q: l(
        "¿Hace falta registrarse para el test de Guardia Civil?",
        "Cal registrar-se per al test de Guàrdia Civil?",
      ),
      a: l(
        "No. Es gratis, sin cuenta, y el resultado no se guarda.",
        "No. És gratuït, sense compte, i el resultat no es desa.",
      ),
    },
  ],
};

const guardiaUrbana: ExamTestContent = {
  slug: "guardia-urbana-barcelona",
  name: l("Guardia Urbana de Barcelona", "Guàrdia Urbana de Barcelona"),
  summary: l(
    "La primera prueba de agente de la Guardia Urbana de Barcelona (convocatoria 29/2025) es un test cultural y teórico de hasta 90 preguntas en catalán: 60 % del temario, 20 % de cultura general y 20 % de actualidad. Son 4 opciones, cada error resta 1/4, 105 minutos, nota de 0 a 21 y mínimo 10. El programa tiene 38 temas: Constitución y derecho administrativo, Barcelona y sus ordenanzas, policía y seguridad, penal y procesal, tráfico y primeros auxilios. Después vienen tests aptitudinales, idioma, físicas, catalán B2, entrevista y médicas. Este test gratis practica conocimientos de los temas de muestra. La Guardia Urbana no es la policía local genérica de Cataluña: tiene temario y ordenanzas propios.",
    "La primera prova d'agent de la Guàrdia Urbana de Barcelona (convocatòria 29/2025) és un test cultural i teòric de fins a 90 preguntes: 60 % del temari, 20 % de cultura general i 20 % d'actualitat. Són 4 opcions, cada error resta 1/4, 105 minuts, nota de 0 a 21 i mínim 10. El programa té 38 temes: Constitució i dret administratiu, Barcelona i les seves ordenances, policia i seguretat, penal i processal, trànsit i primers auxilis. Després vénen tests aptitudinals, idioma, físiques, català B2, entrevista i mèdiques. Aquest test gratuït practica coneixements dels temes de mostra. La Guàrdia Urbana no és la policia local genèrica de Catalunya: té temari i ordenances propis.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy, en catalán como el examen. Revisa cultura general y actualidad aparte del temario: en la 29/2025 pesaban un 20 % cada una. Los psicotécnicos y las pruebas físicas tienen sus páginas. Si opositas a policía local de otro municipio, usa el test de policía local.",
    "Fes les 5 preguntes d'avui, en català com l'examen. Revisa cultura general i actualitat a part del temari: a la 29/2025 pesaven un 20 % cadascuna. Els psicotècnics i les proves físiques tenen les seves pàgines. Si oposiciones a policia local d'un altre municipi, fes servir el test de policia local.",
  ),
  examples: [
    {
      stem: l(
        "La prova cultural i teòrica de la Guàrdia Urbana de Barcelona es fa:",
        "La prova cultural i teòrica de la Guàrdia Urbana de Barcelona es fa:",
      ),
      options: [
        l("En castellà", "En castellà"),
        l("En català", "En català"),
        l("En anglès", "En anglès"),
        l("En el idioma que elija cada aspirante", "En la llengua que triï cada aspirant"),
      ],
      correct: 1,
      explanation: l(
        "L'examen és en català. Per això les preguntes de pràctica d'aquesta oposició també són en català.",
        "L'examen és en català. Per això les preguntes de pràctica d'aquesta oposició també són en català.",
      ),
    },
    {
      stem: l(
        "A la primera prova de la Guàrdia Urbana, cada error:",
        "A la primera prova de la Guàrdia Urbana, cada error:",
      ),
      options: [
        l("No resta", "No resta"),
        l("Resta 1/4", "Resta 1/4"),
        l("Resta 1/3", "Resta 1/3"),
        l("Resta mig encert", "Resta mig encert"),
      ],
      correct: 1,
      explanation: l(
        "Les bases de la 29/2025: 4 opcions i cada error resta 1/4. La nota va de 0 a 21 i el mínim és 10.",
        "Les bases de la 29/2025: 4 opcions i cada error resta 1/4. La nota va de 0 a 21 i el mínim és 10.",
      ),
    },
    {
      stem: l(
        "El temari d'agent de la Guàrdia Urbana de Barcelona té:",
        "El temari d'agent de la Guàrdia Urbana de Barcelona té:",
      ),
      options: [
        l(
          "23 temes, com el temari tipus de policia local",
          "23 temes, com el temari tipus de policia local",
        ),
        l(
          "38 temes, amb Barcelona i les seves ordenances",
          "38 temes, amb Barcelona i les seves ordenances",
        ),
        l("20 temes de la Guia d'estudi de Mossos", "20 temes de la Guia d'estudi de Mossos"),
        l("No hi ha temari: només psicotècnics", "No hi ha temari: només psicotècnics"),
      ],
      correct: 1,
      explanation: l(
        "Són 38 temes oficials. La policia local d'altres municipis té un temari tipus diferent, i Mossos té la Guia d'estudi.",
        "Són 38 temes oficials. La policia local d'altres municipis té un temari tipus diferent, i Mossos té la Guia d'estudi.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test es de Guardia Urbana o de policía local de Cataluña?",
        "Aquest test és de Guàrdia Urbana o de policia local de Catalunya?",
      ),
      a: l(
        "De Guardia Urbana de Barcelona. La policía local de otros ayuntamientos tiene su propio test, con un temario tipo distinto.",
        "De la Guàrdia Urbana de Barcelona. La policia local d'altres ajuntaments té el seu propi test, amb un temari tipus diferent.",
      ),
    },
    {
      q: l(
        "¿En qué idioma está el test de la Guardia Urbana?",
        "En quina llengua és el test de la Guàrdia Urbana?",
      ),
      a: l(
        "En catalán, como el examen. Si abres la página en castellano, el test puede avisarte.",
        "En català, com l'examen. Si obres la pàgina en castellà, el test et pot avisar.",
      ),
    },
    {
      q: l(
        "¿El test gratis incluye psicotécnicos y físicas de la Guardia Urbana?",
        "El test gratuït inclou psicotècnics i físiques de la Guàrdia Urbana?",
      ),
      a: l(
        "No. Aquí se practica la parte cultural y teórica de muestra. Aptitudes y pruebas físicas tienen páginas propias.",
        "No. Aquí es practica la part cultural i teòrica de mostra. Aptituds i proves físiques tenen pàgines pròpies.",
      ),
    },
    {
      q: l(
        "¿Hace falta cuenta para el test de la Guardia Urbana?",
        "Cal compte per al test de la Guàrdia Urbana?",
      ),
      a: l("No. Es gratis y sin registro.", "No. És gratuït i sense registre."),
    },
  ],
  related: [
    {
      slug: "policia-local",
      label: l(
        "Test gratis de policía local en Cataluña",
        "Test gratuït de policia local a Catalunya",
      ),
    },
    {
      slug: "mossos-esquadra",
      label: l("Test gratis de Mossos d'Esquadra", "Test gratuït de Mossos d'Esquadra"),
    },
  ],
};

const policiaLocal: ExamTestContent = {
  slug: "policia-local",
  name: l("Policía local en Cataluña", "Policia local a Catalunya"),
  summary: l(
    "Cada ayuntamiento convoca su policía local con sus propias bases, dentro de la Ley 16/1991 y el Decreto 233/2002. No hay un único examen para toda Cataluña. En Terrassa, modelo de referencia, el ejercicio de conocimientos dura 120 minutos: 50 preguntas culturales y 50 teóricas, 4 opciones, cada error resta 1/4, cada parte de 0 a 12 con mínimo 4 y la suma debe llegar a 12. Otras bases cambian (Sabadell: 50 preguntas de 3 opciones; Mataró añade práctica). El temario tipo de OPOSAPRUEBA tiene 23 temas. El psicotécnico es obligatorio para agente. La Guardia Urbana de Barcelona tiene oposición propia. Este test gratis practica el temario tipo de muestra.",
    "Cada ajuntament convoca la seva policia local amb les seves bases, dins de la Llei 16/1991 i el Decret 233/2002. No hi ha un únic examen per a tot Catalunya. A Terrassa, model de referència, l'exercici de coneixements dura 120 minuts: 50 preguntes culturals i 50 de teòriques, 4 opcions, cada error resta 1/4, cada part de 0 a 12 amb mínim 4 i la suma ha d'arribar a 12. Altres bases canvien (Sabadell: 50 preguntes de 3 opcions; Mataró hi afegeix pràctica). El temari tipus d'OPOSAPRUEBA té 23 temes. El psicotècnic és obligatori per a agent. La Guàrdia Urbana de Barcelona té oposició pròpia. Aquest test gratuït practica el temari tipus de mostra.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy y revisa siempre las bases de tu municipio: el número de preguntas y la puntuación cambian. El psicotécnico se entrena en su página. Si opositas a Guardia Urbana de Barcelona, usa su test, no este.",
    "Fes les 5 preguntes d'avui i revisa sempre les bases del teu municipi: el nombre de preguntes i la puntuació canvien. El psicotècnic s'entrena a la seva pàgina. Si oposiciones a la Guàrdia Urbana de Barcelona, fes servir el seu test, no aquest.",
  ),
  examples: [
    {
      stem: l(
        "Les proves mínimes d'accés a agent de policia local a Catalunya les fixa:",
        "Les proves mínimes d'accés a agent de policia local a Catalunya les fixa:",
      ),
      options: [
        l("Només cada ajuntament, sense marc comú", "Només cada ajuntament, sense marc comú"),
        l(
          "El Decret 233/2002, i cada ajuntament concreta les bases",
          "El Decret 233/2002, i cada ajuntament concreta les bases",
        ),
        l("La Guia d'estudi de Mossos", "La Guia d'estudi de Mossos"),
        l(
          "Una convocatòria única de la Generalitat per a tots els municipis",
          "Una convocatòria única de la Generalitat per a tots els municipis",
        ),
      ],
      correct: 1,
      explanation: l(
        "El Decret 233/2002 fixa les proves mínimes (coneixements, psicotècnic, físiques, mèdiques). El temari i la puntuació els decideix cada ajuntament.",
        "El Decret 233/2002 fixa les proves mínimes (coneixements, psicotècnic, físiques, mèdiques). El temari i la puntuació els decideix cada ajuntament.",
      ),
    },
    {
      stem: l(
        "En el model de Terrassa, l'exercici de coneixements té:",
        "En el model de Terrassa, l'exercici de coneixements té:",
      ),
      options: [
        l("30 preguntes en 35 minuts, com Mossos", "30 preguntes en 35 minuts, com Mossos"),
        l(
          "50 preguntes culturals i 50 de teòriques, en 120 minuts",
          "50 preguntes culturals i 50 de teòriques, en 120 minuts",
        ),
        l("100 preguntes amb 3 alternatives", "100 preguntes amb 3 alternatives"),
        l("Només un psicotècnic", "Només un psicotècnic"),
      ],
      correct: 1,
      explanation: l(
        "Terrassa: 120 minuts, part cultural de 50 i teòrica de 50, 4 opcions i −1/4. Altres municipis poden canviar el format.",
        "Terrassa: 120 minuts, part cultural de 50 i teòrica de 50, 4 opcions i −1/4. Altres municipis poden canviar el format.",
      ),
    },
    {
      stem: l(
        "La Guàrdia Urbana de Barcelona, en aquest test de policia local:",
        "La Guàrdia Urbana de Barcelona, en aquest test de policia local:",
      ),
      options: [
        l("Hi entra, perquè és policia local", "Hi entra, perquè és policia local"),
        l(
          "No hi entra: té oposició, temari i ordenances propis",
          "No hi entra: té oposició, temari i ordenances propis",
        ),
        l("Només hi entra la part de trànsit", "Només hi entra la part de trànsit"),
        l("Comparteix el mateix examen que Terrassa", "Comparteix el mateix examen que Terrassa"),
      ],
      correct: 1,
      explanation: l(
        "La Guàrdia Urbana té la seva pròpia oposició i el seu test gratis. Aquest test és per a la policia local d'altres municipis de Catalunya.",
        "La Guàrdia Urbana té la seva pròpia oposició i el seu test gratuït. Aquest test és per a la policia local d'altres municipis de Catalunya.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Todas las policías locales de Cataluña tienen el mismo examen?",
        "Totes les policies locals de Catalunya tenen el mateix examen?",
      ),
      a: l(
        "No. El Decreto 233/2002 fija las pruebas mínimas, pero el temario, el número de preguntas y la puntuación los decide cada ayuntamiento. Revisa las bases de tu convocatoria.",
        "No. El Decret 233/2002 fixa les proves mínimes, però el temari, el nombre de preguntes i la puntuació els decideix cada ajuntament. Revisa les bases de la teva convocatòria.",
      ),
    },
    {
      q: l(
        "¿Este test sirve para la Guardia Urbana de Barcelona?",
        "Aquest test serveix per a la Guàrdia Urbana de Barcelona?",
      ),
      a: l(
        "No. La Guardia Urbana tiene su propia página de test, con su temario de 38 temas y las ordenanzas de Barcelona.",
        "No. La Guàrdia Urbana té la seva pròpia pàgina de test, amb el seu temari de 38 temes i les ordenances de Barcelona.",
      ),
    },
    {
      q: l(
        "¿El test de policía local incluye el psicotécnico?",
        "El test de policia local inclou el psicotècnic?",
      ),
      a: l(
        "No. El psicotécnico es obligatorio para agente y se practica en la página de psicotécnicos de policía local.",
        "No. El psicotècnic és obligatori per a agent i es practica a la pàgina de psicotècnics de policia local.",
      ),
    },
    {
      q: l("¿Hace falta registrarse para este test?", "Cal registrar-se per a aquest test?"),
      a: l("No. Es gratis y sin cuenta.", "No. És gratuït i sense compte."),
    },
  ],
  related: [
    {
      slug: "guardia-urbana-barcelona",
      label: l(
        "Test gratis de Guardia Urbana de Barcelona",
        "Test gratuït de la Guàrdia Urbana de Barcelona",
      ),
    },
  ],
};

const bombers: ExamTestContent = {
  slug: "bombers-generalitat",
  name: l("Bombers de la Generalitat", "Bombers de la Generalitat"),
  summary: l(
    "La prueba de conocimientos de bombero/a de primera de la Generalitat (convocatoria 81/26) tiene 70 preguntas de 4 opciones (más 7 de reserva) en 80 minutos. Cada error resta 1/4, en blanco no cuenta, la nota va de 0 a 8 y hay que llegar a 4. El temario nuevo (Resolució ISP/2428/2026) tiene 34 temas: legislación, teoría del fuego, física, química, electricidad, instalaciones, hidráulica, construcción, vehículos, rescate, incendios y riesgos. Después vienen físicas, oficios, evaluación psicológica de competencias, médico, idiomas y concurso. No hay psicotécnico de razonamiento. Este test gratis practica conocimientos de los temas de muestra, en catalán como el examen.",
    "La prova de coneixements de bomber/a de primera de la Generalitat (convocatòria 81/26) té 70 preguntes de 4 opcions (més 7 de reserva) en 80 minuts. Cada error resta 1/4, en blanc no compta, la nota va de 0 a 8 i cal arribar a 4. El temari nou (Resolució ISP/2428/2026) té 34 temes: legislació, teoria del foc, física, química, electricitat, instal·lacions, hidràulica, construcció, vehicles, rescat, incendis i riscos. Després vénen físiques, oficis, avaluació psicològica de competències, metge, llengües i concurs. No hi ha psicotècnic de raonament. Aquest test gratuït practica coneixements dels temes de mostra, en català com l'examen.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. El temario de 2026 ya no es el de convocatorias anteriores (geografía, vegetación, meteorología): prioriza los 34 temas actuales. Las físicas tienen su página. Con cuenta puedes seguir el temario y la réplica de la 81/25 solo con las materias que siguen vigentes.",
    "Fes les 5 preguntes d'avui. El temari del 2026 ja no és el de convocatòries anteriors (geografia, vegetació, meteorologia): prioritza els 34 temes actuals. Les físiques tenen la seva pàgina. Amb compte pots seguir el temari i la rèplica de la 81/25 només amb les matèries que continuen vigents.",
  ),
  examples: [
    {
      stem: l(
        "La prova de coneixements de Bombers de la Generalitat (81/26) té:",
        "La prova de coneixements de Bombers de la Generalitat (81/26) té:",
      ),
      options: [
        l("30 preguntes en 35 minuts", "30 preguntes en 35 minuts"),
        l("70 preguntes en 80 minuts", "70 preguntes en 80 minuts"),
        l("100 preguntes en 50 minuts", "100 preguntes en 50 minuts"),
        l("Només proves físiques, sense test", "Només proves físiques, sense test"),
      ],
      correct: 1,
      explanation: l(
        "Les bases de la 81/26: 70 preguntes (més 7 de reserva) de 4 opcions en 80 minuts. Cada error resta 1/4.",
        "Les bases de la 81/26: 70 preguntes (més 7 de reserva) de 4 opcions en 80 minuts. Cada error resta 1/4.",
      ),
    },
    {
      stem: l(
        "El temari de la convocatòria 81/26 de Bombers té:",
        "El temari de la convocatòria 81/26 de Bombers té:",
      ),
      options: [
        l("20 temes de la Guia d'estudi de Mossos", "20 temes de la Guia d'estudi de Mossos"),
        l(
          "34 temes, amb teoria del foc, hidràulica i rescat",
          "34 temes, amb teoria del foc, hidràulica i rescat",
        ),
        l("23 temes de policia local", "23 temes de policia local"),
        l("No hi ha temari", "No hi ha temari"),
      ],
      correct: 1,
      explanation: l(
        "La Resolució ISP/2428/2026 aprova 34 temes. El temari antic, amb geografia i meteorologia, ja no és el de 2026.",
        "La Resolució ISP/2428/2026 aprova 34 temes. El temari antic, amb geografia i meteorologia, ja no és el del 2026.",
      ),
    },
    {
      stem: l(
        "A la prova de coneixements de Bombers, la nota mínima és:",
        "A la prova de coneixements de Bombers, la nota mínima és:",
      ),
      options: [
        l("4 sobre 8", "4 sobre 8"),
        l("5 sobre 10", "5 sobre 10"),
        l("25 sobre 50", "25 sobre 50"),
        l("No hi ha mínim", "No hi ha mínim"),
      ],
      correct: 0,
      explanation: l(
        "La nota va de 0 a 8 i cal un 4. No es publica nota de tall: només la qualificació de cada participant.",
        "La nota va de 0 a 8 i cal un 4. No es publica nota de tall: només la qualificació de cada participant.",
      ),
    },
  ],
  faq: [
    {
      q: l("¿Hay psicotécnicos en el test de Bombers?", "Hi ha psicotècnics al test de Bombers?"),
      a: l(
        "No de razonamiento. La base 6.1.4 prevé una evaluación psicológica de competencias, que no es un test de aptitudes. Esta página practica conocimientos.",
        "No de raonament. La base 6.1.4 preveu una avaluació psicològica de competències, que no és un test d'aptituds. Aquesta pàgina practica coneixements.",
      ),
    },
    {
      q: l(
        "¿Sirven los exámenes antiguos de Bombers para este test?",
        "Serveixen els exàmens antics de Bombers per a aquest test?",
      ),
      a: l(
        "Solo en parte. Hasta la 81/25 el temario era otro. La muestra de esta página sale de los temas gratis del programa vigente.",
        "Només en part. Fins a la 81/25 el temari era un altre. La mostra d'aquesta pàgina surt dels temes gratuïts del programa vigent.",
      ),
    },
    {
      q: l("¿En qué idioma está el test de Bombers?", "En quina llengua és el test de Bombers?"),
      a: l(
        "En catalán, como el examen y el temario de la Generalitat.",
        "En català, com l'examen i el temari de la Generalitat.",
      ),
    },
    {
      q: l("¿Hace falta cuenta para el test de Bombers?", "Cal compte per al test de Bombers?"),
      a: l("No. Es gratis y sin registro.", "No. És gratuït i sense registre."),
    },
  ],
};

const ayudantesIipp: ExamTestContent = {
  slug: "ayudantes-instituciones-penitenciarias",
  name: l("Ayudantes de Instituciones Penitenciarias", "Ajudants d'Institucions Penitenciàries"),
  summary: l(
    "El examen de Ayudantes de Instituciones Penitenciarias (BOE-A-2026-13226) tiene dos partes el mismo día. El test son 120 preguntas de 4 opciones (más 3 de reserva) en 1 h 45 min; cada error resta 1/3. En 2026 cayeron 37 preguntas del bloque A (organización y derecho administrativo), 31 del B (penal), 48 del C (penitenciario) y 4 del D (conducta humana). La segunda parte son 8 supuestos con 5 preguntas cada uno, en 1 h 20 min, con la misma penalización. No hay psicotécnico. Esta oposición es la del Estado: no es la de prisiones de Cataluña (Generalitat, examen en catalán). Este test gratis practica conocimientos de los temas de muestra.",
    "L'examen d'Ajudants d'Institucions Penitenciàries (BOE-A-2026-13226) té dues parts el mateix dia. El test són 120 preguntes de 4 opcions (més 3 de reserva) en 1 h 45 min; cada error resta 1/3. El 2026 en van caure 37 del bloc A (organització i dret administratiu), 31 del B (penal), 48 del C (penitenciari) i 4 del D (conducta humana). La segona part són 8 supòsits amb 5 preguntes cadascun, en 1 h 20 min, amb la mateixa penalització. No hi ha psicotècnic. Aquesta oposició és la de l'Estat: no és la de presons de Catalunya (Generalitat, examen en català). Aquest test gratuït practica coneixements dels temes de mostra.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. El bloque C (derecho penitenciario) fue el que más pesó en 2026. Si opositas a prisiones de Cataluña, usa el test de Serveis Penitenciaris, no este. Instituciones Penitenciarias publica los cuadernillos; los simulacros réplica siguen el examen con redacción propia.",
    "Fes les 5 preguntes d'avui. El bloc C (dret penitenciari) va ser el que més va pesar el 2026. Si oposiciones a presons de Catalunya, fes servir el test de Serveis Penitenciaris, no aquest. Institucions Penitenciàries publica els quaderns; els simulacres rèplica segueixen l'examen amb redacció pròpia.",
  ),
  examples: [
    {
      stem: l("El test de Ayudantes de IIPP tiene:", "El test d'Ajudants d'IIPP té:"),
      options: [
        l("60 preguntas en catalán", "60 preguntes en català"),
        l("120 preguntas de 4 opciones", "120 preguntes de 4 opcions"),
        l("80 preguntas de aptitudes", "80 preguntes d'aptituds"),
        l("Solo supuestos escritos, sin test", "Només supòsits escrits, sense test"),
      ],
      correct: 1,
      explanation: l(
        "La convocatoria: 120 preguntas (más 3 de reserva) en 1 h 45 min. Las 60 preguntas en catalán son de prisiones de Cataluña, otra oposición.",
        "La convocatòria: 120 preguntes (més 3 de reserva) en 1 h 45 min. Les 60 preguntes en català són de presons de Catalunya, una altra oposició.",
      ),
    },
    {
      stem: l("En Ayudantes de IIPP, cada error resta:", "A Ajudants d'IIPP, cada error resta:"),
      options: [
        l("1/4", "1/4"),
        l("1/3", "1/3"),
        l("Medio acierto", "Mig encert"),
        l("Nada", "Res"),
      ],
      correct: 1,
      explanation: l(
        "Tanto el test como los supuestos restan 1/3 por error. En 2026 el corte fue 67 puntos directos en el test y 26,67 en los supuestos.",
        "Tant el test com els supòsits resten 1/3 per error. El 2026 el tall va ser 67 punts directes al test i 26,67 als supòsits.",
      ),
    },
    {
      stem: l(
        "Ayudantes de Instituciones Penitenciarias y prisiones de Cataluña:",
        "Ajudants d'Institucions Penitenciàries i presons de Catalunya:",
      ),
      options: [
        l(
          "Son la misma oposición, con el mismo temario",
          "Són la mateixa oposició, amb el mateix temari",
        ),
        l(
          "Son oposiciones distintas: Estado y Generalitat",
          "Són oposicions diferents: Estat i Generalitat",
        ),
        l("Solo cambia el idioma del examen", "Només canvia la llengua de l'examen"),
        l("Comparten el mismo test gratis", "Comparteixen el mateix test gratuït"),
      ],
      correct: 1,
      explanation: l(
        "Las prisiones de Cataluña están transferidas a la Generalitat (RD 3482/1983). Tienen cuerpo, temario, examen y convocatoria propios.",
        "Les presons de Catalunya estan transferides a la Generalitat (RD 3482/1983). Tenen cos, temari, examen i convocatòria propis.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test es de IIPP del Estado o de prisiones de Cataluña?",
        "Aquest test és d'IIPP de l'Estat o de presons de Catalunya?",
      ),
      a: l(
        "De Ayudantes de Instituciones Penitenciarias (Estado). Prisiones de Cataluña tiene su propio test, en catalán.",
        "D'Ajudants d'Institucions Penitenciàries (Estat). Presons de Catalunya té el seu propi test, en català.",
      ),
    },
    {
      q: l("¿Hay psicotécnicos en Ayudantes de IIPP?", "Hi ha psicotècnics a Ajudants d'IIPP?"),
      a: l(
        "No. La base 6.3 solo prevé el examen de conocimientos (test y supuestos) y el reconocimiento médico.",
        "No. La base 6.3 només preveu l'examen de coneixements (test i supòsits) i el reconeixement mèdic.",
      ),
    },
    {
      q: l("¿Se publican los exámenes de IIPP?", "Es publiquen els exàmens d'IIPP?"),
      a: l(
        "Sí. Esta muestra no copia esos enunciados: son preguntas de práctica de los temas gratis.",
        "Sí. Aquesta mostra no copia aquests enunciats: són preguntes de pràctica dels temes gratuïts.",
      ),
    },
    {
      q: l("¿Hace falta registrarse para el test de IIPP?", "Cal registrar-se per al test d'IIPP?"),
      a: l("No. Es gratis y sin cuenta.", "No. És gratuït i sense compte."),
    },
  ],
  related: [
    {
      slug: "serveis-penitenciaris-catalunya",
      label: l("Test gratis de prisiones de Cataluña", "Test gratuït de presons de Catalunya"),
    },
  ],
};

const prisionesCat: ExamTestContent = {
  slug: "serveis-penitenciaris-catalunya",
  name: l("Prisiones de Cataluña", "Presons de Catalunya"),
  summary: l(
    "En Cataluña el personal de vigilancia de prisiones es el cuerpo técnico de especialistas, escala de servicios penitenciarios (C1) de la Generalitat, no Ayudantes de IIPP del Estado. En la última convocatoria (JU033) la primera prueba tenía un test de 60 preguntas en catalán (15 de la parte general y 45 de la específica) en 1 h 30 min, cada error resta 1/4, nota de 0 a 15 y mínimo 7,5; y un supuesto práctico tipo test de 25 preguntas, de 0 a 20 y mínimo 10. El programa tiene 5 temas generales y 20 específicos. Después hay físicas, catalán B2 si no se acredita, médico, méritos y curso. Este test gratis practica conocimientos de los temas de muestra, en catalán.",
    "A Catalunya el personal de vigilància de presons és el cos tècnic d'especialistes, escala de serveis penitenciaris (C1) de la Generalitat, no Ajudants d'IIPP de l'Estat. A l'última convocatòria (JU033) la primera prova tenia un test de 60 preguntes (15 de la part general i 45 de l'específica) en 1 h 30 min, cada error resta 1/4, nota de 0 a 15 i mínim 7,5; i un supòsit pràctic tipus test de 25 preguntes, de 0 a 20 i mínim 10. El programa té 5 temes generals i 20 d'específics. Després hi ha físiques, català B2 si no s'acredita, metge, mèrits i curs. Aquest test gratuït practica coneixements dels temes de mostra, en català.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy, en catalán como el examen. Distingue esta oposición de Ayudantes de IIPP (Estado, 120 preguntas). Las físicas tienen su página. La oferta de 2026 (133 plazas) estaba pendiente de convocar a 5 de noviembre de 2026: cuando salgan las bases nuevas, actualizaremos el formato si cambia.",
    "Fes les 5 preguntes d'avui, en català com l'examen. Distingeix aquesta oposició d'Ajudants d'IIPP (Estat, 120 preguntes). Les físiques tenen la seva pàgina. L'oferta del 2026 (133 places) estava pendent de convocar a 5 de novembre de 2026: quan surtin les bases noves, actualitzarem el format si canvia.",
  ),
  examples: [
    {
      stem: l(
        "Les proves de la fase d'oposició de serveis penitenciaris de Catalunya es plantegen:",
        "Les proves de la fase d'oposició de serveis penitenciaris de Catalunya es plantegen:",
      ),
      options: [
        l("En castellà", "En castellà"),
        l("En català", "En català"),
        l("En anglès", "En anglès"),
        l("En la llengua que triï cada aspirant", "En la llengua que triï cada aspirant"),
      ],
      correct: 1,
      explanation: l(
        "Les bases de la JU033 diuen que les proves de la fase d'oposició es plantegen en català. A més, cal el nivell B2 o aprovar la prova de català.",
        "Les bases de la JU033 diuen que les proves de la fase d'oposició es plantegen en català. A més, cal el nivell B2 o aprovar la prova de català.",
      ),
    },
    {
      stem: l(
        "El test de coneixements de la JU033 tenia:",
        "El test de coneixements de la JU033 tenia:",
      ),
      options: [
        l("120 preguntes, com Ajudants d'IIPP", "120 preguntes, com Ajudants d'IIPP"),
        l(
          "60 preguntes: 15 de la part general i 45 de l'específica",
          "60 preguntes: 15 de la part general i 45 de l'específica",
        ),
        l("30 preguntes, com Mossos", "30 preguntes, com Mossos"),
        l("Només un psicotècnic", "Només un psicotècnic"),
      ],
      correct: 1,
      explanation: l(
        "JU033: 60 preguntes (més 7 de reserva) en 1 h 30 min. Cada error resta 1/4. El mínim és 7,5 de 15.",
        "JU033: 60 preguntes (més 7 de reserva) en 1 h 30 min. Cada error resta 1/4. El mínim és 7,5 de 15.",
      ),
    },
    {
      stem: l(
        "Serveis penitenciaris de Catalunya i Ajudants d'IIPP:",
        "Serveis penitenciaris de Catalunya i Ajudants d'IIPP:",
      ),
      options: [
        l("Són el mateix cos, amb el mateix examen", "Són el mateix cos, amb el mateix examen"),
        l(
          "Són oposicions diferents: Generalitat i Estat",
          "Són oposicions diferents: Generalitat i Estat",
        ),
        l("Només canvia el nom", "Només canvia el nom"),
        l("Comparteixen el test de 120 preguntes", "Comparteixen el test de 120 preguntes"),
      ],
      correct: 1,
      explanation: l(
        "Les presons de Catalunya estan transferides a la Generalitat (RD 3482/1983). El cos, el temari i l'examen no són els d'IIPP de l'Estat.",
        "Les presons de Catalunya estan transferides a la Generalitat (RD 3482/1983). El cos, el temari i l'examen no són els d'IIPP de l'Estat.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test es de prisiones de Cataluña o de IIPP del Estado?",
        "Aquest test és de presons de Catalunya o d'IIPP de l'Estat?",
      ),
      a: l(
        "De prisiones de Cataluña (Serveis Penitenciaris, Generalitat). Ayudantes de IIPP tiene su propio test.",
        "De presons de Catalunya (Serveis Penitenciaris, Generalitat). Ajudants d'IIPP té el seu propi test.",
      ),
    },
    {
      q: l(
        "¿En qué idioma está el test de prisiones de Cataluña?",
        "En quina llengua és el test de presons de Catalunya?",
      ),
      a: l(
        "En catalán, como las pruebas de la fase de oposición.",
        "En català, com les proves de la fase d'oposició.",
      ),
    },
    {
      q: l(
        "¿Hay psicotécnicos puntuables en esta oposición?",
        "Hi ha psicotècnics puntuables en aquesta oposició?",
      ),
      a: l(
        "No hay una prueba psicotécnica puntuable. Las bases solo permiten pruebas médicas o psicotécnicas para comprobar exclusiones médicas.",
        "No hi ha cap prova psicotècnica puntuable. Les bases només permeten proves mèdiques o psicotècniques per comprovar exclusions mèdiques.",
      ),
    },
    {
      q: l(
        "¿Hace falta cuenta para el test de prisiones de Cataluña?",
        "Cal compte per al test de presons de Catalunya?",
      ),
      a: l("No. Es gratis y sin registro.", "No. És gratuït i sense registre."),
    },
  ],
  related: [
    {
      slug: "ayudantes-instituciones-penitenciarias",
      label: l(
        "Test gratis de Ayudantes de IIPP",
        "Test gratuït d'Ajudants d'Institucions Penitenciàries",
      ),
    },
  ],
};

const tropa: ExamTestContent = {
  slug: "tropa-marineria",
  name: l("Tropa y Marinería", "Tropa i Marineria"),
  summary: l(
    "Tropa y Marinería no tiene temario de conocimientos. La primera fase es una prueba de aptitudes (psicotécnico) que cuenta un 70 % y un concurso de méritos que cuenta un 30 %. Las bases miden siete factores: verbal, numérico, espacial, mecánico, perceptivo, memoria y razonamiento abstracto. La puntuación directa son los aciertos, pasados a una nota de 0 a 10; las bases no hablan de restar errores. La nota final es (7 × aptitudes + 3 × méritos) / 10. Si esta página muestra un test de muestra, sirve para probar el formato de pregunta de OPOSAPRUEBA; la preparación específica es practicar los siete tipos de psicotécnico.",
    "Tropa i Marineria no té temari de coneixements. La primera fase és una prova d'aptituds (psicotècnic) que compta un 70 % i un concurs de mèrits que compta un 30 %. Les bases mesuren set factors: verbal, numèric, espacial, mecànic, perceptiu, memòria i raonament abstracte. La puntuació directa són els encerts, passats a una nota de 0 a 10; les bases no parlen de restar errors. La nota final és (7 × aptituds + 3 × mèrits) / 10. Si aquesta pàgina mostra un test de mostra, serveix per provar el format de pregunta d'OPOSAPRUEBA; la preparació específica és practicar els set tipus de psicotècnic.",
  ),
  practice: l(
    "Si hay preguntas de muestra, hazlas para ver cómo se corrige. Para Tropa y Marinería, entra después en los psicotécnicos: analogías, series, espacial, mecánico, atención y memoria. El carné de conducir y el inglés puntúan en méritos, no en este test.",
    "Si hi ha preguntes de mostra, fes-les per veure com es corregeix. Per a Tropa i Marineria, entra després als psicotècnics: analogies, sèries, espacial, mecànic, atenció i memòria. El carnet de conduir i l'anglès puntuen en mèrits, no en aquest test.",
  ),
  examples: [
    {
      stem: l(
        "En Tropa y Marinería, ¿hay un temario de conocimientos como en Guardia Civil?",
        "A Tropa i Marineria, hi ha un temari de coneixements com a la Guàrdia Civil?",
      ),
      options: [
        l("Sí, 25 temas oficiales", "Sí, 25 temes oficials"),
        l("No: la nota sale de aptitudes y méritos", "No: la nota surt d'aptituds i mèrits"),
        l("Sí, el temario de Policía Nacional", "Sí, el temari de Policia Nacional"),
        l("Solo hay un examen de inglés", "Només hi ha un examen d'anglès"),
      ],
      correct: 1,
      explanation: l(
        "Las bases no fijan temario. La primera fase es concurso de méritos y prueba de aptitudes. El psicotécnico cuenta un 70 %.",
        "Les bases no fixen temari. La primera fase és concurs de mèrits i prova d'aptituds. El psicotècnic compta un 70 %.",
      ),
    },
    {
      stem: l(
        "La prueba de aptitudes de Tropa y Marinería mide, entre otros factores:",
        "La prova d'aptituds de Tropa i Marineria mesura, entre altres factors:",
      ),
      options: [
        l("Solo derecho constitucional", "Només dret constitucional"),
        l(
          "Verbal, numérico, espacial, mecánico, perceptivo, memoria y abstracto",
          "Verbal, numèric, espacial, mecànic, perceptiu, memòria i abstracte",
        ),
        l("Solo pruebas físicas", "Només proves físiques"),
        l(
          "Un supuesto práctico de derecho penitenciario",
          "Un supòsit pràctic de dret penitenciari",
        ),
      ],
      correct: 1,
      explanation: l(
        "Las bases enumeran esos siete factores. Nuestro simulacro tiene 15 ejercicios de cada uno.",
        "Les bases enumeren aquests set factors. El nostre simulacre té 15 exercicis de cadascun.",
      ),
    },
    {
      stem: l(
        "Según las bases de Tropa y Marinería, la puntuación directa del psicotécnico es:",
        "Segons les bases de Tropa i Marineria, la puntuació directa del psicotècnic és:",
      ),
      options: [
        l("Aciertos menos 1/3 de errores", "Encerts menys 1/3 d'errors"),
        l(
          "El número de aciertos, pasado luego a una nota de 0 a 10",
          "El nombre d'encerts, passat després a una nota de 0 a 10",
        ),
        l("Aciertos menos medio error", "Encerts menys mig error"),
        l("Solo cuenta si se llega a 50 de 100", "Només compta si s'arriba a 50 de 100"),
      ],
      correct: 1,
      explanation: l(
        "Las bases dicen que la puntuación directa es el número de aciertos, que luego se pasa a una nota de 0 a 10. No hablan de restar errores.",
        "Les bases diuen que la puntuació directa és el nombre d'encerts, que després es passa a una nota de 0 a 10. No parlen de restar errors.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Este test gratis es el psicotécnico oficial de Tropa y Marinería?",
        "Aquest test gratuït és el psicotècnic oficial de Tropa i Marineria?",
      ),
      a: l(
        "No. El psicotécnico oficial no se publica. Para entrenar los siete factores, usa los psicotécnicos y el simulacro de Tropa y Marinería.",
        "No. El psicotècnic oficial no es publica. Per entrenar els set factors, fes servir els psicotècnics i el simulacre de Tropa i Marineria.",
      ),
    },
    {
      q: l("¿Hay temario en Tropa y Marinería?", "Hi ha temari a Tropa i Marineria?"),
      a: l(
        "No. Por eso esta oposición no se prepara como un test de leyes: lo que más pesa es la prueba de aptitudes.",
        "No. Per això aquesta oposició no es prepara com un test de lleis: el que pesa més és la prova d'aptituds.",
      ),
    },
    {
      q: l(
        "¿Restan los errores en el psicotécnico de Tropa?",
        "Resten els errors al psicotècnic de Tropa?",
      ),
      a: l(
        "Las bases dicen que la puntuación directa es el número de aciertos. No hablan de restar errores.",
        "Les bases diuen que la puntuació directa és el nombre d'encerts. No parlen de restar errors.",
      ),
    },
    {
      q: l("¿Hace falta cuenta para ver esta página?", "Cal compte per veure aquesta pàgina?"),
      a: l(
        "No. Si hay test de muestra, se hace sin registro. Los psicotécnicos de prueba también se pueden empezar sin cuenta, con un cupo gratis.",
        "No. Si hi ha test de mostra, es fa sense registre. Els psicotècnics de prova també es poden començar sense compte, amb un límit gratuït.",
      ),
    },
  ],
};

const agentesHacienda: ExamTestContent = {
  slug: "agentes-hacienda",
  name: l("Agentes de la Hacienda Pública", "Agents de la Hisenda Pública"),
  summary: l(
    "Agentes de la Hacienda Pública es la especialidad del Cuerpo General Administrativo de la AEAT (subgrupo C1). La convocatoria 2026 (BOE-A-2026-26950) tiene dos ejercicios eliminatorios. El primero es un test de 80 preguntas de 4 opciones sobre todo el programa, en 90 minutos: cada error resta 1/4, en blanco no resta, de 0 a 10 y mínimo 5. El segundo son 10 supuestos prácticos escritos de Hacienda Pública y Derecho Tributario, en 2 horas y 30 minutos, de 0 a 30 y mínimo 15. El programa tiene 32 temas: 7 de organización del Estado, 5 de derecho administrativo y 20 de Hacienda y tributos. No hay psicotécnicos. No es Administrativo del Estado ni Auxiliar: el examen y la parte específica son de la Agencia Tributaria.",
    "Agents de la Hisenda Pública és l'especialitat del Cos General Administratiu de l'AEAT (subgrup C1). La convocatòria 2026 (BOE-A-2026-26950) té dos exercicis eliminatoris. El primer és un test de 80 preguntes de 4 opcions sobre tot el programa, en 90 minuts: cada error resta 1/4, en blanc no resta, de 0 a 10 i mínim 5. El segon són 10 supòsits pràctics escrits d'Hisenda Pública i Dret Tributari, en 2 hores i 30 minuts, de 0 a 30 i mínim 15. El programa té 32 temes: 7 d'organització de l'Estat, 5 de dret administratiu i 20 d'Hisenda i tributs. No hi ha psicotècnics. No és Administratiu de l'Estat ni Auxiliar: l'examen i la part específica són de l'Agència Tributària.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy. La parte común se parece a la de Auxiliar y Administrativo, pero el test oficial es de 80 preguntas en 90 minutos y cada error resta 1/4 (no 1/3). Los supuestos escritos no salen en esta muestra. Con cuenta puedes seguir los temas de Hacienda y tributos.",
    "Fes les 5 preguntes d'avui. La part comuna s'assembla a la d'Auxiliar i Administratiu, però el test oficial és de 80 preguntes en 90 minuts i cada error resta 1/4 (no 1/3). Els supòsits escrits no surten en aquesta mostra. Amb compte pots seguir els temes d'Hisenda i tributs.",
  ),
  examples: [
    {
      stem: l(
        "El primer ejercicio de Agentes de Hacienda es:",
        "El primer exercici d'Agents d'Hisenda és:",
      ),
      options: [
        l(
          "70 preguntas y un supuesto de 20, como Administrativo del Estado",
          "70 preguntes i un supòsit de 20, com Administratiu de l'Estat",
        ),
        l("Un test de 80 preguntas en 90 minutos", "Un test de 80 preguntes en 90 minuts"),
        l(
          "110 preguntas con psicotécnicos, como Auxiliar",
          "110 preguntes amb psicotècnics, com Auxiliar",
        ),
        l("Solo 10 supuestos escritos, sin test", "Només 10 supòsits escrits, sense test"),
      ],
      correct: 1,
      explanation: l(
        "La convocatoria 2026: test de 80 preguntas en 90 minutos, cada error resta 1/4, mínimo 5 de 10. El segundo ejercicio son los 10 supuestos escritos.",
        "La convocatòria 2026: test de 80 preguntes en 90 minuts, cada error resta 1/4, mínim 5 de 10. El segon exercici són els 10 supòsits escrits.",
      ),
    },
    {
      stem: l(
        "En el test de Agentes de Hacienda, cada error resta:",
        "Al test d'Agents d'Hisenda, cada error resta:",
      ),
      options: [
        l("1/3, como en Administrativo y Auxiliar", "1/3, com a Administratiu i Auxiliar"),
        l("1/4 de acierto", "1/4 d'encert"),
        l("Medio acierto", "Mig encert"),
        l("Nada", "Res"),
      ],
      correct: 1,
      explanation: l(
        "Las bases: cada error resta un cuarto de acierto y en blanco no resta. En Administrativo y Auxiliar la penalización es 1/3.",
        "Les bases: cada error resta un quart d'encert i en blanc no resta. A Administratiu i Auxiliar la penalització és 1/3.",
      ),
    },
    {
      stem: l(
        "Los supuestos prácticos de Agentes de Hacienda son:",
        "Els supòsits pràctics d'Agents d'Hisenda són:",
      ),
      options: [
        l("Un test de ofimática de 20 preguntas", "Un test d'ofimàtica de 20 preguntes"),
        l(
          "10 supuestos escritos de Hacienda Pública y Derecho Tributario",
          "10 supòsits escrits d'Hisenda Pública i Dret Tributari",
        ),
        l(
          "Dos casos tipo test, como Auxilio Judicial",
          "Dos casos tipus test, com Auxili Judicial",
        ),
        l("Un psicotécnico de tablas", "Un psicotècnic de taules"),
      ],
      correct: 1,
      explanation: l(
        "El segundo ejercicio: 10 supuestos de las materias específicas, con respuestas breves y razonadas por escrito, en 2 horas y 30 minutos. Mínimo 15 de 30.",
        "El segon exercici: 10 supòsits de les matèries específiques, amb respostes breus i raonades per escrit, en 2 hores i 30 minuts. Mínim 15 de 30.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Agentes de Hacienda es lo mismo que Administrativo del Estado?",
        "Agents d'Hisenda és el mateix que Administratiu de l'Estat?",
      ),
      a: l(
        "No. Comparte el subgrupo C1 y parte del temario común, pero es la especialidad de la AEAT, con 20 temas de Hacienda y tributos, un test de 80 preguntas y supuestos escritos. Cada oposición tiene su test.",
        "No. Comparteix el subgrup C1 i part del temari comú, però és l'especialitat de l'AEAT, amb 20 temes d'Hisenda i tributs, un test de 80 preguntes i supòsits escrits. Cada oposició té el seu test.",
      ),
    },
    {
      q: l("¿Hay psicotécnicos en Agentes de Hacienda?", "Hi ha psicotècnics a Agents d'Hisenda?"),
      a: l(
        "No. La convocatoria solo tiene el test de conocimientos y los supuestos prácticos.",
        "No. La convocatòria només té el test de coneixements i els supòsits pràctics.",
      ),
    },
    {
      q: l(
        "¿El test gratis incluye los supuestos escritos?",
        "El test gratuït inclou els supòsits escrits?",
      ),
      a: l(
        "No. La muestra son preguntas tipo test de los temas gratis. Los supuestos se practican con el temario y los materiales de la oposición, con cuenta.",
        "No. La mostra són preguntes tipus test dels temes gratuïts. Els supòsits es practiquen amb el temari i els materials de l'oposició, amb compte.",
      ),
    },
    {
      q: l(
        "¿Hace falta registrarse para el test de Agentes de Hacienda?",
        "Cal registrar-se per al test d'Agents d'Hisenda?",
      ),
      a: l("No. Es gratis y sin cuenta.", "No. És gratuït i sense compte."),
    },
  ],
  related: [
    {
      slug: "administrativo-estado",
      label: l(
        "Test gratis de Administrativo del Estado",
        "Test gratuït d'Administratiu de l'Estat",
      ),
    },
    {
      slug: "auxiliar-administrativo-estado",
      label: l(
        "Test gratis de Auxiliar Administrativo del Estado",
        "Test gratuït d'Auxiliar Administratiu de l'Estat",
      ),
    },
  ],
};

const administrativoSeguridadSocial: ExamTestContent = {
  slug: "administrativo-seguridad-social",
  name: l("Administrativo de la Seguridad Social", "Administratiu de la Seguretat Social"),
  summary: l(
    "Administrativo de la Seguridad Social es el Cuerpo Administrativo de la Administración de la Seguridad Social (subgrupo C1). La convocatoria 2026 (BOE-A-2026-27055) tiene un ejercicio único de 120 minutos con dos partes eliminatorias. La primera son 70 preguntas de 4 opciones del temario general y del de Seguridad Social, de 0 a 50: hacen falta 25 para que corrijan la segunda. La segunda es un supuesto práctico de Seguridad Social con 20 preguntas de 4 opciones, de 0 a 50 y mínimo 25. Cada error resta 1/4 y en blanco no resta. El programa tiene 36 temas: 23 generales y 13 de Seguridad Social. No hay psicotécnicos ni ofimática.",
    "Administratiu de la Seguretat Social és el Cos Administratiu de l'Administració de la Seguretat Social (subgrup C1). La convocatòria 2026 (BOE-A-2026-27055) té un exercici únic de 120 minuts amb dues parts eliminatòries. La primera són 70 preguntes de 4 opcions del temari general i del de Seguretat Social, de 0 a 50: en calen 25 perquè corregeixin la segona. La segona és un supòsit pràctic de Seguretat Social amb 20 preguntes de 4 opcions, de 0 a 50 i mínim 25. Cada error resta 1/4 i en blanc no resta. El programa té 36 temes: 23 generals i 13 de Seguretat Social. No hi ha psicotècnics ni ofimàtica.",
  ),
  practice: l(
    "Haz las 5 preguntas de hoy, de los temas gratis. La parte general se parece a la de Administrativo del Estado, pero aquí cada error resta 1/4 (no 1/3) y no hay ofimática. Con cuenta puedes seguir con los 13 temas de Seguridad Social y practicar el supuesto.",
    "Fes les 5 preguntes d'avui, dels temes gratuïts. La part general s'assembla a la d'Administratiu de l'Estat, però aquí cada error resta 1/4 (no 1/3) i no hi ha ofimàtica. Amb compte pots seguir amb els 13 temes de Seguretat Social i practicar el supòsit.",
  ),
  examples: [
    {
      stem: l(
        "El ejercicio de Administrativo de la Seguridad Social (acceso libre) dura:",
        "L'exercici d'Administratiu de la Seguretat Social (accés lliure) dura:",
      ),
      options: [
        l(
          "100 minutos, como Administrativo del Estado",
          "100 minuts, com Administratiu de l'Estat",
        ),
        l("120 minutos para las dos partes", "120 minuts per a les dues parts"),
        l("90 minutos de test y 150 de supuestos", "90 minuts de test i 150 de supòsits"),
        l("60 minutos por parte", "60 minuts per part"),
      ],
      correct: 1,
      explanation: l(
        "Las bases (6.2.1): ejercicio único de 120 minutos con las 70 preguntas y el supuesto de 20.",
        "Les bases (6.2.1): exercici únic de 120 minuts amb les 70 preguntes i el supòsit de 20.",
      ),
    },
    {
      stem: l(
        "En el test de Administrativo de la Seguridad Social, cada error resta:",
        "Al test d'Administratiu de la Seguretat Social, cada error resta:",
      ),
      options: [
        l("1/3, como en Administrativo del Estado", "1/3, com a Administratiu de l'Estat"),
        l("1/4 de acierto", "1/4 d'encert"),
        l("Medio acierto", "Mig encert"),
        l("Nada", "Res"),
      ],
      correct: 1,
      explanation: l(
        "Las bases: cada contestación errónea descuenta un cuarto del valor de una respuesta correcta; en blanco no resta.",
        "Les bases: cada resposta errònia descompta un quart del valor d'una resposta correcta; en blanc no resta.",
      ),
    },
    {
      stem: l(
        "El supuesto práctico de Administrativo de la Seguridad Social es:",
        "El supòsit pràctic d'Administratiu de la Seguretat Social és:",
      ),
      options: [
        l("Un test de ofimática", "Un test d'ofimàtica"),
        l(
          "Un caso de Seguridad Social con 20 preguntas de 4 opciones",
          "Un cas de Seguretat Social amb 20 preguntes de 4 opcions",
        ),
        l("10 supuestos escritos de respuesta breve", "10 supòsits escrits de resposta breu"),
        l("Una entrevista personal", "Una entrevista personal"),
      ],
      correct: 1,
      explanation: l(
        "La segunda parte es un supuesto del temario específico (anexo I.B) desglosado en 20 preguntas, de 0 a 50 y mínimo 25.",
        "La segona part és un supòsit del temari específic (annex I.B) desglossat en 20 preguntes, de 0 a 50 i mínim 25.",
      ),
    },
  ],
  faq: [
    {
      q: l(
        "¿Es lo mismo que Administrativo del Estado?",
        "És el mateix que Administratiu de l'Estat?",
      ),
      a: l(
        "No. Comparte el subgrupo C1 y casi todo el temario general, pero tiene 13 temas de Seguridad Social, 120 minutos de examen, −1/4 por error y no tiene ofimática.",
        "No. Comparteix el subgrup C1 i gairebé tot el temari general, però té 13 temes de Seguretat Social, 120 minuts d'examen, −1/4 per error i no té ofimàtica.",
      ),
    },
    {
      q: l(
        "¿Hay psicotécnicos en Administrativo de la Seguridad Social?",
        "Hi ha psicotècnics a Administratiu de la Seguretat Social?",
      ),
      a: l(
        "No. Solo el test de conocimientos y el supuesto práctico.",
        "No. Només el test de coneixements i el supòsit pràctic.",
      ),
    },
    {
      q: l(
        "¿Hace falta registrarse para el test de Administrativo de la Seguridad Social?",
        "Cal registrar-se per al test d'Administratiu de la Seguretat Social?",
      ),
      a: l("No. Es gratis y sin cuenta.", "No. És gratuït i sense compte."),
    },
  ],
  related: [
    {
      slug: "administrativo-estado",
      label: l(
        "Test gratis de Administrativo del Estado",
        "Test gratuït d'Administratiu de l'Estat",
      ),
    },
    {
      slug: "agentes-hacienda",
      label: l("Test gratis de Agentes de Hacienda", "Test gratuït d'Agents d'Hisenda"),
    },
  ],
};

const CONTENT: Record<string, ExamTestContent> = {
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
  [prisionesCat.slug]: prisionesCat,
  [tropa.slug]: tropa,
  [agentesHacienda.slug]: agentesHacienda,
  [administrativoSeguridadSocial.slug]: administrativoSeguridadSocial,
  "correos-personal-laboral": {
    slug: "correos-personal-laboral",
    name: l("Correos · Personal laboral", "Correus · Personal laboral"),
    summary: l(
      "El ingreso de personal laboral fijo de Correos (Grupo IV) se hizo, en la última convocatoria, con un test de 100 preguntas de 4 opciones: 90 de temario y 10 psicotécnicas, en 110 minutos. Los errores no restaban. Había que acertar al menos 55 en Reparto/Agente y 60 en Atención al Cliente. El temario tiene 12 temas. A 28/12/2026 no hay convocatoria nueva publicada: este test practica el temario de referencia.",
      "L'ingrés de personal laboral fix de Correus (grup IV) es va fer, a l'última convocatòria, amb un test de 100 preguntes de 4 opcions: 90 de temari i 10 psicotècniques, en 110 minuts. Els errors no restaven. Calia encertar almenys 55 a Repartiment/Agent i 60 a Atenció al Client. El temari té 12 temes. A 28/12/2026 no hi ha convocatòria nova publicada: aquest test practica el temari de referència.",
    ),
    practice: l(
      "Haz las 5 preguntas de hoy, de los primeros temas. En el examen de la última convocatoria no restaba fallar, así que conviene contestar aunque dudes. El psicotécnico tiene su propia página. El simulacro de 100 preguntas en 110 minutos pide cuenta.",
      "Fes les 5 preguntes d'avui, dels primers temes. A l'examen de l'última convocatòria no restava fallar, així que convé contestar encara que dubtis. El psicotècnic té la seva pròpia pàgina. El simulacre de 100 preguntes en 110 minuts demana compte.",
    ),
    examples: [
      {
        stem: l(
          "Según la Ley 43/2010, el operador designado del servicio postal universal es:",
          "Segons la Llei 43/2010, l'operador designat del servei postal universal és:",
        ),
        options: [
          l("Cualquier empresa de mensajería.", "Qualsevol empresa de missatgeria."),
          l(
            "La Sociedad Estatal Correos y Telégrafos.",
            "La Societat Estatal Correus i Telègrafs.",
          ),
          l("Cada ayuntamiento.", "Cada ajuntament."),
          l("La Unión Postal Universal.", "La Unió Postal Universal."),
        ],
        correct: 1,
        explanation: l(
          "La disposición adicional primera de la Ley 43/2010 designa a Correos como operador del servicio postal universal.",
          "La disposició addicional primera de la Llei 43/2010 designa Correus com a operador del servei postal universal.",
        ),
      },
      {
        stem: l(
          "En la última convocatoria de Correos, un error en el test:",
          "A l'última convocatòria de Correus, un error al test:",
        ),
        options: [
          l("Restaba un tercio de acierto.", "Restava un terç d'encert."),
          l("No restaba puntos.", "No restava punts."),
          l("Anulaba el examen.", "Anul·lava l'examen."),
          l("Restaba un cuarto.", "Restava un quart."),
        ],
        correct: 1,
        explanation: l(
          "Las bases de 14/10/2022 dicen que los errores no puntuaban negativamente.",
          "Les bases de 14/10/2022 diuen que els errors no puntuaven negativament.",
        ),
      },
    ],
    faq: [
      {
        q: l(
          "¿Cuántas preguntas tiene el test de Correos?",
          "Quantes preguntes té el test de Correus?",
        ),
        a: l(
          "En la última convocatoria: 100 preguntas, de ellas 10 psicotécnicas, más 10 de reserva, en 110 minutos.",
          "A l'última convocatòria: 100 preguntes, de les quals 10 psicotècniques, més 10 de reserva, en 110 minuts.",
        ),
      },
      {
        q: l("¿Hay que registrarse para este test?", "Cal registrar-se per a aquest test?"),
        a: l(
          "No. Esta muestra es gratis y sin cuenta. El banco completo y el simulacro piden cuenta.",
          "No. Aquesta mostra és gratuïta i sense compte. El banc complet i el simulacre demanen compte.",
        ),
      },
      {
        q: l("¿Está abierta la convocatoria?", "Està oberta la convocatòria?"),
        a: l(
          "No. A 28/12/2026 Correos no ha publicado bases nuevas. Este test sirve para preparar el temario de referencia.",
          "No. A 28/12/2026 Correus no ha publicat bases noves. Aquest test serveix per preparar el temari de referència.",
        ),
      },
    ],
    related: [
      {
        slug: "auxiliar-administrativo-estado",
        label: l(
          "Test gratis de Auxiliar Administrativo del Estado",
          "Test gratuït d'Auxiliar Administratiu de l'Estat",
        ),
      },
    ],
  },
};

export const getExamTestContent = (slug: string): ExamTestContent | undefined => CONTENT[slug];
export const examTestContents = (): ExamTestContent[] => Object.values(CONTENT);
export const examHasTestSeo = (slug: string): boolean => slug in CONTENT;

export function examTestText(value: L, locale: string): string {
  return locale === "ca" ? value.ca : value.es;
}

export function examTestResourceLabel(exam: string, locale: string): string {
  return examTestText(examTestUi.resourceLink, locale).replace("{exam}", exam);
}

/**
 * Textos propios del test gratis por oposición. Viven aquí para no tocar
 * messages/*.json. Solo se sobreescribe cuando el texto genérico no basta.
 */
const SAMPLE_COPY: Record<string, { lead: L; intro: L }> = {
  "mossos-esquadra": {
    lead: {
      es: "5 preguntas con solución y explicación. Sin registrarte.",
      ca: "Test gratuït: 5 preguntes amb solució i explicació. Sense registrar-te.",
    },
    intro: {
      es: "Practica el test de Mossos d'Esquadra por ámbitos y temas de la Guia d'estudi. Cada pregunta trae la solución, la explicación y la referencia oficial. No hace falta registrarse.",
      ca: "Practica el test gratuït de Mossos d'Esquadra per àmbits i temes de la Guia d'estudi. Cada pregunta porta la solució, l'explicació i la referència oficial. No cal registrar-se.",
    },
  },
};

export function examSampleCopy(slug: string, locale: string) {
  const copy = SAMPLE_COPY[slug];
  if (!copy) return undefined;
  const lang = locale === "ca" ? "ca" : "es";
  return { lead: copy.lead[lang], intro: copy.intro[lang] };
}
