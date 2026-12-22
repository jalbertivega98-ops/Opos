import { describe, expect, it } from "vitest";
import {
  questionShortcutFromEvent,
  type QuestionShortcutEvent,
  type QuestionShortcutTarget,
} from "@/lib/learning/keyboard-shortcuts";

function event(key: string, extra: Partial<QuestionShortcutEvent> = {}): QuestionShortcutEvent {
  return {
    key,
    defaultPrevented: false,
    isComposing: false,
    ctrlKey: false,
    metaKey: false,
    altKey: false,
    target: { tagName: "BODY" },
    ...extra,
  };
}

function target(
  tagName: string,
  extra: Partial<QuestionShortcutTarget> = {},
): QuestionShortcutTarget {
  return { tagName, ...extra };
}

describe("selección por número y letra", () => {
  it.each([
    ["1", 0],
    ["2", 1],
    ["3", 2],
    ["4", 3],
    ["5", 4],
    ["6", 5],
  ] as const)("la tecla %s elige el índice %s", (key, index) => {
    expect(questionShortcutFromEvent(event(key), 6)).toEqual({ type: "select", index });
  });

  it.each([
    ["a", 0],
    ["b", 1],
    ["c", 2],
    ["d", 3],
    ["e", 4],
    ["f", 5],
    ["A", 0],
    ["B", 1],
    ["C", 2],
    ["D", 3],
    ["E", 4],
    ["F", 5],
  ] as const)("la letra %s elige el índice %s", (key, index) => {
    expect(questionShortcutFromEvent(event(key), 6)).toEqual({ type: "select", index });
  });
});

describe("límites de optionCount", () => {
  it("acepta solo índices dentro de 0 .. optionCount - 1", () => {
    expect(questionShortcutFromEvent(event("1"), 4)).toEqual({ type: "select", index: 0 });
    expect(questionShortcutFromEvent(event("4"), 4)).toEqual({ type: "select", index: 3 });
    expect(questionShortcutFromEvent(event("d"), 4)).toEqual({ type: "select", index: 3 });
    expect(questionShortcutFromEvent(event("D"), 4)).toEqual({ type: "select", index: 3 });
  });

  it("ignora números y letras fuera del recuento de opciones", () => {
    expect(questionShortcutFromEvent(event("5"), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("6"), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("e"), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("F"), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("3"), 2)).toBeNull();
    expect(questionShortcutFromEvent(event("c"), 2)).toBeNull();
  });

  it("con optionCount 0 no elige ninguna opción", () => {
    expect(questionShortcutFromEvent(event("1"), 0)).toBeNull();
    expect(questionShortcutFromEvent(event("a"), 0)).toBeNull();
  });

  it("ignora teclas que no son 1-6 ni a-f", () => {
    expect(questionShortcutFromEvent(event("0"), 6)).toBeNull();
    expect(questionShortcutFromEvent(event("7"), 6)).toBeNull();
    expect(questionShortcutFromEvent(event("g"), 6)).toBeNull();
    expect(questionShortcutFromEvent(event("G"), 6)).toBeNull();
  });

  it("la tecla m no elige opción aunque haya 6 respuestas", () => {
    expect(questionShortcutFromEvent(event("m"), 6)).toEqual({ type: "flag" });
    expect(questionShortcutFromEvent(event("M"), 6)).toEqual({ type: "flag" });
  });
});

describe("modificadores y estado del evento", () => {
  it.each(["ctrlKey", "metaKey", "altKey"] as const)(
    "ignora el evento si %s está activo",
    (mod) => {
      expect(questionShortcutFromEvent(event("1", { [mod]: true }), 4)).toBeNull();
      expect(questionShortcutFromEvent(event("a", { [mod]: true }), 4)).toBeNull();
      expect(questionShortcutFromEvent(event("ArrowRight", { [mod]: true }), 4)).toBeNull();
      expect(questionShortcutFromEvent(event("Enter", { [mod]: true }), 4)).toBeNull();
      expect(questionShortcutFromEvent(event("Backspace", { [mod]: true }), 4)).toBeNull();
      expect(questionShortcutFromEvent(event("m", { [mod]: true }), 4)).toBeNull();
    },
  );

  it("ignora el evento si defaultPrevented", () => {
    expect(questionShortcutFromEvent(event("2", { defaultPrevented: true }), 4)).toBeNull();
  });

  it("ignora el evento si isComposing", () => {
    expect(questionShortcutFromEvent(event("b", { isComposing: true }), 4)).toBeNull();
  });
});

