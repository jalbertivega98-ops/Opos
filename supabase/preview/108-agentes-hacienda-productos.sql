-- Agentes de la Hacienda Pública (26/12/2026, ADR-121): enlaces del temario propio y productos.
-- Requiere 106- (ficha y temario común) y 107- (temario aeat-*: preguntas en BORRADOR y fichas/apuntes).
-- * Las preguntas aeat-* siguen en borrador hasta que joel las apruebe en /admin/revision/fuentes. Los productos
--   que dependen de ellas (pack de test propio y los dos simulacros) se crean en BORRADOR con config.topic_prefix:
--   «Aprobar y publicar todo» (review_all_batch) los publica solos cuando haya preguntas publicadas suficientes.
-- * Lo que ya funciona con el temario común publicado (pack de materias comunes, 3 temas gratis y Premium) se
--   publica ya. Los packs de 10 simulacros quedan en borrador: se publican cuando el simulacro esté publicado.
-- * Sin psicotécnicos (la convocatoria no los tiene). Precios de DEC-007 / ADR-048: Premium 12,99 €/mes o
--   79,99 €/año; 10 simulacros 9,99 €.
-- Formato del simulacro del primer ejercicio (base 7, acceso libre): 80 preguntas de 4 opciones, 90 minutos,
-- cada error resta 1/4, de 0 a 10 y mínimo 5. Reparto propio (la base no lo fija): 25 de materias comunes
-- (temas de Auxiliar/Administrativo enlazados en 106-) y 55 de materias específicas, tema a tema.
-- Idempotente.
begin;

-- 1. Temario propio: temas aeat-* (creados por 107-) en orden de programa, después del común
insert into public.exam_body_topics (exam_body_id, topic_id, order_index)
select b.id, t.id, 100 + row_number() over (order by t.slug)
  from public.topics t cross join public.exam_bodies b
 where b.slug = 'agentes-hacienda' and t.slug like 'aeat-%'
on conflict (exam_body_id, topic_id) do update set order_index = excluded.order_index;

insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from public.questions q
  join public.topics t on t.id = q.topic_id and t.slug like 'aeat-%'
  cross join public.exam_bodies b
 where b.slug = 'agentes-hacienda' and q.is_test = false
on conflict do nothing;

