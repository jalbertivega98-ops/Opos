import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getFormatter, getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { PrintButton } from "@/components/gifts/print-button";
import { requireUser } from "@/lib/auth/session";
import { myGift } from "@/lib/gifts/queries";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/regalos/[id]/tarjeta">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "gifts.mine" });
  return { title: t("print"), robots: { index: false } };
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/**
 * Tarjeta regalo para imprimir (A5 horizontal). Al imprimir solo sale la tarjeta
 * (regla `.gift-print` en globals.css); el resto de la página se oculta.
 */
export default async function GiftCardPage({
  params,
}: PageProps<"/[locale]/app/regalos/[id]/tarjeta">) {
  const { locale, id } = await params;
  setRequestLocale(locale);
  const { user } = await requireUser(locale, `/app/regalos/${id}/tarjeta`);
  if (!UUID.test(id)) notFound();
  const gift = await myGift(user.id, id);
  if (!gift || gift.status === "void") notFound();
  const t = await getTranslations("gifts.card");
  const format = await getFormatter();
  const date = format.dateTime(new Date(gift.expires_at), { dateStyle: "short" });

  return (
    <div className="mx-auto max-w-4xl">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-3 print:hidden">
        <Link href="/app/regalos" className="text-accent text-sm hover:underline">
          ← {t("back")}
        </Link>
        <PrintButton label={t("print")} />
      </div>
      <p className="text-muted-foreground mb-4 text-sm print:hidden">{t("printHint")}</p>

      <div className="gift-print-wrap overflow-x-auto">
        <article
          className="gift-print relative flex aspect-[210/148] w-full min-w-[640px] flex-col overflow-hidden rounded-2xl bg-[#0b2545] p-[7%] text-white print:rounded-none"
          data-testid="gift-printable"
        >
          <div
            aria-hidden
            className="absolute inset-0 bg-[linear-gradient(rgba(255,255,255,.05)_1px,transparent_1px),linear-gradient(90deg,rgba(255,255,255,.05)_1px,transparent_1px)] bg-[size:4%_5.6%]"
          />
          <div aria-hidden className="absolute top-0 right-[21%] bottom-0 w-[4.8%] bg-[#2dd4bf]" />
          <div aria-hidden className="absolute top-[71%] right-0 left-0 h-[6.8%] bg-[#2dd4bf]" />
          <div
            aria-hidden
            className="absolute top-[62%] right-[14%] text-[min(12vw,110px)] leading-none"
          >
            🎀
          </div>

          <div className="font-display relative flex items-center gap-2 text-xl font-extrabold tracking-tight">
            <svg viewBox="0 0 32 32" className="size-8" aria-hidden>
              <rect width="32" height="32" rx="9" fill="#fff" />
              <path
                d="M9 22 L16 9 L23 22"
                fill="none"
                stroke="#0b2545"
                strokeWidth="3"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
              <path d="M12.5 17.5 H19.5" stroke="#086e65" strokeWidth="3" strokeLinecap="round" />
            </svg>
            <span>
              OPOS<span className="text-[#2dd4bf]">APRUEBA</span>
            </span>
          </div>
          <p className="relative mt-[4%] text-xs font-bold tracking-[0.2em] text-[#ffd166] uppercase sm:text-sm">
            {t("label", { months: gift.months })}
          </p>
          <h1 className="font-display relative mt-2 max-w-[60%] text-3xl leading-tight font-bold sm:text-5xl">
            {t("title")}
          </h1>
          <p className="relative mt-3 max-w-[58%] text-sm text-[#bccae0] sm:text-base">
            {gift.message ?? t("body")}
          </p>
          {(gift.recipient_name || gift.sender_name) && (
            <p className="relative mt-4 flex gap-6 text-sm sm:text-base">
              {gift.recipient_name && (
                <span>
                  {t("to")}: <b className="font-semibold">{gift.recipient_name}</b>
                </span>
              )}
              {gift.sender_name && (
                <span>
                  {t("from")}: <b className="font-semibold">{gift.sender_name}</b>
                </span>
              )}
            </p>
          )}
          <div className="absolute bottom-[8%] left-[7%] w-[57%] rounded-xl bg-white px-[3%] py-[2.5%] text-[#0b2545]">
            <p className="text-[10px] font-bold tracking-[0.15em] text-[#45556d] uppercase">
              {t("code")}
            </p>
            <p className="font-mono text-xl font-bold tracking-wider sm:text-3xl">{gift.code}</p>
            <p className="mt-1 text-[11px] text-[#45556d] sm:text-xs">
              {t("where", { url: "oposaprueba.com/canjear", date })}
            </p>
          </div>
        </article>
      </div>
    </div>
  );
}
