import type { MetadataRoute } from "next";
import { locales } from "@/i18n/routing";
import { listPublicExams, isExamIndexable } from "@/lib/seo/catalog";
import { examPsychoSlugs } from "@/lib/seo/exam-psycho";
import { getExamGuide } from "@/lib/seo/exam-guides";
import { physicalGuides } from "@/lib/seo/physical-tests";
import { scoreCalculators } from "@/lib/seo/score-calculators";
import { lawTests } from "@/lib/seo/law-tests";
import { psychoGuides } from "@/lib/seo/psycho-guides";
import { ABOUT_REVIEWED_ON, STATIC_REVIEWED_ON } from "@/lib/seo/dates";
import { CALENDAR_REVIEWED_ON } from "@/lib/seo/call-calendar";
import { COMPARE_REVIEWED_ON, COMPARE_SLUGS } from "@/lib/seo/exam-compare";
import { SIMULACROS_HUB_REVIEWED_ON } from "@/lib/seo/simulacros-hub";
import { absoluteUrl } from "@/lib/seo/site";
import { INTERVIEW_CORPS } from "@/lib/interview/corps";
import {
  examSampleQuestions,
  packSampleQuestions,
  SAMPLE_MIN,
} from "@/lib/learning/sample/queries";

// Se regenera cada hora para recoger oposiciones que pasen a «disponible».
export const revalidate = 3600;

type Entry = MetadataRoute.Sitemap[number];

