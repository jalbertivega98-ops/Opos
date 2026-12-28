import type { Metadata } from "next";
import { getTranslations, setRequestLocale } from "next-intl/server";
import { Link } from "@/i18n/navigation";
import { Breadcrumbs } from "@/components/seo/breadcrumbs";
import { CalendarFilter } from "@/components/seo/calendar-filter";
import { FaqList } from "@/components/seo/faq-list";
import { Badge, Card } from "@/components/ui/card";
import {
  CALENDAR_PATH,
  COMPARE_INDEX_PATH,
  calendarCopy,
  calendarFaq,
  calendarRowsByBucket,
  localizeFaq,
  type CallBucket,
  type CalendarRow,
} from "@/lib/seo/call-calendar";
import { JsonLd, faqLd, itemListLd } from "@/lib/seo/json-ld";
import { pageMetadata } from "@/lib/seo/site";
import { tr } from "@/lib/seo/exam-guides";

export const revalidate = 600;

export async function generateMetadata({
  params,
}: PageProps<"/[locale]/calendario-convocatorias">): Promise<Metadata> {
  const { locale } = await params;
  return pageMetadata({
    path: CALENDAR_PATH,
    locale,
    title: tr(calendarCopy.title, locale),
    description: tr(calendarCopy.description, locale),
    absoluteTitle: true,
  });
}

