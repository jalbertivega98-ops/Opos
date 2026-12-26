-- Agentes de la Hacienda Pública (26/12/2026, ADR-121): nueva oposición de la AEAT.
-- Convocatoria: Resolución de 3 de diciembre de 2026 de la Presidencia de la AEAT (BOE núm. 317, de 23/12/2026,
-- BOE-A-2026-26950), Cuerpo General Administrativo, especialidad de Agentes de la Hacienda Pública (1135H):
-- 1.065 plazas de acceso libre (144 reservadas a discapacidad) y 500 de promoción interna.
-- Acceso libre: primer ejercicio de 80 preguntas (4 opciones, error −1/4, 90 min, de 0 a 10, mínimo 5) sobre
-- todo el programa; segundo ejercicio de 10 supuestos prácticos de las materias específicas (150 min, de 0 a 30,
-- mínimo 15). Sin psicotécnicos.
-- Este archivo crea la ficha (abierta), la convocatoria y enlaza el temario COMÚN, que ya existe en Auxiliar y
-- Administrativo del Estado (age-aux-*, age-adm-*). El temario propio (aeat-*) llega con 107- y sus productos con
-- 108-. Idempotente.
begin;

insert into public.organizations (slug, name, scope, region_id, website_url)
select 'aeat', 'Agencia Estatal de Administración Tributaria', 'estatal', r.id,
       'https://sede.agenciatributaria.gob.es/Sede/trabajar-agencia-tributaria.html'
  from public.regions r where r.slug = 'espana'
on conflict (slug) do nothing;

insert into public.exam_bodies
  (slug, organization_id, name, name_ca, short_description, short_description_ca, category,
   availability, is_published, sort_order)
select 'agentes-hacienda', o.id, 'Agentes de la Hacienda Pública', 'Agents de la Hisenda Pública',
       'Cuerpo General Administrativo, especialidad de Agentes de la Hacienda Pública (AEAT).',
       'Cos General Administratiu, especialitat d''Agents de la Hisenda Pública (AEAT).',
       'administracion', 'available', true, 95
  from public.organizations o where o.slug = 'aeat'
on conflict (slug) do update set availability = 'available', is_published = true;

-- Quien ya la seguía como «próximamente» pasa a prepararla
update public.user_exam_targets u set follow_only = false
  from public.exam_bodies b
 where u.exam_body_id = b.id and b.slug = 'agentes-hacienda' and u.follow_only;

-- Fuente oficial y convocatoria. Plazo: 20 días hábiles desde el día siguiente a la publicación (base 4):
-- del 24/12/2026 al 25/01/2027, contando como inhábiles sábados, domingos y los festivos nacionales del
-- 25/12/2026, 1/01/2027 y 6/01/2027. La fecha del primer ejercicio se publicará con la lista de admitidos.
insert into public.sources (title, url, kind, publisher, published_on)
values ('Resolución de 3 de diciembre de 2026, de la Presidencia de la AEAT, por la que se convocan procesos selectivos para ingreso en el Cuerpo General Administrativo de la Administración del Estado, especialidad de Agentes de la Hacienda Pública',
        'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-26950', 'boe'::public.source_kind,
        'Agencia Estatal Boletín Oficial del Estado', '2026-12-23')
on conflict (url) do nothing;

insert into public.exam_body_sources (exam_body_id, source_id)
select b.id, s.id from public.exam_bodies b, public.sources s
 where b.slug = 'agentes-hacienda' and s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-26950'
on conflict do nothing;

insert into public.calls (exam_body_id, year, title, status, vacancies, application_start, application_end,
                          exam_date, source_id, is_published)
select b.id, 2026, 'Convocatoria 2026 (BOE 23/12/2026), acceso libre', 'open', 1065,
       '2026-12-24', '2027-01-25', null, s.id, true
  from public.exam_bodies b, public.sources s
 where b.slug = 'agentes-hacienda' and s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-26950'
   and not exists (select 1 from public.calls c where c.exam_body_id = b.id and c.year = 2026);

-- Temario común (materias comunes del Anexo I): temas ya publicados de Auxiliar y Administrativo del Estado.
--   Org. del Estado 1-4 → age-aux-b1-01..05, 08, 09, 10 · Tema 5 → b1-06, b1-07, b1-12, b2-03, b2-04
--   Tema 6 → b1-16 · Tema 7 → b1-13, b1-14, age-adm-41, 42, 44, 45 (provisión), 46 (los dos), 47
--   Derecho administrativo 1 → age-adm-31 · 2 → age-adm-32 (acto) · 3-5 → age-aux-b1-11 y age-adm-33
create temporary table aeat_common (slug text, ord int) on commit drop;
insert into aeat_common values
  ('age-aux-b1-01-constitucion', 1), ('age-aux-b1-02-tc-reforma-corona', 2),
  ('age-aux-b1-03-cortes-defensor', 3), ('age-aux-b1-04-poder-judicial', 4),
  ('age-aux-b1-05-gobierno', 5), ('age-aux-b1-08-age', 6),
  ('age-aux-b1-09-organizacion-territorial', 7), ('age-aux-b1-10-union-europea', 8),
  ('age-aux-b2-04-administracion-electronica', 9), ('age-aux-b2-03-documento-registro-archivo', 10),
  ('age-aux-b1-06-gobierno-abierto', 11), ('age-aux-b1-07-transparencia', 12),
  ('age-aux-b1-12-proteccion-datos', 13), ('age-aux-b1-16-igualdad', 14),
  ('age-aux-b1-13-funcion-publica', 15), ('age-aux-b1-14-derechos-deberes-funcionarios', 16),
  ('age-adm-41-personal', 17), ('age-adm-42-seleccion', 18), ('age-adm-44-situaciones-administrativas', 19),
  ('age-adm-45-provision-carrera', 20), ('age-adm-46-incompatibilidades', 21),
  ('age-adm-46-regimen-disciplinario', 22), ('age-adm-47-muface', 23),
  ('age-adm-31-fuentes', 24), ('age-adm-32-acto-administrativo', 25),
  ('age-aux-b1-11-procedimiento', 26), ('age-adm-33-procedimiento-revision', 27);

insert into public.exam_body_topics (exam_body_id, topic_id, order_index)
select b.id, t.id, c.ord
  from aeat_common c
  join public.topics t on t.slug = c.slug
  cross join public.exam_bodies b
 where b.slug = 'agentes-hacienda'
on conflict (exam_body_id, topic_id) do update set order_index = excluded.order_index;

insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id
  from aeat_common c
  join public.topics t on t.slug = c.slug
  join public.questions q on q.topic_id = t.id and q.is_test = false
  cross join public.exam_bodies b
 where b.slug = 'agentes-hacienda'
on conflict do nothing;

commit;
