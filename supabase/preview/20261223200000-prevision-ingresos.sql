-- Copia de supabase/migrations/20261223200000_admin_revenue_forecast.sql (ADR-112).
-- Previsión de ingresos en el resumen de /admin. Idempotente (create or replace).

-- Previsión de ingresos de los próximos 30 días para el resumen de /admin (ADR-112).
-- Solo devuelve los datos de partida; la cuenta de los escenarios (seguro,
-- probable y techo) se hace en src/lib/admin/forecast.ts para poder probarla.
--   · renovaciones: Premium de pago (Stripe real) activos y sin baja programada
--     cuyo periodo termina en los próximos 30 días, a PRECIO DE LISTA: el 50 %
--     de la oferta del primer mes no se repite al renovar.
--   · bajas: los que tienen la baja programada en esos 30 días (no renuevan).
--   · packs: lo cobrado en packs en los últimos 30 días (se supone el mismo ritmo).
--   · posibles pagadores: alumnos que han practicado en 30 días sin Premium y
--     Premium regalados que caducan en 30 días (sin Premium de pago).
--   · tasa histórica: de los alumnos que alguna vez practicaron, cuántos han
--     pagado Premium alguna vez.
-- Fuera las cuentas de administración. Solo agregados, SECURITY DEFINER e is_admin().

create or replace function public.admin_revenue_forecast()
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_now timestamptz := now();
  v_end timestamptz := now() + interval '30 days';
begin
  if not public.is_admin() then
    raise exception 'Solo administradores' using errcode = '42501';
  end if;
  return (
    with students as (
      select p.id from public.profiles p where p.role not in ('admin', 'owner')
    ),
    paid as (
      select s.*, coalesce(pp.amount_cents, 0) as amount_cents, pp.billing_interval
        from public.subscriptions s
        join students st on st.id = s.user_id
        left join public.product_prices pp on pp.id = s.price_id
       where s.provider = 'stripe' and s.status in ('active', 'trialing', 'past_due')
    ),
    premium_now as (
      select distinct s.user_id from public.subscriptions s
       where s.status in ('active', 'trialing', 'past_due')
         and (s.provider <> 'none' or s.current_period_end is null or s.current_period_end > v_now)
    ),
    gifts as (
      select distinct s.user_id from public.subscriptions s
        join students st on st.id = s.user_id
       where s.provider = 'none' and s.status in ('active', 'trialing')
         and s.current_period_end > v_now and s.current_period_end <= v_end
         and not exists (select 1 from paid p where p.user_id = s.user_id)
    ),
    free_active as (
      select distinct ps.user_id from public.practice_sessions ps
        join students st on st.id = ps.user_id
       where ps.started_at >= v_now - interval '30 days'
         and not exists (select 1 from premium_now pn where pn.user_id = ps.user_id)
    ),
    practiced_ever as (
      select distinct ps.user_id from public.practice_sessions ps
        join students st on st.id = ps.user_id
    ),
    paid_ever as (
      select distinct s.user_id from public.subscriptions s
        join students st on st.id = s.user_id
       where s.provider = 'stripe'
    )
    select jsonb_build_object(
      'renew_count', (select count(*) from paid p
                       where not p.cancel_at_period_end
                         and (p.current_period_end is null or p.current_period_end <= v_end)),
      'renew_cents', (select coalesce(sum(p.amount_cents), 0) from paid p
                       where not p.cancel_at_period_end
                         and (p.current_period_end is null or p.current_period_end <= v_end)),
      'canceling_count', (select count(*) from paid p
                           where p.cancel_at_period_end and p.current_period_end <= v_end),
      'canceling_cents', (select coalesce(sum(p.amount_cents), 0) from paid p
                           where p.cancel_at_period_end and p.current_period_end <= v_end),
      'pack_cents_30d', (select coalesce(sum(o.total_cents), 0) from public.orders o
                          join students st on st.id = o.user_id
                         where o.status = 'paid' and o.provider = 'stripe'
                           and coalesce(o.paid_at, o.created_at) >= v_now - interval '30 days'),
      'free_active', (select count(*) from free_active),
      'gifts_expiring', (select count(*) from gifts),
      'practiced_ever', (select count(*) from practiced_ever),
      'paid_ever', (select count(*) from paid_ever pe
                     where exists (select 1 from practiced_ever x where x.user_id = pe.user_id)),
      -- Mediana de los Premium mensuales publicados (si no hay, de cualquiera activo).
      'price_month_cents', coalesce(
        (select percentile_disc(0.5) within group (order by pp.amount_cents)
           from public.product_prices pp
           join public.products pr on pr.id = pp.product_id
          where pr.type = 'subscription' and pr.status = 'published'
            and pp.active and pp.billing_interval = 'month'),
        (select percentile_disc(0.5) within group (order by pp.amount_cents)
           from public.product_prices pp
           join public.products pr on pr.id = pp.product_id
          where pr.type = 'subscription' and pp.active and pp.billing_interval = 'month'),
        0)
    )
  );
end $$;
revoke execute on function public.admin_revenue_forecast() from public, anon;
grant execute on function public.admin_revenue_forecast() to authenticated;
