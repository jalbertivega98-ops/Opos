"use client";

import { useActionState } from "react";
import { useTranslations } from "next-intl";
import { Button } from "@/components/ui/button";
import { Alert } from "@/components/ui/form";
import {
  scheduleCampaignAction,
  sendBombersCampaignAction,
  sendBombersCampaignTestAction,
  sendCampaignTestAction,
  unsubscribeAction,
  type CampaignActionState,
} from "@/lib/campaigns/actions";
import { BOMBERS_ADMIN_COPY } from "@/lib/campaigns/bombers-admin-copy";

const sel = "border-input bg-background h-11 w-full rounded-lg border px-3 text-base sm:text-sm";

function Message({ state }: { state: CampaignActionState }) {
  const tr = useTranslations();
  if (!state.message) return null;
  return (
    <Alert tone={state.status === "error" ? "error" : "success"}>
      {tr(state.message, state.values ?? {})}
    </Alert>
  );
}

/** Copia de prueba al correo del administrador (ADR-094). */
export function CampaignTestForm() {
  const t = useTranslations("adminCampaigns");
  const [state, action, pending] = useActionState<CampaignActionState, FormData>(
    sendCampaignTestAction,
    { status: "idle" },
  );
  return (
    <form action={action} className="space-y-3" data-testid="campaign-test-form">
      <Message state={state} />
      <div className="flex flex-wrap items-end gap-3">
        <label className="space-y-1.5 text-sm">
          <span className="font-medium">{t("testLocale")}</span>
          <select name="locale" className={sel} defaultValue="es">
            <option value="es">Castellano</option>
            <option value="ca">Català</option>
          </select>
        </label>
        <Button type="submit" variant="outline" disabled={pending}>
          {pending ? t("sending") : t("sendTest")}
        </Button>
      </div>
    </form>
  );
}

/** Programa el envío a la audiencia elegida (ADR-094). */
export function CampaignScheduleForm({
  counts,
  disabled,
  now = false,
}: {
  counts: { consent: number; all: number };
  disabled: boolean;
  /** Ya pasó la hora prevista: el botón envía al momento. */
  now?: boolean;
}) {
  const t = useTranslations("adminCampaigns");
  const [state, action, pending] = useActionState<CampaignActionState, FormData>(
    scheduleCampaignAction,
    { status: "idle" },
  );
  const done = state.status === "success";
  return (
    <form action={action} className="space-y-4" data-testid="campaign-schedule-form">
      <Message state={state} />
      <fieldset className="space-y-2" disabled={disabled || done}>
        <legend className="mb-1 text-sm font-medium">{t("audience")}</legend>
        <label className="flex items-start gap-2 text-sm">
          <input type="radio" name="audience" value="consent" className="mt-1" />
          <span>{t("audienceConsent", { n: counts.consent })}</span>
        </label>
        <label className="flex items-start gap-2 text-sm">
          <input type="radio" name="audience" value="all" defaultChecked className="mt-1" />
          <span>{t("audienceAll", { n: counts.all })}</span>
        </label>
        <label className="flex items-start gap-2 pt-2 text-sm">
          <input type="checkbox" name="confirm" required className="mt-1" />
          <span>{t(now ? "confirmNow" : "confirm")}</span>
        </label>
      </fieldset>
      <Button type="submit" disabled={disabled || pending || done}>
        {pending ? t("scheduling") : t(now ? "sendNow" : "schedule")}
      </Button>
      {pending && <p className="text-muted-foreground text-xs">{t("schedulingHint")}</p>}
    </form>
  );
}

function PlainMessage({ state }: { state: CampaignActionState }) {
  if (!state.message) return null;
  return <Alert tone={state.status === "error" ? "error" : "success"}>{state.message}</Alert>;
}

/** Copia de prueba del aviso de Bombers 81/26 al administrador. */
export function BombersCampaignTestForm() {
  const t = BOMBERS_ADMIN_COPY;
  const [state, action, pending] = useActionState<CampaignActionState, FormData>(
    sendBombersCampaignTestAction,
    { status: "idle" },
  );
  return (
    <form action={action} className="space-y-3" data-testid="bombers-campaign-test-form">
      <input type="hidden" name="campaign" value="bombers-81-26-primera-prova" />
      <PlainMessage state={state} />
      <Button type="submit" variant="outline" disabled={pending}>
        {pending ? t.sending : t.sendTest}
      </Button>
    </form>
  );
}

/** Envío manual del aviso de Bombers 81/26. Nunca se dispara solo. */
export function BombersCampaignSendForm({
  counts,
  disabled,
}: {
  counts: { consent: number; all: number };
  disabled: boolean;
}) {
  const t = BOMBERS_ADMIN_COPY;
  const [state, action, pending] = useActionState<CampaignActionState, FormData>(
    sendBombersCampaignAction,
    { status: "idle" },
  );
  const done = state.status === "success";
  return (
    <form action={action} className="space-y-4" data-testid="bombers-campaign-send-form">
      <PlainMessage state={state} />
      <fieldset className="space-y-2" disabled={disabled || done}>
        <legend className="mb-1 text-sm font-medium">{t.audience}</legend>
        <label className="flex items-start gap-2 text-sm">
          <input type="radio" name="audience" value="consent" defaultChecked className="mt-1" />
          <span>{t.audienceConsent(counts.consent)}</span>
        </label>
        <label className="flex items-start gap-2 text-sm">
          <input type="radio" name="audience" value="all" className="mt-1" />
          <span>{t.audienceAll(counts.all)}</span>
        </label>
        <label className="flex items-start gap-2 pt-2 text-sm">
          <input type="checkbox" name="confirm" required className="mt-1" />
          <span>{t.confirm}</span>
        </label>
      </fieldset>
      <Button type="submit" disabled={disabled || pending || done}>
        {pending ? t.sending : t.sendNow}
      </Button>
      {pending && <p className="text-muted-foreground text-xs">{t.sendingHint}</p>}
    </form>
  );
}

/** Botón de baja de la página pública /baja. */
export function UnsubscribeForm({ u, t: token }: { u: string; t: string }) {
  const t = useTranslations("unsubscribe");
  const [state, action, pending] = useActionState<CampaignActionState, FormData>(
    unsubscribeAction,
    { status: "idle" },
  );
  if (state.status === "success") return <Message state={state} />;
  return (
    <form action={action} className="space-y-3" data-testid="unsubscribe-form">
      <Message state={state} />
      <input type="hidden" name="u" value={u} />
      <input type="hidden" name="t" value={token} />
      <Button type="submit" disabled={pending}>
        {t("button")}
      </Button>
    </form>
  );
}
