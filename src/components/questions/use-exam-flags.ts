"use client";

import { useCallback, useMemo, useSyncExternalStore } from "react";
import {
  clearStoredFlags,
  normalizeFlags,
  readStoredFlags,
  subscribeExamFlags,
  toggleFlag,
  writeStoredFlags,
} from "@/lib/learning/exam-flags";

const EMPTY = "[]";

function parseFlags(serialized: string, total: number): number[] {
  try {
    return normalizeFlags(JSON.parse(serialized) as unknown, total);
  } catch {
    return [];
  }
}

/** Marcas del intento, hidratadas desde `sessionStorage` sin desajustar el SSR. */
export function useExamFlags(storageId: string, total: number) {
  const serialized = useSyncExternalStore(
    subscribeExamFlags,
    () => JSON.stringify(readStoredFlags(storageId, total)),
    () => EMPTY,
  );
  const flags = useMemo(() => parseFlags(serialized, total), [serialized, total]);

  const toggle = useCallback(
    (index: number) => {
      writeStoredFlags(
        storageId,
        toggleFlag(readStoredFlags(storageId, total), index, total),
        total,
      );
    },
    [storageId, total],
  );

  const clear = useCallback(() => {
    clearStoredFlags(storageId);
  }, [storageId]);

  return { flags, toggle, clear };
}
