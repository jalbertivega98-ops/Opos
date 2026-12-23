import "server-only";
import type { SupabaseClient } from "@supabase/supabase-js";
import { createPublicClient } from "@/lib/supabase/public";
import { createClient } from "@/lib/supabase/server";

/** Días de antelación con los que se anuncia una edición programada. */
const PROMO_DAYS_AHEAD = 7;

export type LiveMockPromo = {
  editionId: string;
  examSlug: string;
  examName: string;
  examNameCa: string | null;
  title: string;
  titleCa: string | null;
  opensAt: string;
  closesAt: string;
  questions: number;
  minutes: number;
  phase: "open" | "scheduled";
  /** Primer simulacro en vivo del alumno en esa oposición: va gratis. null si no se sabe (visitante). */
  free: boolean | null;
};

type EditionRow = {
  id: string;
  exam_body_id: string;
  title: string;
  title_ca: string | null;
  opens_at: string;
  closes_at: string;
  questions: number;
  minutes: number;
  exam: { slug: string; name: string; name_ca: string | null } | null;
};

const COLUMNS =
  "id, exam_body_id, title, title_ca, opens_at, closes_at, questions, minutes, exam:exam_bodies(slug, name, name_ca)";

function toPromo(row: EditionRow, now: Date, free: boolean | null): LiveMockPromo | null {
  if (!row.exam) return null;
  return {
    editionId: row.id,
    examSlug: row.exam.slug,
    examName: row.exam.name,
    examNameCa: row.exam.name_ca,
    title: row.title,
    titleCa: row.title_ca,
    opensAt: row.opens_at,
    closesAt: row.closes_at,
    questions: row.questions,
    minutes: row.minutes,
    phase: new Date(row.opens_at) <= now ? "open" : "scheduled",
    free,
  };
}

function upcoming(supabase: SupabaseClient, examIds: string[], now: Date) {
  const horizon = new Date(now.getTime() + PROMO_DAYS_AHEAD * 24 * 60 * 60 * 1000);
  return supabase
    .from("live_mock_editions")
    .select(COLUMNS)
    .in("exam_body_id", examIds)
    .gt("closes_at", now.toISOString())
    .lte("opens_at", horizon.toISOString())
    .order("opens_at", { ascending: true })
    .returns<EditionRow[]>();
}

/**
 * Ediciones abiertas o próximas de las oposiciones del alumno en las que aún no
 * se ha apuntado. Un fallo de lectura no rompe el panel: no se muestra aviso.
 */
export async function liveMockPromosForUser(userId: string): Promise<LiveMockPromo[]> {
  try {
    const supabase = await createClient();
    const { data: targets } = await supabase
      .from("user_exam_targets")
      .select("exam_body_id")
      .eq("user_id", userId);
    const examIds = [...new Set((targets ?? []).map((t) => t.exam_body_id as string))];
    if (examIds.length === 0) return [];
    const now = new Date();
    const [{ data: editions, error }, { data: entries }] = await Promise.all([
      upcoming(supabase, examIds, now),
      supabase
        .from("live_mock_entries")
        .select("edition_id, edition:live_mock_editions(exam_body_id)")
        .eq("user_id", userId)
        .returns<{ edition_id: string; edition: { exam_body_id: string } | null }[]>(),
    ]);
    if (error || !editions) return [];
    const joined = new Set((entries ?? []).map((e) => e.edition_id));
    const triedExam = new Set((entries ?? []).map((e) => e.edition?.exam_body_id));
    const seen = new Set<string>();
    const promos: LiveMockPromo[] = [];
    for (const row of editions) {
      if (joined.has(row.id) || seen.has(row.exam_body_id)) continue;
      seen.add(row.exam_body_id);
      const promo = toPromo(row, now, !triedExam.has(row.exam_body_id));
      if (promo) promos.push(promo);
    }
    return promos;
  } catch {
    return [];
  }
}

/** Próxima edición abierta o programada de una oposición (ficha pública). */
export async function liveMockPromoForExam(examId: string): Promise<LiveMockPromo | null> {
  try {
    const now = new Date();
    const { data, error } = await upcoming(createPublicClient(), [examId], now);
    if (error || !data?.length) return null;
    return toPromo(data[0], now, null);
  } catch {
    return null;
  }
}

export type LiveMockTop = {
  title: string;
  titleCa: string | null;
  closesAt: string;
  participants: number;
  passMark: number;
  maxMark: number;
  cohortCutoff: number | null;
  rows: { alias: string; mark: number; place: number }[];
};

type TopRow = {
  title: string;
  title_ca: string | null;
  closes_at: string;
  participants: number;
  pass_mark: number;
  max_mark: number;
  cohort_cutoff: number | null;
  rows: { alias: string; mark: number; place: number }[];
};

/** Top 10 de la última edición cerrada de una oposición (ficha pública, ADR-110). */
export async function liveMockTopForExam(examSlug: string): Promise<LiveMockTop | null> {
  try {
    const { data, error } = await createPublicClient().rpc("live_mock_public_top", {
      p_exam_slug: examSlug,
    });
    if (error || !data) return null;
    const top = data as TopRow;
    if (!top.participants) return null;
    return {
      title: top.title,
      titleCa: top.title_ca,
      closesAt: top.closes_at,
      participants: top.participants,
      passMark: Number(top.pass_mark),
      maxMark: Number(top.max_mark),
      cohortCutoff: top.cohort_cutoff === null ? null : Number(top.cohort_cutoff),
      rows: top.rows.map((r) => ({ alias: r.alias, mark: Number(r.mark), place: r.place })),
    };
  } catch {
    return null;
  }
}
