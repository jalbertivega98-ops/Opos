import { afterEach, describe, expect, it } from "vitest";
import {
  EXAM_PROGRESS_TTL_MS,
  EXAM_PROGRESS_VERSION,
  clearExamProgress,
  examProgressCopy,
  examProgressStorageKey,
  fingerprintExamItems,
  isMeaningfulProgress,
  mergeChoices,
  parseExamProgress,
  parseExamProgressJson,
  readBootExamProgress,
  readExamProgress,
  resetExamProgressMemory,
  writeExamProgress,
} from "@/lib/learning/exam-progress";

function memoryStorage(initial: Record<string, string> = {}): Storage {
  const map = new Map(Object.entries(initial));
  return {
    get length() {
      return map.size;
    },
    clear() {
      map.clear();
    },
    getItem(key) {
      return map.has(key) ? map.get(key)! : null;
    },
    key(index) {
      return [...map.keys()][index] ?? null;
    },
    removeItem(key) {
      map.delete(key);
    },
    setItem(key, value) {
      map.set(key, String(value));
    },
  };
}

function throwingStorage(): Storage {
  const fail = () => {
    throw new Error("private");
  };
  return {
    get length() {
      return fail();
    },
    clear: fail,
    getItem: fail,
    key: fail,
    removeItem: fail,
    setItem: fail,
  };
}

const originalDescriptor = Object.getOwnPropertyDescriptor(globalThis, "localStorage");

function setLocalStorage(value: Storage | undefined) {
  if (value === undefined) {
    Reflect.deleteProperty(globalThis, "localStorage");
    return;
  }
  Object.defineProperty(globalThis, "localStorage", {
    configurable: true,
    writable: true,
    value,
  });
}

const ITEMS = [
  { stem: "Uno", options: ["A", "B"] },
  { stem: "Dos", options: ["C", "D"] },
  { stem: "Tres", options: ["E", "F"] },
];
const FINGERPRINT = fingerprintExamItems(ITEMS);
const NOW = 1_800_000_000_000;

function expected(now = NOW) {
  return { attemptId: "attempt-1", itemCount: 3, fingerprint: FINGERPRINT, now };
}

function snapshot(overrides: Record<string, unknown> = {}) {
  return {
    v: EXAM_PROGRESS_VERSION,
    attemptId: "attempt-1",
    itemCount: 3,
    fingerprint: FINGERPRINT,
    index: 2,
    flags: [0, 2],
    choices: [1, null, 0],
    savedAt: NOW,
    ...overrides,
  };
}

afterEach(() => {
  resetExamProgressMemory();
  if (originalDescriptor) {
    Object.defineProperty(globalThis, "localStorage", originalDescriptor);
  } else {
    Reflect.deleteProperty(globalThis, "localStorage");
  }
});

describe("fingerprintExamItems", () => {
  it("cambia si cambia el enunciado o las opciones", () => {
    expect(fingerprintExamItems(ITEMS)).toBe(FINGERPRINT);
    expect(
      fingerprintExamItems([{ stem: "Otro", options: ["A", "B"] }, ...ITEMS.slice(1)]),
    ).not.toBe(FINGERPRINT);
  });
});

describe("parseExamProgress", () => {
  it("acepta un guardado válido", () => {
    expect(parseExamProgress(snapshot(), expected())).toEqual(snapshot());
  });

  it("descarta versión, intento, preguntas o caducidad distintos", () => {
    expect(parseExamProgress(snapshot({ v: 2 }), expected())).toBeNull();
    expect(parseExamProgress(snapshot({ attemptId: "otro" }), expected())).toBeNull();
    expect(parseExamProgress(snapshot({ itemCount: 2 }), expected())).toBeNull();
    expect(parseExamProgress(snapshot({ fingerprint: "otra" }), expected())).toBeNull();
    expect(
      parseExamProgress(snapshot({ savedAt: NOW - EXAM_PROGRESS_TTL_MS - 1 }), expected()),
    ).toBeNull();
  });

  it("sanea marcas y rechaza índice o respuestas inválidos", () => {
    expect(parseExamProgress(snapshot({ flags: [2, 9, 0, 0] }), expected())?.flags).toEqual([0, 2]);
    expect(parseExamProgress(snapshot({ index: 9 }), expected())).toBeNull();
    expect(parseExamProgress(snapshot({ choices: [1, null] }), expected())).toBeNull();
    expect(parseExamProgress(snapshot({ choices: [1, "x", 0] }), expected())).toBeNull();
  });
});

describe("parseExamProgressJson", () => {
  it("descarta JSON corrupto en silencio", () => {
    expect(parseExamProgressJson("{no json", expected())).toBeNull();
  });
});

