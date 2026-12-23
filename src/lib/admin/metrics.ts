import "server-only";
import type { ForecastInput } from "@/lib/admin/forecast";
import { createClient } from "@/lib/supabase/server";

/**
 * Métricas reales del panel de administración. Se consultan con la sesión
 * del administrador: RLS (is_admin) autoriza la lectura de todos los perfiles.
 */
export async function getUserMetrics(now = new Date()) {
  const supabase = await createClient();
  const weekAgo = new Date(now.getTime() - 7 * 24 * 3600 * 1000).toISOString();
  const count = { count: "exact" as const, head: true };

  const [total, newUsers, active, onboarded, targets, recent] = await Promise.all([
    supabase.from("profiles").select("id", count),
    supabase.from("profiles").select("id", count).gte("created_at", weekAgo),
    supabase.from("profiles").select("id", count).gte("last_active_at", weekAgo),
    supabase.from("profiles").select("id", count).not("onboarding_completed_at", "is", null),
    supabase.from("user_exam_targets").select("exam:exam_bodies(slug, name)").limit(5000),
    supabase
      .from("profiles")
      .select("id, display_name, role, status, created_at, last_active_at")
      .order("created_at", { ascending: false })
      .limit(10),
  ]);

  for (const r of [total, newUsers, active, onboarded, targets, recent]) {
    if (r.error) throw new Error(`admin metrics: ${r.error.message}`);
  }

  const tally = new Map<string, { name: string; count: number }>();
  for (const row of (targets.data ?? []) as unknown as {
    exam: { slug: string; name: string } | null;
  }[]) {
    if (!row.exam) continue;
    const cur = tally.get(row.exam.slug) ?? { name: row.exam.name, count: 0 };
    cur.count += 1;
    tally.set(row.exam.slug, cur);
  }
  const topExams = [...tally.entries()]
    .map(([slug, v]) => ({ slug, ...v }))
    .sort((a, b) => b.count - a.count)
    .slice(0, 5);

  return {
    totalUsers: total.count ?? 0,
    newUsers7d: newUsers.count ?? 0,
    active7d: active.count ?? 0,
    onboarded: onboarded.count ?? 0,
    topExams,
    recentUsers: recent.data ?? [],
  };
}

export type PracticeMetrics = {
  sessions_total: number;
  sessions_finished_7d: number;
  answers_7d: number;
  practicing_users_7d: number;
  by_type: { item_type: string; answered: number; correct: number; avg_time_ms: number }[];
};

/** Métricas agregadas de práctica (función SQL restringida a administradores). */
export async function getPracticeMetrics(): Promise<PracticeMetrics> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_practice_metrics");
  if (error) throw new Error(`admin practice metrics: ${error.message}`);
  return data as PracticeMetrics;
}

export type AudienceMetrics = {
  users_total: number;
  users_confirmed: number;
  signups_today: number;
  signups_7d: number;
  signups_30d: number;
  logins_today: number;
  logins_7d: number;
  logins_30d: number;
  visits_today: number;
  visits_7d: number;
  visits_30d: number;
};

/** Registrados, entradas (inicio de sesión) y visitas contadas (ADR-037). Solo administradores. */
export async function getAudienceMetrics(): Promise<AudienceMetrics> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_audience_metrics");
  if (error) throw new Error(`admin audience metrics: ${error.message}`);
  return data as AudienceMetrics;
}

export type AudienceDay = { day: string; visits: number; signups: number; logins: number };

/** Serie diaria de los últimos `days` días (hora de Madrid) para la gráfica del panel. */
export async function getAudienceDaily(days = 30): Promise<AudienceDay[]> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_audience_daily", { p_days: days });
  if (error) throw new Error(`admin audience daily: ${error.message}`);
  return ((data ?? []) as { day: string; visits: number; signups: number; logins: number }[]).map(
    (r) => ({
      day: String(r.day),
      visits: Number(r.visits),
      signups: Number(r.signups),
      logins: Number(r.logins),
    }),
  );
}

export const FUNNEL_STEPS = [
  "visits",
  "sample_start",
  "sample_finish",
  "psycho_start",
  "signup_clicks",
  "signups",
  "onboarded",
  "practicing",
  "paying",
] as const;
export type FunnelStepKey = (typeof FUNNEL_STEPS)[number];

export type Funnel = {
  days: number;
  steps: { key: FunnelStepKey; value: number }[];
  byExam: { slug: string; name: string; starts: number; finishes: number; signups: number }[];
  byPsycho: { type: string; starts: number; signups: number }[];
};

