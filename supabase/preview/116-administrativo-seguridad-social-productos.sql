-- Administrativo de la Seguridad Social (28/12/2026, ADR-131): temario propio en orden de programa y productos.
-- Requiere 114- (ficha y temario general) y 115- (temas segsoc-*: preguntas en BORRADOR, fichas y apuntes).
-- * Las preguntas segsoc-* siguen en borrador hasta que joel las apruebe en /admin/revision/fuentes. Lo que depende de
--   ellas (pack de Seguridad Social y los simulacros) se crea en BORRADOR con config.topic_prefix: «Aprobar y publicar
--   todo» (review_all_batch) los publica cuando haya preguntas publicadas suficientes.
-- * Lo que ya funciona con el temario general publicado (pack de temario general, 3 temas gratis y Premium) se publica ya.
-- * Sin psicotécnicos (la convocatoria no los tiene). Precios de DEC-007 / ADR-048: Premium 12,99 €/mes o 79,99 €/año;
--   10 simulacros 9,99 €.
-- Simulacros (base 6.2.1, acceso libre): el examen es un ejercicio único de 120 minutos con 70 preguntas (0-50, 25 para
-- pasar) y un supuesto de 20 (0-50, mínimo 25), error −1/4. Se practican por separado, con el tiempo proporcional:
-- 4 simulacros de la primera parte (70 preguntas, 93 min; config.bank_slice 0-3 de 4 para no repetir preguntas;
-- reparto propio de 30 del temario general y 40 de Seguridad Social) y 1 del supuesto (20 preguntas, 27 min).
-- Idempotente.
begin;

-- 1. Temas propios en orden de programa (los generales 11 y 12 entre los comunes; después los 13 específicos)
insert into public.exam_body_topics (exam_body_id, topic_id, order_index)
select b.id, t.id, v.ord
  from (values ('segsoc-g11-fuentes-derecho-ue', 9), ('segsoc-g12-ministerio-inclusion', 10),
               ('segsoc-s01-seguridad-social-constitucion-lgss', 101), ('segsoc-s02-campo-aplicacion-regimenes', 102),
               ('segsoc-s03-afiliacion-altas-bajas', 103), ('segsoc-s04-cotizacion', 104),
               ('segsoc-s05-gestion-recaudatoria-voluntaria', 105), ('segsoc-s06-recaudacion-via-ejecutiva', 106),
               ('segsoc-s07-accion-protectora', 107), ('segsoc-s08-incapacidad-temporal-permanente', 108),
               ('segsoc-s09-nacimiento-cuidado-menor', 109), ('segsoc-s10-jubilacion', 110),
               ('segsoc-s11-muerte-supervivencia', 111), ('segsoc-s12-no-contributivas-imv', 112),
               ('segsoc-s13-recursos-patrimonio-fondo-reserva', 113), ('segsoc-supuestos-practicos', 120)
       ) as v(slug, ord)
  join public.topics t on t.slug = v.slug
  cross join public.exam_bodies b
 where b.slug = 'administrativo-seguridad-social'
on conflict (exam_body_id, topic_id) do update set order_index = excluded.order_index;

insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from public.questions q
  join public.topics t on t.id = q.topic_id and t.slug like 'segsoc-%'
  cross join public.exam_bodies b
 where b.slug = 'administrativo-seguridad-social' and q.is_test = false
on conflict do nothing;

