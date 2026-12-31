/**
 * ¿Ha terminado el alumno lo que le damos gratis de su oposición? (ADR-139)
 * Sirve para ofrecerle el Premium justo cuando se le acaba lo gratis, con lo que
 * ganaría. Lógica pura: las consultas viven en free-status-queries.ts.
 */

export type FreeTopicProgress = { slug: string; published: number; answered: number };

export type FreeStatus = {
  /** Ya tiene abiertos temas de pago (Premium o pack): no se le ofrece nada. */
  premium: boolean;
  /** Temas gratis con todas sus preguntas vistas, de cuántos. */
  topicsDone: number;
  topicsTotal: number;
  doneTopics: string[];
  /** Simulacro gratis: null si la oposición no tiene simulacros. */
  mockUsed: boolean | null;
  /** Muestra gratis de psicotécnicos: null si la oposición no los tiene o son ilimitados. */
  psycho: { left: number; total: number } | null;
  /** Todo lo gratis hecho (temas, simulacro y psicotécnicos que tenga la oposición). */
  allDone: boolean;
};

/**
 * Un tema gratis está «terminado» cuando ha respondido tantas preguntas como tiene
 * publicadas: el test de tema saca primero las no vistas (practice_start_topic), así
 * que a partir de ahí solo repite.
 */
export function topicDone(t: FreeTopicProgress) {
  return t.published > 0 && t.answered >= t.published;
}

export function summarizeFree(input: {
  freeTopics: string[];
  openTopics: string[];
  progress: FreeTopicProgress[];
  /** ¿Tiene la oposición simulacros? ¿Le queda el gratis? */
  hasMocks: boolean;
  trialLeft: boolean;
  psycho: { left: number; total: number } | null;
  /** Premium o pack completo (psicotécnicos y simulacros sin límite). */
  unlimited?: boolean;
}): FreeStatus {
  const premium = !!input.unlimited || input.openTopics.some((s) => !input.freeTopics.includes(s));
  const bySlug = new Map(input.progress.map((p) => [p.slug, p]));
  const free = input.freeTopics.filter((s) => (bySlug.get(s)?.published ?? 0) > 0);
  const doneTopics = free.filter((s) => topicDone(bySlug.get(s)!));
  const mockUsed = input.hasMocks ? !input.trialLeft : null;
  const topicsOk = free.length === 0 || doneTopics.length === free.length;
  const somethingFree = free.length > 0 || input.hasMocks || input.psycho !== null;
  return {
    premium,
    topicsDone: doneTopics.length,
    topicsTotal: free.length,
    doneTopics,
    mockUsed,
    psycho: input.psycho,
    allDone: somethingFree && topicsOk && mockUsed !== false && (input.psycho?.left ?? 0) === 0,
  };
}

/** Momento en que se le ofrece el Premium. */
export type NudgeReason = "topic" | "mock" | "psycho" | "all";

/**
 * En el panel solo se ofrece cuando ya no le queda tema gratis por terminar (o, en
 * oposiciones sin temario como Tropa, cuando ha gastado todo lo gratis).
 */
export function panelNudge(s: FreeStatus): NudgeReason | null {
  if (s.premium) return null;
  if (s.allDone) return "all";
  if (s.topicsTotal > 0 && s.topicsDone === s.topicsTotal) return "topic";
  return null;
}
