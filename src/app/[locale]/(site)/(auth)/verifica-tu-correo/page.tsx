import { MailCheck } from "lucide-react";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { VerifyActions } from "@/components/auth/verify-actions";
import { emailSchema } from "@/lib/auth/schemas";

export default async function VerifyPage({
  params,
  searchParams,
}: PageProps<"/[locale]/verifica-tu-correo">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const { email } = await searchParams;
  const t = await getTranslations("auth.verify");
  const parsed = emailSchema.safeParse(typeof email === "string" ? email : "");
  const safeEmail = parsed.success ? parsed.data : "";
  return (
    <div className="space-y-4 text-center">
      <MailCheck className="text-accent mx-auto size-12" aria-hidden />
      <h1 className="text-2xl font-bold">{t("title")}</h1>
      <p className="text-muted-foreground">{t("body", { email: safeEmail })}</p>
      <p className="text-muted-foreground text-sm">{t("hint")}</p>
      <VerifyActions email={safeEmail} />
    </div>
  );
}