-- 2. Productos que dependen de los temas propios (BORRADOR hasta que joel publique las preguntas)
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select v.slug, v.type::public.product_type, 'draft', v.title, v.title_ca, v.descr, v.descr_ca,
       b.id, false, true, v.config::jsonb
  from (values
    ('segsoc-temario-especifico-2026', 'question_pack',
     'Administrativo de la Seguridad Social · Temario específico de Seguridad Social (test)',
     'Administratiu de la Seguretat Social · Temari específic de Seguretat Social (test)',
     'Preguntas tipo test de los 13 temas de Seguridad Social (BOE 24/12/2026) y de los temas generales 11 y 12: campo de aplicación, afiliación, cotización, recaudación, incapacidad temporal y permanente, nacimiento y cuidado de menor, jubilación, muerte y supervivencia, ingreso mínimo vital, patrimonio y Fondo de Reserva, con la cita literal de la norma en cada corrección.',
     'Preguntes tipus test dels 13 temes de Seguretat Social i dels temes generals 11 i 12, amb la cita literal de la norma a cada correcció.',
     '{"topic_prefix":"segsoc-","locale":"es"}'),
    ('segsoc-simulacro-primera-parte-2026', 'mock_exam',
     'Administrativo de la Seguridad Social · Simulacro de la primera parte (70 preguntas)',
     'Administratiu de la Seguretat Social · Simulacre de la primera part (70 preguntes)',
     'Como la primera parte del ejercicio único del acceso libre: 70 preguntas de 4 respuestas, 30 del temario general y 40 de Seguridad Social. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 50; hacen falta 25 para que corrijan el supuesto. 93 minutos (la parte proporcional de los 120 del examen, que incluye además el supuesto práctico). El reparto por temas es nuestro (las bases no lo fijan).',
     'Com la primera part de l''exercici únic de l''accés lliure: 70 preguntes de 4 respostes, 30 del temari general i 40 de Seguretat Social. Cada error resta un quart d''encert. Nota de 0 a 50; en calen 25 perquè corregeixin el supòsit. 93 minuts.',
     '{"questions": 70, "minutes": 93, "penalty": 0.25, "pass_mark": 25, "max_mark": 50, "topic_prefix": "segsoc-", "locale": "es", "quotas": [{"topic_prefix": "age-aux-b1-01-", "questions": 2}, {"topic_prefix": "age-aux-b1-02-", "questions": 2}, {"topic_prefix": "age-aux-b1-03-", "questions": 1}, {"topic_prefix": "age-aux-b1-04-", "questions": 1}, {"topic_prefix": "age-aux-b1-05-", "questions": 1}, {"topic_prefix": "age-aux-b1-08-", "questions": 1}, {"topic_prefix": "age-aux-b1-09-", "questions": 1}, {"topic_prefix": "age-aux-b1-10-", "questions": 1}, {"topic_prefix": "segsoc-g11-", "questions": 2}, {"topic_prefix": "segsoc-g12-", "questions": 2}, {"topic_prefix": "age-adm-31-", "questions": 2}, {"topic_prefix": "age-adm-32-acto-", "questions": 1}, {"topic_prefix": "age-aux-b1-11-", "questions": 3}, {"topic_prefix": "age-adm-33-", "questions": 2}, {"topic_prefix": "age-aux-b1-13-", "questions": 1}, {"topic_prefix": "age-aux-b1-14-", "questions": 1}, {"topic_prefix": "age-adm-46-", "questions": 1}, {"topic_prefix": "age-aux-b2-01-", "questions": 1}, {"topic_prefix": "age-aux-b2-02-", "questions": 1}, {"topic_prefix": "age-aux-b1-16-", "questions": 1}, {"topic_prefix": "age-aux-b1-12-", "questions": 1}, {"topic_prefix": "age-aux-b2-04-", "questions": 1}, {"topic_prefix": "segsoc-s01-", "questions": 2}, {"topic_prefix": "segsoc-s02-", "questions": 3}, {"topic_prefix": "segsoc-s03-", "questions": 4}, {"topic_prefix": "segsoc-s04-", "questions": 4}, {"topic_prefix": "segsoc-s05-", "questions": 3}, {"topic_prefix": "segsoc-s06-", "questions": 3}, {"topic_prefix": "segsoc-s07-", "questions": 3}, {"topic_prefix": "segsoc-s08-", "questions": 4}, {"topic_prefix": "segsoc-s09-", "questions": 3}, {"topic_prefix": "segsoc-s10-", "questions": 4}, {"topic_prefix": "segsoc-s11-", "questions": 3}, {"topic_prefix": "segsoc-s12-", "questions": 3}, {"topic_prefix": "segsoc-s13-", "questions": 1}], "bank_slice": {"index": 0, "of": 4}}'),
    ('segsoc-simulacro-primera-parte-2026-2', 'mock_exam',
     'Administrativo de la Seguridad Social · Simulacro de la primera parte nº 2 (70 preguntas)',
     'Administratiu de la Seguretat Social · Simulacre de la primera part núm. 2 (70 preguntes)',
     'Como la primera parte del ejercicio único del acceso libre: 70 preguntas de 4 respuestas, 30 del temario general y 40 de Seguridad Social. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 50; hacen falta 25 para que corrijan el supuesto. 93 minutos (la parte proporcional de los 120 del examen, que incluye además el supuesto práctico). El reparto por temas es nuestro (las bases no lo fijan). Banco distinto del simulacro nº 1 para no repetir preguntas.',
     'Com la primera part de l''exercici únic de l''accés lliure: 70 preguntes de 4 respostes, 30 del temari general i 40 de Seguretat Social. Cada error resta un quart d''encert. Nota de 0 a 50; en calen 25 perquè corregeixin el supòsit. 93 minuts. Banc diferent del simulacre núm. 1.',
     '{"questions": 70, "minutes": 93, "penalty": 0.25, "pass_mark": 25, "max_mark": 50, "topic_prefix": "segsoc-", "locale": "es", "quotas": [{"topic_prefix": "age-aux-b1-01-", "questions": 2}, {"topic_prefix": "age-aux-b1-02-", "questions": 2}, {"topic_prefix": "age-aux-b1-03-", "questions": 1}, {"topic_prefix": "age-aux-b1-04-", "questions": 1}, {"topic_prefix": "age-aux-b1-05-", "questions": 1}, {"topic_prefix": "age-aux-b1-08-", "questions": 1}, {"topic_prefix": "age-aux-b1-09-", "questions": 1}, {"topic_prefix": "age-aux-b1-10-", "questions": 1}, {"topic_prefix": "segsoc-g11-", "questions": 2}, {"topic_prefix": "segsoc-g12-", "questions": 2}, {"topic_prefix": "age-adm-31-", "questions": 2}, {"topic_prefix": "age-adm-32-acto-", "questions": 1}, {"topic_prefix": "age-aux-b1-11-", "questions": 3}, {"topic_prefix": "age-adm-33-", "questions": 2}, {"topic_prefix": "age-aux-b1-13-", "questions": 1}, {"topic_prefix": "age-aux-b1-14-", "questions": 1}, {"topic_prefix": "age-adm-46-", "questions": 1}, {"topic_prefix": "age-aux-b2-01-", "questions": 1}, {"topic_prefix": "age-aux-b2-02-", "questions": 1}, {"topic_prefix": "age-aux-b1-16-", "questions": 1}, {"topic_prefix": "age-aux-b1-12-", "questions": 1}, {"topic_prefix": "age-aux-b2-04-", "questions": 1}, {"topic_prefix": "segsoc-s01-", "questions": 2}, {"topic_prefix": "segsoc-s02-", "questions": 3}, {"topic_prefix": "segsoc-s03-", "questions": 4}, {"topic_prefix": "segsoc-s04-", "questions": 4}, {"topic_prefix": "segsoc-s05-", "questions": 3}, {"topic_prefix": "segsoc-s06-", "questions": 3}, {"topic_prefix": "segsoc-s07-", "questions": 3}, {"topic_prefix": "segsoc-s08-", "questions": 4}, {"topic_prefix": "segsoc-s09-", "questions": 3}, {"topic_prefix": "segsoc-s10-", "questions": 4}, {"topic_prefix": "segsoc-s11-", "questions": 3}, {"topic_prefix": "segsoc-s12-", "questions": 3}, {"topic_prefix": "segsoc-s13-", "questions": 1}], "bank_slice": {"index": 1, "of": 4}}'),
    ('segsoc-simulacro-primera-parte-2026-3', 'mock_exam',
     'Administrativo de la Seguridad Social · Simulacro de la primera parte nº 3 (70 preguntas)',
     'Administratiu de la Seguretat Social · Simulacre de la primera part núm. 3 (70 preguntes)',
     'Como la primera parte del ejercicio único del acceso libre: 70 preguntas de 4 respuestas, 30 del temario general y 40 de Seguridad Social. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 50; hacen falta 25 para que corrijan el supuesto. 93 minutos (la parte proporcional de los 120 del examen, que incluye además el supuesto práctico). El reparto por temas es nuestro (las bases no lo fijan). Banco distinto de los simulacros nº 1 y 2.',
     'Com la primera part de l''exercici únic de l''accés lliure: 70 preguntes de 4 respostes, 30 del temari general i 40 de Seguretat Social. Cada error resta un quart d''encert. Nota de 0 a 50; en calen 25 perquè corregeixin el supòsit. 93 minuts. Banc diferent dels simulacres núm. 1 i 2.',
     '{"questions": 70, "minutes": 93, "penalty": 0.25, "pass_mark": 25, "max_mark": 50, "topic_prefix": "segsoc-", "locale": "es", "quotas": [{"topic_prefix": "age-aux-b1-01-", "questions": 2}, {"topic_prefix": "age-aux-b1-02-", "questions": 2}, {"topic_prefix": "age-aux-b1-03-", "questions": 1}, {"topic_prefix": "age-aux-b1-04-", "questions": 1}, {"topic_prefix": "age-aux-b1-05-", "questions": 1}, {"topic_prefix": "age-aux-b1-08-", "questions": 1}, {"topic_prefix": "age-aux-b1-09-", "questions": 1}, {"topic_prefix": "age-aux-b1-10-", "questions": 1}, {"topic_prefix": "segsoc-g11-", "questions": 2}, {"topic_prefix": "segsoc-g12-", "questions": 2}, {"topic_prefix": "age-adm-31-", "questions": 2}, {"topic_prefix": "age-adm-32-acto-", "questions": 1}, {"topic_prefix": "age-aux-b1-11-", "questions": 3}, {"topic_prefix": "age-adm-33-", "questions": 2}, {"topic_prefix": "age-aux-b1-13-", "questions": 1}, {"topic_prefix": "age-aux-b1-14-", "questions": 1}, {"topic_prefix": "age-adm-46-", "questions": 1}, {"topic_prefix": "age-aux-b2-01-", "questions": 1}, {"topic_prefix": "age-aux-b2-02-", "questions": 1}, {"topic_prefix": "age-aux-b1-16-", "questions": 1}, {"topic_prefix": "age-aux-b1-12-", "questions": 1}, {"topic_prefix": "age-aux-b2-04-", "questions": 1}, {"topic_prefix": "segsoc-s01-", "questions": 2}, {"topic_prefix": "segsoc-s02-", "questions": 3}, {"topic_prefix": "segsoc-s03-", "questions": 4}, {"topic_prefix": "segsoc-s04-", "questions": 4}, {"topic_prefix": "segsoc-s05-", "questions": 3}, {"topic_prefix": "segsoc-s06-", "questions": 3}, {"topic_prefix": "segsoc-s07-", "questions": 3}, {"topic_prefix": "segsoc-s08-", "questions": 4}, {"topic_prefix": "segsoc-s09-", "questions": 3}, {"topic_prefix": "segsoc-s10-", "questions": 4}, {"topic_prefix": "segsoc-s11-", "questions": 3}, {"topic_prefix": "segsoc-s12-", "questions": 3}, {"topic_prefix": "segsoc-s13-", "questions": 1}], "bank_slice": {"index": 2, "of": 4}}'),
    ('segsoc-simulacro-primera-parte-2026-4', 'mock_exam',
     'Administrativo de la Seguridad Social · Simulacro de la primera parte nº 4 (70 preguntas)',
     'Administratiu de la Seguretat Social · Simulacre de la primera part núm. 4 (70 preguntes)',
     'Como la primera parte del ejercicio único del acceso libre: 70 preguntas de 4 respuestas, 30 del temario general y 40 de Seguridad Social. Cada error resta un cuarto de acierto y en blanco no resta. Nota de 0 a 50; hacen falta 25 para que corrijan el supuesto. 93 minutos (la parte proporcional de los 120 del examen, que incluye además el supuesto práctico). El reparto por temas es nuestro (las bases no lo fijan). Banco distinto de los simulacros anteriores.',
     'Com la primera part de l''exercici únic de l''accés lliure: 70 preguntes de 4 respostes, 30 del temari general i 40 de Seguretat Social. Cada error resta un quart d''encert. Nota de 0 a 50; en calen 25 perquè corregeixin el supòsit. 93 minuts. Banc diferent dels simulacres anteriors.',
     '{"questions": 70, "minutes": 93, "penalty": 0.25, "pass_mark": 25, "max_mark": 50, "topic_prefix": "segsoc-", "locale": "es", "quotas": [{"topic_prefix": "age-aux-b1-01-", "questions": 2}, {"topic_prefix": "age-aux-b1-02-", "questions": 2}, {"topic_prefix": "age-aux-b1-03-", "questions": 1}, {"topic_prefix": "age-aux-b1-04-", "questions": 1}, {"topic_prefix": "age-aux-b1-05-", "questions": 1}, {"topic_prefix": "age-aux-b1-08-", "questions": 1}, {"topic_prefix": "age-aux-b1-09-", "questions": 1}, {"topic_prefix": "age-aux-b1-10-", "questions": 1}, {"topic_prefix": "segsoc-g11-", "questions": 2}, {"topic_prefix": "segsoc-g12-", "questions": 2}, {"topic_prefix": "age-adm-31-", "questions": 2}, {"topic_prefix": "age-adm-32-acto-", "questions": 1}, {"topic_prefix": "age-aux-b1-11-", "questions": 3}, {"topic_prefix": "age-adm-33-", "questions": 2}, {"topic_prefix": "age-aux-b1-13-", "questions": 1}, {"topic_prefix": "age-aux-b1-14-", "questions": 1}, {"topic_prefix": "age-adm-46-", "questions": 1}, {"topic_prefix": "age-aux-b2-01-", "questions": 1}, {"topic_prefix": "age-aux-b2-02-", "questions": 1}, {"topic_prefix": "age-aux-b1-16-", "questions": 1}, {"topic_prefix": "age-aux-b1-12-", "questions": 1}, {"topic_prefix": "age-aux-b2-04-", "questions": 1}, {"topic_prefix": "segsoc-s01-", "questions": 2}, {"topic_prefix": "segsoc-s02-", "questions": 3}, {"topic_prefix": "segsoc-s03-", "questions": 4}, {"topic_prefix": "segsoc-s04-", "questions": 4}, {"topic_prefix": "segsoc-s05-", "questions": 3}, {"topic_prefix": "segsoc-s06-", "questions": 3}, {"topic_prefix": "segsoc-s07-", "questions": 3}, {"topic_prefix": "segsoc-s08-", "questions": 4}, {"topic_prefix": "segsoc-s09-", "questions": 3}, {"topic_prefix": "segsoc-s10-", "questions": 4}, {"topic_prefix": "segsoc-s11-", "questions": 3}, {"topic_prefix": "segsoc-s12-", "questions": 3}, {"topic_prefix": "segsoc-s13-", "questions": 1}], "bank_slice": {"index": 3, "of": 4}}'),
    ('segsoc-simulacro-supuesto-2026', 'mock_exam',
     'Administrativo de la Seguridad Social · Simulacro del supuesto práctico (20 preguntas)',
     'Administratiu de la Seguretat Social · Simulacre del supòsit pràctic (20 preguntes)',
     'Como la segunda parte del ejercicio único: 20 preguntas de 4 respuestas sobre casos de Seguridad Social (afiliación, cotización, recaudación, incapacidad temporal, nacimiento, jubilación y supervivencia). Cada error resta un cuarto de acierto. Nota de 0 a 50 y mínimo 25. 27 minutos (la parte proporcional de los 120 del examen). En el examen real las 20 preguntas salen de un único supuesto: aquí cada pregunta resume su caso.',
     'Com la segona part de l''exercici únic: 20 preguntes de 4 respostes sobre casos de Seguretat Social. Cada error resta un quart d''encert. Nota de 0 a 50 i mínim 25. 27 minuts.',
     '{"questions": 20, "minutes": 27, "penalty": 0.25, "pass_mark": 25, "max_mark": 50, "topic_prefix": "segsoc-supuestos", "locale": "es"}')
  ) as v(slug, type, title, title_ca, descr, descr_ca, config)
  cross join public.exam_bodies b
 where b.slug = 'administrativo-seguridad-social'
