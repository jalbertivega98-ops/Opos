import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Gift } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { Card } from "@/components/ui/card";
import { BuyForm } from "@/components/billing/buy-form";
import { billingStatus } from "@/lib/billing/queries";
import { giftCards } from "@/lib/gifts/queries";
import { pageMetadata } from "@/lib/seo/site";
import { formatPrice } from "@/lib/store/schema";
import { premiumInfo } from "@/lib/store/queries";

const PATH = "/regalo";

// Precios de la BD: se renuevan cada hora (ISR).
export const revalidate = 3600;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/regalo">): Promise<Metadata> {
  const { locale } = await params;
  const t = await getTranslations({ locale, namespace: "gifts.meta" });
  return pageMetadata({ path: PATH, locale, title: t("title"), description: t("description") });
}

/** Tarjetas regalo de Premium (ADR-081): se compran aquí y se canjean en /app/canjear. */
export default async function GiftPage({ params }: PageProps<"/[locale]/regalo">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("gifts.page");
  const [cards, premium] = await Promise.all([giftCards(locale), premiumInfo()]);
  const billing = billingStatus();
  const monthly = premium.cents;

  return (
    <div className="mx-auto max-w-4xl px-4 py-10 sm:py-14">
      <p className="text-accent text-sm font-semibold tracking-widest uppercase">{t("eyebrow")}</p>
      <h1 className="mt-2 text-3xl font-bold sm:text-4xl">{t("title")}</h1>
      <p className="text-muted-foreground mt-3 max-w-2xl text-lg">{t("lead")}</p>

      <div className="mt-8 grid gap-4 sm:grid-cols-2" data-testid="gift-cards">
        {cards.map((c) => {
          const perMonth = c.price ? Math.round(c.price.amount_cents / c.months) : null;
          const save =
            monthly && perMonth && perMonth < monthly
              ? Math.round((1 - perMonth / monthly) * 100)
              : null;
          return (
            <Card key={c.slug} className="flex flex-col gap-4 p-6" data-testid="gift-card">
              <div className="flex items-center gap-3">
                <span className="bg-accent-soft text-accent grid size-11 place-items-center rounded-xl">
                  <Gift aria-hidden className="size-6" />
                </span>
                <div>
                  <h2 className="text-xl font-bold">{t("months", { months: c.months })}</h2>
                  {c.price && (
                    <p className="text-muted-foreground text-sm">
                      {formatPrice(c.price.amount_cents, locale)}
                      {c.months > 1 && perMonth
                        ? ` · ${t("perMonth", { price: formatPrice(perMonth, locale) })}`
                        : ""}
                      {save && save >= 5 ? ` · ${t("save", { percent: save })}` : ""}
                    </p>
                  )}
                </div>
              </div>
              {c.description && <p className="text-sm">{c.description}</p>}
              <div className="mt-auto">
                {c.price && billing.enabled ? (
                  <BuyForm
                    slug={c.slug}
                    back={PATH}
                    label={t("buy", { price: formatPrice(c.price.amount_cents, locale) })}
                    testMode={billing.testMode}
                    consentLabel={t("consent")}
                  />
                ) : (
                  <p className="text-muted-foreground text-sm">{t("soon")}</p>
                )}
              </div>
            </Card>
          );
        })}
        {cards.length === 0 && <p className="text-muted-foreground">{t("soon")}</p>}
      </div>
      <p className="text-muted-foreground mt-3 text-sm">{t("needAccount")}</p>

      <section aria-labelledby="gift-how" className="mt-12">
        <h2 id="gift-how" className="text-2xl font-bold">
          {t("how")}
        </h2>
        <ol className="mt-4 grid gap-3 sm:grid-cols-3">
          {(["step1", "step2", "step3"] as const).map((k, i) => (
            <li key={k} className="border-border rounded-xl border p-4">
              <span className="text-accent font-display text-2xl font-bold">{i + 1}</span>
              <p className="mt-1 text-sm">{t(k)}</p>
            </li>
          ))}
        </ol>
      </section>

      <section aria-labelledby="gift-faq" className="mt-12">
        <h2 id="gift-faq" className="text-2xl font-bold">
          {t("faqTitle")}
        </h2>
        <dl className="mt-4 space-y-4">
          {(["faq1", "faq2", "faq3"] as const).map((k) => (
            <div key={k}>
              <dt className="font-semibold">{t(`${k}q`)}</dt>
              <dd className="text-foreground/90 mt-1">{t(`${k}a`)}</dd>
            </div>
          ))}
        </dl>
      </section>

      <p className="mt-10">
        <Link
          href="/app/canjear"
          className="text-accent font-medium underline-offset-2 hover:underline"
          data-testid="gift-redeem-link"
        >
          {t("redeemCta")}
        </Link>
      </p>
    </div>
  );
}
