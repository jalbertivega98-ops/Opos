import { afterEach, describe, expect, it } from "vitest";
import {
  clearStoredFlags,
  examFlagCopy,
  examFlagsStorageKey,
  isFlagged,
  nextFlaggedIndex,
  normalizeFlags,
  readStoredFlags,
  resetExamFlagMemory,
  toggleFlag,
  writeStoredFlags,
} from "@/lib/learning/exam-flags";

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

const originalDescriptor = Object.getOwnPropertyDescriptor(globalThis, "sessionStorage");

function setSessionStorage(value: Storage | undefined) {
  if (value === undefined) {
    Reflect.deleteProperty(globalThis, "sessionStorage");
    return;
  }
  Object.defineProperty(globalThis, "sessionStorage", {
    configurable: true,
    writable: true,
    value,
  });
}

afterEach(() => {
  resetExamFlagMemory();
  if (originalDescriptor) {
    Object.defineProperty(globalThis, "sessionStorage", originalDescriptor);
  } else {
    Reflect.deleteProperty(globalThis, "sessionStorage");
  }
});

describe("normalizeFlags", () => {
  it("conserva índices enteros únicos dentro del total", () => {
    expect(normalizeFlags([2, 0, 2, 1], 4)).toEqual([0, 1, 2]);
  });

  it("descarta valores fuera de rango, no enteros o de otro tipo", () => {
    expect(normalizeFlags([-1, 0, 1.5, 4, "1", null, 3], 4)).toEqual([0, 3]);
  });

  it("devuelve vacío si el total no es válido o el valor no es una lista", () => {
    expect(normalizeFlags([0, 1], 0)).toEqual([]);
    expect(normalizeFlags([0], -2)).toEqual([]);
    expect(normalizeFlags("0,1", 3)).toEqual([]);
    expect(normalizeFlags(null, 3)).toEqual([]);
  });
});

describe("toggleFlag", () => {
  it("marca y desmarca una pregunta", () => {
    expect(toggleFlag([], 1, 4)).toEqual([1]);
    expect(toggleFlag([1], 1, 4)).toEqual([]);
    expect(toggleFlag([0, 2], 1, 4)).toEqual([0, 1, 2]);
  });

  it("ignora un índice fuera de rango y sanea la lista de entrada", () => {
    expect(toggleFlag([0, 9, 0], 8, 3)).toEqual([0]);
    expect(toggleFlag([1], -1, 3)).toEqual([1]);
  });

  it("isFlagged refleja el estado actual", () => {
    expect(isFlagged([0, 2], 2)).toBe(true);
    expect(isFlagged([0, 2], 1)).toBe(false);
  });
});

describe("nextFlaggedIndex", () => {
  it("salta a la siguiente marcada después del índice actual", () => {
    expect(nextFlaggedIndex([0, 2, 4], 0, 5)).toBe(2);
    expect(nextFlaggedIndex([0, 2, 4], 2, 5)).toBe(4);
  });

  it("cicla al inicio cuando no queda ninguna marcada más adelante", () => {
    expect(nextFlaggedIndex([0, 2, 4], 4, 5)).toBe(0);
    expect(nextFlaggedIndex([1], 3, 5)).toBe(1);
  });

  it("si solo está marcada la actual, vuelve a ella", () => {
    expect(nextFlaggedIndex([2], 2, 5)).toBe(2);
  });

  it("con currentIndex -1 devuelve la primera marcada", () => {
    expect(nextFlaggedIndex([3, 1], -1, 5)).toBe(1);
  });

  it("devuelve null si no hay marcas o el total no es válido", () => {
    expect(nextFlaggedIndex([], 0, 5)).toBeNull();
    expect(nextFlaggedIndex([0], 0, 0)).toBeNull();
    expect(nextFlaggedIndex([9], 0, 3)).toBeNull();
  });
});

