-- Agentes de Hacienda, Prisiones de Cataluña y Bombers: de 2 a 5 simulacros (28/12/2026).
-- Cada oposición tenía un simulacro de temario y otro de supuestos o réplica.
-- Se añaden 3 simulacros de temario con el mismo formato oficial. Los de temario
-- usan config.bank_slice para no repetir preguntas entre sí.
-- Los simulacros con cupos reparte cada tema (el hash global de Correos deja
-- cortos los temas de 20 preguntas de Hacienda). Sin cupos, sigue el hash global.
-- Conserva slug, nombre y acceso Free/Premium de los simulacros ya publicados.
-- Idempotente.
begin;

-- Preguntas publicadas de un prefijo, recortadas al tramo del simulacro si lo hay.
-- Con cupos, cada tema se reparte por content_hash; sin cupos, el hash es global.
create or replace function public.mock_sliced_prefix_pool(
  p_prefix text,
  p_locale text,
  p_is_test boolean,
  p_slice jsonb,
  p_by_topic boolean
)
returns table (question_id uuid, topic_slug text)
language sql stable security definer set search_path = '' as $$
  with pool as (
    select m.question_id, m.topic_slug, q.topic_id, q.content_hash
      from public.mock_prefix_pool(p_prefix, p_locale, p_is_test) m
      join public.questions q on q.id = m.question_id
  ),
  numbered as (
    select pool.question_id, pool.topic_slug, pool.content_hash,
           mod(
             (row_number() over (
                partition by pool.topic_id
                order by pool.content_hash, pool.question_id
              ) - 1),
             greatest(coalesce((p_slice->>'of')::int, 1), 1)
           ) as topic_slice
      from pool
  )
  select n.question_id, n.topic_slug
    from numbered n
   where p_slice is null
      or (
        p_by_topic
        and n.topic_slice = (p_slice->>'index')::int
      )
      or (
        not p_by_topic
        and mod(
              (('x' || substr(n.content_hash, 1, 8))::bit(32)::bigint),
              (p_slice->>'of')::bigint
            ) = (p_slice->>'index')::bigint
      )
$$;
revoke execute on function public.mock_sliced_prefix_pool(text, text, boolean, jsonb, boolean)
  from public, anon, authenticated;
grant execute on function public.mock_sliced_prefix_pool(text, text, boolean, jsonb, boolean)
  to service_role;

-- El banco del producto respeta bank_slice. Correos (sin cupos) sigue el hash global.
create or replace function public.mock_pool(p_product uuid)
returns table (question_id uuid, topic_slug text)
language sql stable security definer set search_path = '' as $$
  with cfg as materialized (
    select p.is_test, public.mock_config(p.config) as c
      from public.products p
     where p.id = p_product and p.type = 'mock_exam'
  )
  select s.question_id, s.topic_slug
    from cfg
    cross join lateral public.mock_sliced_prefix_pool(
      cfg.c->>'topic_prefix',
      cfg.c->>'locale',
      cfg.is_test,
      cfg.c->'bank_slice',
      cfg.c ? 'quotas'
    ) s
$$;
revoke execute on function public.mock_pool(uuid) from public, anon, authenticated;
grant execute on function public.mock_pool(uuid) to service_role;

-- Cada cupo tiene que cubrir su tramo, no solo el banco entero.
create or replace function public.mock_quotas_ready(p_product uuid)
returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce(bool_and(
           (select count(*) from public.mock_sliced_prefix_pool(
              e->>'topic_prefix', c->>'locale', p.is_test, c->'bank_slice', true))
             >= (e->>'questions')::int), true)
    from public.products p
    cross join lateral (select public.mock_config(p.config) as c) cfg
    cross join lateral jsonb_array_elements(coalesce(cfg.c->'quotas', '[]'::jsonb)) e
   where p.id = p_product
$$;
revoke execute on function public.mock_quotas_ready(uuid) from public, anon;
grant execute on function public.mock_quotas_ready(uuid) to authenticated;

