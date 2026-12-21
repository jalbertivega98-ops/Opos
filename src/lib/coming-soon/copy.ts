import type { L } from "./exams";

/** Textos de la ficha que no están en messages/*.json. */
export const sheetCopy = {
  requirements: { es: "Requisitos de participación", ca: "Requisits de participació" },
  meanwhile: { es: "Mientras preparas otra", ca: "Mentre prepares una altra" },
  meanwhileLead: {
    es: "Estas oposiciones todavía no se practican en OPOSAPRUEBA. En las que ya están abiertas hay un test gratis sin registro y unos temas de muestra. El temario completo y los simulacros son Premium.",
    ca: "Aquestes oposicions encara no es practiquen a OPOSAPRUEBA. A les que ja són obertes hi ha un test gratuït sense registre i uns temes de mostra. El temari complet i els simulacres són Premium.",
  },
  formTitle: { es: "Avísame cuando esté disponible", ca: "Avisa'm quan estigui disponible" },
  formLead: {
    es: "Un solo correo, cuando publiquemos temario revisado de esta oposición. Sin boletines ni ofertas.",
    ca: "Un sol correu, quan publiquem temari revisat d'aquesta oposició. Sense butlletins ni ofertes.",
  },
  emailLabel: { es: "Correo electrónico", ca: "Correu electrònic" },
  emailPlaceholder: { es: "tu@correo.com", ca: "tu@correu.com" },
  consent: {
    es: "Acepto que OPOSAPRUEBA guarde este correo solo para avisarme de que esta oposición ya se puede practicar.",
    ca: "Accepto que OPOSAPRUEBA desi aquest correu només per avisar-me que aquesta oposició ja es pot practicar.",
  },
  privacy: { es: "Privacidad", ca: "Privacitat" },
  submit: { es: "Avisadme", ca: "Aviseu-me" },
  pending: { es: "Guardando…", ca: "Desant…" },
  ok: {
    es: "Listo. Te escribiremos a este correo cuando se pueda practicar.",
    ca: "Fet. T'escriurem a aquest correu quan es pugui practicar.",
  },
  invalidEmail: { es: "Escribe un correo válido.", ca: "Escriu un correu vàlid." },
  invalidConsent: {
    es: "Hace falta marcar el consentimiento para guardar el correo.",
    ca: "Cal marcar el consentiment per desar el correu.",
  },
  rate: {
    es: "Demasiados intentos seguidos. Espera unos minutos y vuelve a probar.",
    ca: "Massa intents seguits. Espera uns minuts i torna-ho a provar.",
  },
  unavailable: {
    es: "Ahora mismo no podemos guardar el aviso. La ficha sigue disponible y puedes practicar las oposiciones parecidas.",
    ca: "Ara mateix no podem desar l'avís. La fitxa continua disponible i pots practicar les oposicions semblants.",
  },
  error: {
    es: "No se ha podido guardar. Vuelve a intentarlo dentro de un momento.",
    ca: "No s'ha pogut desar. Torna-ho a provar d'aquí a un moment.",
  },
  honeypot: { es: "No rellenar", ca: "No omplir" },
} as const satisfies Record<string, L>;
