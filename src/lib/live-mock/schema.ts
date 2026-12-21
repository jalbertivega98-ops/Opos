import { z } from "zod";

export const joinLiveSchema = z.object({
  editionId: z.uuid(),
  alias: z.string().trim().max(24).optional().or(z.literal("")),
});

export const saveLiveAnswerSchema = z.object({
  entryId: z.uuid(),
  position: z.number().int().min(0).max(119),
  choice: z.number().int().min(0).max(5).nullable(),
});

export const submitLiveSchema = z.object({ entryId: z.uuid() });

export const scheduleLiveSchema = z.object({
  examId: z.uuid(),
  slug: z
    .string()
    .regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/)
    .max(80),
  title: z.string().trim().min(3).max(160),
  titleCa: z.string().trim().max(160).optional().or(z.literal("")),
  opensAt: z.string().regex(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/),
  closesAt: z.string().regex(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/),
  questions: z.coerce.number().int().min(1).max(120),
  minutes: z.coerce.number().int().min(1).max(300),
  penalty: z.coerce.number().min(0).max(1),
  passMark: z.coerce.number().min(0).max(1000),
  maxMark: z.coerce.number().positive().max(1000),
  topicPrefix: z.string().regex(/^[a-z0-9-]{2,80}$/),
  locale: z.enum(["", "es", "ca"]),
});

const topicSchema = z.object({
  slug: z.string(),
  title: z.string().nullable(),
  title_ca: z.string().nullable(),
  correct: z.number().int(),
  wrong: z.number().int(),
  blank: z.number().int(),
  total: z.number().int(),
});

const scoreSchema = z.object({
  correct: z.number().int(),
  wrong: z.number().int(),
  blank: z.number().int(),
  void: z.number().int(),
  score: z.number(),
  mark: z.number(),
  passed: z.boolean(),
  place: z.number().int(),
  percentile: z.number().int(),
  participants: z.number().int(),
  cohort_cutoff: z.number().nullable(),
  passed_count: z.number().int().nullable(),
  topics: z.array(topicSchema).nullish(),
});

const editionSchema = z.object({
  id: z.uuid(),
  slug: z.string(),
  title: z.string(),
  title_ca: z.string().nullable(),
  exam_id: z.uuid(),
  exam_slug: z.string(),
  exam_name: z.string(),
  exam_name_ca: z.string().nullable(),
  opens_at: z.string(),
  closes_at: z.string(),
  questions: z.number().int(),
  minutes: z.number().int(),
  penalty: z.number(),
  pass_mark: z.number(),
  max_mark: z.number(),
});

const resultSchema = z.object({
  found: z.literal(true),
  phase: z.enum(["scheduled", "open", "closed"]),
  premium: z.boolean(),
  participated: z.boolean(),
  entry_id: z.uuid().nullable(),
  alias: z.string().nullable(),
  status: z.enum(["active", "submitted", "expired"]).nullable(),
  playable: z.boolean(),
  can_join: z.boolean(),
  needs_premium: z.boolean(),
  edition: editionSchema,
  score: scoreSchema.nullable(),
});

export type LiveTopic = z.infer<typeof topicSchema>;
export type LiveScore = z.infer<typeof scoreSchema> & { topics: LiveTopic[] | null };
export type LiveEdition = z.infer<typeof editionSchema>;
export type LiveResult =
  { found: false } | (Omit<z.infer<typeof resultSchema>, "score"> & { score: LiveScore | null });

const paperItemSchema = z.object({
  position: z.number().int(),
  stem: z.string(),
  options: z.array(z.string()),
  chosen: z.number().int().nullable(),
});

const paperSchema = z.object({
  ok: z.boolean(),
  remaining_ms: z.number(),
  items: z.array(paperItemSchema),
});

export type LivePaper = {
  ok: boolean;
  remainingMs: number;
  items: z.infer<typeof paperItemSchema>[];
};

const reviewItemSchema = z.object({
  position: z.number().int(),
  topic: z.string().nullable(),
  topic_ca: z.string().nullable(),
  stem: z.string(),
  options: z.array(z.string()),
  chosen: z.number().int().nullable(),
  answer: z.number().int(),
  explanation: z.string().nullable(),
  ref: z.string().nullable(),
});

const reviewSchema = z.object({
  unlocked: z.boolean(),
  items: z.array(reviewItemSchema),
});

export type LiveReview = z.infer<typeof reviewSchema>;

const rankRowSchema = z.object({
  alias: z.string(),
  mark: z.number(),
  place: z.number().int(),
  percentile: z.number().int(),
  mine: z.boolean(),
});

