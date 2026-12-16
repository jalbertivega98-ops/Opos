import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Card } from "@/components/ui/card";
import { CampaignScheduleForm, CampaignTestForm } from "@/components/admin/campaign-forms";
import { CHRISTMAS_2026, christmasSendIsLate } from "@/lib/campaigns/core";
import { audienceSummary, buildEmail, campaignEmailEnabled } from "@/lib/campaigns/server";

export const metadata: Metadata = { title: "Admin · Correos", robots: { index: false } };
/** Programar cientos de correos de uno en uno (límite de Resend) lleva un rato. */
export const maxDuration = 300;

/** Correo de campaña de Navidad (ADR-094): vista previa, prueba y programación. */
export default async function CampaignsPage({ params }: PageProps<"/[locale]/admin/correos">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const t = await getTranslations("adminCampaigns");
  const summary = await audienceSummary();
  const preview = buildEmail({ id: "00000000-0000-0000-0000-000000000000", locale: "es" });
  const when = new Intl.DateTimeFormat("es-ES", {
    dateStyle: "full",
    timeStyle: "short",
    timeZone: "Europe/Madrid",
  }).format(new Date(CHRISTMAS_2026.scheduledAt));
  const enabled = campaignEmailEnabled();
  const late = christmasSendIsLate();
  return (
    <div className="mx-auto max-w-6xl space-y-6 px-4 py-8">
      <div>
        <h1 className="text-3xl font-bold">{t("title")}</h1>
        <p className="text-muted-foreground mt-1 max-w-3xl text-sm">
          {t(late ? "subtitleNow" : "subtitle", { when })}
        </p>
      </div>
      {!enabled && <p className="text-danger text-sm">{t("noResend")}</p>}
      <div className="grid gap-6 lg:grid-cols-2">
        <Card className="space-y-4">
          <h2 className="text-lg font-semibold">{t("audienceTitle")}</h2>
          <ul className="text-muted-foreground space-y-1 text-sm" data-testid="campaign-counts">
            <li>{t("total", { n: summary.total })}</li>
            {Object.entries(summary.excluded).map(([reason, n]) => (
              <li key={reason}>{t(`excluded.${reason}`, { n })}</li>
            ))}
          </ul>
          <CampaignScheduleForm counts={summary.recipients} disabled={!enabled} now={late} />
        </Card>
        <Card className="space-y-4">
          <h2 className="text-lg font-semibold">{t("testTitle")}</h2>
          <p className="text-muted-foreground text-sm">{t("testHelp")}</p>
          <CampaignTestForm />
        </Card>
      </div>
      <Card className="space-y-3 p-0">
        <p className="border-border border-b px-4 py-3 text-sm">
          <b>{t("subject")}:</b> {preview.subject}
        </p>
        <iframe
          title={t("previewTitle")}
          srcDoc={preview.html}
          sandbox=""
          className="h-[760px] w-full rounded-b-xl bg-white"
        />
      </Card>
    </div>
  );
}
