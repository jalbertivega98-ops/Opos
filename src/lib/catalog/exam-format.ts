/**
 * Oposiciones cuyo proceso oficial incluye una prueba psicotécnica, comprobado en cada convocatoria
 * (docs/research): Mossos (aptituds), Auxiliar del Estado (30 preguntas psicotécnicas), Policía
 * Nacional (psicotécnicos), Guardia Civil (aptitudes intelectuales), Guardia Urbana de Barcelona (tests
 * aptitudinales, base 4.2), policías locales de Cataluña (Decreto 233/2002, art. 18.1.a) y Tropa y
 * Marinería (prueba de aptitudes, base 8.2 de la Resolución 452/38557/2025). Administrativo
 * del Estado, Auxilio Judicial, Tramitación Procesal, Prisiones de Cataluña (serveis penitenciaris),
 * Bombers de la Generalitat (evaluación psicológica de competencias, sin razonamiento), Ayudantes de
 * Instituciones Penitenciarias (base 6.3), Agentes de la Hacienda Pública (BOE-A-2026-26950, base 7: test
 * y supuestos prácticos) y Administrativo de la Seguridad Social (BOE-A-2026-27055, base 6.2.1: test y
 * supuesto práctico) NO tienen psicotécnico: su plan y su ficha no deben ofrecerlo.
 */
const WITH_PSYCHO = new Set([
  "mossos-esquadra",
  "auxiliar-administrativo-estado",
  "policia-nacional-basica",
  "guardia-civil-cabos-guardias",
  "guardia-urbana-barcelona",
  "policia-local",
  "tropa-marineria",
  "correos-personal-laboral",
]);

export const examHasPsycho = (slug: string | null | undefined) => !!slug && WITH_PSYCHO.has(slug);

/**
 * Oposiciones con simulacro de psicotécnicos propio y su pack de 10 intentos (ADR-035,
 * ADR-048). Mossos, Auxiliar del Estado y Guardia Civil con el formato oficial publicado;
 * Policía Nacional, Guardia Urbana y Policía Local con un formato orientativo (sus bases no
 * publican ni preguntas ni tiempo). Tropa y Marinería, con el formato orientativo de las academias
 * (105 en 7 bloques; ADR-096). En el resto el plan no pide simulacros de psicotécnicos.
 */
const WITH_PSYCHO_MOCK = new Set([
  "mossos-esquadra",
  "auxiliar-administrativo-estado",
  "guardia-civil-cabos-guardias",
  "policia-nacional-basica",
  "guardia-urbana-barcelona",
  "policia-local",
  "tropa-marineria",
  "correos-personal-laboral",
]);

export const examHasPsychoMock = (slug: string | null | undefined) =>
  !!slug && WITH_PSYCHO_MOCK.has(slug);