/** Embudo de conversión de los últimos `days` días (ADR-047). Solo administradores. */
export async function getFunnel(days = 30): Promise<Funnel> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_funnel", { p_days: days });
  if (error) throw new Error(`admin funnel: ${error.message}`);
  const raw = data as Record<FunnelStepKey, number> & {
    days: number;
    by_exam: { exam: string; starts: number; finishes: number; signups?: number }[];
    by_psycho?: { type: string; starts: number; signups: number }[];
  };
  const slugs = raw.by_exam.map((e) => e.exam);
  const names = new Map<string, string>();
  if (slugs.length) {
    const { data: exams } = await supabase
      .from("exam_bodies")
      .select("slug, name")
      .in("slug", slugs);
    for (const e of exams ?? []) names.set(e.slug, e.name);
  }
  return {
    days: Number(raw.days),
    steps: FUNNEL_STEPS.map((key) => ({ key, value: Number(raw[key] ?? 0) })),
    byExam: raw.by_exam.map((e) => ({
      slug: e.exam,
      name: names.get(e.exam) ?? e.exam,
      starts: Number(e.starts),
      finishes: Number(e.finishes),
      signups: Number(e.signups ?? 0),
    })),
    byPsycho: (raw.by_psycho ?? []).map((p) => ({
      type: p.type,
      starts: Number(p.starts),
      signups: Number(p.signups),
    })),
  };
}

export type OverviewWindow = {
  visits: number;
  signups: number;
  practicing: number;
  pack_sales: number;
  pack_revenue_cents: number;
  new_premium: number;
  new_premium_cents: number;
};

export type Overview = {
  days: number;
  from: string;
  to: string;
  prevFrom: string;
  current: OverviewWindow;
  previous: OverviewWindow;
  premiumPaidActive: number;
  premiumGiftActive: number;
  mrrCents: number;
};

const toWindow = (w: Record<string, unknown> | null | undefined): OverviewWindow => ({
  visits: Number(w?.visits ?? 0),
  signups: Number(w?.signups ?? 0),
  practicing: Number(w?.practicing ?? 0),
  pack_sales: Number(w?.pack_sales ?? 0),
  pack_revenue_cents: Number(w?.pack_revenue_cents ?? 0),
  new_premium: Number(w?.new_premium ?? 0),
  new_premium_cents: Number(w?.new_premium_cents ?? 0),
});

/** Cifras clave del periodo y del anterior de la misma duración (ADR-072). Solo administradores. */
export async function getOverview(days = 30): Promise<Overview> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_overview", { p_days: days });
  if (error) throw new Error(`admin overview: ${error.message}`);
  const raw = data as Record<string, unknown> & {
    current: Record<string, unknown>;
    previous: Record<string, unknown>;
  };
  return {
    days: Number(raw.days),
    from: String(raw.from),
    to: String(raw.to),
    prevFrom: String(raw.prev_from),
    current: toWindow(raw.current),
    previous: toWindow(raw.previous),
    premiumPaidActive: Number(raw.premium_paid_active ?? 0),
    premiumGiftActive: Number(raw.premium_gift_active ?? 0),
    mrrCents: Number(raw.mrr_cents ?? 0),
  };
}

/** Datos de partida de la previsión de ingresos a 30 días (ADR-112). */
export async function getRevenueForecastInput(): Promise<ForecastInput> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_revenue_forecast");
  if (error) throw new Error(`admin revenue forecast: ${error.message}`);
  const r = (data ?? {}) as Record<string, unknown>;
  const num = (k: string) => Number(r[k] ?? 0);
  return {
    renewCount: num("renew_count"),
    renewCents: num("renew_cents"),
    cancelingCount: num("canceling_count"),
    cancelingCents: num("canceling_cents"),
    packCents30d: num("pack_cents_30d"),
    freeActive: num("free_active"),
    giftsExpiring: num("gifts_expiring"),
    practicedEver: num("practiced_ever"),
    paidEver: num("paid_ever"),
    priceMonthCents: num("price_month_cents"),
  };
}

export type RankedUser = {
  id: string;
  email: string;
  name: string | null;
  /** Segundos con la zona del alumno abierta en el periodo. */
  seconds: number;
  /** Días del periodo con tiempo dentro. */
  days: number;
  /** Preguntas y ejercicios respondidos en el periodo. */
  answers: number;
  lastSeen: string | null;
  premium: boolean;
};

export type UserRanking = { days: number; top: RankedUser[]; recent: RankedUser[] };

/** Alumnos que más usan la web en el periodo y últimos en usarla (ADR-072). Solo administradores. */
export async function getUserRanking(days = 30, limit = 10): Promise<UserRanking> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("admin_user_ranking", {
    p_days: days,
    p_limit: limit,
  });
  if (error) throw new Error(`admin user ranking: ${error.message}`);
  const raw = data as {
    days: number;
    top: Record<string, unknown>[];
    recent: Record<string, unknown>[];
  };
  const toUser = (r: Record<string, unknown>): RankedUser => ({
    id: String(r.id),
    email: String(r.email ?? ""),
    name: r.name ? String(r.name) : null,
    seconds: Number(r.seconds ?? 0),
    days: Number(r.days ?? 0),
    answers: Number(r.answers ?? 0),
    lastSeen: r.last_seen ? String(r.last_seen) : null,
    premium: Boolean(r.premium),
  });
  return { days: Number(raw.days), top: raw.top.map(toUser), recent: raw.recent.map(toUser) };
}
