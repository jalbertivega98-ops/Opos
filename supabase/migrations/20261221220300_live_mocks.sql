-- =====================================================================
-- Simulacros en vivo con ránking por oposición (ADR-103)
--
-- Una edición es una ventana fija: las mismas preguntas, en el mismo orden,
-- para quien participe. La clave y la explicación viven en live_mock_keys,
-- sin permisos para anon, authenticated ni service_role. La nota se calcula
-- al entregar, pero las funciones no la devuelven hasta closes_at: así no se
-- puede usar la corrección para filtrar soluciones mientras otros siguen.
--
-- Gratis (cuenta activa): un simulacro en vivo por oposición. Al cerrar ve
-- nota, puesto, percentil y la nota de corte orientativa. Premium de esa
-- oposición (o el Premium global): todas las ediciones, desglose por tema,
-- revisión de fallos y el historial completo.
-- El ránking es anónimo (alias, nunca el nombre del perfil).
-- =====================================================================

create table public.live_mock_editions (
  id uuid primary key default gen_random_uuid(),
  exam_body_id uuid not null references public.exam_bodies (id) on delete restrict,
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(slug) <= 80),
  title text not null check (char_length(title) between 3 and 160),
  title_ca text check (title_ca is null or char_length(title_ca) between 3 and 160),
  opens_at timestamptz not null,
  closes_at timestamptz not null,
  questions smallint not null check (questions between 1 and 120),
  minutes smallint not null check (minutes between 1 and 300),
  penalty numeric(6, 3) not null check (penalty >= 0 and penalty <= 1),
  pass_mark numeric(6, 2) not null check (pass_mark >= 0),
  max_mark numeric(6, 2) not null check (max_mark > 0),
  topic_prefix text not null check (topic_prefix ~ '^[a-z0-9-]{2,80}$'),
  locale text check (locale is null or locale in ('es', 'ca')),
  created_at timestamptz not null default now(),
  check (closes_at > opens_at),
  check (closes_at <= opens_at + interval '24 hours'),
  check (closes_at >= opens_at + interval '5 minutes')
);
create index live_mock_editions_exam_idx on public.live_mock_editions (exam_body_id, opens_at);

-- Enunciado congelado, sin solución.
create table public.live_mock_items (
  edition_id uuid not null references public.live_mock_editions (id) on delete cascade,
  position smallint not null check (position >= 0),
  question_id uuid references public.questions (id) on delete set null,
  topic_slug text,
  presented jsonb not null,
  primary key (edition_id, position)
);

-- Solución. Nadie salvo el propietario de la función (SECURITY DEFINER) la lee.
create table public.live_mock_keys (
  edition_id uuid not null references public.live_mock_editions (id) on delete cascade,
  position smallint not null check (position >= 0),
  answer_index smallint check (answer_index between 0 and 5),
  explanation jsonb,
  topic_slug text,
  primary key (edition_id, position)
);

