-- Copia de supabase/migrations/20261223210000_subscription_first_amount.sql (ADR-113).
-- Idempotente (add column if not exists, create or replace, relleno solo de vacíos).

-- Lo cobrado de verdad en el primer pago de cada suscripción (ADR-113).
-- El resumen de /admin contaba los Premium nuevos a precio de lista, pero desde el
-- 13/12/2026 el primer mes del mensual va al 50 % (ADR-090): marcaba de más.
--   · subscriptions.first_amount_cents: lo que cobró Stripe en el Checkout
--     (amount_total, con descuentos). Lo guarda el webhook con
--     billing_set_first_amount() una sola vez.
--   · Relleno de las ya existentes: Premium mensual de pago real creado entre el
--     13/12/2026 y el fin de la oferta (25/12 23:59 Madrid) y primera suscripción
--     del alumno = 50 % del precio de lista (la misma regla que firstMonthEligible).
--     Las anteriores (p. ej. códigos de Black Friday por privado) se quedan sin
--     dato y cuentan a precio de lista.
--   · admin_overview: «Ingresos» usa first_amount_cents cuando existe.

alter table public.subscriptions
  add column if not exists first_amount_cents integer
  check (first_amount_cents is null or first_amount_cents between 0 and 1000000);

create or replace function public.billing_set_first_amount(p_ref text, p_amount integer)
returns void
language sql security definer set search_path = '' as $$
  update public.subscriptions
     set first_amount_cents = greatest(p_amount, 0)
   where provider_ref = p_ref and first_amount_cents is null;
$$;
revoke execute on function public.billing_set_first_amount(text, integer)
  from public, anon, authenticated;
grant execute on function public.billing_set_first_amount(text, integer) to service_role;

update public.subscriptions s
   set first_amount_cents = round(pp.amount_cents * 0.5)
  from public.product_prices pp
 where pp.id = s.price_id
   and s.first_amount_cents is null
   and s.provider = 'stripe'
   and pp.billing_interval = 'month'
   and s.created_at >= timestamp '2026-12-13 00:00' at time zone 'Europe/Madrid'
   and s.created_at <= timestamptz '2026-12-25T22:59:59Z'
   and not exists (select 1 from public.subscriptions o
                    where o.user_id = s.user_id and o.created_at < s.created_at);

create or replace function public.admin_overview(p_days integer default 30)
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_days integer := least(greatest(coalesce(p_days, 30), 1), 90);
  v_end date := (now() at time zone 'Europe/Madrid')::date;
  v_cur_start date := v_end - (v_days - 1);
  v_prev_start date := v_cur_start - v_days;
  v_cur_from timestamptz := v_cur_start::timestamp at time zone 'Europe/Madrid';
  v_prev_from timestamptz := v_prev_start::timestamp at time zone 'Europe/Madrid';
  v_cur jsonb;
  v_prev jsonb;
begin
  if not public.is_admin() then
    raise exception 'Solo administradores' using errcode = '42501';
  end if;

  select jsonb_build_object(
           'visits', coalesce(sum(t.hits) filter (where t.day >= v_cur_start), 0),
           'prev_visits', coalesce(sum(t.hits) filter (where t.day < v_cur_start), 0))
    into v_cur
    from public.traffic_daily t
   where t.kind = 'visit' and t.day >= v_prev_start and t.day <= v_end;

  with w as (
    select 'cur' as k, v_cur_from as f, now() + interval '1 day' as t
    union all
    select 'prev', v_prev_from, v_cur_from
  ),
  agg as (
    select w.k,
      (select count(*) from auth.users u
        where u.created_at >= w.f and u.created_at < w.t) as signups,
      (select count(distinct s.user_id) from public.practice_sessions s
        where s.started_at >= w.f and s.started_at < w.t) as practicing,
      (select count(*) from public.orders o
        where o.status = 'paid' and o.provider = 'stripe'
          and coalesce(o.paid_at, o.created_at) >= w.f
          and coalesce(o.paid_at, o.created_at) < w.t) as pack_sales,
      (select coalesce(sum(o.total_cents), 0) from public.orders o
        where o.status = 'paid' and o.provider = 'stripe'
          and coalesce(o.paid_at, o.created_at) >= w.f
          and coalesce(o.paid_at, o.created_at) < w.t) as pack_revenue_cents,
      (select count(*) from public.subscriptions s
        where s.provider = 'stripe' and s.created_at >= w.f and s.created_at < w.t) as new_premium,
      (select coalesce(sum(coalesce(s.first_amount_cents, p.amount_cents)), 0)
         from public.subscriptions s
         left join public.product_prices p on p.id = s.price_id
        where s.provider = 'stripe' and s.created_at >= w.f and s.created_at < w.t)
        as new_premium_cents
    from w
  )
  select jsonb_build_object(
           'current', (select jsonb_build_object(
               'visits', (v_cur->>'visits')::bigint, 'signups', a.signups,
               'practicing', a.practicing, 'pack_sales', a.pack_sales,
               'pack_revenue_cents', a.pack_revenue_cents, 'new_premium', a.new_premium,
               'new_premium_cents', a.new_premium_cents) from agg a where a.k = 'cur'),
           'previous', (select jsonb_build_object(
               'visits', (v_cur->>'prev_visits')::bigint, 'signups', a.signups,
               'practicing', a.practicing, 'pack_sales', a.pack_sales,
               'pack_revenue_cents', a.pack_revenue_cents, 'new_premium', a.new_premium,
               'new_premium_cents', a.new_premium_cents) from agg a where a.k = 'prev'))
    into v_prev;

  return v_prev || jsonb_build_object(
    'days', v_days,
    'from', v_cur_start,
    'to', v_end,
    'prev_from', v_prev_start,
    'premium_paid_active', (select count(*) from public.subscriptions s
                             where s.provider = 'stripe'
                               and s.status in ('active', 'trialing', 'past_due')),
    'premium_gift_active', (select count(*) from public.subscriptions s
                             where s.provider = 'none' and s.status in ('active', 'trialing')
                               and (s.current_period_end is null or s.current_period_end > now())),
    'mrr_cents', (select coalesce(sum(case when p.billing_interval = 'year'
                                           then p.amount_cents / 12.0
                                           else p.amount_cents end), 0)::bigint
                    from public.subscriptions s
                    join public.product_prices p on p.id = s.price_id
                   where s.provider = 'stripe' and s.status in ('active', 'trialing', 'past_due')
                     and not s.cancel_at_period_end)
  );
end $$;
revoke execute on function public.admin_overview(integer) from public, anon;
grant execute on function public.admin_overview(integer) to authenticated;
revoke execute on function public.admin_overview(integer) from public, anon;
grant execute on function public.admin_overview(integer) to authenticated;
