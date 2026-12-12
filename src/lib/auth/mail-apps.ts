/** Proveedor de correo conocido para el botón «Abrir …» de /verifica-tu-correo (ADR-089). */
export type MailApp = { name: string; url: string };

const APPS: { domains: string[]; app: MailApp }[] = [
  {
    domains: ["gmail.com", "googlemail.com"],
    // Busca directamente el correo de OPOSAPRUEBA, también si ha caído en spam.
    app: {
      name: "Gmail",
      url: "https://mail.google.com/mail/u/0/#search/from%3Aoposaprueba.com+in%3Aanywhere",
    },
  },
  {
    domains: ["hotmail.com", "hotmail.es", "outlook.com", "outlook.es", "live.com", "msn.com"],
    app: { name: "Outlook", url: "https://outlook.live.com/mail/0/" },
  },
  {
    domains: ["yahoo.com", "yahoo.es"],
    app: { name: "Yahoo Mail", url: "https://mail.yahoo.com/" },
  },
  {
    domains: ["icloud.com", "me.com", "mac.com"],
    app: { name: "iCloud Mail", url: "https://www.icloud.com/mail" },
  },
];

export function mailAppFor(email: string): MailApp | undefined {
  const domain = email.split("@")[1]?.trim().toLowerCase();
  if (!domain) return undefined;
  return APPS.find((a) => a.domains.includes(domain))?.app;
}