-- 2. Productos que dependen del temario propio (BORRADOR hasta que joel publique las preguntas)
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select v.slug, v.type::public.product_type, 'draft', v.title, v.title_ca, v.descr, v.descr_ca,
       b.id, false, true, v.config::jsonb
  from (values
    ('aeat-materias-especificas-2026', 'question_pack',
     'Agentes de Hacienda · Materias específicas: Hacienda Pública y Derecho Tributario (test)',
     'Agents d''Hisenda · Matèries específiques: Hisenda Pública i Dret Tributari (test)',
     'Preguntas tipo test de los 20 temas de Organización de la Hacienda Pública y Derecho Tributario (BOE 23/12/2026): sistema fiscal, AEAT, Ley General Tributaria, gestión, inspección, recaudación, sanciones, revisión, IRPF, Sociedades, IVA y Aduanas, con la cita literal de la norma en cada corrección.',
     'Preguntes tipus test dels 20 temes d''Organització de la Hisenda Pública i Dret Tributari, amb la cita literal de la norma a cada correcció.',
     '{"topic_prefix":"aeat-","locale":"es"}'),
    ('aeat-simulacro-primer-ejercicio-2026', 'mock_exam',
     'Agentes de Hacienda · Simulacro del primer ejercicio (formato oficial)',
     'Agents d''Hisenda · Simulacre del primer exercici (format oficial)',
     'Como el primer ejercicio del acceso libre: 80 preguntas de 4 respuestas en 90 minutos, 25 de materias comunes y 55 de Hacienda Pública y Derecho Tributario. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 10; se supera con 5. El reparto por temas es nuestro (las bases no lo fijan). Cada simulacro es distinto.',
     'Com el primer exercici de l''accés lliure: 80 preguntes de 4 respostes en 90 minuts, 25 de matèries comunes i 55 d''Hisenda Pública i Dret Tributari. Cada error resta un quart d''encert. Nota de 0 a 10; s''aprova amb 5. Cada simulacre és diferent.',
     '{"questions": 80, "minutes": 90, "penalty": 0.25, "pass_mark": 5, "max_mark": 10, "topic_prefix": "aeat-", "locale": "es", "quotas": [{"topic_prefix": "age-aux-b1-01-", "questions": 2}, {"topic_prefix": "age-aux-b1-02-", "questions": 1}, {"topic_prefix": "age-aux-b1-03-", "questions": 1}, {"topic_prefix": "age-aux-b1-04-", "questions": 1}, {"topic_prefix": "age-aux-b1-05-", "questions": 1}, {"topic_prefix": "age-aux-b1-06-", "questions": 1}, {"topic_prefix": "age-aux-b1-07-", "questions": 1}, {"topic_prefix": "age-aux-b1-08-", "questions": 1}, {"topic_prefix": "age-aux-b1-09-", "questions": 1}, {"topic_prefix": "age-aux-b1-10-", "questions": 1}, {"topic_prefix": "age-aux-b1-11-", "questions": 2}, {"topic_prefix": "age-aux-b1-12-", "questions": 1}, {"topic_prefix": "age-aux-b1-13-", "questions": 1}, {"topic_prefix": "age-aux-b1-14-", "questions": 1}, {"topic_prefix": "age-aux-b1-16-", "questions": 1}, {"topic_prefix": "age-aux-b2-04-", "questions": 1}, {"topic_prefix": "age-adm-31-", "questions": 1}, {"topic_prefix": "age-adm-32-acto-", "questions": 1}, {"topic_prefix": "age-adm-33-", "questions": 1}, {"topic_prefix": "age-adm-41-", "questions": 1}, {"topic_prefix": "age-adm-44-", "questions": 1}, {"topic_prefix": "age-adm-46-", "questions": 1}, {"topic_prefix": "age-adm-47-", "questions": 1}, {"topic_prefix": "aeat-01-", "questions": 2}, {"topic_prefix": "aeat-02-", "questions": 2}, {"topic_prefix": "aeat-03-", "questions": 3}, {"topic_prefix": "aeat-04-", "questions": 3}, {"topic_prefix": "aeat-05-", "questions": 3}, {"topic_prefix": "aeat-06-", "questions": 2}, {"topic_prefix": "aeat-07-", "questions": 3}, {"topic_prefix": "aeat-08-", "questions": 3}, {"topic_prefix": "aeat-09-", "questions": 3}, {"topic_prefix": "aeat-10-", "questions": 2}, {"topic_prefix": "aeat-11-", "questions": 3}, {"topic_prefix": "aeat-12-", "questions": 3}, {"topic_prefix": "aeat-13-", "questions": 3}, {"topic_prefix": "aeat-14-", "questions": 3}, {"topic_prefix": "aeat-15-", "questions": 4}, {"topic_prefix": "aeat-16-", "questions": 3}, {"topic_prefix": "aeat-17-", "questions": 3}, {"topic_prefix": "aeat-18-", "questions": 3}, {"topic_prefix": "aeat-19-", "questions": 3}, {"topic_prefix": "aeat-20-", "questions": 1}]}'),
    ('aeat-simulacro-supuestos-2026', 'mock_exam',
     'Agentes de Hacienda · Práctica de supuestos (formato orientativo)',
     'Agents d''Hisenda · Pràctica de supòsits (format orientatiu)',
     '20 preguntas de aplicación sobre casos prácticos de las materias específicas en 40 minutos, con −1/4 por error. Es orientativo: el segundo ejercicio real es escrito, con 10 supuestos prácticos de respuesta breve y razonada en 150 minutos (de 0 a 30, mínimo 15). Para prepararlo, en el temario tienes además supuestos resueltos paso a paso.',
     '20 preguntes d''aplicació sobre casos pràctics de les matèries específiques en 40 minuts, amb −1/4 per error. És orientatiu: el segon exercici real és escrit, amb 10 supòsits pràctics de resposta breu i raonada en 150 minuts.',
     '{"questions":20,"minutes":40,"penalty":0.25,"pass_mark":5,"max_mark":10,"topic_prefix":"aeat-supuestos","locale":"es"}')
  ) as v(slug, type, title, title_ca, descr, descr_ca, config)
  cross join public.exam_bodies b
 where b.slug = 'agentes-hacienda'
on conflict (slug) do update set config = excluded.config, description = excluded.description,
                                 description_ca = excluded.description_ca;

-- Preguntas aeat-* ya aprobadas o publicadas entran en el pack (las demás entran solas al publicarse:
-- trigger questions_autopack)
insert into public.product_items (product_id, position, question_id)
select p.id, row_number() over (partition by p.id order by t.slug, q.created_at), q.id
  from public.products p
  join public.topics t on t.slug like 'aeat-%'
  join public.questions q on q.topic_id = t.id and q.locale = 'es' and q.is_test = false
                         and q.status in ('approved', 'published')
 where p.slug = 'aeat-materias-especificas-2026'
