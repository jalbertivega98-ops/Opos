import { describe, expect, it } from "vitest";
import { dayKey } from "@/lib/learning/calendar";
import { lastDays } from "@/lib/learning/practice/format";

describe("lastDays", () => {
  it("usa el día peninsular justo después de medianoche en invierno", () => {
    // 00:30 del lunes 14/12/2026 en Madrid (UTC+1) = 23:30 UTC del domingo 13.
    const now = Date.parse("2026-12-13T23:30:00Z");
    expect(lastDays(7, now).map((d) => d.key)).toEqual([
      "2026-12-08",
      "2026-12-09",
      "2026-12-10",
      "2026-12-11",
      "2026-12-12",
      "2026-12-13",
      "2026-12-14",
    ]);
    expect(lastDays(7, now).at(-1)?.key).toBe(dayKey(new Date(now)));
  });

  it("tampoco se come el día en horario de verano", () => {
    // 00:30 del 30/6/2026 en Madrid (UTC+2) = 22:30 UTC del 29.
    const now = Date.parse("2026-06-29T22:30:00Z");
    expect(lastDays(3, now).map((d) => d.key)).toEqual(["2026-06-28", "2026-06-29", "2026-06-30"]);
  });

  it("a mediodía coincide con la fecha UTC y el instante es el mediodía", () => {
    const now = Date.parse("2026-12-13T11:00:00Z");
    const days = lastDays(2, now);
    expect(days.map((d) => d.key)).toEqual(["2026-12-12", "2026-12-13"]);
    expect(days[1].date.toISOString()).toBe("2026-12-13T12:00:00.000Z");
  });
});
