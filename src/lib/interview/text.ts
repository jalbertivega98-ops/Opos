export type L = { es: string; ca: string };

export const tx = (text: L, locale: string) => (locale === "ca" ? text.ca : text.es);
