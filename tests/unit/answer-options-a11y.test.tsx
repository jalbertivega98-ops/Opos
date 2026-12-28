/** @vitest-environment jsdom */
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it } from "vitest";
import {
  AnswerLiveRegion,
  ExamAnswerOptions,
  ImmediateAnswerOptions,
} from "@/components/questions/answer-options";

afterEach(() => {
  cleanup();
});

describe("opciones del test con corrección inmediata", () => {
  it("agrupa botones nativos en un fieldset etiquetado por el enunciado", () => {
    render(
      <div>
        <p id="stem-1">¿Cuál es la capital?</p>
        <ImmediateAnswerOptions
          stemId="stem-1"
          legend="Opciones de respuesta"
          options={["Madrid", "Barcelona"]}
          choice={null}
          result={null}
          pending={false}
          onChoose={() => {}}
          correctLabel="¡Correcto!"
          wrongLabel="Incorrecta"
        />
      </div>,
    );

    const group = screen.getByRole("group", { name: "¿Cuál es la capital?" });
    expect(group.tagName).toBe("FIELDSET");
    expect(group.getAttribute("aria-labelledby")).toBe("stem-1");
    const buttons = screen.getAllByRole("button");
    expect(buttons).toHaveLength(2);
    expect(buttons[0]?.tagName).toBe("BUTTON");
    expect(buttons[0]?.textContent).toContain("Madrid");
    expect(buttons[0]?.getAttribute("aria-pressed")).toBe("false");
  });

  it("nombra el acierto y el fallo sin depender solo del color", () => {
    render(
      <ImmediateAnswerOptions
        stemId="stem-1"
        legend="Opciones de respuesta"
        options={["Madrid", "Barcelona"]}
        choice={1}
        result={{ answerIndex: 0, correct: false }}
        pending={false}
        onChoose={() => {}}
        correctLabel="¡Correcto!"
        wrongLabel="Incorrecta"
      />,
    );

    expect(
      screen.getByRole("button", { name: /Madrid/ }).querySelector("[aria-label='¡Correcto!']"),
    ).toBeTruthy();
    expect(
      screen.getByRole("button", { name: /Barcelona/ }).querySelector("[aria-label='Incorrecta']"),
    ).toBeTruthy();
  });
});

describe("anuncio de la corrección", () => {
  it("expone una región aria-live polite aunque aún no haya resultado", () => {
    const { rerender } = render(<AnswerLiveRegion />);
    const live = screen.getByTestId("answer-live");
    expect(live.getAttribute("aria-live")).toBe("polite");
    expect(live.getAttribute("aria-atomic")).toBe("true");
    expect(live.textContent).toBe("");

    rerender(
      <AnswerLiveRegion>
        <p>Incorrecta. La respuesta correcta es la A.</p>
      </AnswerLiveRegion>,
    );
    expect(screen.getByTestId("answer-live").textContent).toContain(
      "Incorrecta. La respuesta correcta es la A.",
    );
  });
});

describe("opciones del simulacro", () => {
  it("usa un radiogroup etiquetado por el enunciado y radios nativos", () => {
    render(
      <div>
        <p id="exam-stem">Enunciado del simulacro</p>
        <ExamAnswerOptions
          stemId="exam-stem"
          selected={0}
          disabled={false}
          onChoose={() => {}}
          options={[{ content: "Primera" }, { content: "Segunda" }]}
        />
      </div>,
    );

    const group = screen.getByRole("radiogroup", { name: "Enunciado del simulacro" });
    expect(group.getAttribute("aria-labelledby")).toBe("exam-stem");
    const radios = screen.getAllByRole("radio");
    expect(radios).toHaveLength(2);
    expect(radios[0]?.getAttribute("aria-checked")).toBe("true");
    expect(radios[1]?.getAttribute("aria-checked")).toBe("false");
    expect(radios[0]?.tagName).toBe("BUTTON");
  });
});
