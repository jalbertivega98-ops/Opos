-- Copia de supabase/migrations/20261210000100_gift_cards.sql (ADR-081) + las dos
-- tarjetas regalo a la venta (1 mes 9,99 € y 3 meses 24,99 €, elegidas el 10/12/2026).
-- Idempotente.
begin;
-- =====================================================================
-- ADR-081 · Tarjetas regalo de Premium (Navidad 2026)
--
--  * Un «regalo» es un producto de pago único (type 'bundle') con
--    config.gift = {"months": N}. Quien lo compra NO recibe acceso: recibe un
--    código de un solo uso (gift_codes) para dárselo a otra persona, impreso
--    o por correo.
--  * billing_record_payment(): si el producto es un regalo, crea el pedido y
--    el código en lugar de la concesión de acceso. Sigue siendo idempotente
--    (un pago = un pedido = un código).
--  * billing_refund_payment(): el reembolso anula el código; si ya se había
--    canjeado, termina el Premium que dio.
--  * redeem_gift_code(): quien recibe el código elige el Premium de su
--    oposición y obtiene una suscripción sin Stripe (provider 'none') con
--    fin de periodo: al acabar no se cobra nada.
--  * Los códigos solo los ven quien los compró y quien los canjeó (RLS).
-- =====================================================================

