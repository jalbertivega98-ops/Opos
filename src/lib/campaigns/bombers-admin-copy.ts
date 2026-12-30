/** Textos del panel /admin/correos para la campaña de Bombers 81/26. Sin messages/*.json. */

export const BOMBERS_ADMIN_COPY = {
  title: "Bombers 81/26 · fecha de la 1.ª prueba",
  subtitle:
    "Aviso en catalán a las cuentas de Bombers de la Generalitat. No se envía solo: hace falta pulsar el botón. Quien ya tiene alerta de convocatoria de Bombers queda fuera para no duplicar el correo.",
  audienceTitle: "Destinatarios",
  total: (n: number) => `Cuentas en total: ${n}`,
  bombers: (n: number) => `Cuentas con Bombers de la Generalitat: ${n}`,
  excluded: {
    otherExam: (n: number) => `Otra oposición: ${n}`,
    internal: (n: number) => `Cuentas internas: ${n}`,
    unconfirmed: (n: number) => `Correo sin confirmar: ${n}`,
    inactive: (n: number) => `Cuenta inactiva: ${n}`,
    staff: (n: number) => `Personal (no alumno): ${n}`,
    optedOut: (n: number) => `Baja previa: ${n}`,
    noConsent: (n: number) => `Sin consentimiento de novedades: ${n}`,
    inCallAlerts: (n: number) => `Ya en alertas de convocatoria: ${n}`,
    hadPremium: (n: number) => `Tuvieron Premium: ${n}`,
  },
  testTitle: "Correo de prueba",
  testHelp: "Envía una copia en catalán al correo del administrador. No llega a ningún alumno.",
  sendTest: "Enviar prueba al admin",
  sending: "Enviando…",
  audience: "Audiencia",
  audienceConsent: (n: number) => `Solo quien aceptó novedades (${n})`,
  audienceAll: (n: number) => `Todas las cuentas de Bombers elegibles (${n})`,
  confirm: "Confirmo que quiero enviar ahora este aviso a la audiencia elegida.",
  sendNow: "Enviar ahora",
  sendingHint:
    "El envío va de uno en uno para respetar el ritmo de Resend. No cierres esta página.",
  subject: "Asunto",
  previewTitle: "Vista previa del correo de Bombers 81/26",
  noResend: "Falta RESEND_API_KEY: se puede ver la audiencia, pero no enviar.",
} as const;