/** Una entrada por idioma, cada una con sus alternativas hreflang y x-default (como el HTML). */
function entries(
  path: string,
  opts: Pick<Entry, "changeFrequency" | "priority" | "lastModified"> = {},
): MetadataRoute.Sitemap {
  const languages: Record<string, string> = Object.fromEntries(
    locales.map((l) => [l, absoluteUrl(path, l)]),
  );
  languages["x-default"] = absoluteUrl(path, "es");
  return locales.map((l) => ({
    url: absoluteUrl(path, l),
    alternates: { languages },
    ...opts,
  }));
}

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const exams = (await listPublicExams()).filter(isExamIndexable);
  // Test gratis sin registro (ADR-041): solo si hay preguntas suficientes.
  const withSample = (
    await Promise.all(
      exams.map(async (e) =>
        (await examSampleQuestions(e.slug, "es")).length >= SAMPLE_MIN ? e.slug : null,
      ),
    )
  ).filter((s): s is string => s !== null);
  // Tests por ley con pack gratis propio (ADR-077): solo si el pack tiene preguntas suficientes.
  const withPack = (
    await Promise.all(
      lawTests()
        .map((l) => l.packSlug)
        .filter((p): p is string => !!p)
        .map(async (p) => ((await packSampleQuestions(p, "es")).length >= SAMPLE_MIN ? p : null)),
    )
  ).filter((s): s is string => s !== null);
  const publishedLawTests = lawTests().filter((l) =>
    l.packSlug ? withPack.includes(l.packSlug) : withSample.includes(l.sourceExam),
  );
  const reviewed = (slug: string) => getExamGuide(slug)?.verifiedOn ?? STATIC_REVIEWED_ON;
  return [
    ...entries("/", { changeFrequency: "weekly", priority: 1, lastModified: STATIC_REVIEWED_ON }),
    ...entries("/oposiciones", {
      changeFrequency: "weekly",
      priority: 0.9,
      lastModified: STATIC_REVIEWED_ON,
    }),
    ...entries("/como-trabajamos", {
      changeFrequency: "monthly",
      priority: 0.5,
      lastModified: ABOUT_REVIEWED_ON,
    }),
    ...entries("/calculadora-probabilidad-temas", {
      changeFrequency: "monthly",
      priority: 0.6,
      lastModified: STATIC_REVIEWED_ON,
    }),
    ...entries("/regalo", {
      changeFrequency: "monthly",
      priority: 0.4,
      lastModified: STATIC_REVIEWED_ON,
    }),
    ...entries("/calendario-convocatorias", {
      changeFrequency: "weekly",
      priority: 0.8,
      lastModified: CALENDAR_REVIEWED_ON,
    }),
    ...entries("/comparar", {
      changeFrequency: "monthly",
      priority: 0.7,
      lastModified: COMPARE_REVIEWED_ON,
    }),
    ...COMPARE_SLUGS.flatMap((slug) =>
      entries(`/comparar/${slug}`, {
        changeFrequency: "monthly",
        priority: 0.7,
        lastModified: COMPARE_REVIEWED_ON,
      }),
    ),
    ...entries("/simulacros", {
      changeFrequency: "weekly",
      priority: 0.8,
      lastModified: SIMULACROS_HUB_REVIEWED_ON,
    }),
    // Índice de tests por ley (ADR-078): solo si hay alguno publicado.
    ...(publishedLawTests.length > 0
      ? entries("/test", {
          changeFrequency: "weekly",
          priority: 0.7,
          lastModified: STATIC_REVIEWED_ON,
        })
      : []),
    ...exams.flatMap((e) =>
      entries(`/oposiciones/${e.slug}`, {
        changeFrequency: "weekly",
        priority: 0.8,
        lastModified: getExamGuide(e.slug)?.verifiedOn ?? e.updated_at ?? STATIC_REVIEWED_ON,
      }),
    ),
    ...withSample.flatMap((slug) =>
      entries(`/oposiciones/${slug}/test`, {
        changeFrequency: "daily",
        priority: 0.8,
        lastModified: reviewed(slug),
      }),
    ),
    // Tests por ley (ADR-076): solo si su oposición de origen tiene test gratis.
    ...publishedLawTests.flatMap((l) =>
      entries(`/test/${l.slug}`, {
        changeFrequency: "daily",
        priority: 0.8,
        lastModified: l.verifiedOn,
      }),
    ),
    ...scoreCalculators()
      .filter((c) => exams.some((e) => e.slug === c.examSlug))
      .flatMap((c) =>
        entries(`/oposiciones/${c.examSlug}/calcular-nota`, {
          changeFrequency: "monthly",
          priority: 0.7,
          lastModified: getExamGuide(c.examSlug)?.verifiedOn ?? STATIC_REVIEWED_ON,
        }),
      ),
    ...physicalGuides()
      .filter((g) => exams.some((e) => e.slug === g.examSlug))
      .flatMap((g) =>
        entries(`/oposiciones/${g.examSlug}/prueba-fisica`, {
          changeFrequency: "weekly",
          priority: 0.8,
          lastModified: g.verifiedOn,
        }),
      ),
    ...examPsychoSlugs()
      .filter((slug) => exams.some((e) => e.slug === slug))
      .flatMap((slug) =>
        entries(`/oposiciones/${slug}/psicotecnicos`, {
          changeFrequency: "weekly",
          priority: 0.8,
          lastModified: reviewed(slug),
        }),
      ),
    // Entrevista y test de personalidad por cuerpo (ADR-101).
    ...entries("/entrevista", {
      changeFrequency: "monthly",
      priority: 0.7,
      lastModified: STATIC_REVIEWED_ON,
    }),
    ...INTERVIEW_CORPS.flatMap((c) =>
      entries(`/entrevista/${c.slug}`, {
        changeFrequency: "monthly",
        priority: 0.7,
        lastModified: STATIC_REVIEWED_ON,
      }),
    ),
    ...entries("/psicotecnicos", {
      changeFrequency: "monthly",
      priority: 0.8,
      lastModified: STATIC_REVIEWED_ON,
    }),
    ...entries("/psicotecnicos/pdf", {
      changeFrequency: "monthly",
      priority: 0.7,
      lastModified: STATIC_REVIEWED_ON,
    }),
    ...psychoGuides().flatMap((g) =>
      entries(`/psicotecnicos/${g.slug}`, {
        changeFrequency: "monthly",
        priority: 0.7,
        lastModified: STATIC_REVIEWED_ON,
      }),
    ),
  ];
}
