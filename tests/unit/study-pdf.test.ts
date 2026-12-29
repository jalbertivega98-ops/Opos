import { readFileSync, readdirSync } from "node:fs";
import { describe, expect, it } from "vitest";
import {
  mockScoreLine,
  pdfText,
  renderStudyPdf,
  type PdfTopic,
} from "@/lib/store/study-pdf/render";

type Q = { stem: string; options: string[]; correct: number; explanation?: string };

/** Un tema del PDF a partir del contenido del repositorio (ficha + lote de preguntas). */
function topicFromContent(slug: string): PdfTopic {
  const notes = JSON.parse(readFileSync(`content/mossos/fichas/${slug}.json`, "utf8"));
  const qs = JSON.parse(readFileSync(`content/mossos/${slug}.json`, "utf8")).questions as Q[];
  return {
    slug,
    title: notes.meta.topic,
    notes: { ...notes, source_url: notes.meta.source.url },
    questions: qs.map((q) => ({
      stem: q.stem,
      explanation: q.explanation ?? null,
      options: q.options.map((body, i) => ({
        label: "ABCD"[i]!,
        body,
        is_correct: i === q.correct,
      })),
    })),
  };
}

describe("PDF de temario (ADR-133)", () => {
  it("deja el texto en caracteres que pinta Helvetica", () => {
    expect(pdfText("Col·legi l’Estatut «art. 5» – 10 €")).toBe(
      "Col·legi l’Estatut «art. 5» – 10 €",
    );
    expect(pdfText("ŀl a→b ≥ 3")).toBe("l·l a->b >= 3");
    expect(pdfText("Œuvre\u200b ok")).toBe("Œuvre ok");
    expect(pdfText("Ā")).toBe("A");
  });

  it("explica la nota con la penalización del examen", () => {
    expect(mockScoreLine(30, 0.25)).toContain("errors x 0,25) / 30 x 10");
  });

  it("genera un PDF con los temas del contenido de Mossos", async () => {
    const slugs = readdirSync("content/mossos/fichas")
      .map((f) => f.replace(/\.json$/, ""))
      .filter((s) => s.startsWith("a1") || s.startsWith("c5"));
    const topics = slugs.map(topicFromContent);
    const mock = topicFromContent("a1-historia-1");
    const pdf = await renderStudyPdf({
      title: "Mossos d'Esquadra",
      subtitle: "Temari complet en PDF",
      edition: "Edició de prova",
      examFacts: [{ label: "Places", value: "1.587" }],
      examParts: [{ name: "Coneixements", detail: "30 preguntes, 35 minuts" }],
      penalty: 0.25,
      sourceTitle: "Guia d'estudi",
      sourceUrl: "https://mossos.gencat.cat",
      practiceUrl: "https://www.oposaprueba.com/ca/oposiciones/mossos-esquadra",
      topics,
      mocks: [{ ...mock, title: "Simulacre 1" }],
      licensee: "alumna@example.test",
    });
    expect(pdf.subarray(0, 5).toString()).toBe("%PDF-");
    const pages = pdf.toString("latin1").match(/\/Type \/Page\b/g)?.length ?? 0;
    expect(pages).toBeGreaterThan(10);
  }, 30_000);
});