create table public.live_mock_entries (
  id uuid primary key default gen_random_uuid(),
  edition_id uuid not null references public.live_mock_editions (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  alias text not null check (char_length(alias) between 2 and 32),
  started_at timestamptz not null default now(),
  deadline timestamptz not null,
  submitted_at timestamptz,
  status text not null default 'active' check (status in ('active', 'submitted', 'expired')),
  unique (edition_id, user_id),
  unique (edition_id, alias)
);
create index live_mock_entries_user_idx on public.live_mock_entries (user_id, started_at desc);

-- Solo la opción elegida. No hay is_correct ni answer_index.
create table public.live_mock_answers (
  entry_id uuid not null references public.live_mock_entries (id) on delete cascade,
  position smallint not null check (position >= 0),
  user_id uuid not null references auth.users (id) on delete cascade,
  chosen_index smallint check (chosen_index between 0 and 5),
  updated_at timestamptz not null default now(),
  primary key (entry_id, position)
);

-- Nota ya calculada. Sin GRANT: no sale por la API hasta que una función la pida
-- y solo si la ventana está cerrada.
create table public.live_mock_results (
  entry_id uuid primary key references public.live_mock_entries (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  correct_count smallint not null,
  wrong_count smallint not null,
  blank_count smallint not null,
  void_count smallint not null,
  score numeric(6, 2) not null,
  mark numeric(6, 2) not null,
  passed boolean not null,
  topic_breakdown jsonb not null,
  scored_at timestamptz not null default now()
);

alter table public.live_mock_editions enable row level security;
alter table public.live_mock_items enable row level security;
alter table public.live_mock_keys enable row level security;
alter table public.live_mock_entries enable row level security;
alter table public.live_mock_answers enable row level security;
alter table public.live_mock_results enable row level security;

revoke all on public.live_mock_editions, public.live_mock_items, public.live_mock_keys,
  public.live_mock_entries, public.live_mock_answers, public.live_mock_results
  from public, anon, authenticated, service_role;
grant select on public.live_mock_editions, public.live_mock_entries, public.live_mock_answers
  to authenticated;

-- La edición no lleva preguntas ni soluciones: el formato se puede leer.
create policy "live_mock_editions: lectura" on public.live_mock_editions
  for select to authenticated using (true);
create policy "live_mock_entries: propios" on public.live_mock_entries
  for select to authenticated using (user_id = (select auth.uid()));
create policy "live_mock_answers: propios" on public.live_mock_answers
  for select to authenticated using (user_id = (select auth.uid()));
-- items, keys y results: sin política y sin GRANT. RLS deniega igual si alguien reabre el GRANT.

-- ---------------------------------------------------------------------
-- Nota mínima del 30 % mejor de esa edición (estadística del grupo, no una
-- nota de corte oficial). null si hay menos de dos notas.
-- ---------------------------------------------------------------------
create function public.live_mock_cohort_cutoff(p_marks numeric[])
returns numeric
language sql immutable set search_path = '' as $$
  select case
    when p_marks is null or cardinality(p_marks) < 2 then null
    else (
      select u.m
        from unnest(p_marks) as u(m)
       order by u.m desc
       offset (ceil(cardinality(p_marks)::numeric * 0.30)::int - 1)
       limit 1)
  end
$$;

-- Misma regla que has_product_access: suscripción active/trialing de la
-- oposición o el Premium antiguo sin oposición.
create function public.live_mock_has_premium(p_exam uuid, p_user uuid)
returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
      from public.subscriptions s
      join public.products sp on sp.id = s.product_id
     where s.user_id = p_user
       and s.status in ('active', 'trialing')
       and (s.current_period_end is null or s.current_period_end > now())
       and (sp.exam_body_id is null or sp.exam_body_id = p_exam))
$$;

create function public.live_mock_compute(p_entry uuid)
returns table (
  correct_count smallint,
  wrong_count smallint,
  blank_count smallint,
  void_count smallint,
  score numeric,
  mark numeric,
  passed boolean,
  topics jsonb
)
language plpgsql stable security definer set search_path = '' as $$
declare
  v_edition uuid;
  v_pen numeric;
  v_max numeric;
  v_pass numeric;
  v_c int := 0;
  v_w int := 0;
  v_b int := 0;
  v_v int := 0;
  v_valid int;
  v_score numeric;
  v_mark numeric;
  v_topics jsonb;
begin
  select e.edition_id, d.penalty, d.max_mark, d.pass_mark
    into v_edition, v_pen, v_max, v_pass
    from public.live_mock_entries e
    join public.live_mock_editions d on d.id = e.edition_id
   where e.id = p_entry;
  if not found then
    return;
  end if;

  select count(*) filter (where k.answer_index is not null and a.chosen_index is not null
                             and a.chosen_index = k.answer_index),
         count(*) filter (where k.answer_index is not null and a.chosen_index is not null
                             and a.chosen_index <> k.answer_index),
         count(*) filter (where k.answer_index is not null and a.chosen_index is null),
         count(*) filter (where k.answer_index is null)
    into v_c, v_w, v_b, v_v
    from public.live_mock_items i
    join public.live_mock_keys k on k.edition_id = i.edition_id and k.position = i.position
    left join public.live_mock_answers a on a.entry_id = p_entry and a.position = i.position
   where i.edition_id = v_edition;

  v_valid := v_c + v_w + v_b;
  v_score := round(greatest(0, v_c - v_w * v_pen), 2);
  v_mark := case when v_valid > 0 then round(v_score * v_max / v_valid, 2) else 0 end;

  select coalesce(jsonb_agg(jsonb_build_object(
           'slug', g.topic_slug,
           'title', t.title,
           'title_ca', t.title_ca,
           'correct', g.ok,
           'wrong', g.bad,
           'blank', g.blank,
           'total', g.total) order by g.topic_slug), '[]'::jsonb)
    into v_topics
    from (
      select i.topic_slug,
             count(*) filter (where k.answer_index is not null and a.chosen_index = k.answer_index)::int as ok,
             count(*) filter (where k.answer_index is not null and a.chosen_index is not null
                                and a.chosen_index <> k.answer_index)::int as bad,
             count(*) filter (where k.answer_index is not null and a.chosen_index is null)::int as blank,
             count(*) filter (where k.answer_index is not null)::int as total
        from public.live_mock_items i
        join public.live_mock_keys k on k.edition_id = i.edition_id and k.position = i.position
        left join public.live_mock_answers a on a.entry_id = p_entry and a.position = i.position
       where i.edition_id = v_edition
       group by i.topic_slug
    ) g
    left join public.topics t on t.slug = g.topic_slug;

  correct_count := v_c::smallint;
  wrong_count := v_w::smallint;
  blank_count := v_b::smallint;
  void_count := v_v::smallint;
  score := v_score;
  mark := v_mark;
  passed := v_mark >= v_pass;
  topics := v_topics;
  return next;
end $$;

-- Guarda la nota si el intento ya no está en juego. No la devuelve.
create function public.live_mock_store(p_entry uuid)
returns void
language plpgsql volatile security definer set search_path = '' as $$
declare
  e public.live_mock_entries%rowtype;
  d public.live_mock_editions%rowtype;
  c record;
begin
  select * into e from public.live_mock_entries where id = p_entry for update;
  if not found then
    return;
  end if;
  if exists (select 1 from public.live_mock_results r where r.entry_id = p_entry) then
    return;
  end if;
  select * into d from public.live_mock_editions where id = e.edition_id;

  if e.status = 'active' and now() < d.closes_at
     and now() <= e.deadline + interval '15 seconds' then
    return;
  end if;

  if e.status = 'active' then
    update public.live_mock_entries
       set status = 'expired',
           submitted_at = coalesce(submitted_at, least(e.deadline, d.closes_at))
     where id = p_entry;
  end if;

  select * into c from public.live_mock_compute(p_entry);
  insert into public.live_mock_results (
    entry_id, user_id, correct_count, wrong_count, blank_count, void_count,
    score, mark, passed, topic_breakdown)
  values (
    p_entry, e.user_id, c.correct_count, c.wrong_count, c.blank_count, c.void_count,
    c.score, c.mark, c.passed, c.topics);
end $$;

create function public.live_mock_finalize(p_edition uuid)
returns void
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_closes timestamptz;
  r record;
begin
  select closes_at into v_closes from public.live_mock_editions where id = p_edition;
  if v_closes is null or now() < v_closes then
    return;
  end if;
  for r in select id from public.live_mock_entries where edition_id = p_edition loop
    perform public.live_mock_store(r.id);
  end loop;
end $$;

create function public.live_mock_standing(p_entry uuid)
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_edition uuid;
  v_mark numeric;
  v_score numeric;
  v_passed boolean;
  v_c smallint;
  v_w smallint;
  v_b smallint;
  v_v smallint;
  v_pass numeric;
  v_n int;
  v_below int;
  v_above int;
  v_passed_count int;
begin
  select e.edition_id, r.mark, r.score, r.passed, r.correct_count, r.wrong_count,
         r.blank_count, r.void_count, d.pass_mark
    into v_edition, v_mark, v_score, v_passed, v_c, v_w, v_b, v_v, v_pass
    from public.live_mock_entries e
    join public.live_mock_results r on r.entry_id = e.id
    join public.live_mock_editions d on d.id = e.edition_id
   where e.id = p_entry;
  if not found then
    return null;
  end if;

  select count(*)::int,
         count(*) filter (where r2.mark < v_mark)::int,
         count(*) filter (where r2.mark > v_mark)::int,
         count(*) filter (where r2.mark >= v_pass)::int
    into v_n, v_below, v_above, v_passed_count
    from public.live_mock_results r2
    join public.live_mock_entries e2 on e2.id = r2.entry_id
   where e2.edition_id = v_edition;

  return jsonb_build_object(
    'correct', v_c,
    'wrong', v_w,
    'blank', v_b,
    'void', v_v,
    'score', v_score,
    'mark', v_mark,
    'passed', v_passed,
    'place', 1 + v_above,
    'percentile', round(100.0 * v_below / v_n)::int,
    'participants', v_n,
    'cohort_cutoff', public.live_mock_cohort_cutoff(array(
      select r2.mark
        from public.live_mock_results r2
        join public.live_mock_entries e2 on e2.id = r2.entry_id
       where e2.edition_id = v_edition)),
    'passed_count', case when v_pass > 0 then v_passed_count else null end);
end $$;

-- ---------------------------------------------------------------------
-- Programar. Congela el examen: una pregunta por tema y después el resto,
-- siempre en el mismo orden (id de pregunta), sin barajar por alumno.
-- ---------------------------------------------------------------------
create function public.live_mock_schedule(
  p_exam uuid,
  p_slug text,
  p_title text,
  p_title_ca text,
  p_opens timestamptz,
  p_closes timestamptz,
  p_questions int,
  p_minutes int,
  p_penalty numeric,
  p_pass_mark numeric,
  p_max_mark numeric,
  p_topic_prefix text,
  p_locale text
) returns uuid
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_id uuid;
  v_n int;
  v_minutes int;
  v_pen numeric;
  v_pass numeric;
  v_max numeric;
  v_locale text;
  v_title_ca text;
  v_pool int;
begin
  if auth.uid() is not null and not public.is_admin() then
    raise exception 'LM_FORBIDDEN' using errcode = '42501';
  end if;
  if not exists (select 1 from public.exam_bodies b where b.id = p_exam) then
    raise exception 'LM_EXAM' using errcode = '22023';
  end if;
  if p_slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' or char_length(p_slug) > 80
     or exists (select 1 from public.live_mock_editions e where e.slug = p_slug) then
    raise exception 'LM_SLUG' using errcode = '22023';
  end if;
  if p_closes is null or p_opens is null or p_closes <= p_opens
     or p_closes > p_opens + interval '24 hours'
     or p_closes < p_opens + interval '5 minutes' then
    raise exception 'LM_WINDOW' using errcode = '22023';
  end if;
  if p_topic_prefix !~ '^[a-z0-9-]{2,80}$' then
    raise exception 'LM_POOL' using errcode = '22023';
  end if;
  v_locale := nullif(p_locale, '');
  if v_locale is not null and v_locale not in ('es', 'ca') then
    raise exception 'LM_FORMAT' using errcode = '22023';
  end if;
  if p_title is null or char_length(btrim(p_title)) < 3 or char_length(btrim(p_title)) > 160 then
    raise exception 'LM_FORMAT' using errcode = '22023';
  end if;
  v_title_ca := nullif(btrim(p_title_ca), '');
  if v_title_ca is not null and (char_length(v_title_ca) < 3 or char_length(v_title_ca) > 160) then
    raise exception 'LM_FORMAT' using errcode = '22023';
  end if;
  v_n := least(greatest(coalesce(p_questions, 30), 1), 120);
  v_minutes := least(greatest(coalesce(p_minutes, 35), 1), 300);
  v_pen := least(greatest(coalesce(p_penalty, 0.25), 0), 1);
  v_pass := greatest(coalesce(p_pass_mark, 0), 0);
  v_max := coalesce(p_max_mark, 10);
  if v_max <= 0 then
    raise exception 'LM_FORMAT' using errcode = '22023';
  end if;

  select count(*) into v_pool
    from public.mock_prefix_pool(p_topic_prefix, v_locale, false);
  if v_pool < v_n then
    raise exception 'LM_POOL' using errcode = '22023';
  end if;

  insert into public.live_mock_editions (
    exam_body_id, slug, title, title_ca, opens_at, closes_at, questions, minutes,
    penalty, pass_mark, max_mark, topic_prefix, locale)
  values (
    p_exam, p_slug, btrim(p_title), v_title_ca, p_opens, p_closes, v_n::smallint, v_minutes::smallint,
    v_pen, v_pass, v_max, p_topic_prefix, v_locale)
  returning id into v_id;

  insert into public.live_mock_items (edition_id, position, question_id, topic_slug, presented)
  select v_id, (o.pos - 1)::smallint, o.question_id, o.topic_slug, public.question_presented(o.question_id)
    from (
      select p.question_id, p.topic_slug,
             row_number() over (order by (p.rn > 1), p.topic_slug, p.question_id) as pos
        from (
          select m.question_id, m.topic_slug,
                 row_number() over (partition by m.topic_slug order by m.question_id) as rn
            from public.mock_prefix_pool(p_topic_prefix, v_locale, false) m
        ) p
    ) o
   where o.pos <= v_n;

  insert into public.live_mock_keys (edition_id, position, answer_index, explanation, topic_slug)
  select i.edition_id, i.position,
         (select (ascii(o.label) - 65)::smallint
            from public.question_options o
           where o.question_id = i.question_id and o.is_correct),
         (select jsonb_build_object('text', q.explanation, 'ref', q.source_ref)
            from public.questions q where q.id = i.question_id),
         i.topic_slug
    from public.live_mock_items i
   where i.edition_id = v_id;

  return v_id;
end $$;

create function public.live_mock_join(p_user uuid, p_edition uuid, p_alias text)
returns uuid
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_status public.account_status;
  v_name text;
  d public.live_mock_editions%rowtype;
  v_id uuid;
  v_alias text;
  v_generated boolean := false;
  v_base text;
  v_i int := 0;
  v_premium boolean;
begin
  select status, display_name into v_status, v_name from public.profiles where id = p_user;
  if v_status is distinct from 'active' then
    raise exception 'LM_FORBIDDEN' using errcode = '42501';
  end if;
  select * into d from public.live_mock_editions where id = p_edition for update;
  if not found then
    raise exception 'LM_EXAM' using errcode = '22023';
  end if;

  select id into v_id from public.live_mock_entries
   where edition_id = p_edition and user_id = p_user;
  if v_id is not null then
    return v_id;
  end if;
  if now() < d.opens_at or now() >= d.closes_at then
    raise exception 'LM_WINDOW' using errcode = '22023';
  end if;

  v_premium := public.live_mock_has_premium(d.exam_body_id, p_user);
  if not v_premium and exists (
    select 1
      from public.live_mock_entries e
      join public.live_mock_editions ed on ed.id = e.edition_id
     where e.user_id = p_user and ed.exam_body_id = d.exam_body_id and e.edition_id <> p_edition
  ) then
    raise exception 'LM_PREMIUM' using errcode = '42501';
  end if;

  v_alias := nullif(btrim(p_alias), '');
  if v_alias is null then
    v_generated := true;
    v_alias := 'Opositor ' || upper(substr(md5(p_user::text || p_edition::text), 1, 4));
  elsif char_length(v_alias) < 2 or char_length(v_alias) > 24
        or v_alias ~ '[[:cntrl:]@<>]' or v_alias ~ '://'
        or (v_name is not null and lower(v_alias) = lower(btrim(v_name))) then
    raise exception 'LM_ALIAS' using errcode = '22023';
  end if;

  if v_generated then
    v_base := v_alias;
    while exists (select 1 from public.live_mock_entries e
                   where e.edition_id = p_edition and e.alias = v_alias) loop
      v_i := v_i + 1;
      v_alias := v_base || ' ' || v_i::text;
      exit when v_i > 20;
    end loop;
  elsif exists (select 1 from public.live_mock_entries e
                 where e.edition_id = p_edition and e.alias = v_alias) then
    raise exception 'LM_ALIAS' using errcode = '22023';
  end if;

  insert into public.live_mock_entries (edition_id, user_id, alias, deadline)
  values (p_edition, p_user, v_alias, least(now() + make_interval(mins => d.minutes), d.closes_at))
  returning id into v_id;

  insert into public.activity_events (user_id, kind, metadata)
  values (p_user, 'live_mock.joined', jsonb_build_object('edition', p_edition));
  update public.profiles set last_active_at = now() where id = p_user;
  return v_id;
end $$;

create function public.live_mock_save(
  p_user uuid, p_entry uuid, p_position smallint, p_choice smallint
) returns void
language plpgsql volatile security definer set search_path = '' as $$
declare
  e public.live_mock_entries%rowtype;
  v_closes timestamptz;
  v_presented jsonb;
begin
  select * into e from public.live_mock_entries where id = p_entry for update;
  if not found or e.user_id <> p_user then
    raise exception 'LM_FORBIDDEN' using errcode = '42501';
  end if;
  select closes_at into v_closes from public.live_mock_editions where id = e.edition_id;
  if e.status <> 'active' or now() >= v_closes or now() > e.deadline + interval '15 seconds' then
    raise exception 'LM_CLOSED' using errcode = '22023';
  end if;
  select presented into v_presented from public.live_mock_items
   where edition_id = e.edition_id and position = p_position;
  if v_presented is null then
    raise exception 'LM_FORMAT' using errcode = '22023';
  end if;
  if p_choice is not null
     and (p_choice < 0 or p_choice >= jsonb_array_length(v_presented->'options')) then
    raise exception 'LM_FORMAT' using errcode = '22023';
  end if;
  insert into public.live_mock_answers (entry_id, position, user_id, chosen_index)
  values (p_entry, p_position, p_user, p_choice)
  on conflict (entry_id, position) do update
    set chosen_index = excluded.chosen_index, updated_at = now();
end $$;

create function public.live_mock_submit(p_user uuid, p_entry uuid)
returns void
language plpgsql volatile security definer set search_path = '' as $$
declare
  e public.live_mock_entries%rowtype;
  v_closes timestamptz;
begin
  select * into e from public.live_mock_entries where id = p_entry for update;
  if not found or e.user_id <> p_user then
    raise exception 'LM_FORBIDDEN' using errcode = '42501';
  end if;
  if e.status <> 'active' then
    return;
  end if;
  select closes_at into v_closes from public.live_mock_editions where id = e.edition_id;
  if now() < v_closes and now() <= e.deadline + interval '15 seconds' then
    update public.live_mock_entries
       set status = 'submitted', submitted_at = now()
     where id = p_entry;
    insert into public.activity_events (user_id, kind, metadata)
    values (p_user, 'live_mock.submitted', jsonb_build_object('edition', e.edition_id));
    update public.profiles set last_active_at = now() where id = p_user;
  end if;
  -- Guarda la nota ya, pero live_mock_result no la entrega hasta el cierre.
  perform public.live_mock_store(p_entry);
end $$;

create function public.live_mock_paper(p_user uuid, p_entry uuid)
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  e public.live_mock_entries%rowtype;
  d public.live_mock_editions%rowtype;
  v_items jsonb;
begin
  select * into e from public.live_mock_entries where id = p_entry;
  if not found or e.user_id <> p_user then
    return jsonb_build_object('ok', false, 'remaining_ms', 0, 'items', '[]'::jsonb);
  end if;
  select * into d from public.live_mock_editions where id = e.edition_id;
  if e.status <> 'active' or now() >= d.closes_at or now() > e.deadline + interval '15 seconds' then
    return jsonb_build_object('ok', false, 'remaining_ms', 0, 'items', '[]'::jsonb);
  end if;
  select coalesce(jsonb_agg(jsonb_build_object(
           'position', i.position,
           'stem', i.presented->>'stem',
           'options', i.presented->'options',
           'chosen', a.chosen_index) order by i.position), '[]'::jsonb)
    into v_items
    from public.live_mock_items i
    left join public.live_mock_answers a on a.entry_id = p_entry and a.position = i.position
   where i.edition_id = e.edition_id;
  return jsonb_build_object(
    'ok', true,
    'remaining_ms', greatest(0, floor(extract(epoch from least(e.deadline, d.closes_at) - now()) * 1000))::int,
    'items', v_items);
end $$;

create function public.live_mock_edition_public(p_edition uuid)
returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'id', d.id,
    'slug', d.slug,
    'title', d.title,
    'title_ca', d.title_ca,
    'exam_id', b.id,
    'exam_slug', b.slug,
    'exam_name', b.name,
    'exam_name_ca', b.name_ca,
    'opens_at', d.opens_at,
    'closes_at', d.closes_at,
    'questions', d.questions,
    'minutes', d.minutes,
    'penalty', d.penalty,
    'pass_mark', d.pass_mark,
    'max_mark', d.max_mark)
    from public.live_mock_editions d
    join public.exam_bodies b on b.id = d.exam_body_id
   where d.id = p_edition
