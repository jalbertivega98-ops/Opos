import { cn } from "@/lib/utils";
import { examShortName, getExamGuide } from "@/lib/seo/exam-guides";

export type BookVariant = "free" | "premium" | "mocks" | "psycho" | "set" | "pdf";

/**
 * Nombre de la oposición para la portada del libro: el corto de la guía sin el
 * paréntesis final, que pasa a subtítulo («Policía Nacional» + «Escala Básica»).
 * `fallback`: título del Premium de la oposición, por si no tiene guía.
 */
export function bookExamTitle(
  slug: string,
  locale: string,
  fallback: string,
): { title: string; subtitle: string | null } {
  const guide = getExamGuide(slug);
  // Sin guía, el título del Premium sin la palabra «Premium»
  const name = guide ? examShortName(guide, locale) : fallback.replace(/^Premium\s+/i, "");
  const m = name.match(/^(.*?)\s*\(([^)]+)\)$/);
  return m ? { title: m[1]!, subtitle: m[2]! } : { title: name, subtitle: null };
}

/**
 * Producto pintado como un libro de temario en 3D que flota (ADR-100). Solo CSS:
 * sin imágenes ni JS. Es decorativo (aria-hidden): el texto de la tarjeta ya dice
 * qué es y cuánto cuesta. Con «reducir movimiento» se queda quieto.
 */
export function ProductBook({
  variant,
  title,
  subtitle,
  kind,
  chip,
  size = "md",
  className,
}: {
  variant: BookVariant;
  title: string;
  subtitle?: string | null;
  kind: string;
  chip?: string;
  size?: "sm" | "md" | "lg";
  className?: string;
}) {
  return (
    <div
      className={cn("pbook", `pbook-${variant}`, `pbook-${size}`, className)}
      aria-hidden
      data-testid="product-book"
    >
      <div className="pbook-float">
        <div className="pbook-3d">
          <div className="pbook-face pbook-back" />
          <div className="pbook-face pbook-spine" />
          <div className="pbook-face pbook-top" />
          <div className="pbook-face pbook-pages" />
          {/* Temario en PDF (ADR-133): cinta de punto de libro que asoma por abajo */}
          {variant === "pdf" && <div className="pbook-face pbook-ribbon" />}
          <div className="pbook-face pbook-front">
            {variant === "pdf" && <span className="pbook-seal">PDF</span>}
            <span className="pbook-brand">
              OPOS<i>APRUEBA</i>
            </span>
            <span className="pbook-band" />
            <span className={cn("pbook-title", title.length > 26 && "pbook-title-long")}>
              {title}
            </span>
            {subtitle && <span className="pbook-sub">{subtitle}</span>}
            <span className="pbook-kind">{kind}</span>
            {chip && <span className="pbook-chip">{chip}</span>}
          </div>
        </div>
      </div>
      <div className="pbook-shadow" />
    </div>
  );
}
