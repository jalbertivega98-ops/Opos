import { redirect } from "@/i18n/navigation";
import { normalizeGiftCode } from "@/lib/gifts/core";

/** Dirección corta de las tarjetas regalo: oposaprueba.com/canjear → /app/canjear (pide entrar). */
export default async function RedeemShortcut({
  params,
  searchParams,
}: PageProps<"/[locale]/canjear">) {
  const { locale } = await params;
  const sp = await searchParams;
  const code = normalizeGiftCode(typeof sp.codigo === "string" ? sp.codigo : "");
  redirect({ href: code ? `/app/canjear?codigo=${code}` : "/app/canjear", locale });
}
