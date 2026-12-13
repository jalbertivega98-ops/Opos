/** Preguntas ya respondidas: las anteriores a la actual y esta, si ya tiene corrección. */
export function answeredCount(index: number, hasResult: boolean) {
  return index + (hasResult ? 1 : 0);
}