describe("textos de las marcas", () => {
  it("usa las etiquetas en castellano", () => {
    const copy = examFlagCopy("es");
    expect(copy.flag).toBe("Marcar para revisar");
    expect(copy.flagged).toBe("Marcada para revisar");
    expect(copy.nextFlagged).toBe("Siguiente marcada");
    expect(copy.reviewFlagged).toBe("Revisar marcadas");
    expect(copy.flaggedCount(1)).toBe("1 pregunta marcada para revisar");
    expect(copy.flaggedCount(3)).toBe("3 preguntas marcadas para revisar");
    expect(copy.confirmFlagged(1)).toBe("Tienes 1 pregunta marcada para revisar.");
    expect(copy.confirmFlagged(2)).toBe("Tienes 2 preguntas marcadas para revisar.");
    expect(copy.navigatorFlagged).toBe(", marcada para revisar");
  });

  it("usa las etiquetas en catalán", () => {
    const copy = examFlagCopy("ca");
    expect(copy.flag).toBe("Marcar per revisar");
    expect(copy.flagged).toBe("Marcada per revisar");
    expect(copy.nextFlagged).toBe("Següent marcada");
    expect(copy.reviewFlagged).toBe("Revisar marcades");
    expect(copy.flaggedCount(1)).toBe("1 pregunta marcada per revisar");
    expect(copy.flaggedCount(2)).toBe("2 preguntes marcades per revisar");
    expect(copy.confirmFlagged(1)).toBe("Tens 1 pregunta marcada per revisar.");
    expect(copy.navigatorFlagged).toBe(", marcada per revisar");
  });

  it("cae a castellano si el idioma no es catalán", () => {
    expect(examFlagCopy("en").flag).toBe("Marcar para revisar");
  });
});

describe("sessionStorage por intento", () => {
  it("escribe, lee y limpia las marcas de un intento", () => {
    setSessionStorage(memoryStorage());
    writeStoredFlags("attempt-1", [2, 0, 9], 4);
    expect(readStoredFlags("attempt-1", 4)).toEqual([0, 2]);
    expect(sessionStorage.getItem(examFlagsStorageKey("attempt-1"))).toBe("[0,2]");
    expect(readStoredFlags("attempt-2", 4)).toEqual([]);
    clearStoredFlags("attempt-1");
    expect(readStoredFlags("attempt-1", 4)).toEqual([]);
  });

  it("sanea un JSON corrupto o con índices inválidos", () => {
    setSessionStorage(
      memoryStorage({
        [examFlagsStorageKey("bad")]: "{no json",
        [examFlagsStorageKey("mixed")]: JSON.stringify([0, 8, "1", 1]),
      }),
    );
    expect(readStoredFlags("bad", 3)).toEqual([]);
    expect(readStoredFlags("mixed", 3)).toEqual([0, 1]);
  });

  it("no falla en SSR ni si sessionStorage lanza", () => {
    setSessionStorage(undefined);
    expect(readStoredFlags("ssr", 3)).toEqual([]);
    writeStoredFlags("ssr", [0], 3);
    expect(readStoredFlags("ssr", 3)).toEqual([0]);
    clearStoredFlags("ssr");
    expect(readStoredFlags("ssr", 3)).toEqual([]);

    setSessionStorage(throwingStorage());
    expect(readStoredFlags("priv", 3)).toEqual([]);
    expect(() => writeStoredFlags("priv", [1], 3)).not.toThrow();
    expect(readStoredFlags("priv", 3)).toEqual([1]);
    expect(() => clearStoredFlags("priv")).not.toThrow();
    expect(readStoredFlags("priv", 3)).toEqual([]);
  });

  it("ignora un identificador vacío", () => {
    setSessionStorage(memoryStorage());
    writeStoredFlags("", [0], 2);
    expect(readStoredFlags("", 2)).toEqual([]);
    expect(sessionStorage.length).toBe(0);
  });
});
