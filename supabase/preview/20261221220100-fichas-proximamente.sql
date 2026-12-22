-- Copia de supabase/migrations/20261221220100_exam_availability_alerts.sql (ADR-103), PR #119.
-- Idempotente (on conflict / if not exists / or replace).

-- =====================================================================
-- Aviso por correo de oposiciones «próximamente» (ADR-103)
--
--  * Tres fichas públicas aún sin temario: el correo solo se guarda con
--    consentimiento, para avisar cuando se puedan practicar.
--  * La tabla no la lee nadie por la API: RLS sin políticas y sin permisos
--    para anon, authenticated ni service_role.
--  * Escribe solo subscribe_exam_alert() (SECURITY DEFINER, solo
--    service_role). Si la migración no está aplicada, la web sigue y el
--    formulario dice que el aviso aún no se puede guardar.
-- =====================================================================

insert into public.regions (slug, name, level)
values
  ('espana', 'España', 'estatal'),
  ('catalunya', 'Cataluña', 'autonomico')
on conflict (slug) do nothing;

insert into public.organizations (slug, name, scope, region_id, website_url)
select v.slug, v.name, v.scope::public.scope_level, r.id, v.website
from (
  values
    ('administracion-justicia', 'Administración de Justicia', 'estatal', 'espana', null::text),
    ('generalitat-catalunya', 'Generalitat de Catalunya', 'autonomico', 'catalunya', 'https://web.gencat.cat/')
) as v(slug, name, scope, region_slug, website)
join public.regions r on r.slug = v.region_slug
on conflict (slug) do nothing;

insert into public.exam_bodies (
  slug, organization_id, name, name_ca, short_description, short_description_ca,
  category, availability, is_published, sort_order
)
select
  v.slug, o.id, v.name, v.name_ca, v.descr, v.descr_ca,
  v.category::public.exam_category, 'coming_soon', true, v.sort_order
from (
  values
    (
      'auxiliar-administratiu-generalitat',
      'generalitat-catalunya',
      'Auxiliar Administrativo de la Generalitat (C2)',
      'Auxiliar administratiu/va de la Generalitat (C2)',
      'Escala auxiliar administrativa de la Generalitat. Aún sin temario en OPOSAPRUEBA.',
      'Escala auxiliar administrativa de la Generalitat. Encara sense temari a OPOSAPRUEBA.',
      'administracion',
      125
    ),
    (
      'administratiu-generalitat',
      'generalitat-catalunya',
      'Administrativo de la Generalitat (C1)',
      'Administratiu/va de la Generalitat (C1)',
      'Escala administrativa de la Generalitat. Aún sin temario en OPOSAPRUEBA.',
      'Escala administrativa de la Generalitat. Encara sense temari a OPOSAPRUEBA.',
      'administracion',
      126
    ),
    (
      'gestion-procesal',
      'administracion-justicia',
      'Gestión Procesal y Administrativa',
      'Gestió Processal i Administrativa',
      'Cuerpo de la Administración de Justicia. Aún sin temario en OPOSAPRUEBA.',
      'Cos de l''Administració de Justícia. Encara sense temari a OPOSAPRUEBA.',
      'justicia',
      127
    )
) as v(slug, org_slug, name, name_ca, descr, descr_ca, category, sort_order)
join public.organizations o on o.slug = v.org_slug
on conflict (slug) do nothing;

create table if not exists public.exam_availability_alerts (
  id uuid primary key default gen_random_uuid(),
  exam_slug text not null check (exam_slug ~ '^[a-z0-9-]{2,80}$'),
  email text not null check (
    char_length(email) between 3 and 254
    and email = lower(email)
    and email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'
  ),
  locale text not null check (locale in ('es', 'ca')),
  consent_at timestamptz not null,
  created_at timestamptz not null default now(),
  unique (exam_slug, email)
);

comment on table public.exam_availability_alerts is
  'Correos que pidieron aviso cuando una oposición «próximamente» se pueda practicar. Solo con consentimiento.';

create index if not exists exam_availability_alerts_slug_idx
  on public.exam_availability_alerts (exam_slug, created_at);

alter table public.exam_availability_alerts enable row level security;
revoke all on table public.exam_availability_alerts from public, anon, authenticated, service_role;

create or replace function public.subscribe_exam_alert(
  p_slug text,
  p_email text,
  p_locale text
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_email text;
  v_id uuid;
begin
  if p_slug is null or p_slug not in (
    'auxiliar-administratiu-generalitat',
    'administratiu-generalitat',
    'gestion-procesal'
  ) then
    raise exception 'Oposición no válida' using errcode = '22023';
  end if;

  v_email := lower(btrim(coalesce(p_email, '')));
  if char_length(v_email) > 254
     or v_email !~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$' then
    raise exception 'Correo no válido' using errcode = '22023';
  end if;

  if p_locale is null or p_locale not in ('es', 'ca') then
    raise exception 'Idioma no válido' using errcode = '22023';
  end if;

  insert into public.exam_availability_alerts as a (exam_slug, email, locale, consent_at)
  values (p_slug, v_email, p_locale, pg_catalog.now())
  on conflict (exam_slug, email) do nothing
  returning a.id into v_id;

  if v_id is null then
    update public.exam_availability_alerts
       set locale = p_locale,
           consent_at = pg_catalog.now()
     where exam_slug = p_slug
       and email = v_email;
    return jsonb_build_object('status', 'exists');
  end if;

  return jsonb_build_object('status', 'created');
end $$;

comment on function public.subscribe_exam_alert(text, text, text) is
  'Guarda un aviso de disponibilidad. Solo service_role. No devuelve el correo.';

revoke all on function public.subscribe_exam_alert(text, text, text)
  from public, anon, authenticated;
grant execute on function public.subscribe_exam_alert(text, text, text) to service_role;
