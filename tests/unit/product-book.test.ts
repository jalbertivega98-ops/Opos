import { describe, expect, it } from "vitest";
import { bookExamTitle } from "@/components/store/product-book";

describe("bookExamTitle (portada del libro, ADR-100)", () => {
  it("usa el nombre corto de la guía", () => {
    expect(bookExamTitle("auxiliar-administrativo-estado", "es", "x")).toEqual({
      title: "Auxiliar Administrativo del Estado",
      subtitle: null,
    });
  });
  it("pasa el paréntesis final a subtítulo", () => {
    expect(bookExamTitle("policia-nacional-basica", "es", "x")).toEqual({
      title: "Policía Nacional",
      subtitle: "Escala Básica",
    });
  });
  it("en catalán usa el nombre catalán", () => {
    expect(bookExamTitle("auxiliar-administrativo-estado", "ca", "x").title).toBe(
      "Auxiliar Administratiu de l'Estat",
    );
  });
  it("sin guía, el título del Premium sin la palabra «Premium»", () => {
    expect(bookExamTitle("sin-guia", "es", "Premium Correos")).toEqual({
      title: "Correos",
      subtitle: null,
    });
  });
});
