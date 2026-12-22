import { describe, expect, it } from "vitest";
import {
  classifyReviewItem,
  countReviewOutcomes,
  filterReviewItems,
  reviewFilterCopy,
  shouldShowReviewFilterBar,
  visibleReviewFilters,
  type ReviewFilterItem,
} from "@/lib/learning/review-filter";

function item(
  is_correct: boolean | null,
  chosen_index: number | null,
  extra: Record<string, unknown> = {},
): ReviewFilterItem & Record<string, unknown> {
  return { is_correct, chosen_index, ...extra };
}

describe("classifyReviewItem", () => {
  it("marca acierto cuando is_correct es true", () => {
    expect(classifyReviewItem(item(true, 2))).toBe("correct");
    expect(classifyReviewItem(item(true, null))).toBe("correct");
  });

  it("marca en blanco cuando no es acierto y no hay elección", () => {
    expect(classifyReviewItem(item(false, null))).toBe("blank");
    expect(classifyReviewItem(item(null, null))).toBe("blank");
  });

  it("marca fallo cuando hay elección y no es acierto", () => {
    expect(classifyReviewItem(item(false, 0))).toBe("wrong");
    expect(classifyReviewItem(item(null, 1))).toBe("wrong");
  });
});

describe("countReviewOutcomes", () => {
  it("cuenta todas, fallos, blancos y aciertos", () => {
    const items = [
      item(true, 0),
      item(false, 1),
      item(false, null),
      item(true, 2),
      item(null, null),
      item(false, 3),
    ];
    expect(countReviewOutcomes(items)).toEqual({
      all: 6,
      wrong: 2,
      blank: 2,
      correct: 2,
    });
  });

  it("devuelve ceros con una lista vacía", () => {
    expect(countReviewOutcomes([])).toEqual({ all: 0, wrong: 0, blank: 0, correct: 0 });
  });
});

describe("filterReviewItems", () => {
  const items = [
    item(true, 0, { id: "a" }),
    item(false, 1, { id: "b" }),
    item(false, null, { id: "c" }),
    item(true, 2, { id: "d" }),
    item(false, 3, { id: "e" }),
  ];

  it("con all devuelve todos los ítems y su índice original", () => {
    expect(filterReviewItems(items, "all")).toEqual(
      items.map((entry, originalIndex) => ({ item: entry, originalIndex })),
    );
  });

  it("filtra fallos, blancos y aciertos sin renumerar", () => {
    expect(filterReviewItems(items, "wrong").map((row) => row.originalIndex)).toEqual([1, 4]);
    expect(filterReviewItems(items, "blank").map((row) => row.originalIndex)).toEqual([2]);
    expect(filterReviewItems(items, "correct").map((row) => row.originalIndex)).toEqual([0, 3]);
    expect(filterReviewItems(items, "wrong").map((row) => row.item.id)).toEqual(["b", "e"]);
  });

  it("preserva originalIndex aunque el filtro deje un solo ítem", () => {
    const filtered = filterReviewItems(items, "blank");
    expect(filtered).toHaveLength(1);
    expect(filtered[0]?.originalIndex).toBe(2);
    expect(filtered[0]?.item.id).toBe("c");
  });
});

describe("barra de filtros", () => {
  it("se oculta si hay una sola categoría o una sola pregunta", () => {
    expect(shouldShowReviewFilterBar(countReviewOutcomes([item(true, 0)]))).toBe(false);
    expect(
      shouldShowReviewFilterBar(countReviewOutcomes([item(true, 0), item(true, 1), item(true, 2)])),
    ).toBe(false);
    expect(shouldShowReviewFilterBar(countReviewOutcomes([item(false, 0), item(false, 1)]))).toBe(
      false,
    );
    expect(shouldShowReviewFilterBar(countReviewOutcomes([]))).toBe(false);
  });

  it("se muestra cuando hay al menos dos categorías con recuento > 0", () => {
    expect(shouldShowReviewFilterBar(countReviewOutcomes([item(true, 0), item(false, 1)]))).toBe(
      true,
    );
    expect(
      shouldShowReviewFilterBar(countReviewOutcomes([item(false, 1), item(false, null)])),
    ).toBe(true);
  });

  it("lista Todas más solo las categorías presentes", () => {
    expect(visibleReviewFilters(countReviewOutcomes([item(true, 0), item(false, 1)]))).toEqual([
      "all",
      "wrong",
      "correct",
    ]);
    expect(
      visibleReviewFilters(countReviewOutcomes([item(true, 0), item(false, 1), item(false, null)])),
    ).toEqual(["all", "wrong", "blank", "correct"]);
  });
});

describe("textos de los filtros", () => {
  it("usa las etiquetas en castellano", () => {
    expect(reviewFilterCopy("es")).toEqual({
      groupLabel: "Filtrar la corrección por resultado",
      all: "Todas",
      wrong: "Fallos",
      blank: "En blanco",
      correct: "Aciertos",
    });
  });

  it("usa las etiquetas en catalán", () => {
    expect(reviewFilterCopy("ca")).toEqual({
      groupLabel: "Filtrar la correcció per resultat",
      all: "Totes",
      wrong: "Errors",
      blank: "En blanc",
      correct: "Encerts",
    });
  });

  it("cae a castellano si el idioma no es catalán", () => {
    expect(reviewFilterCopy("en").all).toBe("Todas");
  });
});