describe("mergeChoices e isMeaningfulProgress", () => {
  it("no pisa una respuesta del servidor y rellena huecos locales", () => {
    expect(mergeChoices([1, null, 0], [0, 2, 1])).toEqual([1, 2, 0]);
  });

  it("solo ofrece reanudar si hay otra pregunta o marcas", () => {
    expect(isMeaningfulProgress({ index: 0, flags: [], choices: [null, null] })).toBe(false);
    expect(isMeaningfulProgress({ index: 0, flags: [], choices: [1, null] })).toBe(false);
    expect(isMeaningfulProgress({ index: 1, flags: [], choices: [null, null] })).toBe(true);
    expect(isMeaningfulProgress({ index: 0, flags: [0], choices: [null, null] })).toBe(true);
  });
});

describe("textos", () => {
  it("están en castellano y catalán", () => {
    expect(examProgressCopy("es").continue).toBe("Continuar donde lo dejaste");
    expect(examProgressCopy("ca").continue).toBe("Continuar on ho vas deixar");
    expect(examProgressCopy("en").restart).toBe("Empezar de nuevo");
  });
});

describe("localStorage por intento", () => {
  it("escribe, lee y borra el progreso", () => {
    setLocalStorage(memoryStorage());
    writeExamProgress({
      attemptId: "attempt-1",
      itemCount: 3,
      fingerprint: FINGERPRINT,
      index: 2,
      flags: [2, 0],
      choices: [1, null, 0],
      savedAt: Date.now(),
    });
    const read = readExamProgress({
      attemptId: "attempt-1",
      itemCount: 3,
      fingerprint: FINGERPRINT,
    });
    expect(read?.index).toBe(2);
    expect(read?.flags).toEqual([0, 2]);
    expect(localStorage.getItem(examProgressStorageKey("attempt-1"))).toContain('"index":2');
    expect(
      readExamProgress({ attemptId: "attempt-2", itemCount: 3, fingerprint: FINGERPRINT }),
    ).toBeNull();
    clearExamProgress("attempt-1");
    expect(
      readExamProgress({ attemptId: "attempt-1", itemCount: 3, fingerprint: FINGERPRINT }),
    ).toBeNull();
  });

  it("congela el aviso de al abrir aunque luego se autoguarda", () => {
    setLocalStorage(memoryStorage());
    writeExamProgress({
      attemptId: "attempt-1",
      itemCount: 3,
      fingerprint: FINGERPRINT,
      index: 2,
      flags: [1],
      choices: [1, null, 0],
      savedAt: Date.now(),
    });
    const boot = { attemptId: "attempt-1", itemCount: 3, fingerprint: FINGERPRINT };
    expect(readBootExamProgress(boot)?.index).toBe(2);
    writeExamProgress({
      attemptId: "attempt-1",
      itemCount: 3,
      fingerprint: FINGERPRINT,
      index: 0,
      flags: [],
      choices: [null, null, null],
    });
    expect(readBootExamProgress(boot)?.index).toBe(2);
    expect(readExamProgress(boot)?.index).toBe(0);
  });

  it("borra un JSON corrupto o unas preguntas que ya no coinciden", () => {
    const store = memoryStorage({
      [examProgressStorageKey("bad")]: "{no json",
      [examProgressStorageKey("mismatch")]: JSON.stringify(
        snapshot({ attemptId: "mismatch", fingerprint: "vieja" }),
      ),
    });
    setLocalStorage(store);
    expect(
      readExamProgress({ attemptId: "bad", itemCount: 3, fingerprint: FINGERPRINT }),
    ).toBeNull();
    expect(store.getItem(examProgressStorageKey("bad"))).toBeNull();
    expect(
      readExamProgress({ attemptId: "mismatch", itemCount: 3, fingerprint: FINGERPRINT }),
    ).toBeNull();
    expect(store.getItem(examProgressStorageKey("mismatch"))).toBeNull();
  });

  it("no falla en SSR ni si localStorage lanza", () => {
    setLocalStorage(undefined);
    expect(
      readExamProgress({ attemptId: "ssr", itemCount: 3, fingerprint: FINGERPRINT }),
    ).toBeNull();
    writeExamProgress({
      attemptId: "ssr",
      itemCount: 3,
      fingerprint: FINGERPRINT,
      index: 1,
      flags: [0],
      choices: [1, null, null],
    });
    expect(
      readExamProgress({ attemptId: "ssr", itemCount: 3, fingerprint: FINGERPRINT })?.index,
    ).toBe(1);

    setLocalStorage(throwingStorage());
    resetExamProgressMemory();
    expect(
      readExamProgress({ attemptId: "priv", itemCount: 3, fingerprint: FINGERPRINT }),
    ).toBeNull();
    expect(() =>
      writeExamProgress({
        attemptId: "priv",
        itemCount: 3,
        fingerprint: FINGERPRINT,
        index: 0,
        flags: [],
        choices: [null, null, null],
      }),
    ).not.toThrow();
    expect(() => clearExamProgress("priv")).not.toThrow();
  });
});
