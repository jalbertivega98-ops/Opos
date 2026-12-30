/**
 * Textos de explicación de reglas nuevas de psicotécnicos (es/ca).
 * Las claves antiguas siguen en messages/*.json; estas no los tocan.
 */

export type RuleLocale = "es" | "ca";

type Values = Record<string, string | number> | undefined;

const addInfinitive = (add: number) => {
  const n = Math.abs(add);
  return add >= 0 ? `sumar ${n}` : `restar ${n}`;
};

const addConjugated = (add: number) => {
  const n = Math.abs(add);
  return add >= 0 ? `suma ${n}` : `resta ${n}`;
};

const MATRIX_ATTR: Record<
  RuleLocale,
  Record<"shape" | "count" | "fill", Record<string, string>>
> = {
  es: {
    shape: {
      const: "la misma en todas las casillas",
      row: "cambia de una fila a otra",
      col: "cambia de una columna a otra",
      latin: "cada fila y cada columna tiene las tres formas",
    },
    count: {
      const: "el mismo en todas",
      row: "cambia por filas",
      col: "cambia por columnas",
      latin: "cada fila y columna tiene 1, 2 y 3",
    },
    fill: {
      const: "el mismo en todas",
      row: "cambia por filas",
      col: "cambia por columnas",
      latin: "cada fila y columna tiene los tres rellenos",
    },
  },
  ca: {
    shape: {
      const: "la mateixa a totes les caselles",
      row: "canvia d'una fila a una altra",
      col: "canvia d'una columna a una altra",
      latin: "cada fila i cada columna té les tres formes",
    },
    count: {
      const: "el mateix a totes",
      row: "canvia per files",
      col: "canvia per columnes",
      latin: "cada fila i columna té 1, 2 i 3",
    },
    fill: {
      const: "el mateix a totes",
      row: "canvia per files",
      col: "canvia per columnes",
      latin: "cada fila i columna té els tres farciments",
    },
  },
};

function matrixProgRot(locale: RuleLocale, values: Values): string {
  const v = values ?? {};
  const attr = MATRIX_ATTR[locale];
  const dir = Number(v.dir);
  const axis = String(v.axis ?? "col");
  const turn =
    locale === "ca"
      ? dir < 0
        ? "gira 90° en sentit horari invers"
        : "gira 90° en sentit horari"
      : dir < 0
        ? "gira 90° en sentido antihorario"
        : "gira 90° en sentido horario";
  const along =
    locale === "ca"
      ? axis === "row"
        ? "en cada columna, amb un desfasament per fila"
        : "en cada fila, amb un desfasament per columna"
      : axis === "row"
        ? "en cada columna, con un desfase por fila"
        : "en cada fila, con un desfase por columna";
  if (locale === "ca") {
    return `Forma: ${attr.shape[String(v.shape)] ?? ""}. Nombre: ${attr.count[String(v.count)] ?? ""}. Farciment: ${attr.fill[String(v.fill)] ?? ""}. Gir: la figura ${turn} ${along}.`;
  }
  return `Forma: ${attr.shape[String(v.shape)] ?? ""}. Número: ${attr.count[String(v.count)] ?? ""}. Relleno: ${attr.fill[String(v.fill)] ?? ""}. Giro: la figura ${turn} ${along}.`;
}

const nNote = (loc: RuleLocale) =>
  loc === "ca"
    ? " Recorda que l'alfabet espanyol inclou la Ñ."
    : " Recuerda que el alfabeto español incluye la Ñ.";

function withN(loc: RuleLocale, key: string, text: string): string {
  return key.endsWith("_n") ? `${text}${nNote(loc)}` : text;
}

function signedStep(v: string | number | undefined): string {
  const n = Number(v);
  if (!Number.isFinite(n)) return String(v ?? "");
  return n > 0 ? `+${n}` : String(n);
}

function successiveCopy(loc: RuleLocale, v: Record<string, string | number>): string {
  const n = Number(v.n);
  const p1 = Number(v.p1);
  const p2 = Number(v.p2);
  const mode = Number(v.mode);
  const answer = v.answer;
  const firstUp = mode === 1;
  const secondUp = mode === 3;
  const mid = firstUp ? (n * (100 + p1)) / 100 : (n * (100 - p1)) / 100;
  if (loc === "ca") {
    const a = firstUp ? `puja un ${p1} %` : `baixa un ${p1} %`;
    const b = secondUp ? `puja un ${p2} %` : `baixa un ${p2} %`;
    return `Primer ${a} i després ${b}: ${n} → ${mid} → ${answer}. No n'hi ha prou de sumar o restar els percentatges.`;
  }
  const a = firstUp ? `sube un ${p1} %` : `baja un ${p1} %`;
  const b = secondUp ? `sube un ${p2} %` : `baja un ${p2} %`;
  return `Primero ${a} y después ${b}: ${n} → ${mid} → ${answer}. No basta con sumar o restar los porcentajes.`;
}

function shareCopy(loc: RuleLocale, v: Record<string, string | number>): string {
  const total = Number(v.total);
  const a = Number(v.a);
  const b = Number(v.b);
  const c = Number(v.c);
  const which = Number(v.which);
  const answer = v.answer;
  const sum = a + b + c;
  const unit = total / sum;
  const part = which === 1 ? Math.max(a, b, c) : Math.min(a, b, c);
  if (loc === "ca") {
    const asked = which === 1 ? "gran" : "petita";
    return `Les parts sumen ${a}+${b}+${c}=${sum}. Cada part val ${total}÷${sum}=${unit}. La part més ${asked} és ${part}×${unit}=${answer}.`;
  }
  const asked = which === 1 ? "mayor" : "menor";
  return `Las partes suman ${a}+${b}+${c}=${sum}. Cada parte vale ${total}÷${sum}=${unit}. La parte ${asked} es ${part}×${unit}=${answer}.`;
}

