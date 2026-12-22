-- Copia idempotente de supabase/migrations/20261221220200_call_alerts.sql (ADR-105).
-- La aplica la acción de preview al fusionar. En producción: supabase db push.

-- Alertas de convocatoria por correo (ADR-105).
--
--  * La suscripción es por oposición y correo, con el texto de consentimiento
--    guardado. Un alumno solo lee las suyas. Nadie escribe con su JWT: el alta
--    y la baja pasan por el servidor (service_role), con límite de intentos.
--  * Los avisos (bases, plazos, admitidos, fecha de examen) salen de las
--    convocatorias publicadas con fecha de hoy o futura, y también se pueden
--    insertar a mano (dedupe_key manual:…). Una fecha que cambia deja el aviso
--    anterior como sustituido y no se envía.
--  * Quien se apunta después no recibe avisos ya publicados.

do $$ begin
  create type public.call_alert_kind as enum (
    'bases', 'application_open', 'application_close', 'admitted', 'exam_date'
  );
exception when duplicate_object then null;
end $$;

create table if not exists public.call_alert_subscriptions (
  id uuid primary key default gen_random_uuid(),
  exam_body_id uuid not null references public.exam_bodies (id) on delete cascade,
  email text not null check (
    email = lower(email)
    and char_length(email) <= 254
    and email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
  ),
  user_id uuid references auth.users (id) on delete cascade,
  locale text not null default 'es' check (locale in ('es', 'ca')),
  consent_at timestamptz not null default now(),
  consent_text text not null check (char_length(consent_text) between 20 and 500),
  unsubscribed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists call_alert_subs_active
  on public.call_alert_subscriptions (exam_body_id, email)
  where unsubscribed_at is null;
create index if not exists call_alert_subs_user_idx
  on public.call_alert_subscriptions (user_id)
  where user_id is not null;

drop trigger if exists call_alert_subscriptions_updated_at on public.call_alert_subscriptions;
create trigger call_alert_subscriptions_updated_at
  before update on public.call_alert_subscriptions
  for each row execute function public.tg_set_updated_at();

create table if not exists public.call_alert_events (
  id uuid primary key default gen_random_uuid(),
  exam_body_id uuid not null references public.exam_bodies (id) on delete cascade,
  call_id uuid references public.calls (id) on delete cascade,
  kind public.call_alert_kind not null,
  title text not null check (char_length(title) between 1 and 200),
  title_ca text check (title_ca is null or char_length(title_ca) between 1 and 200),
  detail text not null default '' check (char_length(detail) <= 500),
  detail_ca text check (detail_ca is null or char_length(detail_ca) <= 500),
  occurs_on date,
  source_url text check (source_url is null or source_url ~ '^https://'),
  dedupe_key text not null unique check (
    dedupe_key ~ '^call:[0-9a-f-]{36}:(bases|application_open|application_close|admitted|exam_date):[0-9]{4}-[0-9]{2}-[0-9]{2}$'
    or dedupe_key ~ '^manual:[a-z0-9-]{3,80}$'
  ),
  published_at timestamptz,
  superseded_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists call_alert_events_exam_idx
  on public.call_alert_events (exam_body_id, published_at);
create index if not exists call_alert_events_call_kind_idx
  on public.call_alert_events (call_id, kind)
  where call_id is not null;

create table if not exists public.call_alert_deliveries (
  subscription_id uuid not null references public.call_alert_subscriptions (id) on delete cascade,
  event_id uuid not null references public.call_alert_events (id) on delete cascade,
  sent_at timestamptz not null default now(),
  primary key (subscription_id, event_id)
);

alter table public.user_exam_targets
  add column if not exists target_date_source text;

do $$ begin
  alter table public.user_exam_targets
    add constraint user_exam_targets_date_source_ck
    check (
      target_date_source is null
      or (target_date is not null and target_date_source in ('manual', 'official', 'expected'))
    );
exception when duplicate_object then null;
end $$;

-- ---------------------------------------------------------------------
-- RLS: el alumno solo lee sus suscripciones. El resto, solo service_role.
-- ---------------------------------------------------------------------
alter table public.call_alert_subscriptions enable row level security;
alter table public.call_alert_events enable row level security;
alter table public.call_alert_deliveries enable row level security;

revoke all on public.call_alert_subscriptions from public, anon, authenticated, service_role;
revoke all on public.call_alert_events from public, anon, authenticated, service_role;
revoke all on public.call_alert_deliveries from public, anon, authenticated, service_role;

grant select on public.call_alert_subscriptions to authenticated;
grant select, insert, update on public.call_alert_subscriptions to service_role;
grant select, insert, update on public.call_alert_events to service_role;
grant select, insert on public.call_alert_deliveries to service_role;

drop policy if exists "alertas: las propias" on public.call_alert_subscriptions;
create policy "alertas: las propias" on public.call_alert_subscriptions
  for select to authenticated
  using (user_id = auth.uid());

-- ---------------------------------------------------------------------
-- Sincroniza avisos con las convocatorias publicadas (fechas de hoy o futuras,
-- hora de Madrid). Sustituye el aviso anterior si la fecha cambia.
-- ---------------------------------------------------------------------
create or replace function public.sync_call_alert_events()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  r record;
  slot record;
  v_today date := (pg_catalog.now() at time zone 'Europe/Madrid')::date;
  v_key text;
  v_rows integer;
  n integer := 0;
begin
  for r in
    select c.id, c.exam_body_id, c.title, c.application_start, c.application_end, c.exam_date,
           s.url as source_url
      from public.calls c
      left join public.sources s on s.id = c.source_id
     where c.is_published
  loop
    for slot in
      select * from (
        values
          ('application_open'::public.call_alert_kind, r.application_start),
          ('application_close'::public.call_alert_kind, r.application_end),
          ('exam_date'::public.call_alert_kind, r.exam_date)
      ) as v(kind, day)
    loop
      v_key := case
        when slot.day is not null and slot.day >= v_today
          then 'call:' || r.id::text || ':' || slot.kind::text || ':' || slot.day::text
        else null
      end;
      if v_key is not null then
        insert into public.call_alert_events (
          exam_body_id, call_id, kind, title, detail, occurs_on, source_url, dedupe_key, published_at
        ) values (
          r.exam_body_id, r.id, slot.kind, r.title, '', slot.day, r.source_url, v_key, pg_catalog.now()
        )
        on conflict (dedupe_key) do nothing;
        get diagnostics v_rows = row_count;
        n := n + v_rows;
      end if;
      update public.call_alert_events e
         set superseded_at = pg_catalog.now()
       where e.call_id = r.id
         and e.kind = slot.kind
         and e.superseded_at is null
         and (v_key is null or e.dedupe_key is distinct from v_key);
    end loop;
  end loop;
  return n;
end $$;

revoke all on function public.sync_call_alert_events() from public, anon, authenticated, service_role;
grant execute on function public.sync_call_alert_events() to service_role;

-- Avisos pendientes: suscritos antes de publicarse el aviso y aún no enviados.
create or replace function public.pending_call_alert_deliveries(p_limit integer)
returns table (
  event_id uuid,
  subscription_id uuid,
  email text,
  locale text,
  kind public.call_alert_kind,
  title text,
  title_ca text,
  detail text,
  detail_ca text,
  occurs_on date,
  source_url text,
  exam_name text,
  exam_name_ca text,
  exam_slug text
)
language sql
stable
security definer
set search_path = ''
as $$
  select e.id, s.id, s.email, s.locale, e.kind, e.title, e.title_ca, e.detail, e.detail_ca,
         e.occurs_on, e.source_url, b.name, b.name_ca, b.slug
    from public.call_alert_events e
    join public.call_alert_subscriptions s
      on s.exam_body_id = e.exam_body_id
     and s.unsubscribed_at is null
     and s.created_at <= e.published_at
    join public.exam_bodies b on b.id = e.exam_body_id
   where e.published_at is not null
     and e.superseded_at is null
     and not exists (
       select 1 from public.call_alert_deliveries d
        where d.event_id = e.id and d.subscription_id = s.id
     )
   order by e.published_at, s.created_at
   limit greatest(1, least(coalesce(p_limit, 20), 50))
$$;

revoke all on function public.pending_call_alert_deliveries(integer) from public, anon, authenticated, service_role;
grant execute on function public.pending_call_alert_deliveries(integer) to service_role;

create or replace function public.record_call_alert_delivery(p_subscription uuid, p_event uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.call_alert_deliveries (subscription_id, event_id)
  values (p_subscription, p_event)
  on conflict do nothing;
end $$;

revoke all on function public.record_call_alert_delivery(uuid, uuid) from public, anon, authenticated, service_role;
grant execute on function public.record_call_alert_delivery(uuid, uuid) to service_role;

-- Exportación RGPD: incluye las alertas ligadas a la cuenta y el origen de la fecha del plan.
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
    'generated_at', pg_catalog.now(),
    'account', (select jsonb_build_object('id', u.id, 'email', u.email, 'created_at', u.created_at,
                                          'email_confirmed_at', u.email_confirmed_at,
                                          'last_sign_in_at', u.last_sign_in_at)
                from auth.users u where u.id = v_uid),
    'profile', (select to_jsonb(p) - 'id' from public.profiles p where p.id = v_uid),
    'exam_targets', coalesce((select jsonb_agg(jsonb_build_object(
                       'exam', b.slug, 'name', b.name, 'is_primary', t.is_primary,
                       'follow_only', t.follow_only, 'notify_consent', t.notify_consent,
                       'level', t.level, 'weekly_hours', t.weekly_hours, 'goals', t.goals,
                       'target_date', t.target_date, 'target_date_source', t.target_date_source,
                       'created_at', t.created_at))
                     from public.user_exam_targets t join public.exam_bodies b on b.id = t.exam_body_id
                     where t.user_id = v_uid), '[]'::jsonb),
    'call_alerts', coalesce((select jsonb_agg(jsonb_build_object(
                       'exam', b.slug, 'email', s.email, 'locale', s.locale,
                       'consent_at', s.consent_at, 'consent_text', s.consent_text,
                       'unsubscribed_at', s.unsubscribed_at, 'created_at', s.created_at)
                       order by s.created_at)
                     from public.call_alert_subscriptions s
                     join public.exam_bodies b on b.id = s.exam_body_id
                     where s.user_id = v_uid), '[]'::jsonb),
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
                          from public.access_grants g where g.user_id = v_uid), '[]'::jsonb)
  );
end $$;

revoke all on function public.export_my_data() from public, anon, authenticated;
grant execute on function public.export_my_data() to authenticated;
