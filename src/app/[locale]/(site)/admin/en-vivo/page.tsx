import type { Metadata } from "next";
import { setRequestLocale } from "next-intl/server";
import { Button } from "@/components/ui/button";
import { Card, EmptyState } from "@/components/ui/card";
import { Alert, Input, Label } from "@/components/ui/form";
import { localized } from "@/lib/catalog/queries";
import { scheduleLiveMockAction } from "@/lib/live-mock/actions";
import { liveCopy } from "@/lib/live-mock/copy";
import { createClient } from "@/lib/supabase/server";

const ERRORS = [
  "premium",
  "alias",
  "window",
  "closed",
  "pool",
  "auth",
  "start",
  "invalid",
  "format",
  "slug",
  "exam",
  "short",
  "long",
  "order",
] as const;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/admin/en-vivo">): Promise<Metadata> {
  const { locale } = await params;
  return { title: liveCopy(locale).adminTitle, robots: { index: false } };
}

function when(locale: string, iso: string) {
  return new Intl.DateTimeFormat(locale === "ca" ? "ca-ES" : "es-ES", {
    dateStyle: "medium",
    timeStyle: "short",
    timeZone: "Europe/Madrid",
  }).format(new Date(iso));
}

export default async function AdminLiveMocksPage({
  params,
  searchParams,
}: PageProps<"/[locale]/admin/en-vivo">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const copy = liveCopy(locale);
  const sp = await searchParams;
  const errorKey =
    typeof sp.error === "string" && ERRORS.includes(sp.error as (typeof ERRORS)[number])
      ? (sp.error as (typeof ERRORS)[number])
      : null;
  const supabase = await createClient();
  const [{ data: exams }, { data: editions }] = await Promise.all([
    supabase.from("exam_bodies").select("id, name, name_ca").order("name"),
    supabase
      .from("live_mock_editions")
      .select(
        "id, title, title_ca, opens_at, closes_at, questions, exam:exam_bodies(name, name_ca)",
      )
      .order("opens_at", { ascending: false })
      .limit(20),
  ]);

  return (
    <div className="mx-auto max-w-3xl space-y-6 px-4 py-8">
      <div>
        <h1 className="text-3xl font-bold">{copy.adminTitle}</h1>
        <p className="text-muted-foreground mt-1 text-sm">{copy.adminIntro}</p>
      </div>
      {errorKey && <Alert tone="error">{copy.errors[errorKey]}</Alert>}
      {sp.ok === "1" && <Alert tone="success">{copy.adminOk}</Alert>}
      <Card>
        <form action={scheduleLiveMockAction} className="grid gap-4 sm:grid-cols-2">
          <div className="space-y-2 sm:col-span-2">
            <Label htmlFor="examId">{copy.adminExam}</Label>
            <select
              id="examId"
              name="examId"
              required
              className="border-input bg-background h-11 w-full rounded-lg border px-3 text-sm"
            >
              {(exams ?? []).map((exam) => (
                <option key={exam.id} value={exam.id}>
                  {localized(locale, exam.name, exam.name_ca)}
                </option>
              ))}
            </select>
          </div>
          <Field id="slug" name="slug" label={copy.adminSlug} required />
          <Field id="title" name="title" label={copy.adminTitleField} required />
          <Field id="titleCa" name="titleCa" label={copy.adminTitleCa} />
          <Field
            id="opensAt"
            name="opensAt"
            label={copy.adminOpens}
            type="datetime-local"
            required
          />
          <Field
            id="closesAt"
            name="closesAt"
            label={copy.adminCloses}
            type="datetime-local"
            required
          />
          <Field
            id="questions"
            name="questions"
            label={copy.adminQuestions}
            type="number"
            defaultValue="30"
            required
          />
          <Field
            id="minutes"
            name="minutes"
            label={copy.adminMinutes}
            type="number"
            defaultValue="35"
            required
          />
          <Field
            id="penalty"
            name="penalty"
            label={copy.adminPenalty}
            defaultValue="0.25"
            required
          />
          <Field id="passMark" name="passMark" label={copy.adminPass} defaultValue="5" required />
          <Field id="maxMark" name="maxMark" label={copy.adminMax} defaultValue="10" required />
          <Field id="topicPrefix" name="topicPrefix" label={copy.adminPrefix} required />
          <div className="space-y-2">
            <Label htmlFor="locale">{copy.adminLocale}</Label>
            <select
              id="locale"
              name="locale"
              className="border-input bg-background h-11 w-full rounded-lg border px-3 text-sm"
              defaultValue=""
            >
              <option value="">{copy.adminLocaleAny}</option>
              <option value="es">es</option>
              <option value="ca">ca</option>
            </select>
          </div>
          <div className="sm:col-span-2">
            <Button type="submit" variant="accent">
              {copy.adminSubmit}
            </Button>
          </div>
        </form>
      </Card>
      <section className="space-y-3">
        <h2 className="text-lg font-semibold">{copy.adminList}</h2>
        {(editions ?? []).length === 0 ? (
          <EmptyState title={copy.adminEmpty} />
        ) : (
          <ul className="divide-border divide-y rounded-xl border">
            {(editions ?? []).map((edition) => {
              const exam = Array.isArray(edition.exam) ? edition.exam[0] : edition.exam;
              return (
                <li key={edition.id} className="space-y-1 px-4 py-3 text-sm">
                  <p className="font-medium">
                    {localized(locale, edition.title, edition.title_ca)}
                  </p>
                  <p className="text-muted-foreground">
                    {exam ? localized(locale, exam.name, exam.name_ca) : ""} · {edition.questions} ·{" "}
                    {when(locale, edition.opens_at)} – {when(locale, edition.closes_at)}
                  </p>
                </li>
              );
            })}
          </ul>
        )}
      </section>
    </div>
  );
}

function Field({
  id,
  name,
  label,
  type = "text",
  required,
  defaultValue,
}: {
  id: string;
  name: string;
  label: string;
  type?: string;
  required?: boolean;
  defaultValue?: string;
}) {
  return (
    <div className="space-y-2">
      <Label htmlFor={id}>{label}</Label>
      <Input id={id} name={name} type={type} required={required} defaultValue={defaultValue} />
    </div>
  );
}