on conflict (slug) do update set config = excluded.config, title = excluded.title, title_ca = excluded.title_ca,
                                 description = excluded.description, description_ca = excluded.description_ca;

-- Preguntas segsoc-* ya aprobadas o publicadas entran en el pack (las demás entran solas al publicarse:
-- trigger questions_autopack)
insert into public.product_items (product_id, position, question_id)
select p.id, row_number() over (partition by p.id order by t.slug, q.created_at), q.id
  from public.products p
  join public.topics t on t.slug like 'segsoc-%'
  join public.questions q on q.topic_id = t.id and q.locale = 'es' and q.is_test = false
                         and q.status in ('approved', 'published')
 where p.slug = 'segsoc-temario-especifico-2026'
on conflict do nothing;

-- 3. Productos que ya funcionan con el temario general publicado
create temporary table segsoc_common_pack (slug text) on commit drop;
insert into segsoc_common_pack
select t.slug from public.exam_body_topics e
  join public.topics t on t.id = e.topic_id
  join public.exam_bodies b on b.id = e.exam_body_id
 where b.slug = 'administrativo-seguridad-social' and t.slug like 'age-%';

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'segsoc-temario-general-2026', 'question_pack', 'published',
       'Administrativo de la Seguridad Social · Temario general (test)',
       'Administratiu de la Seguretat Social · Temari general (test)',
       'Los temas del anexo I.A que coinciden con Auxiliar y Administrativo del Estado: Constitución, Corona, Cortes, Poder Judicial, Gobierno, AGE, organización territorial, Unión Europea, fuentes, acto administrativo, procedimiento y recursos, personal, atención al público, igualdad, protección de datos y administración electrónica, con la cita literal del BOE en cada corrección.',
       'Els temes de l''annex I.A que coincideixen amb Auxiliar i Administratiu de l''Estat, amb la cita literal del BOE a cada correcció.',
       b.id, false, true,
       jsonb_build_object('topic_slugs', (select jsonb_agg(slug order by slug) from segsoc_common_pack), 'locale', 'es'),
       now()
  from public.exam_bodies b where b.slug = 'administrativo-seguridad-social'
