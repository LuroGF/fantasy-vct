export const supportedLocales = ["es", "en", "fr"] as const;

export type Locale = (typeof supportedLocales)[number];

export const defaultLocale: Locale = "es";
export const localeCookieName = "spikepick-locale";
// Conservamos la clave anterior una transición para no reiniciar el idioma de
// quienes ya usaban la beta antes del cambio de marca.
export const legacyLocaleCookieName = "vfantasy-locale";

export function isLocale(value: string | null | undefined): value is Locale {
  return supportedLocales.includes(value as Locale);
}