$$;

create function public.live_mock_result(p_user uuid, p_edition uuid)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  d public.live_mock_editions%rowtype;
  e public.live_mock_entries%rowtype;
  v_phase text;
  v_premium boolean;
  v_needs boolean;
  v_score jsonb;
  v_topics jsonb;
begin
  select * into d from public.live_mock_editions where id = p_edition;
  if not found then
    return jsonb_build_object('found', false);
  end if;
  if exists (select 1 from public.profiles p where p.id = p_user and p.status is distinct from 'active') then
    raise exception 'LM_FORBIDDEN' using errcode = '42501';
  end if;

  v_phase := case when now() < d.opens_at then 'scheduled'
                  when now() < d.closes_at then 'open'
                  else 'closed' end;
  if v_phase = 'closed' then
    perform public.live_mock_finalize(p_edition);
  end if;

  select * into e from public.live_mock_entries where edition_id = p_edition and user_id = p_user;
  v_premium := public.live_mock_has_premium(d.exam_body_id, p_user);
  v_needs := not v_premium and e.id is null and exists (
    select 1
      from public.live_mock_entries en
      join public.live_mock_editions ed on ed.id = en.edition_id
     where en.user_id = p_user and ed.exam_body_id = d.exam_body_id);

  v_score := null;
  v_topics := null;
  if v_phase = 'closed' and e.id is not null then
    v_score := public.live_mock_standing(e.id);
    if v_premium then
      select r.topic_breakdown into v_topics
        from public.live_mock_results r where r.entry_id = e.id;
    end if;
    if v_score is not null then
      v_score := v_score || jsonb_build_object('topics', v_topics);
    end if;
  end if;

  return jsonb_build_object(
    'found', true,
    'phase', v_phase,
    'premium', v_premium,
    'participated', e.id is not null,
    'entry_id', e.id,
    'alias', e.alias,
    'status', e.status,
    'playable', e.id is not null and e.status = 'active' and v_phase = 'open'
                and now() <= e.deadline + interval '15 seconds',
    'can_join', v_phase = 'open' and e.id is null and not v_needs,
    'needs_premium', v_phase <> 'closed' and e.id is null and v_needs,
    'edition', public.live_mock_edition_public(p_edition),
    'score', v_score);