on conflict (slug) do update set config = excluded.config;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'segsoc-temas-gratis', 'question_pack', 'published',
       b.name || ' · 3 temas gratis', coalesce(b.name_ca, b.name) || ' · 3 temes gratis',
       'Preguntas tipo test de los 3 primeros temas, con explicación y fuente, para empezar a practicar gratis.',
       'Preguntes tipus test dels 3 primers temes, amb explicació i font, per començar a practicar gratis.',
       b.id, true, true,
       '{"topic_slugs":["age-aux-b1-01-constitucion","age-aux-b1-02-tc-reforma-corona","age-aux-b1-03-cortes-defensor"],"locale":"es"}'::jsonb,
       now()
  from public.exam_bodies b where b.slug = 'administrativo-seguridad-social'
on conflict (slug) do update set config = excluded.config, is_free = true;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'segsoc-premium', 'subscription', 'published',
       'Premium · Administrativo de la Seguridad Social', 'Premium · Administratiu de la Seguretat Social',
       'Todo lo de Administrativo de la Seguridad Social: temario general y de Seguridad Social en test con apuntes, simulacros de la primera parte y del supuesto práctico con el formato oficial, repaso de errores y plan semanal. Cancela cuando quieras.',
       'Tot l''Administratiu de la Seguretat Social: temari general i de Seguretat Social en test amb apunts, simulacres de la primera part i del supòsit pràctic amb el format oficial, repàs d''errors i pla setmanal. Cancel·la quan vulguis.',
       b.id, false, false, '{}'::jsonb, now()
  from public.exam_bodies b where b.slug = 'administrativo-seguridad-social'
