import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { OnboardingForm } from "@/components/onboarding-form";
import { listExamBodies, localized } from "@/lib/catalog/queries";
import { getSession } from "@/lib/auth/session";
import { psychoParam } from "@/lib/paths";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/onboarding">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "onboarding" });
  return { title: t("title"), robots: { index: false } };
}

export default async function OnboardingPage({
  params,
  searchParams,
}: PageProps<"/[locale]/app/onboarding">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const { exam, psico } = await searchParams;
  const t = await getTranslations();
  const [exams, { user, profile }] = await Promise.all([listExamBodies({}, 500), getSession()]);
  // El enlace del correo de confirmación llega sin consulta: lo elegido antes de
  // registrarse se guarda en los metadatos de la cuenta (ADR-089).
  const meta = (user?.user_metadata ?? {}) as Record<string, unknown>;
  const pick = (v: unknown) => (typeof v === "string" ? v : undefined);
  const wantedExam = pick(exam) ?? pick(meta.signup_exam);
  const psycho = psychoParam(pick(psico) ?? pick(meta.signup_psycho));
  const options = exams.map((e) => ({
    slug: e.slug,
    label: localized(locale, e.name, e.name_ca),
    availability: e.availability,
    group: t(`category.${e.category}`),
  }));
  const initialExam =
    wantedExam && options.some((o) => o.slug === wantedExam) ? wantedExam : undefined;
  return (
    <div className="mx-auto max-w-2xl">
      <h1 className="text-3xl font-bold">{t("onboarding.title")}</h1>
      <div className="mt-8">
        <OnboardingForm
          exams={options}
          initialExam={initialExam}
          initialName={profile?.display_name ?? undefined}
          psycho={psycho}
        />
      </div>
    </div>
  );
}