create table if not exists public.gift_codes (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^OPOS-[A-Z2-9]{4}-[A-Z2-9]{4}-[A-Z2-9]{4}$'),
  order_id uuid not null unique references public.orders (id) on delete restrict,
  gift_product_id uuid not null references public.products (id) on delete restrict,
  months integer not null check (months between 1 and 24),
  buyer_id uuid references auth.users (id) on delete set null,
  status text not null default 'active' check (status in ('active', 'redeemed', 'void')),
  recipient_name text check (char_length(recipient_name) <= 60),
  sender_name text check (char_length(sender_name) <= 60),
  message text check (char_length(message) <= 400),
  redeemed_by uuid references auth.users (id) on delete set null,
  redeemed_at timestamptz,
  subscription_id uuid references public.subscriptions (id) on delete set null,
  -- Correos del regalo enviados por la web (sin guardar la dirección de destino)
  email_count integer not null default 0 check (email_count between 0 and 3),
  emailed_at timestamptz,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
alter table public.gift_codes add column if not exists email_count integer not null default 0
  check (email_count between 0 and 3);
alter table public.gift_codes add column if not exists emailed_at timestamptz;
create index if not exists gift_codes_buyer_idx on public.gift_codes (buyer_id, created_at desc);

alter table public.gift_codes enable row level security;
drop policy if exists "gift_codes: comprador o quien lo canjeó" on public.gift_codes;
create policy "gift_codes: comprador o quien lo canjeó" on public.gift_codes
  for select to authenticated
  using (buyer_id = (select auth.uid()) or redeemed_by = (select auth.uid()) or public.is_admin());
revoke all on public.gift_codes from anon;
revoke insert, update, delete, truncate on public.gift_codes from authenticated;
grant select on public.gift_codes to authenticated;
grant select, insert, update on public.gift_codes to service_role;

-- Código legible: OPOS-XXXX-XXXX-XXXX con 32 símbolos sin 0/O/1/I (60 bits).
create or replace function public.gift_new_code()
returns text
language plpgsql volatile set search_path = '' as $$
declare
  alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  b bytea := extensions.gen_random_bytes(12);
  s text := '';
  i int;
begin
  for i in 0..11 loop
    s := s || substr(alphabet, (get_byte(b, i) % 32) + 1, 1);
    if i in (3, 7) then
      s := s || '-';
    end if;
  end loop;
  return 'OPOS-' || s;
end $$;
revoke execute on function public.gift_new_code() from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- Pago único: regalo → código; resto → acceso (como antes)
-- ---------------------------------------------------------------------
create or replace function public.billing_record_payment(
  p_user uuid, p_product uuid, p_price uuid, p_ref text, p_amount integer,
  p_currency text, p_provider text)
returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  v_order uuid;
  v_months int;
  v_code text;
begin
  if p_provider not in ('stripe_test', 'stripe') then
    raise exception 'Proveedor no válido' using errcode = '22023';
  end if;
  -- idempotente: el mismo pago (payment_intent) solo crea un pedido
  select id into v_order from public.orders where provider_ref = p_ref;
  if v_order is not null then
    return v_order;
  end if;
  if not exists (select 1 from public.products where id = p_product and type <> 'subscription') then
    raise exception 'Producto no válido para pago único' using errcode = '22023';
  end if;
  if not exists (select 1 from auth.users where id = p_user) then
    raise exception 'Usuario no encontrado' using errcode = '22023';
  end if;
  insert into public.orders (user_id, status, currency, total_cents, provider, provider_ref, paid_at)
  values (p_user, 'paid', upper(p_currency), p_amount, p_provider, p_ref, now())
  returning id into v_order;
  insert into public.order_items (order_id, product_id, price_id, amount_cents)
  values (v_order, p_product,
          (select id from public.product_prices where id = p_price and product_id = p_product),
          p_amount);

  select (config -> 'gift' ->> 'months')::int into v_months
    from public.products where id = p_product and config ? 'gift';
  if v_months is not null then
    -- Regalo: un código para otra persona, sin acceso para quien paga
    loop
      v_code := public.gift_new_code();
      exit when not exists (select 1 from public.gift_codes where code = v_code);
    end loop;
    insert into public.gift_codes (code, order_id, gift_product_id, months, buyer_id, expires_at)
    values (v_code, v_order, p_product, v_months, p_user, now() + interval '1 year');
  else
    insert into public.access_grants (user_id, product_id, source, order_id)
    values (p_user, p_product, 'purchase', v_order);
  end if;
  return v_order;
end $$;

create or replace function public.billing_refund_payment(p_ref text)
returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  v_order uuid;
  v_sub uuid;
begin
  update public.orders set status = 'refunded'
   where provider_ref = p_ref and status <> 'refunded'
  returning id into v_order;
  if v_order is null then
    return false;
  end if;
  update public.access_grants set revoked_at = now()
   where order_id = v_order and revoked_at is null;
  -- Regalo reembolsado: se anula el código y, si ya se canjeó, el Premium que dio
  update public.gift_codes set status = 'void'
   where order_id = v_order and status <> 'void'
  returning subscription_id into v_sub;
  if v_sub is not null then
    update public.subscriptions
       set status = 'canceled', current_period_end = least(coalesce(current_period_end, now()), now())
     where id = v_sub and provider = 'none' and status in ('active', 'trialing');
  end if;
  return true;
end $$;

revoke execute on function public.billing_record_payment(uuid, uuid, uuid, text, integer, text, text)
  from public, anon, authenticated;
revoke execute on function public.billing_refund_payment(text) from public, anon, authenticated;
grant execute on function public.billing_record_payment(uuid, uuid, uuid, text, integer, text, text)
  to service_role;
grant execute on function public.billing_refund_payment(text) to service_role;

-- ---------------------------------------------------------------------
-- Quien compra pone «Para», «De» y un mensaje (para la tarjeta y el correo)
-- ---------------------------------------------------------------------
create or replace function public.gift_personalize(p_id uuid, p_to text, p_from text, p_message text)
returns void
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión' using errcode = '42501';
  end if;
  update public.gift_codes
     set recipient_name = nullif(left(btrim(coalesce(p_to, '')), 60), ''),
         sender_name = nullif(left(btrim(coalesce(p_from, '')), 60), ''),
         message = nullif(left(btrim(coalesce(p_message, '')), 400), '')
   where id = p_id and buyer_id = auth.uid() and status = 'active';
  if not found then
    raise exception 'Regalo no encontrado' using errcode = '22023';
  end if;
end $$;
revoke execute on function public.gift_personalize(uuid, text, text, text) from public, anon;
grant execute on function public.gift_personalize(uuid, text, text, text) to authenticated;

-- ---------------------------------------------------------------------
-- Correo del regalo (Resend): máximo 3 envíos por código, solo quien lo compró
-- ---------------------------------------------------------------------
create or replace function public.gift_reserve_email(p_id uuid)
returns table (code text, months integer, recipient_name text, sender_name text,
               message text, expires_at timestamptz)
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión' using errcode = '42501';
  end if;
  return query
  update public.gift_codes g
     set email_count = g.email_count + 1, emailed_at = now()
   where g.id = p_id and g.buyer_id = auth.uid() and g.status = 'active' and g.email_count < 3
  returning g.code, g.months, g.recipient_name, g.sender_name, g.message, g.expires_at;
  if not found then
    raise exception 'gift_email_limit' using errcode = '22023';
  end if;
end $$;
revoke execute on function public.gift_reserve_email(uuid) from public, anon;
grant execute on function public.gift_reserve_email(uuid) to authenticated;

create or replace function public.gift_release_email(p_id uuid)
returns void
language sql security definer set search_path = '' as $$
  -- Si Resend no acepta el correo, el intento no cuenta
  update public.gift_codes set email_count = greatest(email_count - 1, 0)
   where id = p_id and buyer_id = auth.uid() and email_count > 0;
$$;
revoke execute on function public.gift_release_email(uuid) from public, anon;
grant execute on function public.gift_release_email(uuid) to authenticated;

-- ---------------------------------------------------------------------
-- Canje: Premium de la oposición elegida durante N meses (sin cobro)
-- ---------------------------------------------------------------------
create or replace function public.redeem_gift_code(p_code text, p_product uuid)
returns timestamptz
language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_raw text := upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
  v_code text;
  g public.gift_codes;
  v_sub uuid;
  v_end timestamptz;
begin
  if v_uid is null then
    raise exception 'Inicia sesión' using errcode = '42501';
  end if;
  if v_raw !~ '^OPOS[A-Z0-9]{12}$' then
    raise exception 'gift_not_found' using errcode = 'P0002';
  end if;
  v_code := 'OPOS-' || substr(v_raw, 5, 4) || '-' || substr(v_raw, 9, 4) || '-' || substr(v_raw, 13, 4);
  select * into g from public.gift_codes where code = v_code for update;
  if g.id is null or g.status = 'void' then
    raise exception 'gift_not_found' using errcode = 'P0002';
  end if;
  if g.status = 'redeemed' then
    raise exception 'gift_used' using errcode = '22023';
  end if;
  if g.expires_at <= now() then
    raise exception 'gift_expired' using errcode = '22023';
  end if;
  if not exists (select 1 from public.products
                  where id = p_product and type = 'subscription' and status = 'published'
                    and is_test = false and exam_body_id is not null) then
    raise exception 'gift_product' using errcode = '22023';
  end if;
  -- Ya tiene Premium de pago de esa oposición (o el global): que elija otra
  if exists (select 1 from public.subscriptions s
               join public.products sp on sp.id = s.product_id
              where s.user_id = v_uid and s.provider <> 'none'
                and s.status in ('active', 'trialing')
                and (s.current_period_end is null or s.current_period_end > now())
                and (s.product_id = p_product or sp.exam_body_id is null)) then
    raise exception 'gift_already_premium' using errcode = '22023';
  end if;
  -- Si ya tenía un Premium regalado de esa oposición, se alarga
  select id, current_period_end into v_sub, v_end
    from public.subscriptions
   where user_id = v_uid and product_id = p_product and provider = 'none'
     and status in ('active', 'trialing') and current_period_end > now()
   order by current_period_end desc
   limit 1;
  if v_sub is not null then
    v_end := v_end + make_interval(months => g.months);
    update public.subscriptions set current_period_end = v_end where id = v_sub;
  else
    v_end := now() + make_interval(months => g.months);
    insert into public.subscriptions (user_id, product_id, status, current_period_end, provider)
    values (v_uid, p_product, 'active', v_end, 'none')
    returning id into v_sub;
  end if;
  update public.gift_codes
     set status = 'redeemed', redeemed_by = v_uid, redeemed_at = now(), subscription_id = v_sub
   where id = g.id;
  return v_end;
end $$;
revoke execute on function public.redeem_gift_code(text, uuid) from public, anon;
grant execute on function public.redeem_gift_code(text, uuid) to authenticated;


-- ---------------------------------------------------------------------
-- Tarjetas regalo a la venta
-- ---------------------------------------------------------------------
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             is_free, included_in_premium, config, published_at)
values
  ('regalo-premium-1-mes', 'bundle', 'published',
   'Tarjeta regalo · 1 mes de Premium', 'Targeta regal · 1 mes de Premium',
   'Un mes de Premium para la oposición que elija quien lo recibe. Sin renovación ni cobros al terminar.',
   'Un mes de Premium per a l''oposició que triï qui el rep. Sense renovació ni cobraments en acabar.',
   false, false, '{"gift": {"months": 1}}', now()),
  ('regalo-premium-3-meses', 'bundle', 'published',
   'Tarjeta regalo · 3 meses de Premium', 'Targeta regal · 3 mesos de Premium',
   'Tres meses de Premium para la oposición que elija quien lo recibe. Sin renovación ni cobros al terminar.',
   'Tres mesos de Premium per a l''oposició que triï qui el rep. Sense renovació ni cobraments en acabar.',
   false, false, '{"gift": {"months": 3}}', now())
on conflict (slug) do nothing;

insert into public.product_prices (product_id, amount_cents, billing_interval)
select p.id, v.cents, null
  from (values ('regalo-premium-1-mes', 999), ('regalo-premium-3-meses', 2499)) v(slug, cents)
  join public.products p on p.slug = v.slug
 where not exists (select 1 from public.product_prices x where x.product_id = p.id and x.active);

commit;