-- Inicio: con cupos, cada cupo sale de su tramo; sin cupos, mock_pool ya recorta.
create or replace function public.mock_start(p_user uuid, p_product uuid)
returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_p public.products%rowtype;
  v_c jsonb;
  v_n int;
  v_id uuid;
  v_status public.account_status;
  v_q jsonb;
  v_pos int := 0;
  v_k int;
begin
  select status into v_status from public.profiles where id = p_user;
  if v_status is distinct from 'active' then
    raise exception 'Cuenta no activa' using errcode = '42501';
  end if;
  if not public.has_product_access(p_product, p_user) then
    raise exception 'Sin acceso a este producto' using errcode = '42501';
  end if;
  select * into v_p from public.products where id = p_product;
  if v_p.type <> 'mock_exam' then
    raise exception 'El producto no es un simulacro' using errcode = '22023';
  end if;
  v_c := public.mock_config(v_p.config);
  if v_c->>'kind' in ('psycho', 'sections') then
    raise exception 'Este simulacro se genera en el servidor' using errcode = '22023';
  end if;

  select id into v_id from public.mock_attempts
   where user_id = p_user and product_id = p_product and status = 'active' and deadline > now()
   order by started_at desc limit 1;
  if v_id is not null then
    return v_id;
  end if;

  v_n := (v_c->>'questions')::int;
  if v_c ? 'quotas' then
    if not public.mock_quotas_ready(p_product) then
      raise exception 'El simulacro aún no tiene suficientes preguntas publicadas' using errcode = '22023';
    end if;
  elsif (select count(*) from public.mock_pool(p_product)) < v_n then
    raise exception 'El simulacro aún no tiene suficientes preguntas publicadas' using errcode = '22023';
  end if;

  insert into public.mock_attempts (user_id, product_id, title, title_ca, config, item_count, deadline)
  values (p_user, p_product, v_p.title, v_p.title_ca, v_c, v_n,
          now() + make_interval(mins => (v_c->>'minutes')::int))
  returning id into v_id;

  if v_c ? 'quotas' then
    for v_q in select e from jsonb_array_elements(v_c->'quotas') e loop
      insert into public.mock_attempt_items (attempt_id, position, user_id, question_id, topic_slug, presented)
      select v_id, (v_pos + row_number() over (order by random()) - 1)::smallint, p_user,
             s.question_id, s.topic_slug, public.question_presented(s.question_id)
        from (select r.question_id, r.topic_slug
                from (select m.*, row_number() over (partition by m.topic_slug order by random()) as rn
                        from public.mock_sliced_prefix_pool(
                               v_q->>'topic_prefix', v_c->>'locale', v_p.is_test,
                               v_c->'bank_slice', true) m
                       where not exists (select 1 from public.mock_attempt_items x
                                          where x.attempt_id = v_id and x.question_id = m.question_id)) r
               order by r.rn, random()
               limit (v_q->>'questions')::int) s;
      get diagnostics v_k = row_count;
      v_pos := v_pos + v_k;
    end loop;
    with shuffled as (
      select position as old_pos, (row_number() over (order by random()) - 1)::smallint as new_pos
        from public.mock_attempt_items where attempt_id = v_id)
    update public.mock_attempt_items i
       set position = (s.new_pos + 1000)::smallint
      from shuffled s
     where i.attempt_id = v_id and i.position = s.old_pos;
    update public.mock_attempt_items set position = (position - 1000)::smallint
     where attempt_id = v_id;
    update public.mock_attempts set item_count = v_pos where id = v_id;
  else
    insert into public.mock_attempt_items (attempt_id, position, user_id, question_id, topic_slug, presented)
    select v_id, (row_number() over (order by random()) - 1)::smallint, p_user, s.question_id,
           s.topic_slug, public.question_presented(s.question_id)
      from (select r.question_id, r.topic_slug
              from (select m.*, row_number() over (partition by m.topic_slug order by random()) as rn
                      from public.mock_pool(p_product) m) r
             order by r.rn, random()
             limit v_n) s;
  end if;

  insert into public.activity_events (user_id, kind, metadata)
  values (p_user, 'mock.started', jsonb_build_object('attempt', v_id, 'product', p_product));
  update public.profiles set last_active_at = now() where id = p_user;
  return v_id;
