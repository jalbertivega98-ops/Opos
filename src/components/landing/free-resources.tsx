import { getTranslations } from "next-intl/server";
import { ArrowRight, Brain, Calculator, Dumbbell, FileText } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Card } from "@/components/ui/card";
import { IconBadge } from "@/components/ui/icon-badge";
import { examShortName, getExamGuide, tr } from "@/lib/seo/exam-guides";
import { examPsychoSlugs } from "@/lib/seo/exam-psycho";
import { lawNamespace, lawTests } from "@/lib/seo/law-tests";
import { lawQuestions, lawTestIsReady } from "@/lib/seo/law-test-questions";
import { physicalGuides } from "@/lib/seo/physical-tests";
import { scoreCalculators } from "@/lib/seo/score-calculators";

type Item = { href: string; label: string };

/** Nombre corto sin el paréntesis final («(agente)»), como en los títulos (ADR-075). */
const shortName = (slug: string, locale: string) => {
  const g = getExamGuide(slug);
  return g ? examShortName(g, locale).replace(/\s*\([^)]*\)$/, "") : undefined;
};

/**
 * Portada: «Gratis y sin registro» (ADR-086). Enlaza desde el cuerpo de la portada las
 * páginas gratuitas que ya existen (tests por ley, psicotécnicos por oposición, pruebas
 * físicas y calculadoras). Solo lista lo publicado: los tests por ley, si tienen preguntas.
 */
export async function FreeResources({ locale }: { locale: string }) {
  const t = await getTranslations("landing.freeTools");
  const tAll = await getTranslations();

  const laws = (
    await Promise.all(
      lawTests().map(async (l) => ({ l, n: (await lawQuestions(l, locale)).length })),
    )
  )
    .filter(({ n }) => lawTestIsReady(n))
    .map(({ l }) => ({
      href: `/test/${l.slug}`,
      label: tAll(`${lawNamespace(l)}.h1`, { law: tr(l.shortName, locale) }),
    }));

  const named = (slugs: string[], path: (s: string) => string, key: string): Item[] =>
    slugs.flatMap((slug) => {
      const exam = shortName(slug, locale);
      return exam ? [{ href: path(slug), label: t(key, { exam }) }] : [];
    });

  const groups: { id: string; title: string; icon: typeof Brain; items: Item[]; all?: Item }[] = [
    {
      id: "tests",
      title: t("tests"),
      icon: FileText,
      items: laws,
      all: { href: "/test", label: t("allTests") },
    },
    {
      id: "psycho",
      title: t("psycho"),
      icon: Brain,
      items: [
        { href: "/psicotecnicos/pdf", label: t("psychoPdf") },
        ...named(examPsychoSlugs(), (s) => `/oposiciones/${s}/psicotecnicos`, "psychoOf"),
      ],
      all: { href: "/psicotecnicos", label: t("allPsycho") },
    },
    {
      id: "physical",
      title: t("physical"),
      icon: Dumbbell,
      items: named(
        physicalGuides().map((g) => g.examSlug),
        (s) => `/oposiciones/${s}/prueba-fisica`,
        "physicalOf",
      ),
    },
    {
      id: "calc",
      title: t("calc"),
      icon: Calculator,
      items: [
        ...named(
          scoreCalculators().map((c) => c.examSlug),
          (s) => `/oposiciones/${s}/calcular-nota`,
          "calcOf",
        ),
        { href: "/calculadora-probabilidad-temas", label: t("topicCalc") },
      ],
    },
  ];

  return (
    <div className="mt-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-4 2xl:gap-6">
      {groups
        .filter((g) => g.items.length > 0)
        .map(({ id, title, icon, items, all }) => (
          <Card key={id} className="flex flex-col p-5" data-testid={`free-${id}`}>
            <h3 className="flex items-center gap-3 font-semibold">
              <IconBadge icon={icon} />
              {title}
            </h3>
            <ul className="mt-4 grid gap-2 text-sm">
              {items.map((it) => (
                <li key={it.href}>
                  <Link
                    href={it.href}
                    className="hover:text-accent underline-offset-4 hover:underline"
                  >
                    {it.label}
                  </Link>
                </li>
              ))}
            </ul>
            {all && (
              <Link
                href={all.href}
                className="text-accent mt-auto inline-flex items-center gap-1 pt-4 text-sm font-medium hover:underline"
              >
                {all.label} <ArrowRight className="size-4" aria-hidden />
              </Link>
            )}
          </Card>
        ))}
    </div>
  );
}
