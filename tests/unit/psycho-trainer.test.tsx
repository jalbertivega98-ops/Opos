/** @vitest-environment jsdom */
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { NextIntlClientProvider } from "next-intl";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { PsychoTrainer } from "@/components/psycho/trainer";
import { psychoTrainerCopy } from "@/lib/learning/psycho/trainer-copy";
import type { PublicPsychoItem } from "@/lib/learning/psycho/types";
import es from "../../messages/es.json";
import ca from "../../messages/ca.json";

const checkDemoAnswer = vi.fn();
const trackPsychoDemoStepAction = vi.fn();
const answerPracticeAction = vi.fn();

vi.mock("@/lib/learning/practice/actions", () => ({
  checkDemoAnswer: (...args: unknown[]) => checkDemoAnswer(...args),
  trackPsychoDemoStepAction: (...args: unknown[]) => trackPsychoDemoStepAction(...args),
  answerPracticeAction: (...args: unknown[]) => answerPracticeAction(...args),
}));

// El cuadro final trae «Continuar con Google» (ADR-137); aquí no se prueba el inicio de sesión.
vi.mock("@/lib/auth/actions", () => ({ googleSignInAction: vi.fn() }));

vi.mock("@/components/auth/use-auth", () => ({
  useAuth: () => ({ status: "anon", isAdmin: false }),
}));

vi.mock("@/i18n/navigation", () => ({
  Link: ({
    href,
    children,
    ...props
  }: {
    href: string;
    children: React.ReactNode;
  } & React.AnchorHTMLAttributes<HTMLAnchorElement>) => (
    <a href={href} {...props}>
      {children}
    </a>
  ),
  useRouter: () => ({ refresh: vi.fn(), push: vi.fn() }),
}));

const items: PublicPsychoItem[] = [
  {
    type: "series",
    seed: 1,
    difficulty: 1,
    version: 1,
    presentation: { kind: "sequence", terms: ["2", "4", "6"] },
    options: ["8", "7", "9", "10"],
  },
  {
    type: "series",
    seed: 2,
    difficulty: 1,
    version: 1,
    presentation: { kind: "sequence", terms: ["3", "6", "9"] },
    options: ["12", "11", "10", "15"],
  },
  {
    type: "matrices",
    seed: 3,
    difficulty: 2,
    version: 1,
    presentation: {
      kind: "matrix",
      size: 3,
      cells: [
        "g:circle:1:e:0",
        "g:circle:1:e:0",
        "g:circle:1:e:0",
        "g:square:1:e:0",
        "g:square:1:e:0",
        "g:square:1:e:0",
        "g:triangle:1:e:0",
        "g:triangle:1:e:0",
        null,
      ],
    },
    options: ["g:triangle:1:e:0", "g:circle:1:f:0", "g:square:2:e:0", "g:diamond:1:e:0"],
  },
];

function renderTrainer(locale: "es" | "ca" = "es", trainerItems = items.slice(0, 2)) {
  const messages = locale === "ca" ? ca : es;
  return render(
    <NextIntlClientProvider locale={locale} messages={messages}>
      <PsychoTrainer items={trainerItems} mode={{ kind: "demo" }} />
    </NextIntlClientProvider>,
  );
}

function press(key: string, target: Window | Document | Element = window) {
  fireEvent.keyDown(target, { key, bubbles: true });
}

beforeEach(() => {
  checkDemoAnswer.mockReset();
  trackPsychoDemoStepAction.mockReset();
  answerPracticeAction.mockReset();
  trackPsychoDemoStepAction.mockResolvedValue(undefined);
  checkDemoAnswer.mockResolvedValue({
    ok: true,
    correct: true,
    answerIndex: 0,
    explanation: { key: "arithmetic", values: { step: "+2" } },
  });
  Element.prototype.scrollIntoView = vi.fn();
});

afterEach(() => {
  cleanup();
});

describe("textos del entrenador", () => {
  it("tiene el aviso de corrección en castellano y catalán", () => {
    expect(psychoTrainerCopy("es").checking).toBe("Corrigiendo…");
    expect(psychoTrainerCopy("ca").checking).toBe("Corregint…");
  });
});