end $$;
revoke execute on function public.mock_start(uuid, uuid) from public, anon, authenticated;
grant execute on function public.mock_start(uuid, uuid) to service_role;

-- Simulacro de temario original: mismo slug, nombre y acceso; ahora tramo 0 de 4.
update public.products
   set config = config || '{"bank_slice":{"index":0,"of":4}}'::jsonb
 where slug in (
   'aeat-simulacro-primer-ejercicio-2026',
   'pcat-simulacre-test-2026',
   'bomb-simulacre-coneixements-2026'
 );

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select v.slug, 'mock_exam', 'draft', v.title, v.title_ca, v.descr, v.descr_ca,
       src.exam_body_id, false, true,
       src.config || jsonb_build_object('bank_slice', jsonb_build_object('index', v.idx, 'of', 4))
  from (values
    ('aeat-simulacro-primer-ejercicio-2026', 1,
     'aeat-simulacro-primer-ejercicio-2026-2',
     'Agentes de Hacienda · Simulacro del primer ejercicio nº 2 (formato oficial)',
     'Agents d''Hisenda · Simulacre del primer exercici núm. 2 (format oficial)',
     'Como el primer ejercicio del acceso libre: 80 preguntas de 4 respuestas en 90 minutos, 25 de materias comunes y 55 de Hacienda Pública y Derecho Tributario. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 10; se supera con 5. Banco distinto del simulacro nº 1 para no repetir preguntas.',
     'Com el primer exercici de l''accés lliure: 80 preguntes de 4 respostes en 90 minuts. Cada error resta un quart d''encert. Nota de 0 a 10; s''aprova amb 5. Banc diferent del simulacre núm. 1.'),
    ('aeat-simulacro-primer-ejercicio-2026', 2,
     'aeat-simulacro-primer-ejercicio-2026-3',
     'Agentes de Hacienda · Simulacro del primer ejercicio nº 3 (formato oficial)',
     'Agents d''Hisenda · Simulacre del primer exercici núm. 3 (format oficial)',
     'Como el primer ejercicio del acceso libre: 80 preguntas de 4 respuestas en 90 minutos, 25 de materias comunes y 55 de Hacienda Pública y Derecho Tributario. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 10; se supera con 5. Banco distinto de los simulacros nº 1 y 2.',
     'Com el primer exercici de l''accés lliure: 80 preguntes en 90 minuts. Cada error resta un quart d''encert. Nota de 0 a 10; s''aprova amb 5. Banc diferent dels simulacres núm. 1 i 2.'),
    ('aeat-simulacro-primer-ejercicio-2026', 3,
     'aeat-simulacro-primer-ejercicio-2026-4',
     'Agentes de Hacienda · Simulacro del primer ejercicio nº 4 (formato oficial)',
     'Agents d''Hisenda · Simulacre del primer exercici núm. 4 (format oficial)',
     'Como el primer ejercicio del acceso libre: 80 preguntas de 4 respuestas en 90 minutos, 25 de materias comunes y 55 de Hacienda Pública y Derecho Tributario. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 10; se supera con 5. Banco distinto de los simulacros anteriores.',
     'Com el primer exercici de l''accés lliure: 80 preguntes en 90 minuts. Cada error resta un quart d''encert. Nota de 0 a 10; s''aprova amb 5. Banc diferent dels simulacres anteriors.'),
    ('pcat-simulacre-test-2026', 1,
     'pcat-simulacre-test-2026-2',
     'Prisiones de Cataluña · Simulacro del test de conocimientos nº 2 (60 preguntas)',
     'Presons de Catalunya · Simulacre del test de coneixements núm. 2 (60 preguntes)',
     '60 preguntas de 4 opciones, como el primer ejercicio: 15 de la parte general y 45 de la específica. Cada error resta 1/4 de acierto y en blanco no resta. Nota de 0 a 15; el mínimo oficial es 7,5. 90 minutos. Banco distinto del simulacro nº 1 para no repetir preguntas.',
     '60 preguntes de 4 opcions, com el primer exercici: 15 de la part general i 45 de l''específica. Cada error resta 1/4 d''encert. Nota de 0 a 15; el mínim oficial és 7,5. 90 minuts. Banc diferent del simulacre núm. 1.'),
    ('pcat-simulacre-test-2026', 2,
     'pcat-simulacre-test-2026-3',
     'Prisiones de Cataluña · Simulacro del test de conocimientos nº 3 (60 preguntas)',
     'Presons de Catalunya · Simulacre del test de coneixements núm. 3 (60 preguntes)',
     '60 preguntas de 4 opciones, como el primer ejercicio: 15 de la parte general y 45 de la específica. Cada error resta 1/4 de acierto y en blanco no resta. Nota de 0 a 15; el mínimo oficial es 7,5. 90 minutos. Banco distinto de los simulacros nº 1 y 2.',
     '60 preguntes de 4 opcions, com el primer exercici. Cada error resta 1/4 d''encert. Nota de 0 a 15; el mínim oficial és 7,5. 90 minuts. Banc diferent dels simulacres núm. 1 i 2.'),
    ('pcat-simulacre-test-2026', 3,
     'pcat-simulacre-test-2026-4',
     'Prisiones de Cataluña · Simulacro del test de conocimientos nº 4 (60 preguntas)',
     'Presons de Catalunya · Simulacre del test de coneixements núm. 4 (60 preguntes)',
     '60 preguntas de 4 opciones, como el primer ejercicio: 15 de la parte general y 45 de la específica. Cada error resta 1/4 de acierto y en blanco no resta. Nota de 0 a 15; el mínimo oficial es 7,5. 90 minutos. Banco distinto de los simulacros anteriores.',
     '60 preguntes de 4 opcions, com el primer exercici. Cada error resta 1/4 d''encert. Nota de 0 a 15; el mínim oficial és 7,5. 90 minuts. Banc diferent dels simulacres anteriors.'),
    ('bomb-simulacre-coneixements-2026', 1,
     'bomb-simulacre-coneixements-2026-2',
     'Bombers de la Generalitat · Simulacro de la prueba de conocimientos nº 2 (70 preguntas)',
     'Bombers de la Generalitat · Simulacre de la prova de coneixements núm. 2 (70 preguntes)',
     'Como la prueba de conocimientos de la convocatoria 81/26: 70 preguntas de 4 opciones de los 34 temas, con más peso de las materias técnicas y de intervención. 80 minutos, cada error resta 1/4 y en blanco no cuenta. Nota de 0 a 8 y mínimo 4. Banco distinto del simulacro nº 1 para no repetir preguntas.',
     'Com la prova de coneixements de la convocatòria 81/26: 70 preguntes en 80 minuts. Cada error resta 1/4. Nota de 0 a 8 i mínim 4. Banc diferent del simulacre núm. 1.'),
    ('bomb-simulacre-coneixements-2026', 2,
     'bomb-simulacre-coneixements-2026-3',
     'Bombers de la Generalitat · Simulacro de la prueba de conocimientos nº 3 (70 preguntas)',
     'Bombers de la Generalitat · Simulacre de la prova de coneixements núm. 3 (70 preguntes)',
     'Como la prueba de conocimientos de la convocatoria 81/26: 70 preguntas de 4 opciones de los 34 temas. 80 minutos, cada error resta 1/4 y en blanco no cuenta. Nota de 0 a 8 y mínimo 4. Banco distinto de los simulacros nº 1 y 2.',
     'Com la prova de coneixements de la convocatòria 81/26: 70 preguntes en 80 minuts. Cada error resta 1/4. Nota de 0 a 8 i mínim 4. Banc diferent dels simulacres núm. 1 i 2.'),
    ('bomb-simulacre-coneixements-2026', 3,
     'bomb-simulacre-coneixements-2026-4',
     'Bombers de la Generalitat · Simulacro de la prueba de conocimientos nº 4 (70 preguntas)',
     'Bombers de la Generalitat · Simulacre de la prova de coneixements núm. 4 (70 preguntes)',
     'Como la prueba de conocimientos de la convocatoria 81/26: 70 preguntas de 4 opciones de los 34 temas. 80 minutos, cada error resta 1/4 y en blanco no cuenta. Nota de 0 a 8 y mínimo 4. Banco distinto de los simulacros anteriores.',
     'Com la prova de coneixements de la convocatòria 81/26: 70 preguntes en 80 minuts. Cada error resta 1/4. Nota de 0 a 8 i mínim 4. Banc diferent dels simulacres anteriors.')
  ) as v(src_slug, idx, slug, title, title_ca, descr, descr_ca)
  join public.products src on src.slug = v.src_slug
