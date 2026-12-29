/**
 * Progreso local de un simulacro en curso: pregunta actual, marcas y
 * respuestas de respaldo. Módulo puro salvo el acceso defensivo a
 * `localStorage`. Las respuestas oficiales siguen en el servidor.
 */

import { normalizeFlags } from "@/lib/learning/exam-flags";

export const EXAM_PROGRESS_VERSION = 1;
export const EXAM_PROGRESS_TTL_MS = 24 * 60 * 60 * 1000;

const STORAGE_PREFIX = "opos.exam-progress.v1.";

export type ExamProgressCopy = {
  title: string;
  body: string;
  continue: string;
  restart: string;
  restartHint: string;
};

const COPY: Record<"es" | "ca", ExamProgressCopy> = {
  es: {
    title: "Simulacro a medias",
    body: "Puedes seguir en la pregunta donde lo dejaste, con las marcas para revisar. El tiempo sigue corriendo.",
    continue: "Continuar donde lo dejaste",
    restart: "Empezar de nuevo",
    restartHint:
      "Vuelves a la primera pregunta y se quitan las marcas. Las respuestas ya guardadas se mantienen.",
  },
  ca: {
    title: "Simulacre a mitges",
    body: "Pots seguir a la pregunta on ho vas deixar, amb les marques per revisar. El temps continua corrent.",
    continue: "Continuar on ho vas deixar",
    restart: "Tornar a començar",
    restartHint:
      "Tornes a la primera pregunta i es treuen les marques. Les respostes ja desades es mantenen.",
  },
};

export type ExamProgressItem = {
  stem?: string;
  options: readonly string[];
};

export type ExamProgressSnapshot = {
  v: typeof EXAM_PROGRESS_VERSION;
  attemptId: string;
  itemCount: number;
  fingerprint: string;
  index: number;
  flags: number[];
  choices: (number | null)[];
  savedAt: number;
};

export type ExamProgressExpectation = {
  attemptId: string;
  itemCount: number;
  fingerprint: string;
  now?: number;
};

const memoryProgress = new Map<string, ExamProgressSnapshot>();
/** Primera lectura de cada intento en esta carga: el autoguardado posterior no debe reabrir el aviso. */
const bootOffers = new Map<string, string>();

export function examProgressCopy(locale: string): ExamProgressCopy {
  return locale === "ca" ? COPY.ca : COPY.es;
}

export function examProgressStorageKey(attemptId: string): string {
  return `${STORAGE_PREFIX}${attemptId}`;
}

