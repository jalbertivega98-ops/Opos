import type { Metadata } from "next";
import { getFormatter, getTranslations, setRequestLocale } from "next-intl/server";
import { Mail, Printer } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Button } from "@/components/ui/button";
import { Badge, Card, EmptyState } from "@/components/ui/card";
import { Alert } from "@/components/ui/form";
import { CopyCode, PersonalizeGiftForm, SendGiftEmailForm } from "@/components/gifts/gift-forms";
import { requireUser } from "@/lib/auth/session";
import { checkoutReturnNotice } from "@/lib/billing/checkout-return";
import { publicEnv } from "@/lib/env";
import { giftMailto, giftSendOptions, redeemUrl } from "@/lib/gifts/core";
import { giftEmailEnabled } from "@/lib/gifts/email";
import { myGifts } from "@/lib/gifts/queries";

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/app/regalos">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "gifts.mine" });
  return { title: t("title"), robots: { index: false } };
}

/** «Mis regalos» (ADR-081): códigos comprados, tarjeta imprimible y correo listo para enviar. */
export default async function MyGiftsPage({
  params,
  searchParams,
}: PageProps<"/[locale]/app/regalos">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const sp = await searchParams;
  const { user } = await requireUser(locale, "/app/regalos");
  const t = await getTranslations("gifts.mine");
  const tp = await getTranslations("gifts.page");
  const format = await getFormatter();
  const [notice, gifts] = await Promise.all([checkoutReturnNotice(sp, user.id), myGifts(user.id)]);
  const emailOn = giftEmailEnabled();
  const whens = giftSendOptions(new Date()).map((o) => o.when);
  const date = (iso: string) => format.dateTime(new Date(iso), { dateStyle: "long" });

  return (
    <div className="mx-auto max-w-3xl">
      <h1 className="text-2xl font-bold sm:text-3xl">{t("title")}</h1>
      <p className="text-muted-foreground mt-2">{t("lead")}</p>
      {notice === "ok" && (
        <Alert tone="success" className="mt-4">
          <span data-testid="gift-paid">{t("paid")}</span>
        </Alert>
      )}
      {notice === "pendiente" && (
        <Alert tone="info" className="mt-4">
          {t("pending")}
        </Alert>
      )}

      {gifts.length === 0 ? (
        <div className="mt-6">
          <EmptyState
            title={t("empty")}
            action={
              <Button asChild variant="accent">
                <Link href="/regalo">{t("buyOne")}</Link>
              </Button>
            }
          />
        </div>
      ) : (
        <ul className="mt-6 space-y-4" data-testid="my-gifts">
          {gifts.map((g) => {
            const url = redeemUrl(publicEnv.NEXT_PUBLIC_SITE_URL, locale, g.code);
            const mailto = giftMailto({
              subject: t("emailSubject", { months: g.months }),
              body: t("emailBody", {
                months: g.months,
                code: g.code,
                url,
                date: date(g.expires_at),
                to: g.recipient_name ? ` ${g.recipient_name}` : "",
                message: g.message ? `${g.message}\n\n` : "",
                from: g.sender_name ?? "",
              }),
            });
            return (
              <li key={g.id}>
                <Card className="space-y-4 p-5" data-testid="my-gift">
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <div>
                      <p className="text-muted-foreground text-xs font-semibold tracking-widest uppercase">
                        {t("code")}
                      </p>
                      <p
                        className="font-mono text-xl font-bold tracking-wider"
                        data-testid="gift-code"
                      >
                        {g.code}
                      </p>
                      <p className="text-muted-foreground text-sm">
                        {tp("months", { months: g.months })}
                        {g.status === "active"
                          ? ` · ${t("validUntil", { date: date(g.expires_at) })}`
                          : null}
                      </p>
                    </div>
                    <Badge>
                      {g.status === "redeemed"
                        ? t("status.redeemed", { date: date(g.redeemed_at ?? g.created_at) })
                        : t(`status.${g.status}`)}
                    </Badge>
                  </div>
                  {g.status === "active" && (
                    <>
                      <PersonalizeGiftForm
                        id={g.id}
                        to={g.recipient_name ?? ""}
                        from={g.sender_name ?? ""}
                        message={g.message ?? ""}
                      />
                      {emailOn && <SendGiftEmailForm id={g.id} whens={whens} />}
                      {g.email_count > 0 && (
                        <p className="text-muted-foreground text-xs">
                          {t("sentCount", { count: g.email_count })}
                        </p>
                      )}
                      <div className="flex flex-wrap gap-2">
                        <Button asChild variant="accent" size="sm">
                          <Link href={`/app/regalos/${g.id}/tarjeta`} data-testid="gift-print">
                            <Printer aria-hidden />
                            {t("print")}
                          </Link>
                        </Button>
                        <Button asChild variant="outline" size="sm">
                          <a href={mailto} data-testid="gift-email">
                            <Mail aria-hidden />
                            {emailOn ? t("orMailto") : t("email")}
                          </a>
                        </Button>
                        <CopyCode code={g.code} />
                      </div>
                      <p className="text-muted-foreground text-xs">{t("emailHint")}</p>
                    </>
                  )}
                </Card>
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}
