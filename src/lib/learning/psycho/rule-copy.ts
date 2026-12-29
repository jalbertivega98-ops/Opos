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

/** Devuelve el texto de una regla nueva, o null si la clave sigue en messages. */
export function formatRuleCopy(
  locale: string,
  explanation: { key: string; values?: Record<string, string | number> },
): string | null {
  const loc: RuleLocale = locale === "ca" ? "ca" : "es";
  const v = explanation.values ?? {};
  switch (explanation.key) {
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
