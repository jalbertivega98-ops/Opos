/** @vitest-environment jsdom */
import { cleanup, renderHook } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { useUnsavedChangesWarning } from "@/hooks/use-unsaved-changes-warning";

function beforeUnloadCalls(spy: { mock: { calls: unknown[][] } }) {
  return spy.mock.calls.filter(([type]) => type === "beforeunload");
}

afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
});

describe("aviso beforeunload de cambios sin guardar", () => {
  it("registra el listener cuando está activo y lo quita al desactivar o desmontar", () => {
    const add = vi.spyOn(window, "addEventListener");
    const remove = vi.spyOn(window, "removeEventListener");

    const { rerender, unmount } = renderHook(
      ({ enabled }: { enabled: boolean }) => useUnsavedChangesWarning(enabled),
      { initialProps: { enabled: false } },
    );

    expect(beforeUnloadCalls(add)).toHaveLength(0);

    rerender({ enabled: true });
    expect(beforeUnloadCalls(add)).toHaveLength(1);
    const handler = beforeUnloadCalls(add)[0]?.[1];
    expect(handler).toEqual(expect.any(Function));

    rerender({ enabled: false });
    expect(beforeUnloadCalls(remove).some((call) => call[1] === handler)).toBe(true);

    rerender({ enabled: true });
    const handlerAgain = beforeUnloadCalls(add).at(-1)?.[1];
    unmount();
    expect(beforeUnloadCalls(remove).some((call) => call[1] === handlerAgain)).toBe(true);
  });

  it("pide la confirmación estándar del navegador sin texto propio", () => {
    renderHook(() => useUnsavedChangesWarning(true));

    const event = new Event("beforeunload", { cancelable: true }) as BeforeUnloadEvent;
    Object.defineProperty(event, "returnValue", { writable: true, value: "previo" });
    window.dispatchEvent(event);

    expect(event.defaultPrevented).toBe(true);
    expect(event.returnValue).toBe("");
  });

  it("no intercepta la salida cuando está inactivo", () => {
    renderHook(() => useUnsavedChangesWarning(false));

    const event = new Event("beforeunload", { cancelable: true }) as BeforeUnloadEvent;
    Object.defineProperty(event, "returnValue", { writable: true, value: "previo" });
    window.dispatchEvent(event);

    expect(event.defaultPrevented).toBe(false);
    expect(event.returnValue).toBe("previo");
  });
});
