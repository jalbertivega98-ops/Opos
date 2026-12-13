-- =====================================================================
-- Límite de intentos compartido entre instancias (ADR-091, SEC-002)
--
--  * Un cubo por clave ya resumida (HMAC-SHA256 en el servidor). La tabla no
--    guarda IP ni identificador de usuario.
--  * consume_rate_limit() es el único escritor: bloquea el cubo, aplica la
--    ventana deslizante y borra cubos caducados. Solo service_role puede
--    ejecutarla. anon y authenticated no tienen permiso, y RLS sin políticas
--    niega la lectura aunque alguien conceda SELECT más adelante.
-- =====================================================================

create table public.rate_limit_buckets (
  bucket text primary key check (bucket ~ '^[0-9a-f]{64}$'),
  hits timestamptz[] not null default '{}',
  window_ms integer not null check (window_ms between 1000 and 86400000),
  updated_at timestamptz not null default now()
);

comment on table public.rate_limit_buckets is
  'Ventanas de rate limit. bucket es un HMAC-SHA256; no hay IP ni usuario en claro.';

create index rate_limit_buckets_updated_idx on public.rate_limit_buckets (updated_at);

alter table public.rate_limit_buckets enable row level security;
revoke all on table public.rate_limit_buckets from public, anon, authenticated, service_role;

create or replace function public.consume_rate_limit(
  p_bucket text,
  p_limit integer,
  p_window_ms integer
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_hits timestamptz[];
  v_recent timestamptz[];
  v_cutoff timestamptz;
  v_retry integer;
begin
  if p_bucket is null or p_bucket !~ '^[0-9a-f]{64}$' then
    raise exception 'Bucket no válido' using errcode = '22023';
  end if;
  if p_limit is null or p_limit < 1 or p_limit > 10000 then
    raise exception 'Límite no válido' using errcode = '22023';
  end if;
  if p_window_ms is null or p_window_ms < 1000 or p_window_ms > 86400000 then
    raise exception 'Ventana no válida' using errcode = '22023';
  end if;

  -- Una sola escritura a la vez por cubo, también entre instancias.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_bucket, 0));

  -- Cubos cuyo último uso ya quedó fuera de su ventana (con un margen).
  -- Orden fijo y skip locked para no bloquear el intento que está en curso.
  with stale as (
    select b.bucket
      from public.rate_limit_buckets b
     where b.updated_at < now()
           - (b.window_ms * interval '1 millisecond')
           - interval '2 minutes'
     order by b.bucket
     limit 100
     for update skip locked
  )
  delete from public.rate_limit_buckets as d
   using stale
   where d.bucket = stale.bucket;

  insert into public.rate_limit_buckets as b (bucket, hits, window_ms)
  values (p_bucket, '{}', p_window_ms)
  on conflict (bucket) do update
    set window_ms = greatest(b.window_ms, excluded.window_ms)
  returning hits into v_hits;

  v_cutoff := now() - (p_window_ms * interval '1 millisecond');
  select coalesce(array_agg(h order by h), '{}'::timestamptz[])
    into v_recent
    from unnest(coalesce(v_hits, '{}'::timestamptz[])) as u(h)
   where h > v_cutoff;

  if cardinality(v_recent) >= p_limit then
    v_retry := greatest(
      1,
      ceil(extract(epoch from (
        v_recent[1] + (p_window_ms * interval '1 millisecond') - now()
      )))::integer
    );
    update public.rate_limit_buckets
       set hits = v_recent, updated_at = now()
     where bucket = p_bucket;
    return jsonb_build_object(
      'ok', false,
      'remaining', 0,
      'retry_after_seconds', v_retry
    );
  end if;

  v_recent := v_recent || now();
  update public.rate_limit_buckets
     set hits = v_recent, updated_at = now()
   where bucket = p_bucket;

  return jsonb_build_object(
    'ok', true,
    'remaining', p_limit - cardinality(v_recent),
    'retry_after_seconds', 0
  );
end $$;

comment on function public.consume_rate_limit(text, integer, integer) is
  'Consume un intento de la ventana deslizante. Solo service_role.';

revoke all on function public.consume_rate_limit(text, integer, integer)
  from public, anon, authenticated;
grant execute on function public.consume_rate_limit(text, integer, integer) to service_role;
