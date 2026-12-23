import { describe, expect, it } from "vitest";
import { pickKeyDate } from "@/lib/catalog/key-date";

const call = (exam_date: string | null, application_end: string | null, is_published = true) => ({
  exam_date,
  application_end,
  is_published,
});

describe("pickKeyDate", () => {
  it("prefiere el examen futuro más cercano", () => {
    expect(
      pickKeyDate([call("2027-03-01", null), call("2027-01-30", "2027-01-10")], "2026-12-23"),
    ).toEqual({ kind: "exam", date: "2027-01-30", days: 38 });
  });

  it("si no hay examen, usa el fin del plazo de solicitudes", () => {
    expect(pickKeyDate([call(null, "2026-12-29")], "2026-12-23")).toEqual({
      kind: "applications",
      date: "2026-12-29",
      days: 6,
    });
  });

  it("ignora fechas pasadas y convocatorias sin publicar", () => {
    expect(
      pickKeyDate(
        [call("2026-10-17", "2026-06-30"), call("2027-01-30", null, false)],
        "2026-12-23",
      ),
    ).toBeNull();
  });

  it("el mismo día cuenta 0 días", () => {
    expect(pickKeyDate([call("2026-12-23", null)], "2026-12-23")?.days).toBe(0);
  });
});
