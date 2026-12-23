export type LiveCopy = {
  title: string;
  subtitle: string;
  trialNote: string;
  emptyTitle: string;
  emptyBody: string;
  emptyCta: string;
  examEmpty: string;
  next: string;
  scheduled: string;
  openNow: string;
  closed: string;
  countdownOpens: string;
  countdownCloses: string;
  formatLine: (questions: number, minutes: number, penalty: string) => string;
  start: string;
  resume: string;
  seeRanking: string;
  aliasLabel: string;
  aliasHint: string;
  premiumTitle: string;
  detailTitle: string;
  premiumBody: string;
  premiumCta: string;
  waitingTitle: string;
  waitingBody: string;
  timeUpTitle: string;
  timeUpBody: string;
  yourResult: string;
  yourMark: string;
  mark: string;
  placeLabel: string;
  place: (place: number, total: number) => string;
  percentile: string;
  percentileHint: string;
  cutoff: string;
  cutoffHint: string;
  noMinimum: string;
  cohort: string;
  cohortHint: string;
  aboveCutoff: (count: number) => string;
  participants: (count: number) => string;
  correct: string;
  wrong: string;
  blank: string;
  passed: string;
  failed: string;
  ranking: string;
  rankingEmpty: string;
  you: string;
  topics: string;
  topic: string;
  review: string;
  reviewEmpty: string;
  yourAnswer: string;
  rightAnswer: string;
  blankAnswer: string;
  history: string;
  historyEmpty: string;
  hidden: (count: number) => string;
  back: string;
  notParticipated: string;
  bannerTitle: string;
  bannerBody: string;
  bannerCta: string;
  promoLive: string;
  promoSoon: string;
  promoTitle: (exam: string) => string;
  promoFree: string;
  promoBody: string;
  promoClosesAt: (when: string) => string;
  promoOpensAt: (when: string) => string;
  promoFormat: (questions: number, minutes: number) => string;
  promoCta: string;
  promoCtaGuest: string;
  topTitle: string;
  topIntro: (title: string, participants: number) => string;
  topFew: (participants: number) => string;
  topPlace: string;
  topAlias: string;
  topMark: string;
  topReference: (mark: string) => string;
  topNext: string;
  timeLeft: string;
  answered: (answered: number, total: number) => string;
  navigator: string;
  question: (n: number, total: number) => string;
  goTo: (n: number, blank: boolean) => string;
  options: string;
  clear: string;
  prev: string;
  nextQ: string;
  rules: (penalty: string) => string;
  rulesNoPenalty: string;
  confirmBlank: (blank: number) => string;
  confirmAll: string;
  submit: string;
  submitConfirm: string;
  keepGoing: string;
  saveError: string;
  closedError: string;
  errors: Record<
    | "premium"
    | "alias"
    | "window"
    | "closed"
    | "pool"
    | "auth"
    | "start"
    | "invalid"
    | "format"
    | "slug"
    | "exam"
    | "short"
    | "long"
    | "order",
    string
  >;
  adminTitle: string;
  adminIntro: string;
  adminExam: string;
  adminSlug: string;
  adminTitleField: string;
  adminTitleCa: string;
  adminOpens: string;
  adminCloses: string;
  adminQuestions: string;
  adminMinutes: string;
  adminPenalty: string;
  adminPass: string;
  adminMax: string;
  adminPrefix: string;
  adminLocale: string;
  adminLocaleAny: string;
  adminSubmit: string;
  adminOk: string;
  adminList: string;
  adminEmpty: string;
  adminWhen: string;
};