function CalendarTable({ rows, locale }: { rows: CalendarRow[]; locale: string }) {
  const labels = {
    exam: tr(calendarCopy.colExam, locale),
    status: tr(calendarCopy.colStatus, locale),
    seats: tr(calendarCopy.colSeats, locale),
    milestone: tr(calendarCopy.colMilestone, locale),
    links: tr(calendarCopy.colLinks, locale),
  };
  return (
    <Card className="mt-4 overflow-x-auto p-0">
      <table className="w-full text-left text-sm max-sm:block">
        <thead className="border-border border-b max-sm:hidden">
          <tr>
            <th scope="col" className="px-4 py-3 font-semibold">
              {labels.exam}
            </th>
            <th scope="col" className="px-4 py-3 font-semibold">
              {labels.status}
            </th>
            <th scope="col" className="px-4 py-3 font-semibold">
              {labels.seats}
            </th>
            <th scope="col" className="px-4 py-3 font-semibold">
              {labels.milestone}
            </th>
            <th scope="col" className="px-4 py-3 font-semibold">
              {labels.links}
            </th>
          </tr>
        </thead>
        <tbody className="max-sm:block">
          {rows.map((row) => (
            <tr
              key={row.slug}
              className="border-border border-b last:border-0 max-sm:block max-sm:px-4 max-sm:py-4"
              data-cal-row
              data-bucket={row.bucket}
              data-search={row.searchText}
            >
              <th
                scope="row"
                className="px-4 py-3 font-medium max-sm:block max-sm:px-0 max-sm:py-1"
              >
                <Link href={`/oposiciones/${row.slug}`} className="hover:underline">
                  {row.name}
                </Link>
              </th>
              <td className="px-4 py-3 max-sm:block max-sm:px-0 max-sm:py-1">
                <span className="text-muted-foreground mr-2 font-medium sm:hidden">
                  {labels.status}:
                </span>
                <Badge
                  tone={
                    row.bucket === "open"
                      ? "success"
                      : row.bucket === "pending"
                        ? "warning"
                        : "neutral"
                  }
                >
                  {row.status}
                </Badge>
              </td>
              <td className="text-muted-foreground px-4 py-3 max-sm:block max-sm:px-0 max-sm:py-1">
                <span className="mr-2 font-medium sm:hidden">{labels.seats}:</span>
                {row.seats}
              </td>
              <td className="px-4 py-3 max-sm:block max-sm:px-0 max-sm:py-1">
                <span className="text-muted-foreground mr-2 font-medium sm:hidden">
                  {labels.milestone}:
                </span>
                <p>{row.milestone}</p>
                <p className="text-muted-foreground mt-1 text-xs">{row.note}</p>
              </td>
              <td className="px-4 py-3 max-sm:block max-sm:px-0 max-sm:py-1">
                <span className="text-muted-foreground mr-2 font-medium sm:hidden">
                  {labels.links}:
                </span>
                <ul className="space-y-1 max-sm:mt-1">
                  <li>
                    <Link href={`/oposiciones/${row.slug}`} className="text-accent hover:underline">
                      {tr(calendarCopy.linkGuide, locale)}
                    </Link>
                  </li>
                  {row.hasSampleTest ? (
                    <li>
                      <Link
                        href={`/oposiciones/${row.slug}/test`}
                        className="text-accent whitespace-nowrap hover:underline"
                      >
                        {tr(calendarCopy.linkTest, locale)}
                      </Link>
                    </li>
                  ) : (
                    <li className="text-muted-foreground text-xs">
                      {tr(calendarCopy.noTest, locale)}
                    </li>
                  )}
                  <li>
                    <Link href={row.alertHref} className="text-accent hover:underline">
                      {tr(calendarCopy.linkAlert, locale)}
                    </Link>
                  </li>
                </ul>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </Card>
  );
}

export default async function CallCalendarPage({
  params,
}: PageProps<"/[locale]/calendario-convocatorias">) {
  const { locale } = await params;
  setRequestLocale(locale);
  const ts = await getTranslations("seo");
  const faq = localizeFaq(calendarFaq, locale);
  const sections: { id: CallBucket; title: string; lead: string }[] = [
    {
      id: "open",
      title: tr(calendarCopy.openTitle, locale),
      lead: tr(calendarCopy.openLead, locale),
    },
    {
      id: "held2026",
      title: tr(calendarCopy.heldTitle, locale),
      lead: tr(calendarCopy.heldLead, locale),
    },
    {
      id: "pending",
      title: tr(calendarCopy.pendingTitle, locale),
      lead: tr(calendarCopy.pendingLead, locale),
    },
  ];
  const allRows = sections.flatMap((s) => calendarRowsByBucket(locale, s.id));

  return (
    <div className="wrap py-10 sm:py-14">
      <JsonLd
        data={[
          faqLd(faq),
          itemListLd(
            tr(calendarCopy.h1, locale),
            allRows.map((r) => ({ name: r.name, path: `/oposiciones/${r.slug}` })),
            locale,
          ),
        ]}
      />
      <Breadcrumbs
        locale={locale}
        label={ts("breadcrumbs")}
        items={[
          { name: ts("home_crumb"), path: "/" },
          { name: tr(calendarCopy.crumb, locale), path: CALENDAR_PATH },
        ]}
      />
      <h1 className="mt-3 text-3xl font-bold sm:text-4xl">{tr(calendarCopy.h1, locale)}</h1>
      <p className="text-muted-foreground mt-3 max-w-3xl text-lg">
        {tr(calendarCopy.intro, locale)}
      </p>
      <p className="text-muted-foreground mt-2 text-sm">{tr(calendarCopy.reviewed, locale)}</p>

      <section aria-labelledby="calendar-answer" className="mt-8 max-w-3xl">
        <h2 id="calendar-answer" className="text-2xl font-bold">
          {tr(calendarCopy.answerTitle, locale)}
        </h2>
        <p className="mt-2 leading-relaxed">{tr(calendarCopy.answer, locale)}</p>
      </section>

      <CalendarFilter
        labels={{
          legend: tr(calendarCopy.filterLabel, locale),
          all: tr(calendarCopy.filterAll, locale),
          open: tr(calendarCopy.openTitle, locale),
          held: tr(calendarCopy.heldTitle, locale),
          pending: tr(calendarCopy.pendingTitle, locale),
          search: tr(calendarCopy.filterSearch, locale),
          empty: tr(calendarCopy.filterEmpty, locale),
        }}
      />

      {sections.map((section) => {
        const rows = calendarRowsByBucket(locale, section.id);
        return (
          <section
            key={section.id}
            aria-labelledby={`calendar-${section.id}`}
            className="mt-10"
            data-cal-section
          >
            <h2 id={`calendar-${section.id}`} className="text-2xl font-bold">
              {section.title}
            </h2>
            <p className="text-muted-foreground mt-2 max-w-3xl">{section.lead}</p>
            <CalendarTable rows={rows} locale={locale} />
          </section>
        );
      })}

      <section aria-labelledby="calendar-alerts" className="mt-10 max-w-3xl">
        <h2 id="calendar-alerts" className="text-2xl font-bold">
          {tr(calendarCopy.alertsTitle, locale)}
        </h2>
        <p className="mt-2 leading-relaxed">{tr(calendarCopy.alertsBody, locale)}</p>
        <p className="mt-3 flex flex-wrap gap-4 text-sm font-medium">
          <Link href={COMPARE_INDEX_PATH} className="text-accent hover:underline">
            {tr(calendarCopy.compareLink, locale)}
          </Link>
          <Link href="/oposiciones" className="text-accent hover:underline">
            {tr(calendarCopy.catalogLink, locale)}
          </Link>
        </p>
      </section>

      <section aria-labelledby="calendar-faq" className="mt-10 max-w-3xl">
        <h2 id="calendar-faq" className="text-2xl font-bold">
          {tr(calendarCopy.faqTitle, locale)}
        </h2>
        <div className="mt-4">
          <FaqList items={faq} />
        </div>
      </section>
    </div>
  );
}
