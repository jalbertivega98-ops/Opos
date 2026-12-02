-- Test de la Ley 39/2015 (ADR-077). joel lo aprobó el 02/12/2026 («si»: dejar gratis unas pocas
-- preguntas, como con la Constitución). Crea la función pack_sample_questions (migración
-- 20261202000100) y un pack GRATIS de Auxiliar del Estado con 20 preguntas publicadas del tema
-- I.11 que citan la Ley 39/2015 (fuente BOE-A-2015-10565), elegidas de forma estable.
-- El resto del tema sigue siendo Premium. Idempotente.
begin;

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

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'age-aux-ley-39-2015-gratis', 'question_pack', 'published',
       'Ley 39/2015 · 20 preguntas gratis', 'Llei 39/2015 · 20 preguntes gratis',
       'Preguntas tipo test de la Ley 39/2015 del Procedimiento Administrativo Común, con explicación y artículo del BOE.',
       'Preguntes tipus test de la Llei 39/2015 del Procediment Administratiu Comú, amb explicació i article del BOE.',
       b.id, true, true, '{"locale":"es"}'::jsonb, now()
  from public.exam_bodies b
 where b.slug = 'auxiliar-administrativo-estado'
on conflict (slug) do nothing;

insert into public.product_items (product_id, position, question_id)
select p.id, row_number() over (order by md5(q.id::text)), q.id
  from public.products p
  cross join lateral (
    select q.id
      from public.questions q
      join public.topics t on t.id = q.topic_id and t.slug = 'age-aux-b1-11-procedimiento'
      join public.sources s on s.id = q.source_id
                           and s.url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2015-10565'
     where q.status = 'published' and q.is_test = false
     order by md5(q.id::text)
     limit 20) q
 where p.slug = 'age-aux-ley-39-2015-gratis'
   and not exists (select 1 from public.product_items i where i.product_id = p.id);

commit;