const es: LiveCopy = {
  title: "Simulacros en vivo",
  subtitle:
    "El mismo examen para todo el mundo, en una ventana fija, con clasificación anónima al cerrar.",
  trialNote:
    "El primero de cada oposición es gratis: al cerrar ves tu nota, tu puesto y el percentil. El desglose por temas, la revisión de fallos y el historial completo son de Premium.",
  emptyTitle: "Todavía no hay un simulacro en vivo",
  emptyBody:
    "Cuando sigas una oposición, aquí verás el próximo simulacro y la clasificación al cerrar.",
  emptyCta: "Elegir oposición",
  examEmpty: "Aún no hay un simulacro programado para esta oposición.",
  next: "Próximo simulacro",
  scheduled: "Programado",
  openNow: "En curso",
  closed: "Cerrado",
  countdownOpens: "Empieza en",
  countdownCloses: "Cierra en",
  formatLine: (questions, minutes, penalty) =>
    `${questions} preguntas · ${minutes} min · cada fallo resta ${penalty}`,
  start: "Participar",
  resume: "Continuar",
  seeRanking: "Ver clasificación",
  aliasLabel: "Alias en la clasificación",
  aliasHint: "No uses tu nombre: el top 10 se ve en la web. Si lo dejas vacío, te asignamos uno.",
  premiumTitle: "Este simulacro es de Premium",
  detailTitle: "El detalle es de Premium",
  premiumBody:
    "Ya has usado el simulacro en vivo gratis de esta oposición. Con Premium puedes hacer los siguientes.",
  premiumCta: "Ver la oposición",
  waitingTitle: "Respuestas guardadas",
  waitingBody:
    "La nota y la clasificación se publican cuando cierre la ventana, para que nadie vea las soluciones mientras otros siguen.",
  timeUpTitle: "Tiempo agotado",
  timeUpBody:
    "Hemos guardado lo que habías respondido. La clasificación sale al cerrar la ventana.",
  yourResult: "Tu resultado",
  yourMark: "Tu nota",
  mark: "Nota",
  placeLabel: "Puesto",
  place: (place, total) => `${place}.º de ${total}`,
  percentile: "Percentil",
  percentileHint: "Porcentaje de participantes con una nota más baja que la tuya.",
  cutoff: "Nota mínima habitual",
  cutoffHint:
    "Es la nota mínima de este tipo de ejercicio, solo orientativa. No es la nota de corte oficial de la convocatoria.",
  noMinimum: "Este ejercicio no tiene nota mínima. La nota solo ordena.",
  cohort: "Umbral del 30 % mejor",
  cohortHint:
    "En esta edición, el 30 % con mejor nota quedó en esta nota o por encima. Es un dato del grupo, no una nota oficial.",
  aboveCutoff: (count) => `${count} con la nota mínima habitual o más`,
  participants: (count) => (count === 1 ? "1 participante" : `${count} participantes`),
  correct: "Aciertos",
  wrong: "Fallos",
  blank: "En blanco",
  passed: "Por encima de la nota mínima habitual",
  failed: "Por debajo de la nota mínima habitual",
  ranking: "Clasificación",
  rankingEmpty: "Nadie ha entregado este simulacro.",
  you: "Tú",
  topics: "Desglose por temas",
  topic: "Tema",
  review: "Revisión de fallos",
  reviewEmpty: "No tienes fallos ni blancos en este simulacro.",
  yourAnswer: "Tu respuesta",
  rightAnswer: "Respuesta correcta",
  blankAnswer: "En blanco",
  history: "Tus simulacros en vivo",
  historyEmpty: "Cuando cierre un simulacro en el que participes, la nota quedará aquí.",
  hidden: (count) =>
    count === 1
      ? "Hay 1 simulacro anterior en el historial de Premium."
      : `Hay ${count} simulacros anteriores en el historial de Premium.`,
  back: "Volver a simulacros en vivo",
  notParticipated: "No participaste. La clasificación es anónima.",
  bannerTitle: "Simulacros en vivo",
  bannerBody: "Haz el mismo examen que el resto y mira tu puesto cuando cierre.",
  bannerCta: "Ver el próximo",
  promoLive: "En vivo ahora",
  promoSoon: "Próximamente",
  promoTitle: (exam) => `Simulacro en vivo de ${exam}`,
  promoFree: "Gratis y con clasificación",
  promoBody:
    "El mismo examen para todos, a la misma hora. Al cerrar ves tu nota, tu puesto y el ránking anónimo.",
  promoClosesAt: (when) => `Abierto hasta el ${when}`,
  promoOpensAt: (when) => `Abre el ${when}`,
  promoFormat: (questions, minutes) => `${questions} preguntas · ${minutes} min`,
  promoCta: "Apuntarme",
  promoCtaGuest: "Apuntarme gratis",
  topTitle: "Ranking del último simulacro en vivo",
  topIntro: (title, participants) =>
    `${title} · ${participants === 1 ? "1 participante" : `${participants} participantes`}. Solo se muestran alias.`,
  topFew: (participants) =>
    `Aún sois pocos (${participants}): en el próximo puedes estar arriba del todo.`,
  topPlace: "Puesto",
  topAlias: "Alias",
  topMark: "Nota",
  topReference: (mark) => `Referencia: nota de corte orientativa ${mark} (no es un participante)`,
  topNext: "Apúntate al próximo",
  timeLeft: "Tiempo restante",
  answered: (answered, total) => `${answered} de ${total} respondidas`,
  navigator: "Preguntas",
  question: (n, total) => `Pregunta ${n} de ${total}`,
  goTo: (n, blank) =>
    blank ? `Ir a la pregunta ${n}, en blanco` : `Ir a la pregunta ${n}, respondida`,
  options: "Opciones",
  clear: "Dejar en blanco",
  prev: "Anterior",
  nextQ: "Siguiente",
  rules: (penalty) =>
    `Cada fallo resta ${penalty} aciertos. Las preguntas en blanco no restan. Puedes cambiar la respuesta hasta entregar.`,
  rulesNoPenalty:
    "Los fallos no restan. Las preguntas en blanco no suman. Puedes cambiar la respuesta hasta entregar.",
  confirmBlank: (blank) =>
    blank === 1
      ? "Te queda 1 pregunta en blanco. ¿Entregas?"
      : `Te quedan ${blank} preguntas en blanco. ¿Entregas?`,
  confirmAll: "Has respondido todas. ¿Entregas?",
  submit: "Entregar",
  submitConfirm: "Entregar ahora",
  keepGoing: "Seguir",
  saveError: "No se ha guardado la respuesta. Vuelve a intentarlo.",
  closedError: "El simulacro ya no admite cambios.",
  errors: {
    premium: "Este simulacro en vivo es de Premium.",
    alias: "Elige otro alias: de 2 a 24 caracteres, sin ser tu nombre ni un correo.",
    window: "La ventana de este simulacro no está abierta.",
    closed: "El simulacro ya no admite cambios.",
    pool: "Todavía no hay preguntas publicadas suficientes para ese temario.",
    auth: "No se ha podido abrir el simulacro con esta cuenta.",
    start: "No se ha podido empezar el simulacro.",
    invalid: "Revisa los datos e inténtalo de nuevo.",
    format: "Revisa el título, la nota y el número de preguntas.",
    slug: "Ese identificador ya existe o no es válido.",
    exam: "No encontramos esa oposición.",
    short: "La ventana tiene que durar al menos 5 minutos.",
    long: "La ventana no puede durar más de 24 horas.",
    order: "La hora de cierre tiene que ser posterior a la de apertura.",
  },
  adminTitle: "Programar simulacro en vivo",
  adminIntro:
    "Mismas preguntas para todo el mundo. Las soluciones no se muestran hasta que cierre la ventana. Las horas son de Madrid.",
  adminExam: "Oposición",
  adminSlug: "Identificador",
  adminTitleField: "Título",
  adminTitleCa: "Título en catalán",
  adminOpens: "Apertura",
  adminCloses: "Cierre",
  adminQuestions: "Preguntas",
  adminMinutes: "Minutos",
  adminPenalty: "Penalización por fallo",
  adminPass: "Nota mínima habitual",
  adminMax: "Nota máxima",
  adminPrefix: "Prefijo de temas",
  adminLocale: "Idioma de las preguntas",
  adminLocaleAny: "Cualquiera",
  adminSubmit: "Programar",
  adminOk: "Simulacro programado.",
  adminList: "Ediciones",
  adminEmpty: "Todavía no hay ninguna.",
  adminWhen: "Horario",
};

