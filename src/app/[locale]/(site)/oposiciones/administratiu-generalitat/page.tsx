import type { Metadata } from "next";
import { ComingSoonExamPage, comingSoonMetadata } from "@/components/coming-soon/sheet";

const SLUG = "administratiu-generalitat" as const;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/oposiciones/administratiu-generalitat">): Promise<Metadata> {
  const { locale } = await params;
  return comingSoonMetadata(SLUG, locale);
}

export default async function Page({
  params,
}: PageProps<"/[locale]/oposiciones/administratiu-generalitat">) {
  const { locale } = await params;
  return <ComingSoonExamPage slug={SLUG} locale={locale} />;
}
