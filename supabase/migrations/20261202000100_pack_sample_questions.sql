-- =====================================================================
-- 20261202000100 · Tests por ley con un pack gratis concreto (ADR-077)
-- /test/<ley> enseña preguntas de un pack gratuito propio (p. ej. 20 de la
-- Ley 39/2015 en Auxiliar), no todos los temas gratis de la oposición.
-- La corrección sigue en check_exam_sample_answer: el pack es gratis de esa oposición.
-- =====================================================================

-- Muestra del día de un pack GRATIS concreto (tests por ley, ADR-077): mismas columnas y
-- mismo orden diario que exam_sample_questions, sin respuesta ni explicación. Solo packs
-- de preguntas gratuitos y publicados de una oposición publicada; cualquier otro, vacío.
create or replace function public.pack_sample_questions(p_product_slug text, p_limit int default 10)
returns table (id uuid, stem text, options jsonb, ref text, locale text, topic_title text, topic_title_ca text)
language sql stable security definer set search_path = '' as $$
  select q.id, q.stem,
         (select jsonb_agg(o.body order by o.label)
            from public.question_options o where o.question_id = q.id),
         q.source_ref, q.locale::text, t.title, t.title_ca
    from public.products p
    join public.exam_bodies b on b.id = p.exam_body_id and b.is_published
    cross join lateral public.product_question_ids(p.id) pq(id)
    join public.questions q on q.id = pq.id
    left join public.topics t on t.id = q.topic_id
   where p.slug = p_product_slug and p.is_free and p.status = 'published'
     and p.is_test = false and p.type = 'question_pack'
     and q.status = 'published' and q.is_test = false
   order by md5(q.id::text || (now() at time zone 'Europe/Madrid')::date::text)
   limit least(greatest(coalesce(p_limit, 10), 1), 20)
$$;
revoke execute on function public.pack_sample_questions(text, int) from public;
grant execute on function public.pack_sample_questions(text, int) to anon, authenticated, service_role;
