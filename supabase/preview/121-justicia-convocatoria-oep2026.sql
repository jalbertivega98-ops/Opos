-- Justicia OEP 2026: convocatoria de acceso libre de Gestión Procesal, Tramitación Procesal y Auxilio Judicial.
-- Fuente: Orden PJC/1411/2026, de 21 de diciembre (BOE núm. 323, de 30/12/2026, BOE-A-2026-27553).
-- Plazas (base 2.2): Gestión 658 (66 discapacidad), Tramitación 1.010 (101), Auxilio 335 (34).
-- Solicitudes (base 4.7): 20 días hábiles desde el día siguiente a la publicación, es decir, desde el 31/12/2026.
-- El BOE no da el último día: application_end queda vacío (regla de joel: solo datos oficiales).
-- Examen (bases 5.1 y 7.2): dentro de los cinco meses siguientes; fecha y lugar con la lista provisional.
-- Solo INSERT/UPDATE (ningún borrado). Idempotente.

begin;

insert into public.sources (title, url, kind, publisher, published_on)
values ('Orden PJC/1411/2026, de 21 de diciembre, por la que se convoca proceso selectivo para ingreso, por el sistema general de acceso libre, a los Cuerpos de Gestión Procesal y Administrativa, Tramitación Procesal y Administrativa y Auxilio Judicial de la Administración de Justicia',
        'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27553', 'boe'::public.source_kind,
        'Agencia Estatal Boletín Oficial del Estado', '2026-12-30')
on conflict (url) do nothing;

create temporary table jus2026 (slug text, title text, vacancies int) on commit drop;
insert into jus2026 values
  ('gestion-procesal', 'Convocatoria 2026 (BOE 30/12/2026), acceso libre: 658 plazas', 658),
  ('tramitacion-procesal', 'Convocatoria 2026 (BOE 30/12/2026), acceso libre: 1.010 plazas', 1010),
  ('auxilio-judicial', 'Convocatoria 2026 (BOE 30/12/2026), acceso libre: 335 plazas', 335);

insert into public.exam_body_sources (exam_body_id, source_id)
select b.id, s.id
  from jus2026 j
  join public.exam_bodies b on b.slug = j.slug
  join public.sources s on s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27553'
on conflict do nothing;

-- Si ya había una convocatoria 2026 «prevista» sin fuente, se completa con los datos oficiales.
update public.calls c
   set title = j.title, status = 'open', vacancies = j.vacancies, application_start = '2026-12-31',
       application_end = null, exam_date = null, source_id = s.id, is_published = true, updated_at = now()
  from jus2026 j, public.exam_bodies b, public.sources s
 where b.slug = j.slug and c.exam_body_id = b.id and c.year = 2026
   and c.source_id is null and c.status in ('expected', 'announced')
   and s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27553';

-- Si no, se crea (sin tocar las convocatorias anteriores, que guardan el examen del 3/10/2026).
insert into public.calls (exam_body_id, year, title, status, vacancies, application_start, application_end,
                          exam_date, source_id, is_published)
select b.id, 2026, j.title, 'open', j.vacancies, '2026-12-31', null, null, s.id, true
  from jus2026 j
  join public.exam_bodies b on b.slug = j.slug
  join public.sources s on s.url = 'https://www.boe.es/diario_boe/txt.php?id=BOE-A-2026-27553'
 where not exists (select 1 from public.calls c where c.exam_body_id = b.id and c.source_id = s.id);

commit;
