import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Card } from "@/components/ui/card";
import { RedeemGiftForm } from "@/components/gifts/gift-forms";
import { requireUser } from "@/lib/auth/session";
import { getPrimaryExamSlug } from "@/lib/learning/plan-queries";
import { normalizeGiftCode } from "@/lib/gifts/core";
import { premiumChoices } from "@/lib/gifts/queries";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/canjear">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "gifts.redeem" });
  return { title: t("title"), robots: { index: false } };
}

/** Canjear un código regalo (ADR-081). El código puede llegar en ?codigo= desde el correo. */
export default async function RedeemPage({
  params,
  searchParams,
}: PageProps<"/[locale]/app/canjear">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const sp = await searchParams;
  await requireUser(locale, "/app/canjear");
  const t = await getTranslations("gifts.redeem");
  const [choices, examSlug] = await Promise.all([premiumChoices(locale), getPrimaryExamSlug()]);
  const raw = typeof sp.codigo === "string" ? sp.codigo : "";
  const code = normalizeGiftCode(raw) ?? "";
  const defaultProduct = choices.find((c) => c.slug === examSlug)?.id;

  return (
    <div className="mx-auto max-w-xl">
      <h1 className="text-2xl font-bold sm:text-3xl">{t("title")}</h1>
      <p className="text-muted-foreground mt-2">{t("lead")}</p>
      <Card className="mt-6 p-5 sm:p-6">
        <RedeemGiftForm
          code={code}
          choices={choices.map(({ id, name }) => ({ id, name }))}
          defaultProduct={defaultProduct}
        />
      </Card>
    </div>
  );
}
