-- Simulacro completo de Auxiliar del Estado: 110 minutos, como el ejercicio único de la convocatoria 2026
-- (BOE-A-2026-24839, Anexo I; en 2025 eran 90). joel lo aprobó el 02/12/2026. Solo cambia el tiempo,
-- el título y la descripción; preguntas y reparto siguen igual. Idempotente.
begin;

update public.products
   set config = jsonb_set(config, '{minutes}', '110'::jsonb),
       title = replace(title, '(90 min)', '(110 min)'),
       title_ca = replace(title_ca, '(90 min)', '(110 min)'),
       description = replace(description, 'todo en 90 minutos', 'todo en 110 minutos, como en la convocatoria 2026'),
       description_ca = replace(description_ca, 'tot en 90 minuts', 'tot en 110 minuts, com a la convocatòria 2026')
 where slug = 'age-aux-simulacro-completo-2026'
   and (config->>'minutes')::int = 90;

commit;
