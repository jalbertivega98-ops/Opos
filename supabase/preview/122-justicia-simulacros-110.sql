-- Justicia OEP 2026 (Orden PJC/1411/2026, BOE 30/12/2026): el primer ejercicio (test de 100 preguntas)
-- de Auxilio Judicial y de Tramitación Procesal pasa de 100 a 110 minutos (anexos IV y V).
-- Los simulacros de ese test se ponen a 110 minutos. Los de casos prácticos y ofimática no cambian
-- (60, 30 y 40 minutos, igual que en las bases nuevas). joel lo aprobó el 31/12/2026.
-- Solo UPDATE. Idempotente.

update public.products p
   set config = jsonb_set(p.config, '{minutes}', '110'::jsonb),
       description = replace(p.description, '100 preguntas, 100 minutos', '100 preguntas, 110 minutos'),
       description_ca = replace(p.description_ca, '100 preguntes, 100 minuts', '100 preguntes, 110 minuts'),
       updated_at = now()
  from public.exam_bodies b
 where p.exam_body_id = b.id
   and b.slug in ('auxilio-judicial', 'tramitacion-procesal')
   and p.type = 'mock_exam'
   and p.config->>'minutes' = '100'
   and p.config->>'max_mark' = '60';
