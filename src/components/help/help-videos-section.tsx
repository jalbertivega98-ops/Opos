import { getTranslations } from "next-intl/server";
import { HelpVideo } from "@/components/help/help-video";
import { FAQ_VIDEOS } from "@/lib/help/videos";

/** «¿Tienes dudas?»: vídeos cortos con lo común de la academia (portada, ADR-055). */
export async function HelpVideosSection({ locale }: { locale: string }) {
  const t = await getTranslations("help");
  return (
    <div className="mt-14" data-testid="help-videos">
      <h3 className="text-2xl font-bold">{t("faqTitle")}</h3>
      <p className="text-muted-foreground mt-2 max-w-2xl">{t("faqSubtitle")}</p>
      {/* En el móvil, una fila deslizable en vez de 3 filas (ADR-115): ahorra ~900 px. */}
      <ul className="-mx-4 mt-6 flex snap-x snap-mandatory gap-4 overflow-x-auto px-4 pb-2 sm:mx-0 sm:grid sm:grid-cols-3 sm:gap-x-4 sm:gap-y-8 sm:overflow-visible sm:px-0 sm:pb-0 lg:grid-cols-6">
        {FAQ_VIDEOS.map((v) => (
          <li key={v.id} className="w-[42%] shrink-0 snap-start sm:w-auto">
            <HelpVideo
              src={v.src}
              poster={v.poster}
              title={t(`faq.${v.id}`)}
              transcript={v.transcript}
              transcriptLabel={t("transcript")}
              playLabel={t("play")}
              note={locale === "ca" ? t("spanishNote") : undefined}
            />
          </li>
        ))}
      </ul>
    </div>
  );
}
