/** Textos de las alertas de convocatoria. Viven aquí (es y ca) para no tocar messages/. */

export type CallLocale = "es" | "ca";

export const CALL_ALERT_KINDS = [
  "bases",
  "application_open",
  "application_close",
  "admitted",
  "exam_date",
] as const;

export type CallAlertKind = (typeof CALL_ALERT_KINDS)[number];

const COPY = {
  es: {
    formTitle: "Avisos de la convocatoria",
    formLead:
      "Te escribimos solo cuando haya bases, se abra o se cierre el plazo, salga la lista de admitidos o se fije la fecha de examen.",
    free: "Es gratis. No hace falta Premium ni tener cuenta.",
    email: "Correo",
    consent:
      "Quiero recibir por correo avisos de esta oposición: bases, apertura y cierre del plazo, lista de admitidos y fecha de examen. Puedo darme de baja cuando quiera.",
    submit: "Quiero estos avisos",
    pending: "Guardando…",
    messages: {
      subscribed:
        "Listo. Te hemos enviado un correo para confirmarlo. Cada aviso lleva un enlace para darte de baja.",
      subscribed_no_mail:
        "Listo. Hemos guardado el aviso. El correo de confirmación saldrá cuando el envío esté activo; la baja irá en cada aviso.",
      already: "Este correo ya recibe los avisos de esta oposición.",
      invalid: "Revisa el correo o elige una oposición publicada.",
      consent: "Marca la casilla para confirmar que quieres estos avisos.",
      rate: "Demasiados intentos seguidos. Espera unos minutos y vuelve a probar.",
      error: "No se ha podido guardar. Inténtalo de nuevo dentro de un momento.",
    },
    kinds: {
      bases: "Bases publicadas",
      application_open: "Apertura del plazo",
      application_close: "Cierre del plazo",
      admitted: "Lista de admitidos",
      exam_date: "Fecha de examen",
    },
    confirmSubject: (exam: string) => `Avisos de la convocatoria: ${exam}`,
    confirmTitle: "Avisos de la convocatoria",
    confirmBody: (exam: string) =>
      `Has pedido que te avisemos por correo de la oposición «${exam}»: bases, apertura y cierre del plazo, lista de admitidos y fecha de examen. Solo escribiremos cuando haya algo nuevo.`,
    eventSubject: (exam: string, kind: string) => `${exam}: ${kind}`,
    eventIntro: (exam: string) => `Novedad de la convocatoria de ${exam}.`,
    eventWhen: "Fecha",
    eventSource: "Fuente oficial",
    unsubscribe: "Darme de baja de estos avisos",
    why: "Recibes este correo porque lo pediste en OPOSAPRUEBA.",
    anchorTitle: "Fecha de la convocatoria",
    anchorFree:
      "Anclar el plan es gratis. No cambia las horas ni el nivel, y no toca tu fecha hasta que pulses el botón.",
    anchorOffer: (kind: string, date: string, label: string) =>
      `Hay una ${kind} el ${date} (${label}).`,
    anchorReplace: (current: string) => `Ahora el plan apunta al ${current}.`,
    anchorEmpty: "Si aún no has puesto fecha, el plan reparte las semanas sin un día de examen.",
    anchorButton: (date: string) => `Anclar el plan al ${date}`,
    anchorSaving: "Anclando…",
    anchored: (kind: string, date: string) =>
      `El plan está anclado a la ${kind} del ${date}. Si escribes otra fecha abajo y guardas, vuelve a ser la tuya.`,
    anchorMatch: (kind: string, date: string) =>
      `Tu fecha coincide con la ${kind} del ${date}. Si la convocatoria cambia, podrás anclar el plan al nuevo día.`,
    kindsDate: { official: "fecha oficial de examen", expected: "fecha prevista de examen" },
    anchorMessages: {
      saved:
        "Plan anclado a la fecha de la convocatoria. Tu fecha anterior no se ha tocado hasta este momento.",
      missing: "Esta oposición no tiene una fecha de examen conocida.",
      past: "Esa fecha ya ha pasado.",
      auth: "Tu sesión ha caducado. Vuelve a entrar.",
      error: "No se ha podido anclar el plan. Inténtalo de nuevo.",
    },
    unsubTitle: "Baja de los avisos de convocatoria",
    unsubBody:
      "Este enlace deja de enviarte los avisos de una oposición. Los antivirus abren los enlaces solos, así que hace falta este clic.",
    unsubButton: "Darme de baja",
    unsubInvalid: "El enlace no es válido o está incompleto.",
    unsubDone:
      "Listo. Ya no recibirás estos avisos. Puedes volver a apuntarte desde la ficha de la oposición.",
    unsubError: "No se ha podido completar la baja. Inténtalo de nuevo dentro de un momento.",
  },
  ca: {
    formTitle: "Avisos de la convocatòria",
    formLead:
      "T'escrivim només quan hi hagi bases, s'obri o es tanqui el termini, surti la llista d'admesos o es fixi la data d'examen.",
    free: "És gratuït. No cal Premium ni tenir compte.",
    email: "Correu",
    consent:
      "Vull rebre per correu avisos d'aquesta oposició: bases, obertura i tancament del termini, llista d'admesos i data d'examen. Me'n puc donar de baixa quan vulgui.",
    submit: "Vull aquests avisos",
    pending: "Desant…",
    messages: {
      subscribed:
        "Fet. T'hem enviat un correu per confirmar-ho. Cada avís porta un enllaç per donar-te de baixa.",
      subscribed_no_mail:
        "Fet. Hem desat l'avís. El correu de confirmació sortirà quan l'enviament estigui actiu; la baixa anirà a cada avís.",
      already: "Aquest correu ja rep els avisos d'aquesta oposició.",
      invalid: "Revisa el correu o tria una oposició publicada.",
      consent: "Marca la casella per confirmar que vols aquests avisos.",
      rate: "Massa intents seguits. Espera uns minuts i torna-ho a provar.",
      error: "No s'ha pogut desar. Torna-ho a provar d'aquí a un moment.",
    },
    kinds: {
      bases: "Bases publicades",
      application_open: "Obertura del termini",
      application_close: "Tancament del termini",
      admitted: "Llista d'admesos",
      exam_date: "Data d'examen",
    },
    confirmSubject: (exam: string) => `Avisos de la convocatòria: ${exam}`,
    confirmTitle: "Avisos de la convocatòria",
    confirmBody: (exam: string) =>
      `Has demanat que t'avisem per correu de l'oposició «${exam}»: bases, obertura i tancament del termini, llista d'admesos i data d'examen. Només escriurem quan hi hagi alguna novetat.`,
    eventSubject: (exam: string, kind: string) => `${exam}: ${kind}`,
    eventIntro: (exam: string) => `Novetat de la convocatòria de ${exam}.`,
    eventWhen: "Data",
    eventSource: "Font oficial",
    unsubscribe: "Donar-me de baixa d'aquests avisos",
    why: "Reps aquest correu perquè ho vas demanar a OPOSAPRUEBA.",
    anchorTitle: "Data de la convocatòria",
    anchorFree:
      "Ancorar el pla és gratuït. No canvia les hores ni el nivell, i no toca la teva data fins que premis el botó.",
    anchorOffer: (kind: string, date: string, label: string) =>
      `Hi ha una ${kind} el ${date} (${label}).`,
    anchorReplace: (current: string) => `Ara el pla apunta al ${current}.`,
    anchorEmpty:
      "Si encara no has posat data, el pla reparteix les setmanes sense un dia d'examen.",
    anchorButton: (date: string) => `Ancorar el pla al ${date}`,
    anchorSaving: "Ancorant…",
    anchored: (kind: string, date: string) =>
      `El pla està ancorat a la ${kind} del ${date}. Si escrius una altra data a sota i deses, torna a ser la teva.`,
    anchorMatch: (kind: string, date: string) =>
      `La teva data coincideix amb la ${kind} del ${date}. Si la convocatòria canvia, podràs ancorar el pla al dia nou.`,
    kindsDate: { official: "data oficial d'examen", expected: "data prevista d'examen" },
    anchorMessages: {
      saved:
        "Pla ancorat a la data de la convocatòria. La teva data anterior no s'ha tocat fins aquest moment.",
      missing: "Aquesta oposició no té una data d'examen coneguda.",
      past: "Aquesta data ja ha passat.",
      auth: "La teva sessió ha caducat. Torna a entrar.",
      error: "No s'ha pogut ancorar el pla. Torna-ho a provar.",
    },
    unsubTitle: "Baixa dels avisos de convocatòria",
    unsubBody:
      "Aquest enllaç deixa d'enviar-te els avisos d'una oposició. Els antivirus obren els enllaços sols, així que cal aquest clic.",
    unsubButton: "Donar-me de baixa",
    unsubInvalid: "L'enllaç no és vàlid o està incomplet.",
    unsubDone:
      "Fet. Ja no rebràs aquests avisos. Te'n pots tornar a apuntar des de la fitxa de l'oposició.",
    unsubError: "No s'ha pogut completar la baixa. Torna-ho a provar d'aquí a un moment.",
  },
};

export function callCopy(locale: string) {
  return locale === "ca" ? COPY.ca : COPY.es;
}

export type CallCopy = ReturnType<typeof callCopy>;

/** Frase exacta que se guarda como prueba del consentimiento. */
export function consentSentence(locale: string): string {
  return callCopy(locale).consent;
}