on conflict (slug) do update set
  config = excluded.config,
  title = excluded.title,
  title_ca = excluded.title_ca,
  description = excluded.description,
  description_ca = excluded.description_ca,
  is_free = false,
  included_in_premium = true;

-- Publica los nuevos si el simulacro de temario original ya está publicado y el tramo cubre los cupos.
update public.products p
   set status = 'published', published_at = coalesce(p.published_at, now())
 where p.slug in (
         'aeat-simulacro-primer-ejercicio-2026-2',
         'aeat-simulacro-primer-ejercicio-2026-3',
         'aeat-simulacro-primer-ejercicio-2026-4',
         'pcat-simulacre-test-2026-2',
         'pcat-simulacre-test-2026-3',
         'pcat-simulacre-test-2026-4',
         'bomb-simulacre-coneixements-2026-2',
         'bomb-simulacre-coneixements-2026-3',
         'bomb-simulacre-coneixements-2026-4'
       )
   and p.status <> 'published'
   and public.mock_quotas_ready(p.id)
   and exists (
     select 1 from public.products src
      where src.slug = case
        when p.slug like 'aeat-%' then 'aeat-simulacro-primer-ejercicio-2026'
        when p.slug like 'pcat-%' then 'pcat-simulacre-test-2026'
        else 'bomb-simulacre-coneixements-2026'
      end
        and src.status = 'published'
   );