describe("elementos editables", () => {
  it.each(["INPUT", "TEXTAREA", "SELECT"] as const)("ignora el foco en %s", (tagName) => {
    const focused = target(tagName);
    expect(questionShortcutFromEvent(event("1", { target: focused }), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("ArrowLeft", { target: focused }), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("Enter", { target: focused }), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("Delete", { target: focused }), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("m", { target: focused }), 4)).toBeNull();
  });

  it("ignora un elemento contentEditable", () => {
    const focused = target("DIV", { isContentEditable: true });
    expect(questionShortcutFromEvent(event("c", { target: focused }), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("ArrowRight", { target: focused }), 4)).toBeNull();
  });

  it("ignora un descendiente de un campo editable", () => {
    const focused = target("SPAN", { parentElement: target("TEXTAREA") });
    expect(questionShortcutFromEvent(event("1", { target: focused }), 4)).toBeNull();
  });
});

describe("navegación y dejar en blanco", () => {
  it("ArrowRight pide la pregunta siguiente", () => {
    expect(questionShortcutFromEvent(event("ArrowRight"), 4)).toEqual({ type: "next" });
  });

  it("ArrowLeft pide la pregunta anterior", () => {
    expect(questionShortcutFromEvent(event("ArrowLeft"), 4)).toEqual({ type: "prev" });
  });

  it("Backspace y Delete piden dejar en blanco", () => {
    expect(questionShortcutFromEvent(event("Backspace"), 4)).toEqual({ type: "blank" });
    expect(questionShortcutFromEvent(event("Delete"), 4)).toEqual({ type: "blank" });
  });
});

describe("marcar para revisar", () => {
  it("m y M piden marcar la pregunta actual", () => {
    expect(questionShortcutFromEvent(event("m"), 4)).toEqual({ type: "flag" });
    expect(questionShortcutFromEvent(event("M"), 4)).toEqual({ type: "flag" });
  });

  it("ignora m si defaultPrevented o isComposing", () => {
    expect(questionShortcutFromEvent(event("m", { defaultPrevented: true }), 4)).toBeNull();
    expect(questionShortcutFromEvent(event("M", { isComposing: true }), 4)).toBeNull();
  });

  it("un BUTTON sigue pudiendo marcar con m, porque no es Enter", () => {
    expect(questionShortcutFromEvent(event("m", { target: target("BUTTON") }), 4)).toEqual({
      type: "flag",
    });
  });
});

describe("Enter y doble disparo", () => {
  it("Enter avanza cuando el foco no está en un botón ni en un enlace", () => {
    expect(questionShortcutFromEvent(event("Enter"), 4)).toEqual({ type: "advance" });
    expect(questionShortcutFromEvent(event("Enter", { target: target("DIV") }), 4)).toEqual({
      type: "advance",
    });
    expect(questionShortcutFromEvent(event("Enter", { target: target("H2") }), 4)).toEqual({
      type: "advance",
    });
  });

  it("Enter no dispara la acción si el foco está en un BUTTON", () => {
    expect(questionShortcutFromEvent(event("Enter", { target: target("BUTTON") }), 4)).toBeNull();
  });

  it("Enter no dispara la acción si el foco está en un A", () => {
    expect(questionShortcutFromEvent(event("Enter", { target: target("A") }), 4)).toBeNull();
  });

  it("Enter no dispara si el foco está dentro de un botón o un enlace", () => {
    expect(
      questionShortcutFromEvent(
        event("Enter", { target: target("SPAN", { parentElement: target("BUTTON") }) }),
        4,
      ),
    ).toBeNull();
    expect(
      questionShortcutFromEvent(
        event("Enter", { target: target("SPAN", { parentElement: target("A") }) }),
        4,
      ),
    ).toBeNull();
  });

  it("un BUTTON sigue pudiendo elegir opción con 1-N, porque no es Enter", () => {
    expect(questionShortcutFromEvent(event("2", { target: target("BUTTON") }), 4)).toEqual({
      type: "select",
      index: 1,
    });
  });
});
