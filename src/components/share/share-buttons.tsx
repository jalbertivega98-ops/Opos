"use client";

import { useState, useSyncExternalStore } from "react";
import { useTranslations } from "next-intl";
import { Check, Link2, MessageCircle, Send, Share2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { shareUrl, telegramHref, whatsappHref } from "@/lib/analytics/share";

const noopSubscribe = () => () => {};

/**
 * Botones para compartir un resultado o una página (ADR-132): WhatsApp,
 * Telegram, copiar enlace y, en móvil, el menú nativo de compartir.
 * Los enlaces llevan utm_source/utm_campaign para medir lo que traen.
 */
export function ShareButtons({
  text,
  campaign,
  title,
  testId = "share-buttons",
}: {
  text: string;
  campaign: string;
  title?: string;
  testId?: string;
}) {
  const t = useTranslations("share");
  // En el servidor no hay URL: los botones aparecen al hidratar.
  const pageUrl = useSyncExternalStore(
    noopSubscribe,
    () => window.location.href,
    () => null,
  );
  const canNativeShare = useSyncExternalStore(
    noopSubscribe,
    () => typeof navigator.share === "function",
    () => false,
  );
  const [copied, setCopied] = useState(false);

  if (!pageUrl) return null;
  const url = pageUrl;

  async function copy() {
    try {
      await navigator.clipboard.writeText(`${text} ${shareUrl(url, "copy", campaign)}`);
      setCopied(true);
      setTimeout(() => setCopied(false), 2500);
    } catch {
      setCopied(false);
    }
  }

  async function nativeShare() {
    try {
      await navigator.share({ text, url: shareUrl(url, "native", campaign) });
    } catch {
      // La persona ha cerrado el menú: no hay nada que hacer.
    }
  }

  return (
    <div className="space-y-2" data-testid={testId}>
      <p className="text-sm font-semibold">{title ?? t("title")}</p>
      <div className="flex flex-wrap gap-2">
        <Button asChild variant="outline" size="sm">
          <a
            href={whatsappHref(text, shareUrl(url, "whatsapp", campaign))}
            target="_blank"
            rel="noopener noreferrer"
            data-testid={`${testId}-whatsapp`}
          >
            <MessageCircle aria-hidden /> {t("whatsapp")}
          </a>
        </Button>
        <Button asChild variant="outline" size="sm">
          <a
            href={telegramHref(text, shareUrl(url, "telegram", campaign))}
            target="_blank"
            rel="noopener noreferrer"
            data-testid={`${testId}-telegram`}
          >
            <Send aria-hidden /> {t("telegram")}
          </a>
        </Button>
        <Button variant="outline" size="sm" onClick={copy} data-testid={`${testId}-copy`}>
          {copied ? <Check aria-hidden /> : <Link2 aria-hidden />}
          {copied ? t("copied") : t("copy")}
        </Button>
        {canNativeShare && (
          <Button variant="outline" size="sm" onClick={nativeShare}>
            <Share2 aria-hidden /> {t("more")}
          </Button>
        )}
      </div>
      <p className="sr-only" aria-live="polite">
        {copied ? t("copied") : ""}
      </p>
    </div>
  );
}
