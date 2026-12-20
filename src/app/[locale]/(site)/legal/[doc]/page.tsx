import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { CookiePolicy, LegalNotice, PrivacyPolicy, SaleTerms } from "@/components/legal/legal-docs";
import { legalOwner } from "@/lib/legal/owner";
import { pageMetadata } from "@/lib/seo/site";

const DOCS = {
  "aviso-legal": { key: "notice", Body: LegalNotice },
  condiciones: { key: "terms", Body: SaleTerms },
  privacidad: { key: "privacy", Body: PrivacyPolicy },
  cookies: { key: "cookies", Body: CookiePolicy },
} as const;

/** Descripciones propias: las legales no deben heredar el texto genérico del sitio. */
const LEGAL_DESCRIPTION = {
  "aviso-legal": {
    es: "Aviso legal de OPOSAPRUEBA: titular, condiciones de uso del sitio y datos de contacto.",
    ca: "Avís legal d'OPOSAPRUEBA: titular, condicions d'ús del lloc i dades de contacte.",
  },
  condiciones: {
    es: "Condiciones de contratación de OPOSAPRUEBA: planes, pagos, desistimiento y acceso al contenido.",
    ca: "Condicions de contractació d'OPOSAPRUEBA: plans, pagaments, desistiment i accés al contingut.",
  },
  privacidad: {
    es: "Política de privacidad de OPOSAPRUEBA: datos de la cuenta, pagos y derechos de las personas usuarias.",
    ca: "Política de privacitat d'OPOSAPRUEBA: dades del compte, pagaments i drets de les persones usuàries.",
  },
  cookies: {
    es: "Política de cookies de OPOSAPRUEBA: cookies técnicas y medición de visitas sin cookies publicitarias.",
    ca: "Política de galetes d'OPOSAPRUEBA: galetes tècniques i mesura de visites sense galetes publicitàries.",
  },
} as const;
type DocSlug = keyof typeof DOCS;
const isDoc = (d: string): d is DocSlug => d in DOCS;

export function generateStaticParams() {
  return Object.keys(DOCS).map((doc) => ({ doc }));
}

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/legal/[doc]">): Promise<Metadata> {
  const { locale, doc } = await params;
  if (!isDoc(doc)) return {};
  const t = await getTranslations({ locale, namespace: "footer" });
  const description = LEGAL_DESCRIPTION[doc];
  return pageMetadata({
    path: `/legal/${doc}`,
    locale,
    title: t(DOCS[doc].key),
    description: locale === "ca" ? description.ca : description.es,
    index: false,
  });
}

/**
 * Textos legales (src/components/legal/legal-docs.tsx). Los datos del titular
 * vienen de `legalOwner()` (marca OPOSAPRUEBA por defecto).
 */
export default async function LegalPage({ params }: PageProps<"/[locale]/legal/[doc]">) {
  const { locale, doc } = await params;
  setRequestLocale(locale);
  if (!isDoc(doc)) notFound();
  const t = await getTranslations("footer");
  const owner = legalOwner();
  const { key, Body } = DOCS[doc];
  return (
    <article className="text-foreground/90 mx-auto max-w-3xl px-4 py-12 leading-relaxed [&_a]:underline [&_li]:mt-1 [&_ol]:list-decimal [&_ol]:pl-6 [&_p]:mt-3 [&_ul]:list-disc [&_ul]:pl-6">
      <h1 className="text-foreground text-3xl font-bold">{t(key)}</h1>
      {locale === "ca" && <p className="text-muted-foreground text-sm">{t("spanishOnly")}</p>}
      <Body owner={owner} />
      <p className="text-muted-foreground mt-10 text-sm">{t("updated")}</p>
    </article>
  );
}
