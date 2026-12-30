-- Copia de supabase/migrations/20261230000100_sample_easy_first.sql (ADR-137).
-- Idempotente (create or replace con las mismas columnas).

-- Test gratis sin registro (ADR-041, ADR-117): la muestra del día sigue siendo la misma,
-- pero las preguntas salen de la más fácil a la más difícil (ADR-137). En Auxiliar del
-- Estado 5 empezaban y solo 1 terminaba: las primeras eran artículos sueltos de la
-- Constitución. Acertar la primera anima a seguir hasta el final, donde se invita a
-- crear la cuenta. Mismas columnas: no cambia nada en la web ni en los permisos.
create or replace function public.exam_sample_questions(p_exam_slug text, p_limit int default 10)
returns table (id uuid, stem text, options jsonb, ref text, locale text, topic_title text, topic_title_ca text)
language sql stable security definer set search_path = '' as $$
  select s.id, s.stem, s.options, s.ref, s.locale, s.topic_title, s.topic_title_ca
    from (
      select q.id, q.stem,
             (select jsonb_agg(o.body order by o.label)
                from public.question_options o where o.question_id = q.id) as options,
             q.source_ref as ref, q.locale::text as locale, t.title as topic_title,
             t.title_ca as topic_title_ca, q.difficulty,
             md5(q.id::text || (now() at time zone 'Europe/Madrid')::date::text) as day_order
        from public.questions q
        left join public.topics t on t.id = q.topic_id
       where q.id in (select public.exam_free_question_ids(p_exam_slug))
       order by day_order
       limit least(greatest(coalesce(p_limit, 10), 1), 20)
    ) s
   order by s.difficulty, s.day_order
$$;
revoke execute on function public.exam_sample_questions(text, int) from public;
grant execute on function public.exam_sample_questions(text, int) to anon, authenticated, service_role;