function secondOrderCopy(loc: RuleLocale, v: Record<string, string | number>): string {
  const step = Number(v.step);
  const delta = Number(v.delta);
  if (loc === "ca") {
    if (delta < 0 || step < 0) {
      return `Els salts entre lletres canvien ${delta} cada vegada (comencen en ${step}).`;
    }
    return `Els salts entre lletres augmenten ${delta} cada vegada (comencen en ${step}).`;
  }
  if (delta < 0 || step < 0) {
    return `Los saltos entre letras cambian ${delta} cada vez (empiezan en ${step}).`;
  }
  return `Los saltos entre letras aumentan ${delta} cada vez (empiezan en ${step}).`;
}

/** Enunciado de una plantilla nueva, o null si la clave sigue en messages. */
export function formatProblemCopy(
  locale: string,
  key: string,
  values?: Record<string, string | number>,
): string | null {
  const loc: RuleLocale = locale === "ca" ? "ca" : "es";
  const v = values ?? {};
  switch (key) {
    case "numeric_successive_percent": {
      const n = v.n;
      const p1 = v.p1;
      const p2 = v.p2;
      const mode = Number(v.mode);
      if (loc === "ca") {
        if (mode === 2)
          return `Un article de ${n} € té un descompte del ${p1} % i, sobre el preu rebaixat, un altre del ${p2} %. Quin és el preu final en euros?`;
        if (mode === 3)
          return `Una quantitat de ${n} baixa un ${p1} % i, després, puja un ${p2} %. Quin és el valor final?`;
        return `Un article de ${n} € puja un ${p1} % i, després, baixa un ${p2} %. Quin és el preu final en euros?`;
      }
      if (mode === 2)
        return `Un artículo de ${n} € tiene un descuento del ${p1} % y, sobre el precio rebajado, otro del ${p2} %. ¿Cuál es el precio final en euros?`;
      if (mode === 3)
        return `Una cantidad de ${n} baja un ${p1} % y, después, sube un ${p2} %. ¿Cuál es el valor final?`;
      return `Un artículo de ${n} € sube un ${p1} % y, después, baja un ${p2} %. ¿Cuál es el precio final en euros?`;
    }
    case "numeric_proportional_share": {
      const total = v.total;
      const a = v.a;
      const b = v.b;
      const c = v.c;
      const which = Number(v.which);
      if (loc === "ca") {
        const asked = which === 1 ? "gran" : "petita";
        return `Es reparteixen ${total} € en parts proporcionals a ${a}:${b}:${c}. Quants euros corresponen a la part més ${asked}?`;
      }
      const asked = which === 1 ? "mayor" : "menor";
      return `Se reparten ${total} € en partes proporcionales a ${a}:${b}:${c}. ¿Cuántos euros corresponden a la parte ${asked}?`;
    }
    default:
      return null;
  }
}

/** Devuelve el texto de una regla nueva, o null si la clave sigue en messages. */
export function formatRuleCopy(
  locale: string,
  explanation: { key: string; values?: Record<string, string | number> },
): string | null {
  const loc: RuleLocale = locale === "ca" ? "ca" : "es";
  const v = explanation.values ?? {};
  const key = explanation.key;
  switch (key) {
    case "letters_cyclic":
    case "letters_cyclic_n": {
      const step = signedStep(v.step);
      const n = Number(v.step);
      const back = Number.isFinite(n) && n < 0;
      const text =
        loc === "ca"
          ? back
            ? `Es retrocedeix ${Math.abs(n)} posicions a l'alfabet cada vegada i, en passar de la A, es continua per la Z (mòdul 27).`
            : `S'avança ${step} posicions a l'alfabet cada vegada i, en passar de la Z, es continua per la A (mòdul 27).`
          : back
            ? `Se retrocede ${Math.abs(n)} posiciones en el alfabeto cada vez y, al pasar de la A, se continúa por la Z (módulo 27).`
            : `Se avanza ${step} posiciones en el alfabeto cada vez y, al pasar de la Z, se continúa por la A (módulo 27).`;
      return withN(loc, key, text);
    }
    case "letters_second_order":
    case "letters_second_order_n":
      return withN(loc, key, secondOrderCopy(loc, v));
    case "numeric_successive_percent":
      return successiveCopy(loc, v);
    case "numeric_proportional_share":
      return shareCopy(loc, v);
    case "mul_add": {
      const ratio = Number(v.ratio);
      const add = Number(v.add);
      return loc === "ca"
        ? `Cada terme es multiplica per ${ratio} i es ${addConjugated(add)}.`
        : `Cada término se multiplica por ${ratio} y se ${addConjugated(add)}.`;
    }
    case "mul_alt_add": {
      const ratio = Number(v.ratio);
      const add = Number(v.add);
      const first = String(v.first ?? "mul");
      if (loc === "ca") {
        return first === "add"
          ? `S'alterna ${addInfinitive(add)} i multiplicar per ${ratio}, començant per ${addInfinitive(add)}.`
          : `S'alterna multiplicar per ${ratio} i ${addInfinitive(add)}, començant per multiplicar.`;
      }
      return first === "add"
        ? `Se alterna ${addInfinitive(add)} y multiplicar por ${ratio}, empezando por ${addInfinitive(add)}.`
        : `Se alterna multiplicar por ${ratio} y ${addInfinitive(add)}, empezando por multiplicar.`;
    }
    case "matrix_prog_rot":
      return matrixProgRot(loc, v);
    default:
      return null;
  }
}
