/**
 * Traduce un evento de teclado a una acción de estudio en los reproductores
 * de test. Módulo puro: no toca el DOM ni llama a preventDefault.
 */

export type QuestionShortcutAction =
  | { type: "select"; index: number }
  | { type: "next" }
  | { type: "prev" }
  | { type: "advance" }
  | { type: "blank" }
  | { type: "flag" };

export type QuestionShortcutEvent = {
  key: string;
  defaultPrevented?: boolean;
  isComposing?: boolean;
  ctrlKey?: boolean;
  metaKey?: boolean;
  altKey?: boolean;
  target?: EventTarget | QuestionShortcutTarget | null;
};

export type QuestionShortcutTarget = {
  tagName?: string;
  isContentEditable?: boolean;
  parentElement?: QuestionShortcutTarget | null;
};

const LETTERS = "abcdef";
const EDITABLE_TAGS = new Set(["INPUT", "TEXTAREA", "SELECT"]);
const ACTIVATE_TAGS = new Set(["BUTTON", "A"]);

function asTarget(value: unknown): QuestionShortcutTarget | null {
  if (!value || typeof value !== "object") return null;
  return value as QuestionShortcutTarget;
}

function tagNameOf(target: QuestionShortcutTarget): string {
  return typeof target.tagName === "string" ? target.tagName.toUpperCase() : "";
}

function walkTargets(start: QuestionShortcutTarget | null): QuestionShortcutTarget[] {
  const chain: QuestionShortcutTarget[] = [];
  let current = start;
  const seen = new Set<QuestionShortcutTarget>();
  while (current && !seen.has(current)) {
    seen.add(current);
    chain.push(current);
    current = current.parentElement ?? null;
  }
  return chain;
}

function isEditableTarget(target: QuestionShortcutTarget | null): boolean {
  return walkTargets(target).some(
    (node) => EDITABLE_TAGS.has(tagNameOf(node)) || node.isContentEditable === true,
  );
}

function isNativeActivateTarget(target: QuestionShortcutTarget | null): boolean {
  return walkTargets(target).some((node) => ACTIVATE_TAGS.has(tagNameOf(node)));
}

function optionIndexFromKey(key: string): number | null {
  if (key.length !== 1) return null;
  if (key >= "1" && key <= "6") return key.charCodeAt(0) - "1".charCodeAt(0);
  const letter = key.toLowerCase();
  const letterIndex = LETTERS.indexOf(letter);
  return letterIndex >= 0 ? letterIndex : null;
}

/**
 * Devuelve la acción semántica o `null` si el evento debe ignorarse.
 * `optionCount` acota `1`-`6` y `a`-`f` al rango `0 .. optionCount - 1`.
 */
export function questionShortcutFromEvent(
  event: QuestionShortcutEvent,
  optionCount: number,
): QuestionShortcutAction | null {
  if (event.defaultPrevented || event.isComposing) return null;
  if (event.ctrlKey || event.metaKey || event.altKey) return null;

  const target = asTarget(event.target);
  if (isEditableTarget(target)) return null;

  const optionIndex = optionIndexFromKey(event.key);
  if (optionIndex !== null) {
    if (optionIndex < 0 || optionIndex >= optionCount) return null;
    return { type: "select", index: optionIndex };
  }

  if (event.key === "ArrowRight") return { type: "next" };
  if (event.key === "ArrowLeft") return { type: "prev" };
  if (event.key === "Backspace" || event.key === "Delete") return { type: "blank" };
  if (event.key === "m" || event.key === "M") return { type: "flag" };

  if (event.key === "Enter") {
    if (isNativeActivateTarget(target)) return null;
    return { type: "advance" };
  }

  return null;
}