end $$;

create function public.live_mock_ranking(p_user uuid, p_edition uuid)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  d public.live_mock_editions%rowtype;
  v_rows jsonb;
  v_mine jsonb;
  v_n int;
  v_cutoff numeric;
  v_passed int;
begin
  select * into d from public.live_mock_editions where id = p_edition;
  if not found then
    return jsonb_build_object('ready', false, 'participants', 0, 'pass_mark', 0, 'max_mark', 0,
                              'cohort_cutoff', null, 'passed_count', null, 'rows', '[]'::jsonb);
  end if;
  if now() < d.closes_at then
    return jsonb_build_object(
      'ready', false, 'participants', 0, 'pass_mark', d.pass_mark, 'max_mark', d.max_mark,
      'cohort_cutoff', null, 'passed_count', null, 'rows', '[]'::jsonb);
  end if;
  perform public.live_mock_finalize(p_edition);

  select count(*)::int,
         count(*) filter (where r.mark >= d.pass_mark)::int,
         public.live_mock_cohort_cutoff(array(
           select r2.mark
             from public.live_mock_results r2
             join public.live_mock_entries e2 on e2.id = r2.entry_id
            where e2.edition_id = p_edition))
    into v_n, v_passed, v_cutoff
    from public.live_mock_results r
    join public.live_mock_entries e on e.id = r.entry_id
   where e.edition_id = p_edition;

  select coalesce(jsonb_agg(jsonb_build_object(
           'alias', s.alias, 'mark', s.mark, 'place', s.place,
           'percentile', s.percentile, 'mine', s.user_id = p_user)
         order by s.place, s.alias), '[]'::jsonb)
    into v_rows
    from (
      select e.alias, e.user_id, r.mark,
             (1 + (select count(*) from public.live_mock_results r3
                    join public.live_mock_entries e3 on e3.id = r3.entry_id
                   where e3.edition_id = p_edition and r3.mark > r.mark))::int as place,
             round(100.0 * (select count(*) from public.live_mock_results r4
                             join public.live_mock_entries e4 on e4.id = r4.entry_id
                            where e4.edition_id = p_edition and r4.mark < r.mark)
                   / nullif(v_n, 0))::int as percentile
        from public.live_mock_entries e
        join public.live_mock_results r on r.entry_id = e.id
       where e.edition_id = p_edition
       order by r.mark desc, e.alias
       limit 100
    ) s;

  select jsonb_build_object(
           'alias', e.alias, 'mark', r.mark,
           'place', (1 + (select count(*) from public.live_mock_results r3
                           join public.live_mock_entries e3 on e3.id = r3.entry_id
                          where e3.edition_id = p_edition and r3.mark > r.mark))::int,
           'percentile', round(100.0 * (select count(*) from public.live_mock_results r4
                                         join public.live_mock_entries e4 on e4.id = r4.entry_id
                                        where e4.edition_id = p_edition and r4.mark < r.mark)
                               / nullif(v_n, 0))::int,
           'mine', true)
    into v_mine
    from public.live_mock_entries e
    join public.live_mock_results r on r.entry_id = e.id
   where e.edition_id = p_edition and e.user_id = p_user;

  if v_mine is not null and not exists (
    select 1 from jsonb_array_elements(v_rows) el where (el->>'mine')::boolean
  ) then
    v_rows := v_rows || jsonb_build_array(v_mine);
  end if;

  return jsonb_build_object(
    'ready', true,
    'participants', v_n,
    'pass_mark', d.pass_mark,
    'max_mark', d.max_mark,
    'cohort_cutoff', v_cutoff,
    'passed_count', case when d.pass_mark > 0 then v_passed else null end,
    'rows', v_rows);
