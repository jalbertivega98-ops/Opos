import { describe, expect, it } from "vitest";
import { panelNudge, summarizeFree, topicDone } from "@/lib/store/free-status";

const free = ["t1", "t2", "t3"];
const base = {
  freeTopics: free,
  openTopics: free,
  progress: [
    { slug: "t1", published: 40, answered: 40 },
    { slug: "t2", published: 40, answered: 12 },
    { slug: "t3", published: 30, answered: 0 },
    { slug: "t4", published: 50, answered: 0 },
  ],
  hasMocks: true,
  trialLeft: true,
  psycho: { left: 85, total: 85 },
};

describe("topicDone", () => {
  it("un tema está hecho cuando ha respondido tantas como tiene publicadas", () => {
    expect(topicDone({ slug: "a", published: 40, answered: 40 })).toBe(true);
    expect(topicDone({ slug: "a", published: 40, answered: 39 })).toBe(false);
    expect(topicDone({ slug: "a", published: 0, answered: 5 })).toBe(false);
  });
});

describe("summarizeFree", () => {
  it("cuenta los temas gratis terminados", () => {
    const s = summarizeFree(base);
    expect(s.premium).toBe(false);
    expect(s.topicsDone).toBe(1);
    expect(s.topicsTotal).toBe(3);
    expect(s.doneTopics).toEqual(["t1"]);
    expect(s.mockUsed).toBe(false);
    expect(s.allDone).toBe(false);
    expect(panelNudge(s)).toBeNull();
  });

  it("con temas de pago abiertos es Premium y no se ofrece nada", () => {
    const s = summarizeFree({ ...base, openTopics: [...free, "t4"] });
    expect(s.premium).toBe(true);
    expect(panelNudge(s)).toBeNull();
  });

  it("Premium o pack completo (sin límite) también cuenta como Premium", () => {
    expect(summarizeFree({ ...base, unlimited: true }).premium).toBe(true);
  });

  it("todos los temas gratis hechos: aviso en el panel aunque quede simulacro", () => {
    const progress = base.progress.map((p) => ({ ...p, answered: p.published }));
    const s = summarizeFree({ ...base, progress });
    expect(s.topicsDone).toBe(3);
    expect(s.allDone).toBe(false);
    expect(panelNudge(s)).toBe("topic");
  });

  it("todo lo gratis hecho: temas, simulacro y psicotécnicos", () => {
    const progress = base.progress.map((p) => ({ ...p, answered: p.published }));
    const s = summarizeFree({
      ...base,
      progress,
      trialLeft: false,
      psycho: { left: 0, total: 85 },
    });
    expect(s.mockUsed).toBe(true);
    expect(s.allDone).toBe(true);
    expect(panelNudge(s)).toBe("all");
  });

  it("oposición sin temario (Tropa): todo hecho con simulacro y psicotécnicos gastados", () => {
    const s = summarizeFree({
      freeTopics: [],
      openTopics: [],
      progress: [],
      hasMocks: true,
      trialLeft: false,
      psycho: { left: 0, total: 85 },
    });
    expect(s.topicsTotal).toBe(0);
    expect(panelNudge(s)).toBe("all");
  });

  it("sin simulacros ni psicotécnicos no exige esas partes", () => {
    const progress = base.progress.map((p) => ({ ...p, answered: p.published }));
    const s = summarizeFree({ ...base, progress, hasMocks: false, psycho: null });
    expect(s.mockUsed).toBeNull();
    expect(s.allDone).toBe(true);
  });

  it("los temas gratis sin preguntas publicadas no cuentan", () => {
    const s = summarizeFree({
      ...base,
      freeTopics: ["t1", "vacío"],
      openTopics: ["t1", "vacío"],
    });
    expect(s.topicsTotal).toBe(1);
    expect(s.topicsDone).toBe(1);
  });
});
