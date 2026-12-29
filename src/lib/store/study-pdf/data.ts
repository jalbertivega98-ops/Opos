import "server-only";
import { createServiceClient } from "@/lib/supabase/service";
import type { PdfLesson, PdfQuestion, PdfTopic } from "./render";

/** Configuración de un producto «pdf» de temario (products.config). */
export type StudyPdfConfig = {
  kind: "study_pdf";
  exam_slug: string;
  locale: "es" | "ca";
  /** Nombre de la oposición en la portada. */
  title: string;
  /** Fuente oficial del temario (título y URL de descarga gratuita). */
  source_title: string;
  source_url: string;
  /** Temas del temario, en orden. No es `topic_slugs` a propósito: no abre test en la web. */
  pdf_topics: string[];
  /** Temas que se imprimen como simulacro (réplicas de examen), en orden. */
  pdf_mocks?: string[];
  penalty?: number;
};

export function isStudyPdfConfig(c: unknown): c is StudyPdfConfig {
  const v = c as Partial<StudyPdfConfig> | null;
  return (
    !!v &&
    v.kind === "study_pdf" &&
    typeof v.exam_slug === "string" &&
    (v.locale === "ca" || v.locale === "es") &&
    typeof v.title === "string" &&
    typeof v.source_title === "string" &&
    typeof v.source_url === "string" &&
    v.source_url.startsWith("https://") &&
    Array.isArray(v.pdf_topics) &&
    v.pdf_topics.every((s) => typeof s === "string")
  );
}

type NotesRow = {
  topic_id: string;
  outline: { n: string; title: string }[];
  key_ideas: string[];
  key_ideas_page: number | null;
  glossary: string[];
  amendments: { text: string; url?: string }[];
  lessons: PdfLesson[] | null;
  page_from: number | null;
  page_to: number | null;
  source_url: string | null;
};
type QuestionRow = {
  id: string;
  topic_id: string;
  stem: string;
  explanation: string | null;
  content_hash: string;
  options: { label: string; body: string; is_correct: boolean }[];
};

/**
 * Contenido PUBLICADO (y no de prueba) de los temas del PDF. Usa service_role
 * porque las respuestas correctas no se leen con la sesión del alumno: solo se
 * llama después de comprobar que tiene acceso al producto.
 */
export async function loadStudyPdfTopics(
  cfg: StudyPdfConfig,
): Promise<{ topics: PdfTopic[]; mocks: PdfTopic[] }> {
  const db = createServiceClient();
  const slugs = [...cfg.pdf_topics, ...(cfg.pdf_mocks ?? [])];
  const { data: topics, error } = await db
    .from("topics")
    .select("id, slug, title, title_ca")
    .in("slug", slugs);
  if (error) throw error;
  const ids = (topics ?? []).map((t) => t.id as string);

  const [{ data: notes, error: e1 }, questions] = await Promise.all([
    db
      .from("topic_notes")
      .select(
        "topic_id, outline, key_ideas, key_ideas_page, glossary, amendments, lessons, page_from, page_to, source_url",
      )
      .in("topic_id", ids)
      .eq("locale", cfg.locale)
      .eq("status", "published"),
    loadQuestions(ids, cfg.locale),
  ]);
  if (e1) throw e1;

  const notesBy = new Map(((notes ?? []) as NotesRow[]).map((n) => [n.topic_id, n]));
  const qBy = new Map<string, PdfQuestion[]>();
  for (const q of questions) {
    const list = qBy.get(q.topic_id) ?? [];
    list.push({
      stem: q.stem,
      explanation: q.explanation,
      options: [...q.options].sort((a, b) => a.label.localeCompare(b.label)),
    });
    qBy.set(q.topic_id, list);
  }
  const bySlug = new Map((topics ?? []).map((t) => [t.slug as string, t]));
  const build = (slug: string): PdfTopic | null => {
    const t = bySlug.get(slug);
    if (!t) return null;
    const n = notesBy.get(t.id as string);
    const title = (cfg.locale === "ca" && (t.title_ca as string | null)) || (t.title as string);
    return {
      slug,
      title,
      notes: n ? { ...n, lessons: n.lessons ?? [] } : null,
      questions: qBy.get(t.id as string) ?? [],
    };
  };
  const ok = (x: PdfTopic | null): x is PdfTopic => !!x && (!!x.notes || x.questions.length > 0);
  return {
    topics: cfg.pdf_topics.map(build).filter(ok),
    mocks: (cfg.pdf_mocks ?? []).map(build).filter(ok),
  };
}

async function loadQuestions(topicIds: string[], locale: string): Promise<QuestionRow[]> {
  const db = createServiceClient();
  const out: QuestionRow[] = [];
  // PostgREST corta en 1.000 filas: por páginas, en un orden estable
  for (let from = 0; ; from += 1000) {
    const { data, error } = await db
      .from("questions")
      .select(
        "id, topic_id, stem, explanation, content_hash, options:question_options(label, body, is_correct)",
      )
      .in("topic_id", topicIds)
      .eq("status", "published")
      .eq("is_test", false)
      .eq("locale", locale)
      .order("created_at")
      .order("id")
      .range(from, from + 999);
    if (error) throw error;
    out.push(...((data ?? []) as unknown as QuestionRow[]));
    if (!data || data.length < 1000) break;
  }
  return out;
}