end $$;

create function public.live_mock_review(p_user uuid, p_edition uuid)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  d public.live_mock_editions%rowtype;
  v_entry uuid;
  v_items jsonb;
begin
  select * into d from public.live_mock_editions where id = p_edition;
  if not found or now() < d.closes_at or not public.live_mock_has_premium(d.exam_body_id, p_user) then
    return jsonb_build_object('unlocked', false, 'items', '[]'::jsonb);
  end if;
  select id into v_entry from public.live_mock_entries
   where edition_id = p_edition and user_id = p_user;
  if v_entry is null then
    return jsonb_build_object('unlocked', false, 'items', '[]'::jsonb);
  end if;
  perform public.live_mock_finalize(p_edition);

  select coalesce(jsonb_agg(jsonb_build_object(
           'position', i.position,
           'topic', t.title,
           'topic_ca', t.title_ca,
           'stem', i.presented->>'stem',
           'options', i.presented->'options',
           'chosen', a.chosen_index,
           'answer', k.answer_index,
           'explanation', k.explanation->>'text',
           'ref', k.explanation->>'ref') order by i.position), '[]'::jsonb)
    into v_items
    from public.live_mock_items i
    join public.live_mock_keys k on k.edition_id = i.edition_id and k.position = i.position
    left join public.live_mock_answers a on a.entry_id = v_entry and a.position = i.position
    left join public.topics t on t.slug = i.topic_slug
   where i.edition_id = p_edition
     and k.answer_index is not null
     and (a.chosen_index is null or a.chosen_index <> k.answer_index);

  return jsonb_build_object('unlocked', true, 'items', v_items);