-- Los packs de intentos y el pack completo incluyen los simulacros nuevos.
insert into public.product_items (product_id, position, child_product_id)
select pack.id,
       coalesce((select max(i.position) from public.product_items i where i.product_id = pack.id), 0)
         + row_number() over (partition by pack.id order by child.slug),
       child.id
  from (values
    ('aeat-10-simulacros', 'aeat-simulacro-primer-ejercicio-2026-2'),
    ('aeat-10-simulacros', 'aeat-simulacro-primer-ejercicio-2026-3'),
    ('aeat-10-simulacros', 'aeat-simulacro-primer-ejercicio-2026-4'),
    ('pcat-10-simulacros', 'pcat-simulacre-test-2026-2'),
    ('pcat-10-simulacros', 'pcat-simulacre-test-2026-3'),
    ('pcat-10-simulacros', 'pcat-simulacre-test-2026-4'),
    ('pcat-pack-complet-2026', 'pcat-simulacre-test-2026-2'),
    ('pcat-pack-complet-2026', 'pcat-simulacre-test-2026-3'),
    ('pcat-pack-complet-2026', 'pcat-simulacre-test-2026-4'),
    ('bomb-10-simulacros', 'bomb-simulacre-coneixements-2026-2'),
    ('bomb-10-simulacros', 'bomb-simulacre-coneixements-2026-3'),
    ('bomb-10-simulacros', 'bomb-simulacre-coneixements-2026-4')
  ) as v(pack_slug, child_slug)
  join public.products pack on pack.slug = v.pack_slug
  join public.products child on child.slug = v.child_slug
 where not exists (
   select 1 from public.product_items i
    where i.product_id = pack.id and i.child_product_id = child.id
 );

commit;
