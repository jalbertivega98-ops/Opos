-- Tests de la Ley 40/2015, Word y Excel (ADR-078), con el mismo patrón que la Ley 39/2015 (98-):
-- un pack GRATIS de Auxiliar del Estado con 20 preguntas publicadas de cada uno, elegidas de forma
-- estable. El resto de cada tema sigue siendo Premium. Requiere 98- (pack_sample_questions).
-- joel aprobó el patrón el 02/12/2026; esta tanda se fusiona solo con su «fusiona». Idempotente.
begin;

create temporary table free_law_pack (slug text, title text, title_ca text, descr text, descr_ca text,
                                      topic text, source_url text) on commit drop;
insert into free_law_pack values
  ('age-aux-ley-40-2015-gratis', 'Ley 40/2015 · 20 preguntas gratis', 'Llei 40/2015 · 20 preguntes gratis',
   'Preguntas tipo test de la Ley 40/2015 de Régimen Jurídico del Sector Público, con explicación y artículo del BOE.',
   'Preguntes tipus test de la Llei 40/2015 de Règim Jurídic del Sector Públic, amb explicació i article del BOE.',
   'age-aux-b1-08-age', 'https://www.boe.es/buscar/act.php?id=BOE-A-2015-10566'),
  ('age-aux-word-gratis', 'Word · 20 preguntas gratis', 'Word · 20 preguntes gratis',
   'Preguntas tipo test de Word para Microsoft 365 como las del Bloque II, con explicación y fuente.',
   'Preguntes tipus test de Word per a Microsoft 365 com les del Bloc II, amb explicació i font.',
   'age-aux-b2-08-word', null),
  ('age-aux-excel-gratis', 'Excel · 20 preguntas gratis', 'Excel · 20 preguntes gratis',
   'Preguntas tipo test de Excel para Microsoft 365 como las del Bloque II, con explicación y fuente.',
   'Preguntes tipus test d''Excel per a Microsoft 365 com les del Bloc II, amb explicació i font.',
   'age-aux-b2-09-excel', null);

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select f.slug, 'question_pack', 'published', f.title, f.title_ca, f.descr, f.descr_ca,
       b.id, true, true, '{"locale":"es"}'::jsonb, now()
  from free_law_pack f
  join public.exam_bodies b on b.slug = 'auxiliar-administrativo-estado'
on conflict (slug) do nothing;

insert into public.product_items (product_id, position, question_id)
select p.id, row_number() over (partition by p.id order by md5(q.id::text)), q.id
  from free_law_pack f
  join public.products p on p.slug = f.slug
  cross join lateral (
    select q.id
      from public.questions q
      join public.topics t on t.id = q.topic_id and t.slug = f.topic
      left join public.sources s on s.id = q.source_id
     where q.status = 'published' and q.is_test = false
       and (f.source_url is null or s.url = f.source_url)
     order by md5(q.id::text)
     limit 20) q
 where not exists (select 1 from public.product_items i where i.product_id = p.id);

commit;