on conflict (slug) do nothing;

-- Pack de 10 simulacros: BORRADOR hasta que se publiquen los simulacros
insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select 'segsoc-10-simulacros', 'bundle', 'draft',
       b.name || ' · 10 simulacros', coalesce(b.name_ca, b.name) || ' · 10 simulacres',
       '10 intentos de simulacro con el formato oficial, a tu ritmo y sin suscripción.',
       '10 intents de simulacre amb el format oficial, al teu ritme i sense subscripció.',
       b.id, false, false, '{"attempts":10}'::jsonb
  from public.exam_bodies b where b.slug = 'administrativo-seguridad-social'
on conflict (slug) do nothing;

insert into public.product_items (product_id, position, child_product_id)
select p.id, v.pos, c.id
  from (values (1, 'segsoc-simulacro-primera-parte-2026'), (2, 'segsoc-simulacro-supuesto-2026'),
               (3, 'segsoc-simulacro-primera-parte-2026-2'), (4, 'segsoc-simulacro-primera-parte-2026-3'),
               (5, 'segsoc-simulacro-primera-parte-2026-4')) v(pos, child)
  join public.products p on p.slug = 'segsoc-10-simulacros'
  join public.products c on c.slug = v.child
on conflict do nothing;

insert into public.product_prices (product_id, amount_cents, billing_interval)
select p.id, v.cents, v.intv
  from (values ('segsoc-premium', 1299, 'month'), ('segsoc-premium', 7999, 'year'),
               ('segsoc-10-simulacros', 999, null)) v(slug, cents, intv)
  join public.products p on p.slug = v.slug
 where not exists (select 1 from public.product_prices x
                    where x.product_id = p.id and x.active
                      and x.billing_interval is not distinct from v.intv)
on conflict do nothing;

commit;