describe("PsychoTrainer: atajos y flujo básico", () => {
  it("anuncia el atajo en cada opción y no cambia el nombre accesible", () => {
    renderTrainer();
    const options = screen.getAllByTestId("psycho-option");
    expect(options).toHaveLength(4);
    expect(options[0]?.getAttribute("aria-keyshortcuts")).toBe("1 A");
    expect(options[1]?.getAttribute("aria-keyshortcuts")).toBe("2 B");
    expect(options[2]?.getAttribute("aria-keyshortcuts")).toBe("3 C");
    expect(options[3]?.getAttribute("aria-keyshortcuts")).toBe("4 D");
    expect(options[0]?.getAttribute("aria-label")).toBe("8");
    expect(screen.getByRole("button", { name: "8" })).toBe(options[0]);
    expect(options[0]?.textContent).toContain("A");
  });

  it("mientras corrige anuncia el estado y no acepta otra tecla", async () => {
    let finish: (value: unknown) => void = () => {};
    checkDemoAnswer.mockImplementation(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    renderTrainer();
    try {
      press("1");
      expect((await screen.findByRole("status")).textContent).toBe("Corrigiendo…");
      press("2");
      expect(checkDemoAnswer).toHaveBeenCalledTimes(1);
      finish({
        ok: true,
        correct: true,
        answerIndex: 0,
        explanation: { key: "arithmetic", values: { step: "+2" } },
      });
      expect(await screen.findByRole("button", { name: "Siguiente" })).toBeTruthy();
    } finally {
      finish({
        ok: true,
        correct: true,
        answerIndex: 0,
        explanation: { key: "arithmetic", values: { step: "+2" } },
      });
    }
  });

  it("elige la opción con 1-4 o A-D y muestra la corrección", async () => {
    renderTrainer();
    press("2");
    await waitFor(() => expect(checkDemoAnswer).toHaveBeenCalledTimes(1));
    expect(checkDemoAnswer.mock.calls[0]?.[0]).toMatchObject({ choice: 1 });
    expect(await screen.findByRole("button", { name: "Siguiente" })).toBeTruthy();

    fireEvent.click(screen.getByRole("button", { name: "Siguiente" }));
    expect(screen.getByRole("heading", { name: "Ejercicio 2 de 2" })).toBeTruthy();

    press("c");
    await waitFor(() => expect(checkDemoAnswer).toHaveBeenCalledTimes(2));
    expect(checkDemoAnswer.mock.calls[1]?.[0]).toMatchObject({ choice: 2 });
  });

  it("Enter sobre «Siguiente» (autoFocus) no salta dos ejercicios", async () => {
    renderTrainer();
    press("1");
    const next = await screen.findByRole("button", { name: "Siguiente" });
    next.focus();
    expect(document.activeElement).toBe(next);

    // El atajo ignora Enter en BUTTON; el clic nativo avanza una sola vez.
    press("Enter", next);
    expect(screen.getByRole("heading", { name: "Ejercicio 1 de 2" })).toBeTruthy();
    fireEvent.click(next);

    expect(screen.getByRole("heading", { name: "Ejercicio 2 de 2" })).toBeTruthy();
    expect(screen.queryByTestId("series-result")).toBeNull();
  });

  it("Enter fuera de un botón y ArrowRight avanzan un solo ejercicio", async () => {
    renderTrainer();
    press("a");
    await screen.findByRole("button", { name: "Siguiente" });

    press("Enter", document.body);
    expect(screen.getByRole("heading", { name: "Ejercicio 2 de 2" })).toBeTruthy();

    press("4");
    await screen.findByRole("button", { name: "Ver resultado" });
    press("ArrowRight");
    expect(await screen.findByTestId("series-result")).toBeTruthy();
  });

  it("al avanzar desplaza la tarjeta al inicio y enfoca el título", async () => {
    renderTrainer();
    press("1");
    fireEvent.click(await screen.findByRole("button", { name: "Siguiente" }));

    await waitFor(() => {
      expect(Element.prototype.scrollIntoView).toHaveBeenCalled();
    });
    expect(document.activeElement).toBe(screen.getByRole("heading", { name: "Ejercicio 2 de 2" }));
  });

  it("en opciones visuales el atajo y la letra no sustituyen el aria-label", () => {
    renderTrainer("es", items.slice(2));
    const options = screen.getAllByTestId("psycho-option");
    expect(options[0]?.getAttribute("aria-keyshortcuts")).toBe("1 A");
    expect(options[0]?.getAttribute("aria-label")).toMatch(/triángulo|triangle/i);
    expect(options[0]?.closest("[role='group']")?.className).toContain("grid-cols-2");
    expect(options[0]?.closest("[role='group']")?.className).toContain("sm:grid-cols-4");
  });

  it("en catalán el flujo básico responde y corrige", async () => {
    renderTrainer("ca");
    expect(screen.getByRole("heading", { name: "Exercici 1 de 2" })).toBeTruthy();
    press("1");
    expect(await screen.findByRole("button", { name: "Següent" })).toBeTruthy();
  });
});