end $$;

create function public.live_mock_overview(p_user uuid)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_status public.account_status;
  v_exams jsonb := '[]'::jsonb;
  rec record;
  v_premium boolean;
  v_has_up boolean;
  v_has_entry boolean;
  v_up public.live_mock_editions%rowtype;
  v_up_entry public.live_mock_entries%rowtype;
  v_closed_id uuid;
  v_closed_title text;
  v_closed_title_ca text;
  v_closed_at timestamptz;
  v_hist jsonb;
  v_hidden int;
  v_total int;
  v_row record;
  v_stand jsonb;
  v_latest jsonb;
  v_participants int;
  v_needs boolean;
begin
  select status into v_status from public.profiles where id = p_user;
  if v_status is distinct from 'active' then
    raise exception 'LM_FORBIDDEN' using errcode = '42501';
  end if;

  for rec in
    select b.id, b.slug, b.name, b.name_ca,
           bool_or(coalesce(t.is_primary, false)) as is_primary
      from public.exam_bodies b
      left join public.user_exam_targets t
        on t.exam_body_id = b.id and t.user_id = p_user
     where t.user_id is not null
        or exists (
          select 1 from public.live_mock_entries e
            join public.live_mock_editions d on d.id = e.edition_id
           where e.user_id = p_user and d.exam_body_id = b.id)
     group by b.id
     order by bool_or(coalesce(t.is_primary, false)) desc, b.name
  loop
    v_premium := public.live_mock_has_premium(rec.id, p_user);

    v_has_up := false;
    select * into v_up
      from public.live_mock_editions d
     where d.exam_body_id = rec.id and d.closes_at > now()
     order by (d.opens_at <= now()) desc, d.opens_at
     limit 1;
    v_has_up := found;
    v_has_entry := false;
    if v_has_up then
      select * into v_up_entry from public.live_mock_entries
       where edition_id = v_up.id and user_id = p_user;
      v_has_entry := found;
    end if;
    v_needs := not v_premium and v_has_up and not v_has_entry and exists (
      select 1 from public.live_mock_entries e
        join public.live_mock_editions d on d.id = e.edition_id
       where e.user_id = p_user and d.exam_body_id = rec.id and e.edition_id <> v_up.id);

    v_hist := '[]'::jsonb;
    v_total := 0;
    for v_row in
      select d.id as edition_id, d.title, d.title_ca, d.closes_at, d.max_mark, e.id as entry_id
        from public.live_mock_entries e
        join public.live_mock_editions d on d.id = e.edition_id
       where e.user_id = p_user and d.exam_body_id = rec.id and d.closes_at <= now()
       order by d.closes_at desc
    loop
      v_total := v_total + 1;
      if v_premium or v_total = 1 then
        perform public.live_mock_finalize(v_row.edition_id);
        v_stand := public.live_mock_standing(v_row.entry_id);
        v_hist := v_hist || jsonb_build_array(jsonb_build_object(
          'id', v_row.edition_id,
          'title', v_row.title,
          'title_ca', v_row.title_ca,
          'closes_at', v_row.closes_at,
          'max_mark', v_row.max_mark,
          'mark', v_stand->'mark',
          'place', v_stand->'place',
          'percentile', v_stand->'percentile',
          'participants', v_stand->'participants',
          'passed', v_stand->'passed'));
      end if;
    end loop;
    v_hidden := v_total - case when v_premium then v_total when v_total > 0 then 1 else 0 end;

    v_latest := null;
    v_closed_id := null;
    select d.id, d.title, d.title_ca, d.closes_at
      into v_closed_id, v_closed_title, v_closed_title_ca, v_closed_at
      from public.live_mock_editions d
     where d.exam_body_id = rec.id and d.closes_at <= now()
     order by d.closes_at desc
     limit 1;
    if v_closed_id is not null then
      perform public.live_mock_finalize(v_closed_id);
      select count(*)::int into v_participants
        from public.live_mock_entries e where e.edition_id = v_closed_id;
      v_latest := jsonb_build_object(
        'id', v_closed_id, 'title', v_closed_title, 'title_ca', v_closed_title_ca,
        'closes_at', v_closed_at, 'participants', v_participants);
    end if;

    v_exams := v_exams || jsonb_build_array(jsonb_build_object(
      'id', rec.id,
      'slug', rec.slug,
      'name', rec.name,
      'name_ca', rec.name_ca,
      'primary', rec.is_primary,
      'premium', v_premium,
      'upcoming', case when not v_has_up then null else jsonb_build_object(
        'id', v_up.id, 'slug', v_up.slug, 'title', v_up.title, 'title_ca', v_up.title_ca,
        'opens_at', v_up.opens_at, 'closes_at', v_up.closes_at,
        'questions', v_up.questions, 'minutes', v_up.minutes,
        'penalty', v_up.penalty, 'pass_mark', v_up.pass_mark, 'max_mark', v_up.max_mark,
        'phase', case when now() < v_up.opens_at then 'scheduled' else 'open' end,
        'joined', v_has_entry,
        'entry_id', case when v_has_entry then v_up_entry.id else null end,
        'alias', case when v_has_entry then v_up_entry.alias else null end,
        'resume', v_has_entry and v_up_entry.status = 'active'
                  and now() < v_up.closes_at and now() <= v_up_entry.deadline + interval '15 seconds',
        'can_join', now() >= v_up.opens_at and now() < v_up.closes_at
                    and not v_has_entry and not v_needs,
        'needs_premium', v_needs) end,
      'latest_closed', v_latest,
      'history', v_hist,
      'hidden_history', v_hidden));
  end loop;

  return jsonb_build_object('exams', v_exams);
