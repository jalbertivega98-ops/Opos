-- Tropa y Marinería (18/12/2026, ADR-096): nueva oposición sin temario. El proceso es concurso de
-- méritos + prueba de aptitudes (verbal, numérica, espacial, mecánica, perceptiva, memoria y
-- razonamiento abstracto), según la Resolución 452/38557/2025 (BOE-A-2026-436, base 8.2).
-- Las bases no publican ni el número de preguntas ni el tiempo: el simulacro usa el formato que
-- describen las academias (7 bloques de 15 preguntas, 7 minutos por bloque, sin penalización) y
-- se presenta como ORIENTATIVO. La nota de aptitudes no tiene mínimo: cuenta un 70 % de la final.
-- Crea la ficha (abierta: availability 'available'), el simulacro, el pack de 10 simulacros de
-- psicotécnicos (6,99 €) y el Premium (12,99 €/mes o 79,99 €/año). Idempotente.
begin;

insert into public.organizations (slug, name, scope, region_id)
select 'ministerio-defensa', 'Ministerio de Defensa', 'estatal', r.id
  from public.regions r where r.slug = 'espana'
on conflict (slug) do nothing;

insert into public.exam_bodies
  (slug, organization_id, name, name_ca, short_description, short_description_ca, category,
   availability, is_published, sort_order)
select 'tropa-marineria', o.id, 'Tropa y Marinería', 'Tropa i Marineria',
       'Ingreso como militar de tropa y marinería en las Fuerzas Armadas.',
       'Ingrés com a militar de tropa i marineria a les Forces Armades.',
       'seguridad', 'available', true, 65
  from public.organizations o where o.slug = 'ministerio-defensa'
on conflict (slug) do update set availability = 'available', is_published = true;

-- Quien ya la seguía como «próximamente» pasa a prepararla
update public.user_exam_targets u set follow_only = false
  from public.exam_bodies b
 where u.exam_body_id = b.id and b.slug = 'tropa-marineria' and u.follow_only;

-- Simulacro de la prueba de aptitudes: 105 ejercicios, 15 por aptitud, en bloques
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'tropa-simulacro-aptitudes-2027', 'mock_exam', 'published',
       'Tropa y Marinería · Simulacro de la prueba de aptitudes (formato orientativo)',
       'Tropa i Marineria · Simulacre de la prova d''aptituds (format orientatiu)',
       '105 ejercicios, 15 de cada aptitud de las bases (verbal, numérica, espacial, mecánica, perceptiva, memoria y razonamiento abstracto), en 49 minutos y sin penalización. Las bases no publican el número de preguntas ni el tiempo: seguimos el formato que describen las academias (7 bloques de 15 en 7 minutos cada uno), así que es orientativo. Nota de 0 a 10; la prueba no tiene mínimo y cuenta un 70 % de la nota final. Cada simulacro es distinto.',
       '105 exercicis, 15 de cada aptitud de les bases (verbal, numèrica, espacial, mecànica, perceptiva, memòria i raonament abstracte), en 49 minuts i sense penalització. Les bases no publiquen el nombre de preguntes ni el temps: seguim el format que descriuen les acadèmies (7 blocs de 15 en 7 minuts cadascun), així que és orientatiu. Nota de 0 a 10; la prova no té mínim i compta un 70 % de la nota final. Cada simulacre és diferent.',
       b.id, false, true,
       '{"kind":"psycho","questions":105,"minutes":49,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"analogies":4,"synonyms":4,"antonyms":4,"spelling":3,"numeric":7,"percentages":4,"equations":4,"spatial":15,"mechanical":15,"attention":15,"memory":15,"series":5,"letters":5,"matrices":5}}'::jsonb,
       now()
  from public.exam_bodies b where b.slug = 'tropa-marineria'
on conflict (slug) do update set config = excluded.config, description = excluded.description,
                                 description_ca = excluded.description_ca;

-- Pack de 10 simulacros de psicotécnicos
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'tropa-10-psicotecnicos', 'bundle', 'published',
       'Tropa y Marinería · 10 simulacros de psicotécnicos',
       'Tropa i Marineria · 10 simulacres de psicotècnics',
       '10 intentos del simulacro de la prueba de aptitudes. Cada intento es distinto.',
       '10 intents del simulacre de la prova d''aptituds. Cada intent és diferent.',
       b.id, false, false, '{"attempts":10}'::jsonb, now()
  from public.exam_bodies b where b.slug = 'tropa-marineria'
on conflict (slug) do nothing;

insert into public.product_items (product_id, position, child_product_id)
select p.id, 1, c.id
  from public.products p, public.products c
 where p.slug = 'tropa-10-psicotecnicos' and c.slug = 'tropa-simulacro-aptitudes-2027'
on conflict do nothing;

-- Premium de la oposición
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'tropa-premium', 'subscription', 'published',
       'Premium · Tropa y Marinería', 'Premium · Tropa i Marineria',
       'Todo lo de Tropa y Marinería: simulacros ilimitados de la prueba de aptitudes, psicotécnicos ilimitados de los 17 tipos (también mecánica y memoria), repaso de errores y plan semanal. Cancela cuando quieras.',
       'Tot el de Tropa i Marineria: simulacres il·limitats de la prova d''aptituds, psicotècnics il·limitats dels 17 tipus (també mecànica i memòria), repàs d''errors i pla setmanal. Cancel·la quan vulguis.',
       b.id, false, false, '{}'::jsonb, now()
  from public.exam_bodies b where b.slug = 'tropa-marineria'
on conflict (slug) do nothing;

insert into public.product_prices (product_id, amount_cents, billing_interval)
select p.id, v.cents, v.intv
  from (values ('tropa-premium', 1299, 'month'), ('tropa-premium', 7999, 'year'),
               ('tropa-10-psicotecnicos', 699, null)) v(slug, cents, intv)
  join public.products p on p.slug = v.slug
 where not exists (select 1 from public.product_prices x
                    where x.product_id = p.id and x.active
                      and x.billing_interval is not distinct from v.intv)
on conflict do nothing;

commit;
