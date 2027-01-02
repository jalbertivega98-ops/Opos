import { describe, expect, it } from "vitest";
import { generateItem } from "@/lib/learning/psycho/registry";
import { decode, encode, parseMap, solveCodes, verifyCodes } from "@/lib/learning/psycho/codes";
import { formatProblemCopy, formatRuleCopy } from "@/lib/learning/psycho/rule-copy";
import type { Difficulty } from "@/lib/learning/psycho/types";

const DIFFS = [1, 2, 3, 4, 5] as Difficulty[];

describe("codificación y equivalencias", () => {
  it.each(DIFFS)("cientos de semillas verifican (dificultad %i)", (d) => {
    for (let seed = 0; seed < 300; seed++) {
      const item = generateItem("codes", seed, d);
      const v = verifyCodes(item);
      expect(v, `seed ${seed}: ${v.ok ? "" : v.reason}`).toEqual({ ok: true });
      expect(item.version).toBe(2);
      expect(item.options).toHaveLength(4);
      expect(new Set(item.options).size).toBe(4);
      if (item.presentation.kind !== "text") throw new Error("kind");
      const answer = solveCodes(item.presentation);
      expect(answer).toBeTruthy();
      expect(item.options[item.answerIndex]).toBe(answer);
    }
  });

  it("decodifica bloques binarios y de 2 cifras sin ambigüedad de prefijo", () => {
    const bin = "a=0001, b=0010, c=0100, d=1000, e=0011, f=0101";
    expect(decode(bin, "0001010001000010")).toBe("accb");
    expect(encode(bin, "accb")).toBe("0001010001000010");
    const digits = "a=47, b=74, c=49, d=94, e=18, f=81";
    expect(parseMap(digits)?.size).toBe(6);
    expect(decode(digits, "477449")).toBe("abc");
    expect(encode(digits, "abc")).toBe("477449");
    expect(decode(digits, "4774")).toBe("ab");
    expect(decode("a=47, b=474, c=49, d=94", "4749")).toBeNull();
  });

  it("cubre decodificación, codificación y códigos de 2 cifras, con textos es/ca", () => {
    let decodeBin = 0;
    let decodeDigits = 0;
    let encodeBin = 0;
    let encodeDigits = 0;
    for (const d of DIFFS) {
      for (let seed = 0; seed < 400; seed++) {
        const item = generateItem("codes", seed, d);
        if (item.presentation.kind !== "text") throw new Error("kind");
        const map = String(item.presentation.values?.map ?? "");
        const digits = /=(\d{2})(,|$)/.test(map) && !/=[01]{4}/.test(map);
        if (d >= 3) {
          const n = map.split(", ").length;
          expect(n).toBeGreaterThanOrEqual(7);
          const payload =
            item.presentation.key === "codes_encode"
              ? String(item.options[item.answerIndex])
              : String(item.presentation.values?.code ?? "");
          const width = digits ? 2 : 4;
          expect(payload.length / width).toBeGreaterThanOrEqual(5);
        }
        if (item.presentation.key === "codes") {
          if (digits) decodeDigits += 1;
          else decodeBin += 1;
          if (digits) {
            expect(item.explanation.key).toBe("codes_digits");
            expect(formatRuleCopy("es", item.explanation)).toMatch(/bloques de 2 cifras/);
            expect(formatRuleCopy("ca", item.explanation)).toMatch(/blocs de 2 xifres/);
          }
        } else if (item.presentation.key === "codes_encode") {
          if (digits) encodeDigits += 1;
          else encodeBin += 1;
          const es = formatProblemCopy("es", item.presentation.key, item.presentation.values);
          const ca = formatProblemCopy("ca", item.presentation.key, item.presentation.values);
          expect(es).toMatch(/serie de números/);
          expect(ca).toMatch(/sèrie de números/);
          expect(es).toContain(String(item.presentation.values?.word ?? ""));
          expect(formatRuleCopy("es", item.explanation)).toMatch(/concatenan/);
          expect(formatRuleCopy("ca", item.explanation)).toMatch(/concatenen/);
        } else {
          throw new Error(item.presentation.key);
        }
      }
    }
    expect(decodeBin).toBeGreaterThan(0);
    expect(decodeDigits).toBeGreaterThan(0);
    expect(encodeBin).toBeGreaterThan(0);
    expect(encodeDigits).toBeGreaterThan(0);
  });

  it("rechaza una respuesta manipulada o un mapa ambiguo", () => {
    const item = generateItem("codes", 11, 3);
    expect(verifyCodes({ ...item, answerIndex: (item.answerIndex + 1) % 4 }).ok).toBe(false);
    if (item.presentation.kind !== "text") throw new Error("kind");
    expect(
      verifyCodes({
        ...item,
        presentation: {
          ...item.presentation,
          values: { ...item.presentation.values, map: "a=47, b=47, c=49, d=94" },
        },
      }).ok,
    ).toBe(false);
  });
});
