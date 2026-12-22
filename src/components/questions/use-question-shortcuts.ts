"use client";

import { useEffect, useRef } from "react";
import {
  questionShortcutFromEvent,
  type QuestionShortcutAction,
} from "@/lib/learning/keyboard-shortcuts";

export type QuestionShortcutHandlers = {
  onSelect?: (index: number) => void;
  onNext?: () => void;
  onPrev?: () => void;
  onAdvance?: () => void;
  onBlank?: () => void;
  onFlag?: () => void;
};

function dispatch(action: QuestionShortcutAction, handlers: QuestionShortcutHandlers): boolean {
  switch (action.type) {
    case "select":
      if (!handlers.onSelect) return false;
      handlers.onSelect(action.index);
      return true;
    case "next":
      if (!handlers.onNext) return false;
      handlers.onNext();
      return true;
    case "prev":
      if (!handlers.onPrev) return false;
      handlers.onPrev();
      return true;
    case "advance":
      if (!handlers.onAdvance) return false;
      handlers.onAdvance();
      return true;
    case "blank":
      if (!handlers.onBlank) return false;
      handlers.onBlank();
      return true;
    case "flag":
      if (!handlers.onFlag) return false;
      handlers.onFlag();
      return true;
  }
}

/**
 * Escucha `keydown` en `window` y delega en `questionShortcutFromEvent`.
 * Los handlers viven en un ref para no resuscribir en cada render.
 */
export function useQuestionShortcuts(
  optionCount: number,
  handlers: QuestionShortcutHandlers,
  enabled = true,
) {
  const handlersRef = useRef(handlers);
  const optionCountRef = useRef(optionCount);
  const enabledRef = useRef(enabled);

  useEffect(() => {
    handlersRef.current = handlers;
    optionCountRef.current = optionCount;
    enabledRef.current = enabled;
  });

  useEffect(() => {
    function onKeyDown(event: KeyboardEvent) {
      if (!enabledRef.current) return;
      const action = questionShortcutFromEvent(event, optionCountRef.current);
      if (!action) return;
      if (!dispatch(action, handlersRef.current)) return;
      event.preventDefault();
    }

    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, []);
}
