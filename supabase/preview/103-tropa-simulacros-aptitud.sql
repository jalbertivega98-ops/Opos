-- Tropa y Marinería (18/12/2026, ADR-097): más simulacros para que el Premium compense.
-- 7 simulacros por aptitud (15 ejercicios en 7 minutos, el bloque de cada aptitud del formato
-- orientativo de las academias) y un simulacro exprés de 35 ejercicios (5 de cada aptitud) en
-- 17 minutos. Todos sin penalización ni nota mínima, de 0 a 10, ORIENTATIVOS y solo con Premium
-- (el primer simulacro de la oposición sigue siendo gratis). Requiere 102-. Idempotente.
-- Los slugs ordenan la oferta (va por slug): completo, corto y las 7 partes en el orden de las bases.
begin;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select v.slug, 'mock_exam', 'published', v.title, v.title_ca, v.descr, v.descr_ca,
       b.id, false, true, v.config::jsonb, now()
  from public.exam_bodies b,
       (values
        ('tropa-simulacro-corto-35', 'Tropa y Marinería · Simulacro exprés (35 ejercicios)',
         'Tropa i Marineria · Simulacre exprés (35 exercicis)',
         '5 ejercicios de cada una de las 7 aptitudes en 17 minutos, sin penalización. Para un repaso diario cuando no tienes tiempo para el simulacro completo. Formato orientativo.',
         '5 exercicis de cadascuna de les 7 aptituds en 17 minuts, sense penalització. Per a un repàs diari quan no tens temps per al simulacre complet. Format orientatiu.',
         '{"kind":"psycho","questions":35,"minutes":17,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"analogies":2,"synonyms":1,"antonyms":1,"spelling":1,"numeric":2,"percentages":2,"equations":1,"spatial":5,"mechanical":5,"attention":5,"memory":5,"series":2,"letters":2,"matrices":1}}'),
        ('tropa-simulacro-parte-1-verbal', 'Tropa y Marinería · Simulacro de aptitud verbal',
         'Tropa i Marineria · Simulacre d''aptitud verbal',
         'El bloque verbal de la prueba: 15 ejercicios (analogías, sinónimos, antónimos y ortografía) en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc verbal de la prova: 15 exercicis (analogies, sinònims, antònims i ortografia) en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"analogies":4,"synonyms":4,"antonyms":4,"spelling":3}}'),
        ('tropa-simulacro-parte-2-numerica', 'Tropa y Marinería · Simulacro de aptitud numérica',
         'Tropa i Marineria · Simulacre d''aptitud numèrica',
         'El bloque numérico: 15 ejercicios (cálculo, porcentajes y ecuaciones) en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc numèric: 15 exercicis (càlcul, percentatges i equacions) en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"numeric":7,"percentages":4,"equations":4}}'),
        ('tropa-simulacro-parte-3-espacial', 'Tropa y Marinería · Simulacro de aptitud espacial',
         'Tropa i Marineria · Simulacre d''aptitud espacial',
         'El bloque espacial: 15 ejercicios de figuras y giros en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc espacial: 15 exercicis de figures i girs en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"spatial":15}}'),
        ('tropa-simulacro-parte-4-mecanica', 'Tropa y Marinería · Simulacro de aptitud mecánica',
         'Tropa i Marineria · Simulacre d''aptitud mecànica',
         'El bloque mecánico: 15 ejercicios de engranajes, poleas, palancas, planos inclinados y transmisiones en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc mecànic: 15 exercicis d''engranatges, politges, palanques, plans inclinats i transmissions en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"mechanical":15}}'),
        ('tropa-simulacro-parte-5-perceptiva', 'Tropa y Marinería · Simulacro de aptitud perceptiva',
         'Tropa i Marineria · Simulacre d''aptitud perceptiva',
         'El bloque perceptivo: 15 ejercicios de atención y percepción en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc perceptiu: 15 exercicis d''atenció i percepció en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"attention":15}}'),
        ('tropa-simulacro-parte-6-memoria', 'Tropa y Marinería · Simulacro de memoria',
         'Tropa i Marineria · Simulacre de memòria',
         'El bloque de memoria: 15 cuadrículas para memorizar y responder en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc de memòria: 15 quadrícules per memoritzar i respondre en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"memory":15}}'),
        ('tropa-simulacro-parte-7-abstracto', 'Tropa y Marinería · Simulacro de razonamiento abstracto',
         'Tropa i Marineria · Simulacre de raonament abstracte',
         'El bloque de razonamiento abstracto: 15 ejercicios (series de números, series de letras y matrices) en 7 minutos, sin penalización. Formato orientativo.',
         'El bloc de raonament abstracte: 15 exercicis (sèries de nombres, sèries de lletres i matrius) en 7 minuts, sense penalització. Format orientatiu.',
         '{"kind":"psycho","questions":15,"minutes":7,"penalty":0,"pass_mark":0,"max_mark":10,"locale":"es","orientative":true,"item_types":{"series":5,"letters":5,"matrices":5}}')
       ) v(slug, title, title_ca, descr, descr_ca, config)
 where b.slug = 'tropa-marineria'
on conflict (slug) do update set config = excluded.config, title = excluded.title,
                                 title_ca = excluded.title_ca, description = excluded.description,
                                 description_ca = excluded.description_ca;

update public.products
   set description = 'Todo lo de Tropa y Marinería: simulacros ilimitados de la prueba de aptitudes (completo de 105, exprés de 35 y uno por cada una de las 7 aptitudes), psicotécnicos ilimitados de los 17 tipos (también mecánica y memoria), repaso de errores y plan semanal. Cancela cuando quieras.',
       description_ca = 'Tot el de Tropa i Marineria: simulacres il·limitats de la prova d''aptituds (complet de 105, exprés de 35 i un per cadascuna de les 7 aptituds), psicotècnics il·limitats dels 17 tipus (també mecànica i memòria), repàs d''errors i pla setmanal. Cancel·la quan vulguis.'
 where slug = 'tropa-premium';

commit;
