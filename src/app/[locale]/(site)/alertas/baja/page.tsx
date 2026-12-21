import type { Metadata } from "next";
import { setRequestLocale } from "next-intl/server";
import { CallAlertUnsubscribeForm } from "@/components/calls/unsubscribe-form";
import { callCopy, type CallLocale } from "@/lib/calls/texts";

export const metadata: Metadata = { robots: { index: false, follow: false } };

/** La baja pide un clic: los antivirus que abren el enlace no dan de baja a nadie. */
export default async function CallAlertUnsubscribePage({
  params,
  searchParams,
}: PageProps<"/[locale]/alertas/baja">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const loc: CallLocale = locale === "ca" ? "ca" : "es";
  const copy = callCopy(loc);
  const sp = await searchParams;
  const subscriptionId = typeof sp.s === "string" ? sp.s : "";
  const token = typeof sp.t === "string" ? sp.t : "";
  return (
    <div className="mx-auto max-w-md space-y-4 px-4 py-16 text-center">
      <h1 className="text-2xl font-bold">{copy.unsubTitle}</h1>
      <p className="text-muted-foreground">{copy.unsubBody}</p>
      {subscriptionId && token ? (
        <div className="flex justify-center">
          <CallAlertUnsubscribeForm locale={loc} subscriptionId={subscriptionId} token={token} />
        </div>
      ) : (
        <p className="text-danger text-sm">{copy.unsubInvalid}</p>
      )}
    </div>
  );
}