const rankingSchema = z.object({
  ready: z.boolean(),
  participants: z.number().int(),
  pass_mark: z.number(),
  max_mark: z.number(),
  cohort_cutoff: z.number().nullable(),
  passed_count: z.number().int().nullable(),
  rows: z.array(rankRowSchema),
});

export type LiveRanking = z.infer<typeof rankingSchema>;

const upcomingSchema = z.object({
  id: z.uuid(),
  slug: z.string(),
  title: z.string(),
  title_ca: z.string().nullable(),
  opens_at: z.string(),
  closes_at: z.string(),
  questions: z.number().int(),
  minutes: z.number().int(),
  penalty: z.number(),
  pass_mark: z.number(),
  max_mark: z.number(),
  phase: z.enum(["scheduled", "open"]),
  joined: z.boolean(),
  entry_id: z.uuid().nullable(),
  alias: z.string().nullable(),
  resume: z.boolean(),
  can_join: z.boolean(),
  needs_premium: z.boolean(),
});

const historySchema = z.object({
  id: z.uuid(),
  title: z.string(),
  title_ca: z.string().nullable(),
  closes_at: z.string(),
  max_mark: z.number(),
  mark: z.number(),
  place: z.number().int(),
  percentile: z.number().int(),
  participants: z.number().int(),
  passed: z.boolean(),
});

const closedSchema = z.object({
  id: z.uuid(),
  title: z.string(),
  title_ca: z.string().nullable(),
  closes_at: z.string(),
  participants: z.number().int(),
});

const examSchema = z.object({
  id: z.uuid(),
  slug: z.string(),
  name: z.string(),
  name_ca: z.string().nullable(),
  primary: z.boolean(),
  premium: z.boolean(),
  upcoming: upcomingSchema.nullable(),
  latest_closed: closedSchema.nullable(),
  history: z.array(historySchema),
  hidden_history: z.number().int(),
});

const overviewSchema = z.object({ exams: z.array(examSchema) });

export type LiveOverview = z.infer<typeof overviewSchema>;
export type LiveExamCard = z.infer<typeof examSchema>;

function reject(label: string): never {
  throw new Error(`Simulacro en vivo no válido (${label})`);
}

export function parseLiveResult(input: unknown): LiveResult {
  if (!input || typeof input !== "object" || !("found" in input) || input.found !== true) {
    if (!z.object({ found: z.literal(false) }).safeParse(input).success) reject("result");
    return { found: false };
  }
  const parsed = resultSchema.safeParse(input);
  if (!parsed.success) reject("result");
  const data = parsed.data;
  if (data.phase !== "closed" && data.score !== null) reject("result");
  if (!data.premium && data.score?.topics != null) reject("result");
  return {
    ...data,
    score: data.score
      ? { ...data.score, topics: data.premium ? (data.score.topics ?? null) : null }
      : null,
  };
}

export function parseLivePaper(input: unknown): LivePaper {
  const parsed = paperSchema.safeParse(input);
  if (!parsed.success) reject("paper");
  if (!parsed.data.ok && parsed.data.items.length > 0) reject("paper");
  if (!parsed.data.ok) return { ok: false, remainingMs: 0, items: [] };
  return {
    ok: true,
    remainingMs: parsed.data.remaining_ms,
    items: parsed.data.items.map((item) => ({
      position: item.position,
      stem: item.stem,
      options: item.options,
      chosen: item.chosen,
    })),
  };
}

export function parseLiveReview(input: unknown): LiveReview {
  const parsed = reviewSchema.safeParse(input);
  if (!parsed.success) reject("review");
  if (!parsed.data.unlocked && parsed.data.items.length > 0) reject("review");
  if (!parsed.data.unlocked) return { unlocked: false, items: [] };
  return {
    unlocked: true,
    items: parsed.data.items.map((item) => ({
      position: item.position,
      topic: item.topic,
      topic_ca: item.topic_ca,
      stem: item.stem,
      options: item.options,
      chosen: item.chosen,
      answer: item.answer,
      explanation: item.explanation,
      ref: item.ref,
    })),
  };
}

export function parseLiveRanking(input: unknown): LiveRanking {
  const parsed = rankingSchema.safeParse(input);
  if (!parsed.success) reject("ranking");
  if (!parsed.data.ready && parsed.data.rows.length > 0) reject("ranking");
  if (!parsed.data.ready) {
    return { ...parsed.data, rows: [] };
  }
  return {
    ...parsed.data,
    rows: parsed.data.rows.map((row) => ({
      alias: row.alias,
      mark: row.mark,
      place: row.place,
      percentile: row.percentile,
      mine: row.mine,
    })),
  };
}

export function parseLiveOverview(input: unknown): LiveOverview {
  const parsed = overviewSchema.safeParse(input);
  if (!parsed.success) reject("overview");
  return parsed.data;
}