/** Huella estable de las preguntas mostradas, sin depender del orden de claves JSON. */
export function fingerprintExamItems(items: readonly ExamProgressItem[]): string {
  return `${items.length}|${items
    .map((item) => `${item.stem ?? ""}#${item.options.join("\u001f")}`)
    .join("\u001e")}`;
}

export function normalizeChoices(value: unknown, total: number): (number | null)[] | null {
  if (!Number.isInteger(total) || total <= 0) return null;
  if (!Array.isArray(value) || value.length !== total) return null;
  const next: (number | null)[] = [];
  for (const item of value) {
    if (item === null) {
      next.push(null);
      continue;
    }
    if (typeof item !== "number" || !Number.isInteger(item) || item < 0 || item > 5) return null;
    next.push(item);
  }
  return next;
}

export function normalizeIndex(value: unknown, total: number): number | null {
  if (!Number.isInteger(total) || total <= 0) return null;
  if (typeof value !== "number" || !Number.isInteger(value)) return null;
  if (value < 0 || value >= total) return null;
  return value;
}

export function isMeaningfulProgress(
  snapshot: Pick<ExamProgressSnapshot, "index" | "flags" | "choices">,
): boolean {
  // Las respuestas ya vuelven del servidor: el aviso solo aporta si hay
  // otra pregunta o marcas para revisar.
  if (snapshot.index > 0) return true;
  return snapshot.flags.length > 0;
}

/**
 * Interpreta un valor ya parseado. `null` si el esquema, el intento, las
 * preguntas o la caducidad no coinciden.
 */
export function parseExamProgress(
  value: unknown,
  expected: ExamProgressExpectation,
): ExamProgressSnapshot | null {
  if (!expected.attemptId || !Number.isInteger(expected.itemCount) || expected.itemCount <= 0) {
    return null;
  }
  if (!value || typeof value !== "object") return null;
  const raw = value as Record<string, unknown>;
  if (raw.v !== EXAM_PROGRESS_VERSION) return null;
  if (raw.attemptId !== expected.attemptId) return null;
  if (raw.itemCount !== expected.itemCount) return null;
  if (raw.fingerprint !== expected.fingerprint) return null;
  const index = normalizeIndex(raw.index, expected.itemCount);
  if (index === null) return null;
  const choices = normalizeChoices(raw.choices, expected.itemCount);
  if (!choices) return null;
  if (typeof raw.savedAt !== "number" || !Number.isFinite(raw.savedAt)) return null;
  const now = expected.now ?? Date.now();
  if (raw.savedAt > now + 60_000) return null;
  if (now - raw.savedAt > EXAM_PROGRESS_TTL_MS) return null;
  return {
    v: EXAM_PROGRESS_VERSION,
    attemptId: expected.attemptId,
    itemCount: expected.itemCount,
    fingerprint: expected.fingerprint,
    index,
    flags: normalizeFlags(raw.flags, expected.itemCount),
    choices,
    savedAt: raw.savedAt,
  };
}

export function parseExamProgressJson(
  raw: string,
  expected: ExamProgressExpectation,
): ExamProgressSnapshot | null {
  try {
    return parseExamProgress(JSON.parse(raw) as unknown, expected);
  } catch {
    return null;
  }
}

/** Completa huecos del servidor con el respaldo local; no pisa una respuesta ya guardada. */
export function mergeChoices(
  server: readonly (number | null)[],
  local: readonly (number | null)[],
): (number | null)[] {
  return server.map((choice, i) => (choice !== null ? choice : (local[i] ?? null)));
}

function localStore(): Storage | null {
  try {
    if (typeof localStorage === "undefined") return null;
    return localStorage;
  } catch {
    return null;
  }
}

/** Vacía la copia en memoria. Solo para pruebas unitarias. */
export function resetExamProgressMemory(): void {
  memoryProgress.clear();
  bootOffers.clear();
}

/**
 * Guardado que había al abrir el intento. Las escrituras posteriores de la
 * misma visita no cambian este valor, para no volver a preguntar.
 */
export function readBootExamProgress(
  expected: ExamProgressExpectation,
): ExamProgressSnapshot | null {
  if (!expected.attemptId) return null;
  const key = `${expected.attemptId}\0${expected.fingerprint}\0${expected.itemCount}`;
  if (!bootOffers.has(key)) {
    const saved = readExamProgress(expected);
    bootOffers.set(key, saved && isMeaningfulProgress(saved) ? JSON.stringify(saved) : "");
  }
  const raw = bootOffers.get(key) ?? "";
  if (!raw) return null;
  return parseExamProgressJson(raw, expected);
}

export function readExamProgress(expected: ExamProgressExpectation): ExamProgressSnapshot | null {
  if (!expected.attemptId) return null;
  const cached = memoryProgress.get(expected.attemptId);
  if (cached) {
    const parsed = parseExamProgress(cached, expected);
    if (parsed) return parsed;
    memoryProgress.delete(expected.attemptId);
  }
  const store = localStore();
  if (!store) return null;
  try {
    const raw = store.getItem(examProgressStorageKey(expected.attemptId));
    if (raw === null) return null;
    const parsed = parseExamProgressJson(raw, expected);
    if (!parsed) {
      store.removeItem(examProgressStorageKey(expected.attemptId));
      return null;
    }
    memoryProgress.set(expected.attemptId, parsed);
    return parsed;
  } catch {
    return null;
  }
}

export function writeExamProgress(
  snapshot: Omit<ExamProgressSnapshot, "v" | "savedAt"> & { savedAt?: number },
): void {
  if (!snapshot.attemptId) return;
  const next: ExamProgressSnapshot = {
    v: EXAM_PROGRESS_VERSION,
    attemptId: snapshot.attemptId,
    itemCount: snapshot.itemCount,
    fingerprint: snapshot.fingerprint,
    index: snapshot.index,
    flags: normalizeFlags(snapshot.flags, snapshot.itemCount),
    choices: snapshot.choices,
    savedAt: snapshot.savedAt ?? Date.now(),
  };
  const parsed = parseExamProgress(next, {
    attemptId: next.attemptId,
    itemCount: next.itemCount,
    fingerprint: next.fingerprint,
    now: next.savedAt,
  });
  if (!parsed) return;
  memoryProgress.set(parsed.attemptId, parsed);
  const store = localStore();
  if (!store) return;
  try {
    store.setItem(examProgressStorageKey(parsed.attemptId), JSON.stringify(parsed));
  } catch {
    // Navegación privada o cuota llena: el progreso sigue en memoria.
  }
}

export function clearExamProgress(attemptId: string): void {
  if (!attemptId) return;
  memoryProgress.delete(attemptId);
  const store = localStore();
  if (!store) return;
  try {
    store.removeItem(examProgressStorageKey(attemptId));
  } catch {
    // Igual que al escribir: no bloquear la entrega.
  }
}