on conflict do nothing;

-- 3. Productos que ya funcionan con el temario común publicado
create temporary table aeat_common_pack (slug text) on commit drop;
insert into aeat_common_pack
select t.slug from public.exam_body_topics e
  join public.topics t on t.id = e.topic_id
  join public.exam_bodies b on b.id = e.exam_body_id
 where b.slug = 'agentes-hacienda' and t.slug like 'age-%';

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'aeat-materias-comunes-2026', 'question_pack', 'published',
       'Agentes de Hacienda · Materias comunes: organización del Estado y derecho administrativo (test)',
       'Agents d''Hisenda · Matèries comunes: organització de l''Estat i dret administratiu (test)',
       'Los 12 temas de materias comunes del programa (Constitución, Cortes, Gobierno, organización territorial, UE, administración electrónica, transparencia, protección de datos, igualdad, empleo público, fuentes, acto administrativo, procedimiento y recursos), con la cita literal del BOE en cada corrección. Son los mismos temas que en Auxiliar y Administrativo del Estado.',
       'Els 12 temes de matèries comunes del programa, amb la cita literal del BOE a cada correcció.',
       b.id, false, true,
       jsonb_build_object('topic_slugs', (select jsonb_agg(slug order by slug) from aeat_common_pack), 'locale', 'es'),
       now()
  from public.exam_bodies b where b.slug = 'agentes-hacienda'
on conflict (slug) do update set config = excluded.config;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'aeat-temas-gratis', 'question_pack', 'published',
       b.name || ' · 3 temas gratis', coalesce(b.name_ca, b.name) || ' · 3 temes gratis',
       'Preguntas tipo test de los 3 primeros temas, con explicación y fuente, para empezar a practicar gratis.',
       'Preguntes tipus test dels 3 primers temes, amb explicació i font, per començar a practicar gratis.',
       b.id, true, true,
       '{"topic_slugs":["age-aux-b1-01-constitucion","age-aux-b1-02-tc-reforma-corona","age-aux-b1-03-cortes-defensor"],"locale":"es"}'::jsonb,
       now()
  from public.exam_bodies b where b.slug = 'agentes-hacienda'
on conflict (slug) do update set config = excluded.config, is_free = true;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'aeat-premium', 'subscription', 'published',
       'Premium · Agentes de la Hacienda Pública', 'Premium · Agents de la Hisenda Pública',
       'Todo lo de Agentes de Hacienda: materias comunes y específicas en test, simulacros del primer ejercicio con el formato oficial, práctica de supuestos, repaso de errores y plan semanal. Cancela cuando quieras.',
       'Tot el d''Agents d''Hisenda: matèries comunes i específiques en test, simulacres del primer exercici amb el format oficial, pràctica de supòsits, repàs d''errors i pla setmanal. Cancel·la quan vulguis.',
       b.id, false, false, '{}'::jsonb, now()
  from public.exam_bodies b where b.slug = 'agentes-hacienda'
on conflict (slug) do nothing;

-- Pack de 10 simulacros (sin réplicas): BORRADOR hasta que se publique el simulacro
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select 'aeat-10-simulacros', 'bundle', 'draft',
       b.name || ' · 10 simulacros', coalesce(b.name_ca, b.name) || ' · 10 simulacres',
       '10 intentos de simulacro con el formato oficial, a tu ritmo y sin suscripción.',
       '10 intents de simulacre amb el format oficial, al teu ritme i sense subscripció.',
       b.id, false, false, '{"attempts":10}'::jsonb
  from public.exam_bodies b where b.slug = 'agentes-hacienda'
on conflict (slug) do nothing;

insert into public.product_items (product_id, position, child_product_id)
select p.id, v.pos, c.id
  from (values (1, 'aeat-simulacro-primer-ejercicio-2026'), (2, 'aeat-simulacro-supuestos-2026')) v(pos, child)
  join public.products p on p.slug = 'aeat-10-simulacros'
  join public.products c on c.slug = v.child
on conflict do nothing;

insert into public.product_prices (product_id, amount_cents, billing_interval)
select p.id, v.cents, v.intv
  from (values ('aeat-premium', 1299, 'month'), ('aeat-premium', 7999, 'year'),
               ('aeat-10-simulacros', 999, null)) v(slug, cents, intv)
  join public.products p on p.slug = v.slug
 where not exists (select 1 from public.product_prices x
                    where x.product_id = p.id and x.active
                      and x.billing_interval is not distinct from v.intv)
on conflict do nothing;

commit;
