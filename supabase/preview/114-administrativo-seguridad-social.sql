-- Administrativo de la Seguridad Social (28/12/2026, ADR-131): nueva oposición.
-- Convocatoria: Resolución de 16 de diciembre de 2026, de la Subsecretaría de Inclusión, Seguridad Social y
-- Migraciones (BOE núm. 318, de 24/12/2026, BOE-A-2026-27055), Cuerpo Administrativo de la Administración de la
-- Seguridad Social (código 1616): 1.100 plazas de acceso libre (88 reservadas a discapacidad) y 340 de promoción interna.
-- Acceso libre (base 6.2.1): ejercicio único de 120 minutos con dos partes obligatorias y eliminatorias:
-- 70 preguntas de 4 opciones sobre los anexos I.A y I.B (de 0 a 50, 25 para pasar a la segunda) y un supuesto
-- práctico de 20 preguntas de 4 opciones sobre el anexo I.B (de 0 a 50, mínimo 25). Error −1/4. Sin psicotécnicos.
-- Este archivo crea la ficha (abierta), la convocatoria y enlaza el temario GENERAL que ya existe en Auxiliar y
-- Administrativo del Estado (age-aux-*, age-adm-*). Los temas propios (segsoc-*) llegan con 115- y los
-- productos con 116-. El plazo de solicitudes no se guarda con fecha: las bases solo dicen «veinte días hábiles
-- contados a partir del día siguiente» a la publicación (ADR-122: solo fechas oficiales). Idempotente.
begin;

insert into public.organizations (slug, name, scope, region_id, website_url)
select 'seguridad-social', 'Ministerio de Inclusión, Seguridad Social y Migraciones', 'estatal', r.id,
       'https://www.seg-social.es'
  from public.regions r where r.slug = 'espana'
on conflict (slug) do nothing;

insert into public.exam_bodies
  (slug, organization_id, name, name_ca, short_description, short_description_ca, category,
   availability, is_published, sort_order)
select 'administrativo-seguridad-social', o.id, 'Administrativo de la Seguridad Social',
       'Administratiu de la Seguretat Social',
       'Cuerpo Administrativo de la Administración de la Seguridad Social (C1).',
       'Cos Administratiu de l''Administració de la Seguretat Social (C1).',
       'administracion', 'available', true, 96
  from public.organizations o where o.slug = 'seguridad-social'
on conflict (slug) do update set availability = 'available', is_published = true;

-- Quien ya la seguía como «próximamente» pasa a prepararla
update public.user_exam_targets u set follow_only = false
  from public.exam_bodies b
 where u.exam_body_id = b.id and b.slug = 'administrativo-seguridad-social' and u.follow_only;

insert into public.sources (title, url, kind, publisher, published_on)
values ('Resolución de 16 de diciembre de 2026, de la Subsecretaría, por la que se convoca proceso selectivo para ingreso, por el sistema general de acceso libre y promoción interna, en el Cuerpo Administrativo de la Administración de la Seguridad Social',
        'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27055', 'boe'::public.source_kind,
        'Agencia Estatal Boletín Oficial del Estado', '2026-12-24')
on conflict (url) do nothing;

insert into public.exam_body_sources (exam_body_id, source_id)
select b.id, s.id from public.exam_bodies b, public.sources s
 where b.slug = 'administrativo-seguridad-social'
   and s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27055'
on conflict do nothing;

insert into public.calls (exam_body_id, year, title, status, vacancies, application_start, application_end,
                          exam_date, source_id, is_published)
select b.id, 2026, 'Convocatoria 2026 (BOE 24/12/2026), acceso libre', 'open', 1100,
       '2026-12-25', null, null, s.id, true
  from public.exam_bodies b, public.sources s
 where b.slug = 'administrativo-seguridad-social'
   and s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27055'
   and not exists (select 1 from public.calls c where c.exam_body_id = b.id and c.year = 2026);

-- Temario general (anexo I.A): temas ya publicados de Auxiliar y Administrativo del Estado, en orden de programa.
--   1-2 Constitución y derechos → b1-01 · 3-4 TC, reforma y Corona → b1-02 · 5 Cortes y Defensor → b1-03
--   6 Poder Judicial → b1-04 · 7 Gobierno → b1-05 · 8 AGE → b1-08 · 9 Organización territorial → b1-09
--   10 Instituciones UE → b1-10 · 11-12 propios (segsoc-g11, segsoc-g12, en 115-) · 13-14 Fuentes → age-adm-31
--   15 Acto administrativo → age-adm-32-acto · 16-17 Procedimiento → b1-11 · 18 Recursos → age-adm-33
--   19 Personal → b1-13, b1-14, age-adm-41, 45 (provisión y carrera), 46 (los dos) · 20 Atención al público → b2-01, b2-02
--   21 Igualdad, violencia de género, discapacidad, dependencia y LGTBI → b1-16 · 22 Protección de datos → b1-12
--   23 Funcionamiento electrónico, registros y archivo → b2-04, b2-03
create temporary table segsoc_common (slug text, ord int) on commit drop;
insert into segsoc_common values
  ('age-aux-b1-01-constitucion', 1), ('age-aux-b1-02-tc-reforma-corona', 2),
  ('age-aux-b1-03-cortes-defensor', 3), ('age-aux-b1-04-poder-judicial', 4),
  ('age-aux-b1-05-gobierno', 5), ('age-aux-b1-08-age', 6),
  ('age-aux-b1-09-organizacion-territorial', 7), ('age-aux-b1-10-union-europea', 8),
  ('age-adm-31-fuentes', 11), ('age-adm-32-acto-administrativo', 12),
  ('age-aux-b1-11-procedimiento', 13), ('age-adm-33-procedimiento-revision', 14),
  ('age-aux-b1-13-funcion-publica', 15), ('age-aux-b1-14-derechos-deberes-funcionarios', 16),
  ('age-adm-41-personal', 17), ('age-adm-45-provision-carrera', 18),
  ('age-adm-46-incompatibilidades', 19), ('age-adm-46-regimen-disciplinario', 20),
  ('age-aux-b2-01-atencion-publico', 21), ('age-aux-b2-02-informacion-administrativa', 22),
  ('age-aux-b1-16-igualdad', 23), ('age-aux-b1-12-proteccion-datos', 24),
  ('age-aux-b2-04-administracion-electronica', 25), ('age-aux-b2-03-documento-registro-archivo', 26);

insert into public.exam_body_topics (exam_body_id, topic_id, order_index)
select b.id, t.id, c.ord
  from segsoc_common c
  join public.topics t on t.slug = c.slug
  cross join public.exam_bodies b
 where b.slug = 'administrativo-seguridad-social'
on conflict (exam_body_id, topic_id) do update set order_index = excluded.order_index;

insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id
  from segsoc_common c
  join public.topics t on t.slug = c.slug
  join public.questions q on q.topic_id = t.id and q.is_test = false
  cross join public.exam_bodies b
 where b.slug = 'administrativo-seguridad-social'
on conflict do nothing;

commit;
