import type { Metadata } from "next";
import { ComingSoonExamPage, comingSoonMetadata } from "@/components/coming-soon/sheet";

const SLUG = "gestion-procesal" as const;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/oposiciones/gestion-procesal">): Promise<Metadata> {
  const { locale } = await params;
  return comingSoonMetadata(SLUG, locale);
}

export default async function Page({
  params,
}: PageProps<"/[locale]/oposiciones/gestion-procesal">) {
  const { locale } = await params;
  return <ComingSoonExamPage slug={SLUG} locale={locale} />;
}
