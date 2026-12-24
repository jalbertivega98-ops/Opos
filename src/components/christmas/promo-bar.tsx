import { getTranslations } from "next-intl/server";
import { Gift } from "lucide-react";
import { Link } from "@/i18n/navigation";
import { firstMonthOfferActive } from "@/lib/billing/core";
import { PromoGate } from "./promo-gate";
import { PromoMarquee } from "./promo-marquee";

/** Franja de la promo de Navidad en todas las páginas públicas (ADR-094); el texto se desplaza (ADR-118). */
export async function ChristmasPromoBar() {
  if (!firstMonthOfferActive()) return null;
  const t = await getTranslations("christmas");
  return (
    <PromoGate>
      <div className="christmas-bar text-sm text-white" data-testid="christmas-bar">
        <PromoMarquee labels={{ pause: t("barPause"), play: t("barPlay") }}>
          <span aria-hidden>🎄</span>
          <span className="hidden sm:inline">
            {t.rich("bar", { b: (c) => <b className="text-[#ffd166]">{c}</b> })}
          </span>
          <span className="sm:hidden">
            {t.rich("barShort", { b: (c) => <b className="text-[#ffd166]">{c}</b> })}
          </span>
          <Link
            href="/#navidad"
            className="font-semibold underline decoration-[#ffd166] decoration-2 underline-offset-4 hover:text-[#ffd166]"
          >
            {t("barCta")}
          </Link>
          <span className="hidden sm:inline" aria-hidden>
            ·
          </span>
          <Link
            href="/regalo"
            className="hidden items-center gap-1 font-semibold underline decoration-white/40 underline-offset-4 hover:text-[#ffd166] sm:inline-flex"
          >
            <Gift className="size-4" aria-hidden />
            {t("barGift")}
          </Link>
        </PromoMarquee>
      </div>
    </PromoGate>
  );
}
