"use client";

import { useActionState, useState } from "react";
import { useFormatter, useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { Check, Copy } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Alert, Input, Label } from "@/components/ui/form";
import {
  personalizeGiftAction,
  redeemGiftAction,
  sendGiftEmailAction,
  type GiftState,
} from "@/lib/gifts/actions";
import type { GiftSendWhen } from "@/lib/gifts/core";

const initial: GiftState = { status: "idle" };

/** «Para», «De» y mensaje: salen en la tarjeta imprimible y en el correo. */
export function PersonalizeGiftForm(props: {
  id: string;
  to: string;
  from: string;
  message: string;
}) {
  const t = useTranslations("gifts.mine");
  const [state, action, pending] = useActionState(personalizeGiftAction, initial);
  const f = (name: string) => `gift-${props.id}-${name}`;
  return (
    <form action={action} className="space-y-3" data-testid="gift-personalize">
      <input type="hidden" name="id" value={props.id} />
      <div className="grid gap-3 sm:grid-cols-2">
        <div className="space-y-1.5">
          <Label htmlFor={f("to")}>{t("to")}</Label>
          <Input id={f("to")} name="to" defaultValue={props.to} maxLength={60} />
        </div>
        <div className="space-y-1.5">
          <Label htmlFor={f("from")}>{t("from")}</Label>
          <Input id={f("from")} name="from" defaultValue={props.from} maxLength={60} />
        </div>
      </div>
      <div className="space-y-1.5">
        <Label htmlFor={f("message")}>{t("message")}</Label>
        <textarea
          id={f("message")}
          name="message"
          defaultValue={props.message}
          maxLength={400}
          rows={2}
          placeholder={t("messagePlaceholder")}
          className="border-input bg-background placeholder:text-muted-foreground/70 focus-visible:outline-ring w-full rounded-lg border px-3 py-2 text-base focus-visible:outline-2 sm:text-sm"
        />
      </div>
      <div className="flex items-center gap-3">
        <Button type="submit" variant="outline" size="sm" disabled={pending}>
          {t("saveDetails")}
        </Button>
        {state.status !== "idle" && (
          <span role="status" className="text-sm">
            {state.status === "success" ? t("saved") : t("error")}
          </span>
        )}
      </div>
    </form>
  );
}

export function CopyCode({ code }: { code: string }) {
  const t = useTranslations("gifts.mine");
  const [done, setDone] = useState(false);
  return (
    <Button
      type="button"
      variant="ghost"
      size="sm"
      onClick={() => {
        void navigator.clipboard?.writeText(code).then(() => setDone(true));
      }}
    >
      {done ? <Check aria-hidden /> : <Copy aria-hidden />}
      {done ? t("copied") : t("copy")}
    </Button>
  );
}

/** Canje del código: elige oposición y activa Premium. */
export function RedeemGiftForm({
  code,
  choices,
  defaultProduct,
}: {
  code: string;
  choices: { id: string; name: string }[];
  defaultProduct?: string;
}) {
  const t = useTranslations("gifts.redeem");
  const format = useFormatter();
  const [state, action, pending] = useActionState(redeemGiftAction, initial);
  if (state.status === "success" && state.endsAt) {
    const date = format.dateTime(new Date(state.endsAt), { dateStyle: "long" });
    return (
      <div className="space-y-4">
        <Alert tone="success">
          <span data-testid="gift-redeemed">{t("success", { date })}</span>
        </Alert>
        <Button asChild variant="accent">
          <Link href="/app/plan">{t("goPlan")}</Link>
        </Button>
      </div>
    );
  }
  return (
    <form action={action} className="space-y-4" data-testid="gift-redeem">
      {state.status === "error" && (
        <Alert tone="error">
          <span data-testid="gift-redeem-error">{t(`errors.${state.message ?? "generic"}`)}</span>
        </Alert>
      )}
      <div className="space-y-1.5">
        <Label htmlFor="gift-code">{t("code")}</Label>
        <Input
          id="gift-code"
          name="code"
          defaultValue={code}
          required
          maxLength={40}
          autoComplete="off"
          autoCapitalize="characters"
          placeholder="OPOS-XXXX-XXXX-XXXX"
          className="font-mono tracking-wider uppercase"
        />
      </div>
      <div className="space-y-1.5">
        <Label htmlFor="gift-product">{t("exam")}</Label>
        <select
          id="gift-product"
          name="product"
          required
          defaultValue={defaultProduct ?? ""}
          className="border-input bg-background focus-visible:outline-ring h-11 w-full rounded-lg border px-3 text-base focus-visible:outline-2 sm:text-sm"
        >
          <option value="" disabled>
            {t("choose")}
          </option>
          {choices.map((c) => (
            <option key={c.id} value={c.id}>
              {c.name}
            </option>
          ))}
        </select>
      </div>
      <Button type="submit" variant="accent" disabled={pending} className="w-full sm:w-auto">
        {pending ? t("pending") : t("submit")}
      </Button>
    </form>
  );
}

/** Correo del regalo enviado por la web, ahora o programado (Nochebuena/Reyes). */
export function SendGiftEmailForm({ id, whens }: { id: string; whens: GiftSendWhen[] }) {
  const t = useTranslations("gifts.mine");
  const [state, action, pending] = useActionState(sendGiftEmailAction, initial);
  const f = (name: string) => `gift-${id}-${name}`;
  return (
    <form
      action={action}
      className="bg-surface/40 space-y-3 rounded-xl p-4"
      data-testid="gift-send"
    >
      <p className="text-sm font-semibold">{t("sendTitle")}</p>
      <input type="hidden" name="id" value={id} />
      <div className="grid gap-3 sm:grid-cols-2">
        <div className="space-y-1.5">
          <Label htmlFor={f("to-email")}>{t("sendTo")}</Label>
          <Input
            id={f("to-email")}
            name="to"
            type="email"
            required
            maxLength={254}
            autoComplete="off"
            placeholder="laura@ejemplo.com"
          />
        </div>
        <div className="space-y-1.5">
          <Label htmlFor={f("when")}>{t("sendWhen")}</Label>
          <select
            id={f("when")}
            name="when"
            defaultValue="now"
            className="border-input bg-background focus-visible:outline-ring h-11 w-full rounded-lg border px-3 text-base focus-visible:outline-2 sm:text-sm"
          >
            {whens.map((w) => (
              <option key={w} value={w}>
                {t(`when.${w}`)}
              </option>
            ))}
          </select>
        </div>
      </div>
      <div className="flex flex-wrap items-center gap-3">
        <Button type="submit" variant="accent" size="sm" disabled={pending}>
          {pending ? t("sending") : t("send")}
        </Button>
        {state.status !== "idle" && state.message && (
          <span
            role="status"
            data-testid="gift-send-status"
            className={state.status === "error" ? "text-danger text-sm" : "text-sm"}
          >
            {t(state.message)}
          </span>
        )}
      </div>
    </form>
  );
}
