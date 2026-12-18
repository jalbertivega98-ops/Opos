-- Tropa y Marinería (19/12/2026, ADR-099): joel: «el premium que te dé acceso a 4 test […] si
-- quieren 2100 preguntas, que paguen 35,99 € y obtendrán acceso a todos los test 20».
-- - Premium: solo los exámenes tipo 1 a 4 (420 ejercicios).
-- - Pack «20 exámenes tipo» (bundle, pago único 35,99 €, para siempre): los 20 (2.100 ejercicios).
--   config.set lo identifica como pack de la serie (no es el pack principal de la oferta).
-- - Títulos con dos cifras (nº 01…20) para que se ordenen bien. Requiere 104-. Idempotente.
begin;

update public.products
   set included_in_premium = (substring(slug from '(\d+)$')::int <= 4),
       title = 'Tropa y Marinería · Examen tipo nº ' || substring(slug from '(\d+)$'),
       title_ca = 'Tropa i Marineria · Examen tipus núm. ' || substring(slug from '(\d+)$')
 where config->>'set' = 'tropa-examenes-tipo' and type = 'mock_exam';

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'tropa-20-examenes-tipo', 'bundle', 'published',
       'Tropa y Marinería · Pack de 20 exámenes tipo',
       'Tropa i Marineria · Pack de 20 exàmens tipus',
       'Los 20 exámenes tipo de la prueba de aptitudes: 2.100 ejercicios, unas 15 horas de test. Pago único, sin suscripción y para siempre: repite cada examen las veces que quieras.',
       'Els 20 exàmens tipus de la prova d''aptituds: 2.100 exercicis, unes 15 hores de test. Pagament únic, sense subscripció i per sempre: repeteix cada examen tantes vegades com vulguis.',
       b.id, false, false, '{"set":"tropa-examenes-tipo"}'::jsonb, now()
  from public.exam_bodies b where b.slug = 'tropa-marineria'
on conflict (slug) do update set description = excluded.description,
                                 description_ca = excluded.description_ca, config = excluded.config;

insert into public.product_items (product_id, position, child_product_id)
select p.id, substring(c.slug from '(\d+)$')::int, c.id
  from public.products p, public.products c
 where p.slug = 'tropa-20-examenes-tipo' and c.config->>'set' = 'tropa-examenes-tipo'
   and c.type = 'mock_exam'
on conflict do nothing;

insert into public.product_prices (product_id, amount_cents, billing_interval)
select p.id, 3599, null from public.products p
 where p.slug = 'tropa-20-examenes-tipo'
   and not exists (select 1 from public.product_prices x
                    where x.product_id = p.id and x.active and x.billing_interval is null)
on conflict do nothing;

update public.products
   set description = 'Todo lo de Tropa y Marinería: 4 exámenes tipo fijos de la prueba de aptitudes, simulacros ilimitados (completo de 105, corto de 35 y uno por cada una de las 7 aptitudes), psicotécnicos ilimitados de los 17 tipos (también mecánica y memoria), repaso de errores y plan semanal. Los 20 exámenes tipo van en un pack aparte. Cancela cuando quieras.',
       description_ca = 'Tot el de Tropa i Marineria: 4 exàmens tipus fixos de la prova d''aptituds, simulacres il·limitats (complet de 105, curt de 35 i un per cadascuna de les 7 aptituds), psicotècnics il·limitats dels 17 tipus (també mecànica i memòria), repàs d''errors i pla setmanal. Els 20 exàmens tipus van en un pack a part. Cancel·la quan vulguis.'
 where slug = 'tropa-premium';

commit;
