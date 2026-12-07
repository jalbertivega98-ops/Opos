-- Copia de supabase/migrations/20261207000100_campaign_traffic.sql (ADR-080).
-- Visitas por campaña de oposición (utm_campaign) en /admin/trafico. Idempotente.
begin;
-- =====================================================================
-- Visitas por campaña de oposición (utm_campaign, ADR-080)
--
--  * campaign_daily cuenta, por día, las visitas que llegan con
--    ?utm_campaign=<oposición> y su origen (utm_source o referer ya
--    clasificado). Igual de anónima que traffic_daily: sin IP, cookies ni
--    usuario. El servidor normaliza la campaña a una lista cerrada (o «otra»).
--  * Escribe solo service_role con track_campaign(); lee el personal en
--    /admin/trafico. No toca traffic_daily ni sus funciones.
-- =====================================================================

create table if not exists public.campaign_daily (
  day date not null default current_date,
  campaign text not null check (campaign ~ '^[a-z0-9-]{2,32}$'),
  source text not null check (source ~ '^[a-z0-9-]{2,32}$'),
  hits integer not null default 0 check (hits >= 0),
  primary key (day, campaign, source)
);

create index if not exists campaign_daily_day_idx on public.campaign_daily (day desc);

alter table public.campaign_daily enable row level security;
revoke all on public.campaign_daily from anon, authenticated;
grant select on public.campaign_daily to authenticated;

drop policy if exists "campaign: staff lee" on public.campaign_daily;
create policy "campaign: staff lee" on public.campaign_daily for select to authenticated
  using (public.is_staff());

create or replace function public.track_campaign(p_campaign text, p_source text)
returns void
language sql security definer set search_path = '' as $$
  insert into public.campaign_daily as c (day, campaign, source, hits)
  values (current_date, p_campaign, p_source, 1)
  on conflict (day, campaign, source) do update set hits = c.hits + 1;
$$;

revoke execute on function public.track_campaign(text, text) from public, anon, authenticated;
grant execute on function public.track_campaign(text, text) to service_role;
commit;