end $$;

revoke all on function public.live_mock_cohort_cutoff(numeric[]) from public, anon, authenticated, service_role;
revoke all on function public.live_mock_has_premium(uuid, uuid) from public, anon, authenticated, service_role;
revoke all on function public.live_mock_compute(uuid) from public, anon, authenticated, service_role;
revoke all on function public.live_mock_store(uuid) from public, anon, authenticated, service_role;
revoke all on function public.live_mock_finalize(uuid) from public, anon, authenticated, service_role;
revoke all on function public.live_mock_standing(uuid) from public, anon, authenticated, service_role;
revoke all on function public.live_mock_edition_public(uuid) from public, anon, authenticated, service_role;

revoke all on function public.live_mock_schedule(uuid, text, text, text, timestamptz, timestamptz, int, int, numeric, numeric, numeric, text, text)
  from public, anon, authenticated;
revoke all on function public.live_mock_join(uuid, uuid, text) from public, anon, authenticated;
revoke all on function public.live_mock_save(uuid, uuid, smallint, smallint) from public, anon, authenticated;
revoke all on function public.live_mock_submit(uuid, uuid) from public, anon, authenticated;
revoke all on function public.live_mock_paper(uuid, uuid) from public, anon, authenticated;
revoke all on function public.live_mock_result(uuid, uuid) from public, anon, authenticated;
revoke all on function public.live_mock_ranking(uuid, uuid) from public, anon, authenticated;
revoke all on function public.live_mock_review(uuid, uuid) from public, anon, authenticated;
revoke all on function public.live_mock_overview(uuid) from public, anon, authenticated;

