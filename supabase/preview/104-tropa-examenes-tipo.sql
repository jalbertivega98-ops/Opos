-- Tropa y Marinería (18/12/2026, ADR-098): 20 exámenes tipo fijos de la prueba de aptitudes.
-- joel: «deberías de preparar 15 o 20 de estos». Mismo formato que el simulacro completo (105
-- ejercicios, 7 aptitudes × 15, 49 min, sin penalización ni mínimo, ORIENTATIVO), pero con
-- config.fixed_seed: cada examen tiene siempre las mismas preguntas, para repetirlo y comparar.
-- config.set agrupa los 20 en una sola línea de la oferta. Solo Premium (el primer simulacro de la
-- oposición sigue siendo gratis). Requiere 102-. Idempotente.
begin;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'tropa-simulacro-examen-' || lpad(n::text, 2, '0'), 'mock_exam', 'published',
       'Tropa y Marinería · Examen tipo nº ' || n,
       'Tropa i Marineria · Examen tipus núm. ' || n,
       'Examen tipo fijo nº ' || n || ' de la prueba de aptitudes: 105 ejercicios (15 de cada aptitud) en 49 minutos, sin penalización. Siempre tiene las mismas preguntas, así puedes repetirlo y ver cómo mejoras. Formato orientativo.',
       'Examen tipus fix núm. ' || n || ' de la prova d''aptituds: 105 exercicis (15 de cada aptitud) en 49 minuts, sense penalització. Sempre té les mateixes preguntes, així pots repetir-lo i veure com millores. Format orientatiu.',
       b.id, false, true,
       jsonb_build_object('fixed_seed', 2027000 + n * 7919, 'set', 'tropa-examenes-tipo')
         || '{"kind":"psycho","questions":105,"minutes":49,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"analogies":4,"synonyms":4,"antonyms":4,"spelling":3,"numeric":7,"percentages":4,"equations":4,"spatial":15,"mechanical":15,"attention":15,"memory":15,"series":5,"letters":5,"matrices":5}}'::jsonb,
       now()
  from public.exam_bodies b, generate_series(1, 20) n
 where b.slug = 'tropa-marineria'
on conflict (slug) do update set config = excluded.config, title = excluded.title,
                                 title_ca = excluded.title_ca, description = excluded.description,
                                 description_ca = excluded.description_ca;

update public.products
   set description = 'Todo lo de Tropa y Marinería: 20 exámenes tipo fijos de la prueba de aptitudes, simulacros ilimitados (completo de 105, corto de 35 y uno por cada una de las 7 aptitudes), psicotécnicos ilimitados de los 17 tipos (también mecánica y memoria), repaso de errores y plan semanal. Cancela cuando quieras.',
       description_ca = 'Tot el de Tropa i Marineria: 20 exàmens tipus fixos de la prova d''aptituds, simulacres il·limitats (complet de 105, curt de 35 i un per cadascuna de les 7 aptituds), psicotècnics il·limitats dels 17 tipus (també mecànica i memòria), repàs d''errors i pla setmanal. Cancel·la quan vulguis.'
 where slug = 'tropa-premium';

commit;
