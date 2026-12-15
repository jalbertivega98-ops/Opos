import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { UnsubscribeForm } from "@/components/admin/campaign-forms";

/** Zona privada o sin contenido para buscadores (ADR-025). */
export const metadata: Metadata = { robots: { index: false, follow: false } };

/**
 * Baja de los correos de campaña (ADR-094). Pide un clic para que los
 * antivirus del correo, que abren los enlaces, no den de baja a nadie.
 */
export default async function UnsubscribePage({
  params,
  searchParams,
}: PageProps<"/[locale]/baja">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("unsubscribe");
  const sp = await searchParams;
  const u = typeof sp.u === "string" ? sp.u : "";
  const token = typeof sp.t === "string" ? sp.t : "";
  return (
    <div className="mx-auto max-w-md space-y-4 px-4 py-16 text-center">
      <h1 className="text-2xl font-bold">{t("title")}</h1>
      <p className="text-muted-foreground">{t("body")}</p>
      {u && token ? (
        <div className="flex justify-center">
          <UnsubscribeForm u={u} t={token} />
        </div>
      ) : (
        <p className="text-danger text-sm">{t("invalid")}</p>
      )}
    </div>
  );
}