grant execute on function public.live_mock_schedule(uuid, text, text, text, timestamptz, timestamptz, int, int, numeric, numeric, numeric, text, text) to service_role;
grant execute on function public.live_mock_join(uuid, uuid, text) to service_role;
grant execute on function public.live_mock_save(uuid, uuid, smallint, smallint) to service_role;
grant execute on function public.live_mock_submit(uuid, uuid) to service_role;
grant execute on function public.live_mock_paper(uuid, uuid) to service_role;
grant execute on function public.live_mock_result(uuid, uuid) to service_role;
grant execute on function public.live_mock_ranking(uuid, uuid) to service_role;
grant execute on function public.live_mock_review(uuid, uuid) to service_role;
grant execute on function public.live_mock_overview(uuid) to service_role;

-- ---------------------------------------------------------------------
-- Exportación RGPD: las respuestas propias y, solo con la ventana cerrada,
-- la nota global. Ni la clave, ni la explicación, ni el desglose por tema.
-- ---------------------------------------------------------------------
create or replace function public.export_my_data()
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sesión requerida' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'generated_at', now(),
    'account', (select jsonb_build_object('id', u.id, 'email', u.email, 'created_at', u.created_at,
                                          'email_confirmed_at', u.email_confirmed_at,
                                          'last_sign_in_at', u.last_sign_in_at)
                from auth.users u where u.id = v_uid),
    'profile', (select to_jsonb(p) - 'id' from public.profiles p where p.id = v_uid),
    'exam_targets', coalesce((select jsonb_agg(jsonb_build_object(
                       'exam', b.slug, 'name', b.name, 'is_primary', t.is_primary,
                       'follow_only', t.follow_only, 'notify_consent', t.notify_consent,
                       'level', t.level, 'weekly_hours', t.weekly_hours, 'goals', t.goals,
                       'created_at', t.created_at))
                     from public.user_exam_targets t join public.exam_bodies b on b.id = t.exam_body_id
                     where t.user_id = v_uid), '[]'::jsonb),
    'activity', coalesce((select jsonb_agg(jsonb_build_object('kind', a.kind, 'metadata', a.metadata,
                                                              'created_at', a.created_at) order by a.created_at)
                          from public.activity_events a where a.user_id = v_uid), '[]'::jsonb),
    'time_in_app', coalesce((select jsonb_agg(jsonb_build_object('day', d.day, 'seconds', d.seconds,
                                                                 'first_seen', d.first_seen,
                                                                 'last_seen', d.last_seen) order by d.day)
                          from public.user_presence_daily d where d.user_id = v_uid), '[]'::jsonb),
    'practice_sessions', coalesce((select jsonb_agg(to_jsonb(s) - 'user_id' order by s.started_at)
                          from public.practice_sessions s where s.user_id = v_uid), '[]'::jsonb),
    'practice_answers', coalesce((select jsonb_agg(to_jsonb(i) - 'user_id' order by i.answered_at)
                          from public.practice_items i where i.user_id = v_uid and i.answered_at is not null),
                          '[]'::jsonb),
    'orders', coalesce((select jsonb_agg(to_jsonb(o) - 'user_id' order by o.created_at)
                          from public.orders o where o.user_id = v_uid), '[]'::jsonb),
    'subscriptions', coalesce((select jsonb_agg(to_jsonb(s) - 'user_id' order by s.created_at)
                          from public.subscriptions s where s.user_id = v_uid), '[]'::jsonb),
    'access_grants', coalesce((select jsonb_agg((to_jsonb(g) - 'user_id' - 'granted_by') order by g.created_at)
                          from public.access_grants g where g.user_id = v_uid), '[]'::jsonb),
    'live_mocks', coalesce((
      select jsonb_agg(jsonb_build_object(
               'edition', d.slug,
               'title', d.title,
               'alias', e.alias,
               'started_at', e.started_at,
               'deadline', e.deadline,
               'submitted_at', e.submitted_at,
               'status', e.status,
               'answers', coalesce((
                 select jsonb_agg(jsonb_build_object('position', a.position, 'chosen', a.chosen_index)
                                  order by a.position)
                   from public.live_mock_answers a where a.entry_id = e.id), '[]'::jsonb),
               'mark', case when d.closes_at <= now() then c.mark end,
               'correct', case when d.closes_at <= now() then c.correct_count end,
               'wrong', case when d.closes_at <= now() then c.wrong_count end,
               'blank', case when d.closes_at <= now() then c.blank_count end)
             order by e.started_at)
        from public.live_mock_entries e
        join public.live_mock_editions d on d.id = e.edition_id
        left join lateral public.live_mock_compute(e.id) c on true
       where e.user_id = v_uid), '[]'::jsonb)
  );
end $$;
revoke execute on function public.export_my_data() from anon, public;
grant execute on function public.export_my_data() to authenticated;
