import { getTranslations } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { tr } from "@/lib/seo/exam-guides";
import { examTestResourceLabel } from "@/lib/seo/exam-test-content";
import { examResources, type ExamResourceKind } from "@/lib/seo/exam-resources";
import { getLawTest } from "@/lib/seo/law-tests";

/**
 * «Más sobre la oposición»: enlaces a las otras páginas gratis de la misma oposición
 * (ficha, test gratis, psicotécnicos, pruebas físicas, calculadora, entrevista y tests
 * por ley), sin la página actual. Enlaces internos con texto descriptivo (ADR-119).
 */
export async function ExamResourceLinks({
  slug,
  exam,
  locale,
  exclude,
}: {
  slug: string;
  /** Nombre corto de la oposición, ya localizado. */
  exam: string;
  locale: string;
  /** Tipos que no se enlazan: la página actual y los que ya tienen enlace propio. */
  exclude: ExamResourceKind[];
}) {
  const t = await getTranslations("seo.resources");
  const name = exam.replace(/\s*\([^)]*\)$/, "");
  const items = examResources(slug).filter((r) => !exclude.includes(r.kind));
  if (items.length === 0) return null;
  return (
    <section aria-labelledby="exam-resources" className="mt-12" data-testid="exam-resources">
      <h2 id="exam-resources" className="text-xl font-bold">
        {t("title", { exam: name })}
      </h2>
      <ul className="mt-3 flex flex-wrap gap-2">
        {items.map((r) => {
          const law = r.lawSlug ? getLawTest(r.lawSlug) : undefined;
          const label = law
            ? t("law", { law: tr(law.shortName, locale) })
            : r.kind === "test"
              ? examTestResourceLabel(name, locale)
              : t(r.kind as Exclude<ExamResourceKind, "test" | "law">, { exam: name });
          return (
            <li key={r.href}>
              <Link
                href={r.href}
                className="border-border hover:border-accent inline-block rounded-full border px-3 py-1 text-sm transition-colors"
              >
                {label}
              </Link>
            </li>
          );
        })}
      </ul>
    </section>
  );
}
