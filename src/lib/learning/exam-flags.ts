/**
 * Marcas de «revisar» durante un simulacro. Módulo puro: no toca el DOM
 * salvo el acceso defensivo a `sessionStorage`.
 */

export type ExamFlagCopy = {
  flag: string;
  flagged: string;
  flaggedCount: (count: number) => string;
  nextFlagged: string;
  reviewFlagged: string;
  confirmFlagged: (count: number) => string;
  navigatorFlagged: string;
};

const COPY: Record<"es" | "ca", ExamFlagCopy> = {
  es: {
    flag: "Marcar para revisar",
    flagged: "Marcada para revisar",
    flaggedCount: (count) =>
      count === 1 ? "1 pregunta marcada para revisar" : `${count} preguntas marcadas para revisar`,
    nextFlagged: "Siguiente marcada",
    reviewFlagged: "Revisar marcadas",
    confirmFlagged: (count) =>
      count === 1
        ? "Tienes 1 pregunta marcada para revisar."
        : `Tienes ${count} preguntas marcadas para revisar.`,
    navigatorFlagged: ", marcada para revisar",
  },
  ca: {
    flag: "Marcar per revisar",
    flagged: "Marcada per revisar",
    flaggedCount: (count) =>
      count === 1 ? "1 pregunta marcada per revisar" : `${count} preguntes marcades per revisar`,
    nextFlagged: "Següent marcada",
    reviewFlagged: "Revisar marcades",
    confirmFlagged: (count) =>
      count === 1
        ? "Tens 1 pregunta marcada per revisar."
        : `Tens ${count} preguntes marcades per revisar.`,
    navigatorFlagged: ", marcada per revisar",
  },
};

const STORAGE_PREFIX = "opos.exam-flags.";
const memoryFlags = new Map<string, number[]>();
const listeners = new Set<() => void>();

function emitExamFlags() {
  for (const listener of listeners) listener();
}

/** Suscripción para `useSyncExternalStore` en los reproductores. */
export function subscribeExamFlags(onStoreChange: () => void): () => void {
  listeners.add(onStoreChange);
  return () => {
    listeners.delete(onStoreChange);
  };
}

/** Vacía la copia en memoria. Solo para pruebas unitarias. */
export function resetExamFlagMemory(): void {
  memoryFlags.clear();
}

export function examFlagCopy(locale: string): ExamFlagCopy {
  return locale === "ca" ? COPY.ca : COPY.es;
}

export function examFlagsStorageKey(attemptId: string): string {
  return `${STORAGE_PREFIX}${attemptId}`;
}

/** Índices enteros únicos en `0 .. total - 1`, ordenados. */
export function normalizeFlags(value: unknown, total: number): number[] {
  if (!Number.isInteger(total) || total <= 0) return [];
  if (!Array.isArray(value)) return [];
  const seen = new Set<number>();
  for (const item of value) {
    if (typeof item !== "number" || !Number.isInteger(item)) continue;
    if (item < 0 || item >= total) continue;
    seen.add(item);
  }
  return [...seen].sort((a, b) => a - b);
}

export function isFlagged(flags: readonly number[], index: number): boolean {
  return flags.includes(index);
}

export function toggleFlag(flags: readonly number[], index: number, total: number): number[] {
  const current = normalizeFlags(flags, total);
  if (!Number.isInteger(index) || index < 0 || index >= total) return current;
  if (current.includes(index)) return current.filter((item) => item !== index);
  return normalizeFlags([...current, index], total);
}

/**
 * Siguiente índice marcado después de `currentIndex`, ciclando al inicio.
 * `currentIndex` `-1` devuelve la primera marcada. `null` si no hay ninguna.
 */
export function nextFlaggedIndex(
  flags: readonly number[],
  currentIndex: number,
  total: number,
): number | null {
  if (!Number.isInteger(total) || total <= 0) return null;
  const marked = new Set(normalizeFlags(flags, total));
  if (marked.size === 0) return null;
  const start = Number.isInteger(currentIndex) ? currentIndex : -1;
  for (let step = 1; step <= total; step += 1) {
    const index = (((start + step) % total) + total) % total;
    if (marked.has(index)) return index;
  }
  return null;
}

function sessionStore(): Storage | null {
  try {
    if (typeof sessionStorage === "undefined") return null;
    return sessionStorage;
  } catch {
    return null;
  }
}

export function readStoredFlags(attemptId: string, total: number): number[] {
  if (!attemptId) return [];
  if (memoryFlags.has(attemptId)) {
    return normalizeFlags(memoryFlags.get(attemptId), total);
  }
  const store = sessionStore();
  if (!store) return [];
  try {
    const raw = store.getItem(examFlagsStorageKey(attemptId));
    if (raw === null) return [];
    const flags = normalizeFlags(JSON.parse(raw) as unknown, total);
    memoryFlags.set(attemptId, flags);
    return flags;
  } catch {
    return [];
  }
}

export function writeStoredFlags(attemptId: string, flags: readonly number[], total: number): void {
  if (!attemptId) return;
  const next = normalizeFlags(flags, total);
  memoryFlags.set(attemptId, next);
  const store = sessionStore();
  if (store) {
    try {
      store.setItem(examFlagsStorageKey(attemptId), JSON.stringify(next));
    } catch {
      // Navegación privada o cuota llena: las marcas siguen en memoria.
    }
  }
  emitExamFlags();
}

export function clearStoredFlags(attemptId: string): void {
  if (!attemptId) return;
  memoryFlags.delete(attemptId);
  const store = sessionStore();
  if (store) {
    try {
      store.removeItem(examFlagsStorageKey(attemptId));
    } catch {
      // Igual que al escribir: no bloquear la entrega.
    }
  }
  emitExamFlags();
}