const ca: LiveCopy = {
  title: "Simulacres en viu",
  subtitle:
    "El mateix examen per a tothom, en una finestra fixa, amb classificació anònima en tancar.",
  trialNote:
    "El primer de cada oposició és gratuït: en tancar veus la nota, el lloc i el percentil. El desglossament per temes, la revisió dels errors i l'historial complet són de Premium.",
  emptyTitle: "Encara no hi ha un simulacre en viu",
  emptyBody:
    "Quan segueixis una oposició, aquí veuràs el proper simulacre i la classificació en tancar.",
  emptyCta: "Triar oposició",
  examEmpty: "Encara no hi ha un simulacre programat per a aquesta oposició.",
  next: "Proper simulacre",
  scheduled: "Programat",
  openNow: "En curs",
  closed: "Tancat",
  countdownOpens: "Comença d'aquí a",
  countdownCloses: "Tanca d'aquí a",
  formatLine: (questions, minutes, penalty) =>
    `${questions} preguntes · ${minutes} min · cada error resta ${penalty}`,
  start: "Participar",
  resume: "Continuar",
  seeRanking: "Veure la classificació",
  aliasLabel: "Àlies a la classificació",
  aliasHint:
    "No facis servir el teu nom: el top 10 es veu al web. Si el deixes buit, te n'assignem un.",
  premiumTitle: "Aquest simulacre és de Premium",
  detailTitle: "El detall és de Premium",
  premiumBody:
    "Ja has fet el simulacre en viu gratuït d'aquesta oposició. Amb Premium pots fer els següents.",
  premiumCta: "Veure l'oposició",
  waitingTitle: "Respostes desades",
  waitingBody:
    "La nota i la classificació es publiquen quan tanqui la finestra, perquè ningú vegi les solucions mentre altres continuen.",
  timeUpTitle: "Temps esgotat",
  timeUpBody: "Hem desat el que havies respost. La classificació surt en tancar la finestra.",
  yourResult: "El teu resultat",
  yourMark: "La teva nota",
  mark: "Nota",
  placeLabel: "Lloc",
  place: (place, total) => `${place}è de ${total}`,
  percentile: "Percentil",
  percentileHint: "Percentatge de participants amb una nota més baixa que la teva.",
  cutoff: "Nota mínima habitual",
  cutoffHint:
    "És la nota mínima d'aquest tipus d'exercici, només orientativa. No és la nota de tall oficial de la convocatòria.",
  noMinimum: "Aquest exercici no té nota mínima. La nota només ordena.",
  cohort: "Llindar del 30 % millor",
  cohortHint:
    "En aquesta edició, el 30 % amb millor nota va quedar en aquesta nota o per sobre. És una dada del grup, no una nota oficial.",
  aboveCutoff: (count) => `${count} amb la nota mínima habitual o més`,
  participants: (count) => (count === 1 ? "1 participant" : `${count} participants`),
  correct: "Encerts",
  wrong: "Errors",
  blank: "En blanc",
  passed: "Per sobre de la nota mínima habitual",
  failed: "Per sota de la nota mínima habitual",
  ranking: "Classificació",
  rankingEmpty: "Ningú ha lliurat aquest simulacre.",
  you: "Tu",
  topics: "Desglossament per temes",
  topic: "Tema",
  review: "Revisió dels errors",
  reviewEmpty: "No tens errors ni blancs en aquest simulacre.",
  yourAnswer: "La teva resposta",
  rightAnswer: "Resposta correcta",
  blankAnswer: "En blanc",
  history: "Els teus simulacres en viu",
  historyEmpty: "Quan tanqui un simulacre en què participis, la nota quedarà aquí.",
  hidden: (count) =>
    count === 1
      ? "Hi ha 1 simulacre anterior a l'historial de Premium."
      : `Hi ha ${count} simulacres anteriors a l'historial de Premium.`,
  back: "Tornar als simulacres en viu",
  notParticipated: "No hi vas participar. La classificació és anònima.",
  bannerTitle: "Simulacres en viu",
  bannerBody: "Fes el mateix examen que la resta i mira el teu lloc quan tanqui.",
  bannerCta: "Veure el proper",
  promoLive: "En viu ara",
  promoSoon: "Properament",
  promoTitle: (exam) => `Simulacre en viu de ${exam}`,
  promoFree: "Gratis i amb classificació",
  promoBody:
    "El mateix examen per a tothom, a la mateixa hora. En tancar veus la nota, el teu lloc i el rànquing anònim.",
  promoClosesAt: (when) => `Obert fins al ${when}`,
  promoOpensAt: (when) => `Obre el ${when}`,
  promoFormat: (questions, minutes) => `${questions} preguntes · ${minutes} min`,
  promoCta: "Apuntar-me",
  promoCtaGuest: "Apuntar-me gratis",
  topTitle: "Rànquing de l'últim simulacre en viu",
  topIntro: (title, participants) =>
    `${title} · ${participants === 1 ? "1 participant" : `${participants} participants`}. Només es mostren àlies.`,
  topFew: (participants) =>
    `Encara sou pocs (${participants}): al proper pots quedar a dalt de tot.`,
  topPlace: "Lloc",
  topAlias: "Àlies",
  topMark: "Nota",
  topReference: (mark) => `Referència: nota de tall orientativa ${mark} (no és cap participant)`,
  topNext: "Apunta't al proper",
  timeLeft: "Temps restant",
  answered: (answered, total) => `${answered} de ${total} respostes`,
  navigator: "Preguntes",
  question: (n, total) => `Pregunta ${n} de ${total}`,
  goTo: (n, blank) =>
    blank ? `Anar a la pregunta ${n}, en blanc` : `Anar a la pregunta ${n}, resposta`,
  options: "Opcions",
  clear: "Deixar en blanc",
  prev: "Anterior",
  nextQ: "Següent",
  rules: (penalty) =>
    `Cada error resta ${penalty} encerts. Les preguntes en blanc no resten. Pots canviar la resposta fins que lliuris.`,
  rulesNoPenalty:
    "Els errors no resten. Les preguntes en blanc no sumen. Pots canviar la resposta fins que lliuris.",
  confirmBlank: (blank) =>
    blank === 1
      ? "Et queda 1 pregunta en blanc. Ho lliures?"
      : `Et queden ${blank} preguntes en blanc. Ho lliures?`,
  confirmAll: "Has respost totes. Ho lliures?",
  submit: "Lliurar",
  submitConfirm: "Lliurar ara",
  keepGoing: "Seguir",
  saveError: "No s'ha desat la resposta. Torna-ho a provar.",
  closedError: "El simulacre ja no admet canvis.",
  errors: {
    premium: "Aquest simulacre en viu és de Premium.",
    alias: "Tria un altre àlies: de 2 a 24 caràcters, sense ser el teu nom ni un correu.",
    window: "La finestra d'aquest simulacre no és oberta.",
    closed: "El simulacre ja no admet canvis.",
    pool: "Encara no hi ha prou preguntes publicades per a aquest temari.",
    auth: "No s'ha pogut obrir el simulacre amb aquest compte.",
    start: "No s'ha pogut començar el simulacre.",
    invalid: "Revisa les dades i torna-ho a provar.",
    format: "Revisa el títol, la nota i el nombre de preguntes.",
    slug: "Aquest identificador ja existeix o no és vàlid.",
    exam: "No hem trobat aquesta oposició.",
    short: "La finestra ha de durar almenys 5 minuts.",
    long: "La finestra no pot durar més de 24 hores.",
    order: "L'hora de tancament ha de ser posterior a la d'obertura.",
  },
  adminTitle: "Programar simulacre en viu",
  adminIntro:
    "Les mateixes preguntes per a tothom. Les solucions no es mostren fins que tanqui la finestra. Les hores són de Madrid.",
  adminExam: "Oposició",
  adminSlug: "Identificador",
  adminTitleField: "Títol",
  adminTitleCa: "Títol en català",
  adminOpens: "Obertura",
  adminCloses: "Tancament",
  adminQuestions: "Preguntes",
  adminMinutes: "Minuts",
  adminPenalty: "Penalització per error",
  adminPass: "Nota mínima habitual",
  adminMax: "Nota màxima",
  adminPrefix: "Prefix dels temes",
  adminLocale: "Idioma de les preguntes",
  adminLocaleAny: "Qualsevol",
  adminSubmit: "Programar",
  adminOk: "Simulacre programat.",
  adminList: "Edicions",
  adminEmpty: "Encara no n'hi ha cap.",
  adminWhen: "Horari",
};

export function liveCopy(locale: string): LiveCopy {
  return locale === "ca" ? ca : es;
}
