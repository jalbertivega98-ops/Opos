-- Bombers de la Generalitat 81/26: llista definitiva i data oficial de la 1a prova.
-- Font: Resolució ISP/4751/2026, de 16 de desembre (DOGC núm. 9820, de 22.12.2026).
-- Punt 5: prova de coneixements el 30 de gener de 2027, a les 9.30 h, al campus de la UAB (Bellaterra).
-- Només INSERT/UPDATE (cap esborrat). Idempotent.

insert into public.sources (title, url, kind, publisher, published_on)
values ('Resolució ISP/4751/2026, de 16 de desembre, llista definitiva de persones admeses i excloses i convocatòria a la primera prova (convocatòria 81/26, bomber/a de primera)',
        'https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1062219', 'diario_autonomico'::public.source_kind,
        'Diari Oficial de la Generalitat de Catalunya', '2026-12-22')
on conflict (url) do nothing;

insert into public.exam_body_sources (exam_body_id, source_id)
select b.id, s.id from public.exam_bodies b, public.sources s
 where b.slug = 'bombers-generalitat' and s.url = 'https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1062219'
on conflict do nothing;

-- Si ja hi ha la convocatòria 2026, només s'hi posa la data oficial i la font.
update public.calls c
   set exam_date = '2027-01-30', source_id = s.id, is_published = true,
       status = 'in_progress', updated_at = now()
  from public.exam_bodies b, public.sources s
 where c.exam_body_id = b.id and b.slug = 'bombers-generalitat' and c.year = 2026
   and s.url = 'https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1062219';

-- Si no n'hi ha cap, es crea amb les dades oficials de les bases (DOGC 9751) i de la ISP/4751/2026.
insert into public.calls (exam_body_id, year, title, status, vacancies, application_start, application_end,
                          exam_date, source_id, is_published)
select b.id, 2026, 'Convocatòria 81/26 (300 places)', 'in_progress', 300,
       '2026-09-16', '2026-09-29', '2027-01-30', s.id, true
  from public.exam_bodies b, public.sources s
 where b.slug = 'bombers-generalitat' and s.url = 'https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1062219'
   and not exists (select 1 from public.calls c where c.exam_body_id = b.id and c.year = 2026);
