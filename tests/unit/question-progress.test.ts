import { describe, expect, it } from "vitest";
import { answeredCount } from "@/components/questions/answered-count";

describe("progreso del test de preguntas", () => {
  it("cuenta solo las ya respondidas, no el índice de la pregunta en curso", () => {
    expect(answeredCount(0, false)).toBe(0);
    expect(answeredCount(0, true)).toBe(1);
    expect(answeredCount(4, false)).toBe(4);
    expect(answeredCount(4, true)).toBe(5);
  });
});
