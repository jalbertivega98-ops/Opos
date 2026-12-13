import type { L } from "./text";

/** Textos de la sección. Viven aquí para no tocar messages/es.json ni ca.json. */
export const interviewCopy = {
  indexTitle: {
    es: "Entrevista y test de personalidad",
    ca: "Entrevista i test de personalitat",
  },
  indexLead: {
    es: "Cómo es esa fase en las oposiciones de seguridad del catálogo, con la convocatoria enlazada. El banco de preguntas y el ejercicio de coherencia están en borrador: una persona tiene que revisarlos antes de darlos por publicados.",
    ca: "Com és aquesta fase a les oposicions de seguretat del catàleg, amb la convocatòria enllaçada. El banc de preguntes i l'exercici de coherència són en esborrany: una persona els ha de revisar abans de donar-los per publicats.",
  },
  draft: {
    es: "Borrador. Pendiente de revisión humana. No es material publicado ni una evaluación oficial.",
    ca: "Esborrany. Pendent de revisió humana. No és material publicat ni una avaluació oficial.",
  },
  independent: {
    es: "Academia independiente, sin vinculación con los organismos convocantes.",
    ca: "Acadèmia independent, sense vinculació amb els organismes convocants.",
  },
  hasInterview: { es: "Entrevista", ca: "Entrevista" },
  hasPersonality: { es: "Personalidad", ca: "Personalitat" },
  hasBiodata: { es: "Cuestionario biográfico", ca: "Qüestionari biogràfic" },
  depends: {
    es: "La entrevista depende del ayuntamiento",
    ca: "L'entrevista depèn de l'ajuntament",
  },
  sources: { es: "Fuentes", ca: "Fonts" },
  how: { es: "Qué dice la convocatoria", ca: "Què diu la convocatòria" },
  practice: { es: "Ensayar una respuesta", ca: "Assajar una resposta" },
  practiceLead: {
    es: "Elige una pregunta, lee qué se mira y cómo ordenar la respuesta. Si escribes, el texto se queda en esta pantalla: no se envía ni se guarda.",
    ca: "Tria una pregunta, llegeix què es mira i com ordenar la resposta. Si escrius, el text es queda en aquesta pantalla: no s'envia ni es desa.",
  },
  looksFor: { es: "Qué se mira", ca: "Què es mira" },
  structure: { es: "Cómo ordenarla", ca: "Com ordenar-la" },
  write: {
    es: "Tu respuesta, solo en este dispositivo",
    ca: "La teva resposta, només en aquest dispositiu",
  },
  writeHint: {
    es: "No hace falta escribir. Si lo haces, no lo guardamos. No pongas datos de salud, denuncias ni nada que no quieras tener en la pantalla.",
    ca: "No cal escriure. Si ho fas, no ho desem. No hi posis dades de salut, denúncies ni res que no vulguis tenir a la pantalla.",
  },
  checklist: { es: "Lista para ti", ca: "Llista per a tu" },
  checklistHint: {
    es: "Márcala tú. No hay nota ni apto.",
    ca: "Marca-la tu. No hi ha nota ni apte.",
  },
  personality: { es: "Coherencia y sinceridad", ca: "Coherència i sinceritat" },
  personalityLead: {
    es: "No es el test oficial ni un diagnóstico. Son frases propias para ver dos cosas que esas pruebas miran: si dices lo mismo de dos maneras y si aceptas una frase absoluta que casi nadie puede sostener. Las respuestas no se guardan.",
    ca: "No és el test oficial ni un diagnòstic. Són frases pròpies per veure dues coses que aquestes proves miren: si dius el mateix de dues maneres i si acceptes una frase absoluta que gairebé ningú pot sostenir. Les respostes no es desen.",
  },
  scale: {
    es: "1 en desacuerdo · 5 de acuerdo",
    ca: "1 en desacord · 5 d'acord",
  },
  see: { es: "Ver el repaso", ca: "Veure el repàs" },
  reset: { es: "Borrar respuestas", ca: "Esborrar respostes" },
  reviewTitle: { es: "Repaso", ca: "Repàs" },
  needMore: {
    es: "Responde las dos frases de cada par para ver la coherencia.",
    ca: "Respon les dues frases de cada parell per veure la coherència.",
  },
  consistent: {
    es: "Los pares contestados encajan entre sí.",
    ca: "Els parells contestats encaixen entre si.",
  },
  inconsistent: {
    es: "Estos pares no encajan: has dicho una cosa y la contraria. En un test real, eso se lee como incoherencia, no como un rasgo.",
    ca: "Aquests parells no encaixen: has dit una cosa i la contrària. En un test real, això es llegeix com a incoherència, no com un tret.",
  },
  extreme: {
    es: "Has estado de acuerdo con frases absolutas («nunca», «siempre», «sin excepción»). Sirven para ver si se quiere dar una imagen perfecta. Estar en desacuerdo no es un defecto.",
    ca: "Has estat d'acord amb frases absolutes («mai», «sempre», «sense excepció»). Serveixen per veure si es vol donar una imatge perfecta. Estar en desacord no és un defecte.",
  },
  noExtreme: {
    es: "No has aceptado las frases absolutas. Eso no dice nada de tu personalidad: solo que no has marcado el extremo.",
    ca: "No has acceptat les frases absolutes. Això no diu res de la teva personalitat: només que no has marcat l'extrem.",
  },
  notAScore: {
    es: "Esto no predice un apto ni un no apto. No guardamos las respuestas.",
    ca: "Això no prediu un apte ni un no apte. No desem les respostes.",
  },
  back: { es: "Todas las oposiciones", ca: "Totes les oposicions" },
  open: { es: "Ver cómo es", ca: "Veure com és" },
} satisfies Record<string, L>;
