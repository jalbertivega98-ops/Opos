-- Correos · Personal laboral: ampliación del banco (28/12/2026).
-- Pasa de 240 a 600 preguntas (+30 por cada uno de los 12 temas) y de 2 a 5 simulacros
-- de temario con el formato de la última convocatoria (100 preguntas, 110 min, sin penalización).
-- Cada simulacro usa config.bank_slice para no repetir preguntas entre sí.
-- Idempotente. Las preguntas nuevas entran en borrador y se publican si hay titular.
begin;

-- Reparte el banco por content_hash cuando el simulacro declara bank_slice.
create or replace function public.mock_config(p_config jsonb)
returns jsonb
language sql immutable set search_path = '' as $$
  select jsonb_build_object(
    'kind', case when p_config->>'kind' = 'psycho' then 'psycho'
                 when public.mock_parts(p_config) is not null then 'sections'
                 else 'questions' end,
    'questions', least(greatest(coalesce(
                   (select sum((e->>'questions')::int)::int
                      from jsonb_array_elements(public.mock_parts(p_config)) e),
                   (select sum((e->>'questions')::int)::int
                      from jsonb_array_elements(public.mock_quotas(p_config)) e),
                   (p_config->>'questions')::int, 30), 1), 120),
    'minutes', least(greatest(coalesce((p_config->>'minutes')::int, 35), 1), 300),
    'penalty', least(greatest(coalesce((p_config->>'penalty')::numeric, 0.25), 0), 1),
    'pass_mark', coalesce((p_config->>'pass_mark')::numeric, 4),
    'max_mark', coalesce((p_config->>'max_mark')::numeric, 10),
    'topic_prefix', coalesce(p_config->>'topic_prefix', ''),
    'locale', p_config->>'locale')
  || case when public.mock_parts(p_config) is not null
          then jsonb_build_object('parts', public.mock_parts(p_config),
                                  'cutoffs', coalesce(p_config->'cutoffs', '{}'::jsonb))
          else '{}'::jsonb end
  || case when public.mock_quotas(p_config) is not null
          then jsonb_build_object('quotas', public.mock_quotas(p_config))
          else '{}'::jsonb end
  || case when jsonb_typeof(p_config->'bank_slice') = 'object'
           and coalesce((p_config->'bank_slice'->>'of')::int, 0) between 2 and 20
           and coalesce((p_config->'bank_slice'->>'index')::int, -1)
               between 0 and (p_config->'bank_slice'->>'of')::int - 1
          then jsonb_build_object('bank_slice', jsonb_build_object(
                 'index', (p_config->'bank_slice'->>'index')::int,
                 'of', (p_config->'bank_slice'->>'of')::int))
          else '{}'::jsonb end
$$;

create or replace function public.mock_pool(p_product uuid)
returns table (question_id uuid, topic_slug text)
language sql stable security definer set search_path = '' as $$
  with cfg as materialized (
    select p.is_test, public.mock_config(p.config) as c
      from public.products p
     where p.id = p_product and p.type = 'mock_exam'
  ),
  k as materialized (
    select is_test, c->>'topic_prefix' as prefix, c->>'locale' as loc, c->'bank_slice' as slice
      from cfg
  )
  select q.id, t.slug
    from k
    join public.topics t on k.prefix <> '' and t.slug like k.prefix || '%'
    join public.questions q on q.topic_id = t.id
   where q.status = 'published' and q.is_test = k.is_test
     and (k.loc is null or q.locale::text = k.loc)
     and (
       k.slice is null
       or mod(
            (('x' || substr(q.content_hash, 1, 8))::bit(32)::bigint),
            (k.slice->>'of')::bigint
          ) = (k.slice->>'index')::bigint
     )
$$;
revoke execute on function public.mock_pool(uuid) from public, anon, authenticated;
grant execute on function public.mock_pool(uuid) to service_role;

-- Lote correos-01-marco-normativo-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-01-marco-normativo', 'Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-01-marco-normativo' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 1 del programa oficial menciona expresamente:', 'El Anexo III del primer desarrollo de 14/10/2022 incluye esos contenidos en el tema 1.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 1 (ampliación)', 'Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos.', null, 'b7c16c032ba84bf93b1504e4a1ed0dfac26188c502ea708df6bda3d887154181', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b7c16c032ba84bf93b1504e4a1ed0dfac26188c502ea708df6bda3d887154181')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el Código de Circulación.', false), ('B', 'Organismos reguladores nacionales e internacionales y organizaciones postales internacionales vinculadas con Correos.', true), ('C', 'Únicamente técnicas de soldadura.', false), ('D', 'Solo el Reglamento de explosivos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-01-marco-normativo-l43-amp-v1 (29 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-01-marco-normativo', 'Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-01-marco-normativo' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el artículo 3.14 de la Ley 43/2010, el usuario es:', 'La definición incluye a remitente y destinatario y remite a los derechos del título II.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.14 Ley 43/2010', '«Usuario»: la persona natural o jurídica o ente sin personalidad beneficiaria de la prestación de un servicio postal como remitente o como destinatario y titular de los derechos a que se refiere el Título II de esta ley.', null, '9b9d0d345c74b25dc20d4b97028b72c50915774dd292c114f374dee6f2030c02', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9b9d0d345c74b25dc20d4b97028b72c50915774dd292c114f374dee6f2030c02')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el empleado de Correos que reparte.', false), ('B', 'La persona natural o jurídica o ente sin personalidad beneficiaria de un servicio postal como remitente o destinatario.', true), ('C', 'Únicamente el operador designado.', false), ('D', 'Cualquier transportista de mercancías peligrosas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La autorización administrativa, según el artículo 3.10, es aquella que:', 'El art. 3.10 define la autorización administrativa en el ámbito postal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.10 Ley 43/2010', '«Autorización administrativa»: aquella que permite la prestación de servicios postales de acuerdo con lo previsto en esta ley.', null, '764ca2965f2b9f3d4c8c605b1a4cb288d59ca54b2e100fcfcbd9db989167d02b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '764ca2965f2b9f3d4c8c605b1a4cb288d59ca54b2e100fcfcbd9db989167d02b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sustituye al DNI del destinatario.', false), ('B', 'Permite la prestación de servicios postales de acuerdo con lo previsto en la ley.', true), ('C', 'Autoriza a abrir cualquier envío.', false), ('D', 'Exime del secreto postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los requisitos esenciales del artículo 3.11 son:', 'Sirven de fundamento para las condiciones de prestación de los servicios postales.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.11 Ley 43/2010', '«Requisitos esenciales»: son motivos de interés general y de carácter no económico recogidos en el apartado 2 del artículo 40 que sirven como fundamento para la determinación de las condiciones de prestación de los servicios postales.', null, '45cd9fd1521ed6a337d4ed28a8e426b9e5110b2315808ada4ec0a7d40cd795c8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '45cd9fd1521ed6a337d4ed28a8e426b9e5110b2315808ada4ec0a7d40cd795c8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo tarifas comerciales.', false), ('B', 'Motivos de interés general y de carácter no económico recogidos en el artículo 40.2.', true), ('C', 'Únicamente el peso máximo de los paquetes.', false), ('D', 'Las normas internas de cada oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los servicios prestados según tarifa por unidad son aquellos cuyo precio:', 'El art. 3.17 se refiere a envíos individuales según condiciones generales.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.17 Ley 43/2010', '«Servicios prestados según tarifa por unidad»: servicios postales cuyo precio figure en las condiciones generales del operador designado o de los operadores que actúen en el ámbito del servicio postal universal aplicables a los envíos postales individuales.', null, '80d54d0ed3a144e39ea6c3c71b3996f06bfaf23ece4c3b9eba158292495aedfe', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '80d54d0ed3a144e39ea6c3c71b3996f06bfaf23ece4c3b9eba158292495aedfe')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se pacta siempre en secreto.', false), ('B', 'Figura en las condiciones generales aplicables a los envíos postales individuales.', true), ('C', 'Lo fija el destinatario al recoger el envío.', false), ('D', 'Solo existe para envíos internacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El remitente, según el artículo 3.18, es:', 'La definición identifica el origen del envío.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.18 Ley 43/2010', '«Remitente»: la persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales.', null, '71bd5d5ebea077b7a4ff724862e585c7a349d464a5d4b6b8f86e8d63e07b0e71', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '71bd5d5ebea077b7a4ff724862e585c7a349d464a5d4b6b8f86e8d63e07b0e71')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Quien recibe el envío en destino.', false), ('B', 'La persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales.', true), ('C', 'El cartero de la sección.', false), ('D', 'La Comisión Nacional del Sector Postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Hay régimen de autoprestación cuando los servicios postales:', 'El art. 4 exige, si interviene un tercero, que cubra todo el proceso postal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 4 párrafo 2 Ley 43/2010', 'Se entiende que existe régimen de autoprestación cuando la prestación de los servicios postales se efectúe directamente por el propio remitente de los envíos, o bien cuando se realice valiéndose de un tercero que actúe, en exclusiva, para el mismo.', null, 'a4967d08b61eabc2d66b895cab32a6f8915e5dfcf1b44ba4717488c7923beb83', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a4967d08b61eabc2d66b895cab32a6f8915e5dfcf1b44ba4717488c7923beb83')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los presta cualquier operador con autorización.', false), ('B', 'Los efectúa directamente el propio remitente o un tercero que actúa en exclusiva para él.', true), ('C', 'Se limitan a telegramas.', false), ('D', 'Solo cubren Ceuta y Melilla.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las dimensiones mínimas y máximas de los envíos postales son las establecidas:', 'La ley remite a las normas de la UPU.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 párrafo 3 Ley 43/2010', 'Las dimensiones mínimas y máximas de los envíos postales considerados serán las establecidas en las disposiciones pertinentes adoptadas por la Unión Postal Universal.', null, '0ea91e2d06fec3446ec5cf7de365d50fca160b0db7cfba5f0e616af2cef91aef', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0ea91e2d06fec3446ec5cf7de365d50fca160b0db7cfba5f0e616af2cef91aef')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por cada ayuntamiento.', false), ('B', 'En las disposiciones pertinentes adoptadas por la Unión Postal Universal.', true), ('C', 'Por el destinatario en el aviso de llegada.', false), ('D', 'Solo en el convenio colectivo de Correos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El alcance del servicio postal universal debe responder, entre otros, a los principios de:', 'El art. 8 enumera esos principios y la adecuación a las necesidades de los usuarios.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 párrafo 2 Ley 43/2010', 'deberán responder a los principios de cohesión social y territorial, no discriminación por razón de cualquier circunstancia o condición personal, social o geográfica, continuidad, eficacia y eficiencia en el servicio', null, '3338d6a2087341e80e813ae37bf7f3ce083829cdf35be068fa570d86b51aa423', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3338d6a2087341e80e813ae37bf7f3ce083829cdf35be068fa570d86b51aa423')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Monopolio y secreto comercial.', false), ('B', 'Cohesión social y territorial, no discriminación, continuidad, eficacia y eficiencia.', true), ('C', 'Solo rentabilidad de las oficinas urbanas.', false), ('D', 'Exclusión de las zonas rurales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para el adecuado cumplimiento de las obligaciones de servicio público, el Estado:', 'El art. 8 vincula la garantía estatal a la designación y a las obligaciones de servicio público.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 párrafo 3 Ley 43/2010', 'el Estado garantizará, mediante la designación de un operador y el establecimiento de medios y garantías suficientes, el adecuado cumplimiento de las obligaciones de servicio público del servicio postal universal.', null, 'd5804b9366ec4c03d4e3fd38b7d51898cb3534483842590f87913f8fc5267e4e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd5804b9366ec4c03d4e3fd38b7d51898cb3534483842590f87913f8fc5267e4e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Deja el servicio sin operador designado.', false), ('B', 'Designa un operador y establece medios y garantías suficientes.', true), ('C', 'Privatiza de forma obligatoria todas las oficinas.', false), ('D', 'Crea un impuesto municipal por cada carta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Plan de Prestación del Servicio Postal Universal lo aprueba:', 'El art. 22.3 atribuye la aprobación del Plan al Gobierno, con informe de la CNSP y del Consejo Superior Postal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.3 Ley 43/2010', 'la prestación del servicio postal universal se realizará de conformidad con las previsiones legalmente establecidas y las que se contengan en el Plan de Prestación del Servicio Postal Universal aprobado por el Gobierno', null, '960c8a4cd944302fb96195510ef9eb5937b2a606cdabf512bab643630e18d547', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '960c8a4cd944302fb96195510ef9eb5937b2a606cdabf512bab643630e18d547')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cada oficina de Correos.', false), ('B', 'El Gobierno.', true), ('C', 'El destinatario del envío.', false), ('D', 'La Unión Postal Universal en exclusiva.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El contrato regulador del servicio postal universal tiene naturaleza de:', 'Así lo califica el art. 22.3.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.3 contrato Ley 43/2010', 'Dicho contrato tendrá naturaleza de contrato administrativo especial.', null, '16940461c926e5b96c352cf07aa7509db419b478ab6ec854c24860cda908990d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '16940461c926e5b96c352cf07aa7509db419b478ab6ec854c24860cda908990d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Contrato laboral del cartero.', false), ('B', 'Contrato administrativo especial.', true), ('C', 'Contrato de seguro privado.', false), ('D', 'Arrendamiento de local.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras el plazo de 15 años de la disposición adicional primera, se podrá designar:', 'El art. 22.2 prevé una o varias empresas y cobertura de todo el territorio.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.2 Ley 43/2010', 'Transcurrido el plazo de 15 años a que se refiere la Disposición adicional primera de esta ley se podrá designar a una o varias empresas como proveedores del servicio universal de modo que quede cubierto la totalidad del territorio nacional.', null, '13e9dfb3eb2e58824d2a35c50c335922496043324db187c91c10323a517bf3a9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '13e9dfb3eb2e58824d2a35c50c335922496043324db187c91c10323a517bf3a9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a un operador extranjero sin establecimiento en España.', false), ('B', 'A una o varias empresas como proveedores del servicio universal para cubrir todo el territorio.', true), ('C', 'Únicamente a los ayuntamientos.', false), ('D', 'A ningún operador, porque el servicio desaparece.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Gobierno puede imponer al operador designado otras obligaciones de servicio público cuando lo exijan, entre otras, razones de:', 'El art. 22.5 enumera esas razones y exige compensación.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.5 Ley 43/2010', 'El Gobierno podrá imponer al operador designado para prestar el servicio postal universal otras obligaciones de servicio público, cuando así lo exijan razones de interés general o de cohesión social o territorial', null, 'e032c7bd01e81ec3630d03355649cf4cf79b868e9cf977207147faaf443cfdcb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e032c7bd01e81ec3630d03355649cf4cf79b868e9cf977207147faaf443cfdcb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Conveniencia comercial de un competidor.', false), ('B', 'Interés general o de cohesión social o territorial, o para salvaguardar procesos electorales.', true), ('C', 'Publicidad de una marca privada.', false), ('D', 'Cierre de oficinas rentables.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe llevar una contabilidad analítica que permita:', 'El art. 26.1 exige contabilidad analítica y cuentas separadas.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 26.1 Ley 43/2010', 'El operador designado deberá llevar una contabilidad analítica, que permita conocer el coste de la prestación de los diferentes servicios.', null, 'e0a476279ce3840b10677e75f2cd3e1ad56019dbdcd97b0e88d93895f265a081', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e0a476279ce3840b10677e75f2cd3e1ad56019dbdcd97b0e88d93895f265a081')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ocultar el coste de cada servicio.', false), ('B', 'Conocer el coste de la prestación de los diferentes servicios.', true), ('C', 'Fijar el precio del sello sin control.', false), ('D', 'Eliminar las cuentas separadas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe comunicar a la Comisión Nacional del Sector Postal los nuevos precios de servicios con obligaciones de servicio público con al menos:', 'El art. 34.2 fija tres meses y exige memoria justificativa.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.2 Ley 43/2010', 'deberá comunicar a la Comisión Nacional del Sector Postal tanto el establecimiento de nuevos precios como la modificación de los precios ya vigentes de los servicios prestados con obligaciones de servicio público con, al menos, tres meses de antelación', null, '4e659b7f961ef90e32029620ad5bf933f43205e1465a2b7b4ed2b6129d78c1e8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4e659b7f961ef90e32029620ad5bf933f43205e1465a2b7b4ed2b6129d78c1e8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un día de antelación.', false), ('B', 'Tres meses de antelación a la fecha prevista para su aplicación.', true), ('C', 'Diez años de antelación.', false), ('D', 'Ninguna antelación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para servicios con obligaciones de servicio público, se pueden establecer precios máximos y mínimos para:', 'El art. 34.4 remite a los principios del apartado 1 y permite precios uniformes.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.4 Ley 43/2010', 'podrá establecer precios máximos y mínimos, con el fin de garantizar el cumplimiento de los principios indicados en el apartado 1 del presente artículo.', null, '1bd9956cfd18124a57b0d3f3d8269e4a1a48e56e10e3428c8d7591fa6eae6f6f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1bd9956cfd18124a57b0d3f3d8269e4a1a48e56e10e3428c8d7591fa6eae6f6f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Impedir la asequibilidad.', false), ('B', 'Garantizar el cumplimiento de los principios de precios asequibles, transparentes y no discriminatorios.', true), ('C', 'Eliminar el servicio universal.', false), ('D', 'Obligar a usar solo mensajería privada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el operador designado aplica descuentos a envíos masivos, debe:', 'El art. 35.1 extiende los mismos descuentos a particulares, pymes y entidades en condiciones similares.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 35.1 Ley 43/2010', 'deberá respetar los principios de transparencia y no discriminación, tanto en lo que se refiere a los precios como a las condiciones asociadas.', null, 'f14db9726f80515bf476bb4c8c11f4ceaf1a0f160908a6b7bed8e5c864a5b159', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f14db9726f80515bf476bb4c8c11f4ceaf1a0f160908a6b7bed8e5c864a5b159')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Reservarlos a un único cliente sin publicidad.', false), ('B', 'Respetar transparencia y no discriminación y ofrecerlos a otros usuarios en condiciones similares.', true), ('C', 'Prohibirlos a las pymes.', false), ('D', 'Aplicarlos solo fuera de España.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además de los servicios del servicio postal universal, la ley distingue:', 'El art. 37.2 clasifica los servicios en incluidos y no incluidos en el servicio universal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 37.2.b Ley 43/2010', 'b) Servicios no incluidos en el ámbito del servicio postal universal.', null, '9a60b4e96a78b1f82b918f26b268c09e99387320e33df206323fdbe0d3330552', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9a60b4e96a78b1f82b918f26b268c09e99387320e33df206323fdbe0d3330552')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo servicios militares.', false), ('B', 'Servicios no incluidos en el ámbito del servicio postal universal.', true), ('C', 'Únicamente el telégrafo.', false), ('D', 'Servicios sin destinatario obligatorio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para prestar servicios postales hay que cumplir las condiciones de la ley:', 'El art. 38.1 extiende las condiciones a quienes actúan por cuenta de otro operador.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 38.1 Ley 43/2010', 'Para la prestación de servicios postales se requerirá el cumplimiento de las condiciones establecidas en esta ley, incluso para aquellos operadores que actúen en nombre, representación o por cuenta de otro u otros operadores postales.', null, '019f125dded07a34f51627e3e760e1acd742252e9c5c827bb9edac402a4da1fb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '019f125dded07a34f51627e3e760e1acd742252e9c5c827bb9edac402a4da1fb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo si el operador es extranjero.', false), ('B', 'Incluso si se actúa en nombre, representación o por cuenta de otro operador.', true), ('C', 'Únicamente en envíos certificados.', false), ('D', 'Nunca si hay contrato privado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador debe disponer, al menos, de:', 'El art. 38.2 exige establecimiento permanente y comunicación al Registro.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 38.2 Ley 43/2010', 'En todo caso el operador deberá disponer de, al menos, un establecimiento permanente en territorio español', null, 'bf713c76adaacba98142d10d52746e9506846feb0147635afbb7d6ed49069044', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bf713c76adaacba98142d10d52746e9506846feb0147635afbb7d6ed49069044')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una flota aérea propia.', false), ('B', 'Un establecimiento permanente en territorio español.', true), ('C', 'Cien oficinas en cada provincia.', false), ('D', 'Un banco propio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Registro General de Empresas Prestadoras de Servicios Postales:', 'El art. 39.1 fija dependencia y publicidad del Registro.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 39.1 Ley 43/2010', 'el Registro General de Empresas Prestadoras de Servicios Postales, que dependerá de la Comisión Nacional del Sector Postal y tendrá carácter público.', null, '1512a9f389f7a3fe16023cc1a89746871c606eb024d295f89da5efb93647d000', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1512a9f389f7a3fe16023cc1a89746871c606eb024d295f89da5efb93647d000')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es secreto y depende de cada oficina.', false), ('B', 'Depende de la Comisión Nacional del Sector Postal y tiene carácter público.', true), ('C', 'Solo inscribe a Correos Express.', false), ('D', 'Lo gestiona cada comunidad autónoma en exclusiva.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Quienes pretendan prestar servicios postales no incluidos en el servicio postal universal deben presentar previamente:', 'El art. 40.1 exige declaración responsable previa.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 40.1 Ley 43/2010', 'Quienes pretendan prestar servicios postales no incluidos en el ámbito del servicio postal universal deberán presentar previamente a la Comisión Nacional del Sector Postal una declaración responsable', null, '73082db304c21a22734878bcf5b6a84825e8eeef27fc422b1567a1ad8889afd7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '73082db304c21a22734878bcf5b6a84825e8eeef27fc422b1567a1ad8889afd7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una licencia municipal de obras.', false), ('B', 'Una declaración responsable ante la Comisión Nacional del Sector Postal.', true), ('C', 'Un examen de oposición.', false), ('D', 'Un aval bancario del destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los requisitos esenciales figura el respeto a:', 'El art. 40.2 cita el art. 18.3 CE y la protección de datos y privacidad.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 40.2 Ley 43/2010', 'el respeto, conforme al artículo 18.3 de la Constitución Española, al derecho a la inviolabilidad de la correspondencia, la obligación de protección de los datos y de la privacidad', null, '833e0fed7cdbbd9264468a56dc66bc656ff244844ec9e987f440aeff18a6493d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '833e0fed7cdbbd9264468a56dc66bc656ff244844ec9e987f440aeff18a6493d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La publicidad comercial de un operador.', false), ('B', 'La inviolabilidad de la correspondencia y la protección de datos y de la privacidad.', true), ('C', 'El uso exclusivo de un único embalaje.', false), ('D', 'La prohibición de oficinas rurales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las autoridades nacionales de reglamentación ejercen sus funciones:', 'El art. 3.16 exige independencia respecto de los operadores.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.16 independencia Ley 43/2010', 'Estas autoridades ejercerán sus funciones con plena independencia orgánica y funcional de los operadores postales y del operador designado.', null, 'ef463ce825a47267d3283eb9eb890d2b27acd26e14c038dcb8694926d9f2b770', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ef463ce825a47267d3283eb9eb890d2b27acd26e14c038dcb8694926d9f2b770')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Bajo dependencia orgánica del operador designado.', false), ('B', 'Con plena independencia orgánica y funcional de los operadores postales y del operador designado.', true), ('C', 'Solo cuando lo autorice el destinatario.', false), ('D', 'Únicamente en periodo electoral.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Queda excluido de la definición de operador postal:', 'El art. 3.8 excluye ese supuesto de autoprestación.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.8 exclusión Ley 43/2010', 'El tercero que preste servicios postales en exclusiva para un único remitente que actúe en régimen de autoprestación queda excluido de esta definición.', null, '4e4e967136e08d2e86885f6927edb7ef75950b78366300e2e4bd285e055d97d5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4e4e967136e08d2e86885f6927edb7ef75950b78366300e2e4bd285e055d97d5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier empresa con autorización.', false), ('B', 'El tercero que presta servicios postales en exclusiva para un único remitente en régimen de autoprestación.', true), ('C', 'El operador designado.', false), ('D', 'Cualquier oficina de Correos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si la autoprestación se hace mediante un tercero, los servicios de ese tercero deben comprender:', 'El art. 4 exige el proceso postal completo.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 4 párrafo 2 in fine Ley 43/2010', 'los servicios prestados al remitente por el tercero deberán comprender la totalidad del proceso postal de recogida, admisión, clasificación, transporte, distribución y entrega de los envíos.', null, 'f23ded0412057351a19ddb75aad0b9e58e2d22658ab77ba80e54c8e3547ce2b2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f23ded0412057351a19ddb75aad0b9e58e2d22658ab77ba80e54c8e3547ce2b2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el transporte aéreo.', false), ('B', 'La totalidad del proceso postal de recogida, admisión, clasificación, transporte, distribución y entrega.', true), ('C', 'Únicamente la venta de sellos.', false), ('D', 'Solo la atención telefónica.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La imposición de obligaciones adicionales de servicio público debe ser objeto de:', 'El art. 22.5 cierra con la compensación de esas obligaciones.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.5 compensación Ley 43/2010', 'La imposición de obligaciones adicionales de servicio público deberá ser objeto de compensación.', null, '6199eaffcce49f898931685e53edb44475f6e46936b6e0468191b53509aa6384', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6199eaffcce49f898931685e53edb44475f6e46936b6e0468191b53509aa6384')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sanción al usuario.', false), ('B', 'Compensación.', true), ('C', 'Supresión del secreto postal.', false), ('D', 'Cierre de la red de oficinas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe llevar cuentas separadas para diferenciar:', 'El art. 26.1 exige separación entre servicio universal y el resto.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 26.1 cuentas Ley 43/2010', 'llevará en sus sistemas de contabilidad interna cuentas separadas de modo que se diferencie claramente entre cada uno los servicios y productos que forman parte del servicio universal y los demás servicios y productos que no forman parte del mismo.', null, 'cdf99c8e7dd3fed03d9d1df6334c62e7e7383b70e37f7a6eba74a8074df65fbc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cdf99c8e7dd3fed03d9d1df6334c62e7e7383b70e37f7a6eba74a8074df65fbc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los envíos urgentes de los ordinarios de una misma oficina.', false), ('B', 'Los servicios y productos del servicio universal y los demás que no forman parte de él.', true), ('C', 'Únicamente los ingresos de filatelia.', false), ('D', 'Las cartas de un mismo remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los precios de los servicios con obligaciones de servicio público se publican:', 'El art. 34.2 impone esa doble publicación.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.2 publicación Ley 43/2010', 'Los precios serán publicados en los sitios web de la Comisión y del operador designado.', null, '307ad5a38adf1b88f3bc4919feea7e032ed2c31ea38c8c1c0c66d3473596dfcf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '307ad5a38adf1b88f3bc4919feea7e032ed2c31ea38c8c1c0c66d3473596dfcf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en el tablón de una oficina.', false), ('B', 'En los sitios web de la Comisión y del operador designado.', true), ('C', 'Únicamente en el BOE de hace diez años.', false), ('D', 'Nunca, porque son secretos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-02-personas-igualdad-prl-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 2 del programa oficial incluye también:', 'Así figura en el Anexo III del primer desarrollo de 14/10/2022.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 2 (ampliación)', 'Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación', null, '963f7184f51245309a2db8e87fc5cfe23198f5b587ef60dbbee46968841c8aa0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '963f7184f51245309a2db8e87fc5cfe23198f5b587ef60dbbee46968841c8aa0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo aduanas.', false), ('B', 'Responsabilidad Social Corporativa, ODS, ejes de sostenibilidad, emprendimiento e innovación.', true), ('C', 'Únicamente el Código Penal.', false), ('D', 'Solo filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-02-personas-igualdad-prl-loi-amp-v1 (8 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley Orgánica 3/2007, para la igualdad efectiva de mujeres y hombres (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El principio de igualdad de trato y de oportunidades se garantiza, entre otros ámbitos, en:', 'El art. 5 cubre empleo privado y público.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 5 LO 3/2007', 'se garantizará, en los términos previstos en la normativa aplicable, en el acceso al empleo, incluso al trabajo por cuenta propia, en la formación profesional, en la promoción profesional, en las condiciones de trabajo, incluidas las retributivas y las de despido', null, '2453d3b8b10e949c8a2347051399d3159333d24b7b34394286077b60db661e7e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2453d3b8b10e949c8a2347051399d3159333d24b7b34394286077b60db661e7e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el acceso a la vivienda privada.', false), ('B', 'El acceso al empleo, la formación, la promoción y las condiciones de trabajo, incluidas las retributivas.', true), ('C', 'Únicamente el deporte profesional.', false), ('D', 'Solo las Fuerzas Armadas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Hay discriminación directa por razón de sexo cuando una persona:', 'El art. 6.1 define la discriminación directa.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 6.1 LO 3/2007', 'Se considera discriminación directa por razón de sexo la situación en que se encuentra una persona que sea, haya sido o pudiera ser tratada, en atención a su sexo, de manera menos favorable que otra en situación comparable.', null, '2e655827d6cb0a8529b19ae504be67702b22e2be95b7bdc3e9c780de9ae5d4c6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2e655827d6cb0a8529b19ae504be67702b22e2be95b7bdc3e9c780de9ae5d4c6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Recibe el mismo trato que otra en situación comparable.', false), ('B', 'Es, ha sido o pudiera ser tratada, en atención a su sexo, de manera menos favorable que otra en situación comparable.', true), ('C', 'Solicita un plan de igualdad.', false), ('D', 'Ejerce su derecho de huelga.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La discriminación indirecta por razón de sexo se produce cuando:', 'El art. 6.2 exige además que medios y finalidad no justifiquen la desventaja.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 6.2 LO 3/2007', 'Se considera discriminación indirecta por razón de sexo la situación en que una disposición, criterio o práctica aparentemente neutros pone a personas de un sexo en desventaja particular con respecto a personas del otro', null, 'c5c15ce95a08c3177c6a35c447c04bf68d29e54a38f3119eb5fcd797f5c6ad73', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c5c15ce95a08c3177c6a35c447c04bf68d29e54a38f3119eb5fcd797f5c6ad73')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Hay una orden expresa de discriminar.', false), ('B', 'Una disposición, criterio o práctica aparentemente neutros pone a personas de un sexo en desventaja particular, salvo justificación objetiva.', true), ('C', 'Se aplica un plan de igualdad.', false), ('D', 'Se informa de los riesgos laborales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Constituye acoso sexual:', 'El art. 7.1 lo define sin perjuicio del Código Penal.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 7.1 LO 3/2007', 'constituye acoso sexual cualquier comportamiento, verbal o físico, de naturaleza sexual que tenga el propósito o produzca el efecto de atentar contra la dignidad de una persona, en particular cuando se crea un entorno intimidatorio, degradante u ofensivo.', null, '570672b9fbabe7f76d0830d6ba36fa714dc141d62ba030598cd4f64f6494a628', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '570672b9fbabe7f76d0830d6ba36fa714dc141d62ba030598cd4f64f6494a628')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier discrepancia laboral.', false), ('B', 'Cualquier comportamiento, verbal o físico, de naturaleza sexual que atente contra la dignidad, en particular si crea un entorno intimidatorio, degradante u ofensivo.', true), ('C', 'Una evaluación de riesgos.', false), ('D', 'Un cambio de turno pactado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El acoso sexual y el acoso por razón de sexo:', 'El art. 7.3 los califica siempre como discriminatorios.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 7.3 LO 3/2007', 'Se considerarán en todo caso discriminatorios el acoso sexual y el acoso por razón de sexo.', null, '42bf81c2e64c7f3c10d5b7d53fcd14e929189cfec7fcfc0b2c8fb7ca68c30171', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '42bf81c2e64c7f3c10d5b7d53fcd14e929189cfec7fcfc0b2c8fb7ca68c30171')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Son conductas neutras.', false), ('B', 'Se consideran en todo caso discriminatorios.', true), ('C', 'Solo son infracción si hay condena penal previa.', false), ('D', 'Quedan fuera de la Ley de igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Todo trato desfavorable a las mujeres relacionado con el embarazo o la maternidad:', 'El art. 8 lo califica como discriminación directa.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 8 LO 3/2007', 'Constituye discriminación directa por razón de sexo todo trato desfavorable a las mujeres relacionado con el embarazo o la maternidad.', null, '5e7730dd65bb353932b0371df0717a8832d3a6c60c58cf1c6b1558a0512e5e33', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5e7730dd65bb353932b0371df0717a8832d3a6c60c58cf1c6b1558a0512e5e33')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es una medida organizativa neutra.', false), ('B', 'Constituye discriminación directa por razón de sexo.', true), ('C', 'Solo es relevante en el empleo público.', false), ('D', 'Está permitido si lo pide el cliente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También es discriminación por razón de sexo:', 'El art. 9 protege la indemnidad frente a represalias.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 9 LO 3/2007', 'cualquier trato adverso o efecto negativo que se produzca en una persona como consecuencia de la presentación por su parte de queja, reclamación, denuncia, demanda o recurso', null, '579ad47fc8add888a64e7c323984ad4e04fbe15a21ac2ae38bd3633d4114a702', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '579ad47fc8add888a64e7c323984ad4e04fbe15a21ac2ae38bd3633d4114a702')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier traslado voluntario.', false), ('B', 'El trato adverso por presentar queja, reclamación, denuncia, demanda o recurso para impedir la discriminación.', true), ('C', 'La asistencia a formación preventiva.', false), ('D', 'El uso de EPI.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las acciones positivas en favor de las mujeres:', 'El art. 11.1 las limita al tiempo en que subsista la desigualdad.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 11.1 LO 3/2007', 'los Poderes Públicos adoptarán medidas específicas en favor de las mujeres para corregir situaciones patentes de desigualdad de hecho respecto de los hombres. Tales medidas, que serán aplicables en tanto subsistan dichas situaciones, habrán de ser razonables y proporcionadas', null, 'e2cff91be7b9ee6e97acefd0815db96de13502dfc29f73ecfdff21b652f30a01', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e2cff91be7b9ee6e97acefd0815db96de13502dfc29f73ecfdff21b652f30a01')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Son permanentes aunque desaparezca la desigualdad.', false), ('B', 'Corrigen situaciones patentes de desigualdad de hecho y deben ser razonables y proporcionadas.', true), ('C', 'Están prohibidas en el empleo.', false), ('D', 'Sustituyen a los planes de igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-02-personas-igualdad-prl-lprl-amp-v1 (21 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 31/1995, de Prevención de Riesgos Laborales (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Ley 31/1995 tiene por objeto:', 'El art. 2.1 fija ese objeto preventivo.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 2.1 Ley 31/1995', 'La presente Ley tiene por objeto promover la seguridad y la salud de los trabajadores mediante la aplicación de medidas y el desarrollo de las actividades necesarias para la prevención de riesgos derivados del trabajo.', null, '6f20849f35cc0ab0de5c547f87113c5ed3dbc543f0d4eefec6bdee987a011109', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6f20849f35cc0ab0de5c547f87113c5ed3dbc543f0d4eefec6bdee987a011109')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Regular solo el salario mínimo.', false), ('B', 'Promover la seguridad y la salud de los trabajadores mediante medidas de prevención de riesgos derivados del trabajo.', true), ('C', 'Sustituir el Estatuto de los Trabajadores.', false), ('D', 'Crear el cuerpo de carteros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las disposiciones laborales de la Ley 31/1995 tienen carácter de:', 'El art. 2.2 permite mejorarlas, no reducirlas, en convenio.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 2.2 Ley 31/1995', 'tendrán en todo caso el carácter de Derecho necesario mínimo indisponible, pudiendo ser mejoradas y desarrolladas en los convenios colectivos.', null, 'c9609260e27e3d3c6bc91479ebf86712c6d3bacd216c6418c9534f1c88151903', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c9609260e27e3d3c6bc91479ebf86712c6d3bacd216c6418c9534f1c88151903')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Normas dispositivas que el convenio puede empeorar.', false), ('B', 'Derecho necesario mínimo indisponible, mejorable por convenio colectivo.', true), ('C', 'Recomendaciones sin fuerza jurídica.', false), ('D', 'Normas solo aplicables a funcionarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Por prevención se entiende:', 'La definición legal cubre todas las fases de actividad de la empresa.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 4.1.º Ley 31/1995', 'Se entenderá por «prevención» el conjunto de actividades o medidas adoptadas o previstas en todas las fases de actividad de la empresa con el fin de evitar o disminuir los riesgos derivados del trabajo.', null, 'cdb54ad87bd33b775ab108514fb8f4ed1e4273270a6291e83bee5b61cde38c20', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cdb54ad87bd33b775ab108514fb8f4ed1e4273270a6291e83bee5b61cde38c20')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el botiquín de la oficina.', false), ('B', 'El conjunto de actividades o medidas para evitar o disminuir los riesgos derivados del trabajo.', true), ('C', 'La sanción posterior al accidente.', false), ('D', 'El seguro obligatorio del vehículo de reparto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para calificar la gravedad de un riesgo laboral se valoran conjuntamente:', 'El art. 4.2.º combina probabilidad y severidad.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 4.2.º Ley 31/1995', 'Para calificar un riesgo desde el punto de vista de su gravedad, se valorarán conjuntamente la probabilidad de que se produzca el daño y la severidad del mismo.', null, 'e9f51cb699634f4a239325d6f914fe2bee3621d6c3016559221edbb9b3490733', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e9f51cb699634f4a239325d6f914fe2bee3621d6c3016559221edbb9b3490733')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el coste del equipo.', false), ('B', 'La probabilidad de que se produzca el daño y la severidad del mismo.', true), ('C', 'Únicamente la antigüedad del trabajador.', false), ('D', 'El número de envíos del día.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un riesgo laboral grave e inminente es aquel que:', 'La definición exige probabilidad racional, inmediatez y daño grave.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 4.4.º Ley 31/1995', 'Se entenderá como «riesgo laboral grave e inminente» aquel que resulte probable racionalmente que se materialice en un futuro inmediato y pueda suponer un daño grave para la salud de los trabajadores.', null, '9ebb1ca69cdd37ebb7e918ee935680bd9e79aae99b98a2a6e7fb9aa41042da27', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9ebb1ca69cdd37ebb7e918ee935680bd9e79aae99b98a2a6e7fb9aa41042da27')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo existe si ya hubo un accidente.', false), ('B', 'Resulta probable racionalmente que se materialice en un futuro inmediato y pueda suponer un daño grave para la salud.', true), ('C', 'Es cualquier molestia leve.', false), ('D', 'Solo afecta a visitantes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un equipo de protección individual es:', 'Incluye complementos o accesorios destinados a tal fin.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 4.8.º Ley 31/1995', 'Se entenderá por «equipo de protección individual» cualquier equipo destinado a ser llevado o sujetado por el trabajador para que le proteja de uno o varios riesgos que puedan amenazar su seguridad o su salud en el trabajo', null, '58a154588ebe9dece327b4893b3b9f70bbb6cd6594ed21d2ee89af87860e1f9f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '58a154588ebe9dece327b4893b3b9f70bbb6cd6594ed21d2ee89af87860e1f9f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier máquina de la oficina.', false), ('B', 'Cualquier equipo destinado a ser llevado o sujetado por el trabajador para protegerle de uno o varios riesgos.', true), ('C', 'El uniforme comercial sin función protectora.', false), ('D', 'El vehículo de reparto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los principios de la acción preventiva figura:', 'El art. 15.1.d pide adaptar puestos, equipos y métodos, y atenuar el trabajo monótono y repetitivo.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.d Ley 31/1995', 'Adaptar el trabajo a la persona, en particular en lo que respecta a la concepción de los puestos de trabajo, así como a la elección de los equipos y los métodos de trabajo y de producción', null, '5e1b94085a7c0f19d5c9d9dcffafe50bfe6bd3d540e70b180410007195bd4698', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5e1b94085a7c0f19d5c9d9dcffafe50bfe6bd3d540e70b180410007195bd4698')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Adaptar el trabajo a la persona.', true), ('B', 'Ignorar el trabajo monótono.', false), ('C', 'Aumentar la repetición sin límite.', false), ('D', 'Elegir siempre el método más rápido aunque sea más peligroso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las medidas preventivas deben anteponer:', 'El art. 15.1.h prioriza la protección colectiva.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.h Ley 31/1995', 'Adoptar medidas que antepongan la protección colectiva a la individual.', null, '9fe71349660d6ecb447c7d4ac9705eecf4dfae67dd5e87bd1381804ce203c3ab', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9fe71349660d6ecb447c7d4ac9705eecf4dfae67dd5e87bd1381804ce203c3ab')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La protección individual a la colectiva.', false), ('B', 'La protección colectiva a la individual.', true), ('C', 'El ahorro de equipos a la seguridad.', false), ('D', 'La sanción al trabajador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El empresario debe:', 'Dar instrucciones es un principio de la acción preventiva.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.i Ley 31/1995', 'Dar las debidas instrucciones a los trabajadores.', null, 'b2f10ee0693456da5ab8e7ab7f5ad49c603c5cf8cbba9660476cf166635df389', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b2f10ee0693456da5ab8e7ab7f5ad49c603c5cf8cbba9660476cf166635df389')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Omitir instrucciones si el trabajador es veterano.', false), ('B', 'Dar las debidas instrucciones a los trabajadores.', true), ('C', 'Delegar las instrucciones en el cliente.', false), ('D', 'Publicar las instrucciones solo en redes sociales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La prevención de riesgos laborales debe integrarse:', 'El art. 16.1 exige un plan de prevención integrado.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 16.1 Ley 31/1995', 'La prevención de riesgos laborales deberá integrarse en el sistema general de gestión de la empresa, tanto en el conjunto de sus actividades como en todos los niveles jerárquicos de ésta', null, 'a77fb28a64d9988542a16226db4b31e1f7639a2156c62a3dd75d435cbea10fef', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a77fb28a64d9988542a16226db4b31e1f7639a2156c62a3dd75d435cbea10fef')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en el servicio de limpieza.', false), ('B', 'En el sistema general de gestión de la empresa, en todas sus actividades y niveles jerárquicos.', true), ('C', 'Únicamente tras un accidente grave.', false), ('D', 'Solo en centros de más de mil trabajadores.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los instrumentos esenciales del plan de prevención son:', 'Así lo dice el art. 16.2.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 16.2 Ley 31/1995', 'son la evaluación de riesgos laborales y la planificación de la actividad preventiva', null, '0e80ce3d39e4508a922de571c3aee8d68ee8dd57c7df74c23e8093bfdaac754a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0e80ce3d39e4508a922de571c3aee8d68ee8dd57c7df74c23e8093bfdaac754a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El inventario de sellos y el parte de caja.', false), ('B', 'La evaluación de riesgos laborales y la planificación de la actividad preventiva.', true), ('C', 'Solo el reconocimiento médico anual.', false), ('D', 'La encuesta de clima laboral.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El empresario debe proporcionar equipos de protección individual:', 'El art. 17.2 impone proporcionar EPI y velar por su uso.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 17.2 Ley 31/1995', 'El empresario deberá proporcionar a sus trabajadores equipos de protección individual adecuados para el desempeño de sus funciones y velar por el uso efectivo de los mismos cuando, por la naturaleza de los trabajos realizados, sean necesarios.', null, 'ef4a77182c4313e89af44687e1a3d9365a90858188738cd989b1644f408c96f5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ef4a77182c4313e89af44687e1a3d9365a90858188738cd989b1644f408c96f5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo si el trabajador los compra.', false), ('B', 'Adecuados para el desempeño de sus funciones y velar por su uso efectivo cuando sean necesarios.', true), ('C', 'Únicamente a mandos intermedios.', false), ('D', 'Nunca, porque bastan las instrucciones verbales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El empresario debe informar a los trabajadores de:', 'El art. 18.1 detalla riesgos y medidas, también los específicos del puesto.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 18.1 Ley 31/1995', 'los riesgos para la seguridad y la salud de los trabajadores en el trabajo, tanto aquellos que afecten a la empresa en su conjunto como a cada tipo de puesto de trabajo o función.', null, '806dc8533fb226263826d8a5269375ee3be98d7759add90542071c4eea1ccc42', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '806dc8533fb226263826d8a5269375ee3be98d7759add90542071c4eea1ccc42')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los resultados comerciales.', false), ('B', 'Los riesgos para su seguridad y salud y las medidas de protección y prevención aplicables.', true), ('C', 'Únicamente el calendario de vacaciones.', false), ('D', 'Los datos médicos de sus compañeros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La formación preventiva debe recibirse:', 'El art. 19.1 exige formación teórica y práctica suficiente y adecuada.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 19.1 Ley 31/1995', 'el empresario deberá garantizar que cada trabajador reciba una formación teórica y práctica, suficiente y adecuada, en materia preventiva, tanto en el momento de su contratación', null, '1426dce024ffd21d88b0f4df86e219c5b09c6c6dd963a156745d6b53fceb99d7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1426dce024ffd21d88b0f4df86e219c5b09c6c6dd963a156745d6b53fceb99d7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo al jubilarse.', false), ('B', 'En el momento de la contratación y cuando cambien las funciones o se introduzcan nuevas tecnologías o equipos.', true), ('C', 'Únicamente si el trabajador la pide por escrito.', false), ('D', 'Solo una vez en toda la vida laboral.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El coste de la formación preventiva:', 'El art. 19.2 lo prohíbe repercutir al trabajador.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 19.2 Ley 31/1995', 'su coste no recaerá en ningún caso sobre los trabajadores.', null, '1d9807e231e95ea09ac3ba65565e31ff76d55394cf53fa470d9ab29ad729afb2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1d9807e231e95ea09ac3ba65565e31ff76d55394cf53fa470d9ab29ad729afb2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se descuenta de la nómina.', false), ('B', 'No recaerá en ningún caso sobre los trabajadores.', true), ('C', 'Lo paga siempre el servicio de prevención ajeno al trabajador.', false), ('D', 'Solo lo asumen los temporales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El empresario debe analizar posibles situaciones de emergencia y adoptar medidas de:', 'El art. 20 exige designar personal y comprobar periódicamente el funcionamiento.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 20 Ley 31/1995', 'deberá analizar las posibles situaciones de emergencia y adoptar las medidas necesarias en materia de primeros auxilios, lucha contra incendios y evacuación de los trabajadores', null, '32384e6b92d395c86528525da2eab0f11c1b064f04133f862cee11cf2a39145f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '32384e6b92d395c86528525da2eab0f11c1b064f04133f862cee11cf2a39145f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo marketing.', false), ('B', 'Primeros auxilios, lucha contra incendios y evacuación de los trabajadores.', true), ('C', 'Únicamente control de presencia.', false), ('D', 'Cierre inmediato sin plan.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Ante un riesgo grave e inminente para su vida o salud, el trabajador:', 'El art. 21.2 reconoce ese derecho.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 21.2 Ley 31/1995', 'el trabajador tendrá derecho a interrumpir su actividad y abandonar el lugar de trabajo, en caso necesario, cuando considere que dicha actividad entraña un riesgo grave e inminente para su vida o su salud.', null, 'b713668d38682c5854db30ca57b6ba6b6a60c1e8e9fd03af6409d3cadd4f824c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b713668d38682c5854db30ca57b6ba6b6a60c1e8e9fd03af6409d3cadd4f824c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Debe continuar siempre la actividad.', false), ('B', 'Tiene derecho a interrumpir su actividad y abandonar el lugar de trabajo, en caso necesario.', true), ('C', 'Debe pedir permiso al cliente.', false), ('D', 'Solo puede avisar al día siguiente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La vigilancia periódica de la salud, como regla:', 'El art. 22.1 parte del consentimiento, con excepciones tasadas.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 22.1 Ley 31/1995', 'Esta vigilancia sólo podrá llevarse a cabo cuando el trabajador preste su consentimiento.', null, '923d51cc6d2ec786e9ceff7a2f77371906211d178d2583f86d3e1a81ac8678a5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '923d51cc6d2ec786e9ceff7a2f77371906211d178d2583f86d3e1a81ac8678a5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es obligatoria sin excepciones y sin consentimiento.', false), ('B', 'Solo puede llevarse a cabo cuando el trabajador preste su consentimiento, con las excepciones legales.', true), ('C', 'La decide el compañero de turno.', false), ('D', 'Está prohibida en todo caso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los datos de vigilancia de la salud:', 'El art. 22.4 protege esos datos y limita el acceso a personal médico y autoridades sanitarias.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 22.4 Ley 31/1995', 'Los datos relativos a la vigilancia de la salud de los trabajadores no podrán ser usados con fines discriminatorios ni en perjuicio del trabajador.', null, 'f652a5b9a9cb6d068382ca4ac97a910fd8c4ed6bf035c9b9999b5c7bebb3e086', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f652a5b9a9cb6d068382ca4ac97a910fd8c4ed6bf035c9b9999b5c7bebb3e086')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pueden usarse para discriminar al trabajador.', false), ('B', 'No podrán ser usados con fines discriminatorios ni en perjuicio del trabajador.', true), ('C', 'Se publican en el tablón de la oficina.', false), ('D', 'Se entregan siempre al empresario sin límite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La planificación de la prevención debe buscar:', 'El art. 15.1.g exige esa planificación coherente.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.g Ley 31/1995', 'Planificar la prevención, buscando un conjunto coherente que integre en ella la técnica, la organización del trabajo, las condiciones de trabajo, las relaciones sociales y la influencia de los factores ambientales en el trabajo.', null, 'eef6b7296bd961d18cc9cebd4ffdf1906b9d93b4141a817a3cacf4fa46ab208c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'eef6b7296bd961d18cc9cebd4ffdf1906b9d93b4141a817a3cacf4fa46ab208c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Medidas aisladas sin coherencia.', false), ('B', 'Un conjunto coherente que integre técnica, organización, condiciones de trabajo, relaciones sociales y factores ambientales.', true), ('C', 'Solo la contratación de un seguro.', false), ('D', 'La sanción inmediata del trabajador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al encomendar tareas, el empresario debe considerar:', 'El art. 15.2 exige esa consideración.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.2 Ley 31/1995', 'El empresario tomará en consideración las capacidades profesionales de los trabajadores en materia de seguridad y de salud en el momento de encomendarles las tareas.', null, '50920d767d5118f24d58ca56ea5708c633d3ab324ee3cfe79214841ba054ee90', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '50920d767d5118f24d58ca56ea5708c633d3ab324ee3cfe79214841ba054ee90')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la antigüedad.', false), ('B', 'Las capacidades profesionales de los trabajadores en materia de seguridad y salud.', true), ('C', 'Únicamente el turno de vacaciones.', false), ('D', 'La opinión del destinatario del envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 3 del programa oficial incluye, junto a la paquetería:', 'El Anexo III de 14/10/2022 cita e-commerce y Citypaq.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 3 e-commerce', 'Servicios e-commerce y Citypaq', null, '7e47b1ee8bef1f982c4dda13024a7352643c67e6bc6fb94e4ae41541063f712b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7e47b1ee8bef1f982c4dda13024a7352643c67e6bc6fb94e4ae41541063f712b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el Código Penal.', false), ('B', 'Los servicios de e-commerce y Citypaq.', true), ('C', 'Únicamente la Ley de Aguas.', false), ('D', 'Solo el régimen de clases pasivas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-citypaq-amp-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las taquillas Citypaq, según Correos, están disponibles:', 'La página oficial de Citypaq indica disponibilidad a cualquier hora.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, disponibilidad', 'las taquillas Citypaq están disponibles a cualquier hora del día', null, 'a371f4d841ef120b8f38505973c97ce47cb55a37422bc200fe0e06ff208d37f4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a371f4d841ef120b8f38505973c97ce47cb55a37422bc200fe0e06ff208d37f4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo una hora al día.', false), ('B', 'A cualquier hora del día.', true), ('C', 'Únicamente en días laborables de 9 a 14.', false), ('D', 'Solo con cita previa en oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Citypaq puede encontrarse, según Correos, en lugares como:', 'La web oficial cita esos lugares de tránsito.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, ubicación', 'en lugares de tránsito como supermercados, gasolineras o centros comerciales.', null, 'd4d4cb655351c9fee85daf60201cd6906065d5b613ff4326699b7d50de4fb90f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd4d4cb655351c9fee85daf60201cd6906065d5b613ff4326699b7d50de4fb90f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo aeropuertos internacionales.', false), ('B', 'Supermercados, gasolineras o centros comerciales.', true), ('C', 'Únicamente en aduanas.', false), ('D', 'Solo en domicilios particulares.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El código de Citypaq para depositar un envío:', 'La página oficial indica 24 horas.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, código 24 h', 'se te proporciona un código de Citypaq que estará activo durante 24h.', null, 'a11dfe713d731a748167217aa1e7746bec7a1f48cc4173efc6c8ae121b660efa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a11dfe713d731a748167217aa1e7746bec7a1f48cc4173efc6c8ae121b660efa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No caduca nunca.', false), ('B', 'Está activo durante 24 horas.', true), ('C', 'Dura un mes.', false), ('D', 'Solo vale en oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al enviar desde Citypaq, Correos indica que no es necesario escribir la dirección del destinatario en el paquete porque:', 'La página oficial lo explica así.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, etiquetado por el cartero', 'no es necesario que escribas la dirección del destinatario en tu paquete, ya lo has hecho en la web. Es el cartero quien se encarga de etiquetarlo correctamente al recogerlo.', null, 'e1e44fa7ffb169bcd004d6f1bd4b6196f61acb05dd0e9ce20ae5ff285cc6cd96', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e1e44fa7ffb169bcd004d6f1bd4b6196f61acb05dd0e9ce20ae5ff285cc6cd96')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El envío no tiene destinatario.', false), ('B', 'Ya se ha hecho en la web y el cartero lo etiqueta al recogerlo.', true), ('C', 'Citypaq no admite destinatarios.', false), ('D', 'La dirección la pone el destinatario al recoger.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para devolver con Citypaq, la tienda online debe facilitar:', 'La página oficial de Citypaq lo indica en «Cómo devolver».', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, devoluciones', 'La tienda donde realizaste tu compra te proporcionará un código de devolución válido, siempre que tenga contrato con Correos.', null, 'ff4bbff031460cc73b21134fcf0b43da0e59f0164f6a218cfa0189156e82ea79', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ff4bbff031460cc73b21134fcf0b43da0e59f0164f6a218cfa0189156e82ea79')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El DNI del cartero.', false), ('B', 'Un código de devolución válido, si tiene contrato con Correos.', true), ('C', 'Una autorización judicial.', false), ('D', 'El número de cuenta del destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no se localiza el PIN para recoger en Citypaq, Correos ofrece:', 'La FAQ oficial describe el reenvío de PIN.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, PIN', 'indica el número de seguimiento del envío y el teléfono móvil o email registrados en dicho envío para volver a recibirlo.', null, 'b5d775ff29b2c3e0effd4b8cb04894347f0500b1b067af3c489e1eb1336ca1ba', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b5d775ff29b2c3e0effd4b8cb04894347f0500b1b067af3c489e1eb1336ca1ba')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir la taquilla sin identificación.', false), ('B', 'Un reenvío de PIN indicando el número de seguimiento y el teléfono o email del envío.', true), ('C', 'Entregar el paquete a cualquier viandante.', false), ('D', 'Anular siempre el envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según las condiciones de uso publicadas, Correos:', 'Las condiciones publicadas en la página de Citypaq lo indican.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, coste destinatario', 'CORREOS no cobrará cantidad alguna al usuario/destinatario por el uso del servicio Citypaq.', null, 'd453a4c4c3494a26b5c60ff17082b1feca0c3e3997450ca111d7be6acde9c92e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd453a4c4c3494a26b5c60ff17082b1feca0c3e3997450ca111d7be6acde9c92e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cobra siempre al destinatario por usar Citypaq.', false), ('B', 'No cobrará cantidad alguna al usuario/destinatario por el uso del servicio Citypaq cuando el transporte lo opera íntegramente Correos.', true), ('C', 'Cobra un recargo diario obligatorio.', false), ('D', 'Solo admite pago en metálico en la taquilla.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-enviar-amp-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Burofax Premium, según Correos, ofrece entrega bajo firma:', 'La web oficial destaca la validez legal frente a terceros.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Burofax Premium, validez', 'entrega bajo firma con validez legal frente a terceros.', null, 'd822417eee862199a84f83489861135499d0e049b4064b7f6a42ff04ec7094ca', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd822417eee862199a84f83489861135499d0e049b4064b7f6a42ff04ec7094ca')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún efecto jurídico.', false), ('B', 'Con validez legal frente a terceros.', true), ('C', 'Solo entre particulares sin prueba.', false), ('D', 'Únicamente por SMS.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Burofax Premium, según Correos, permite entregas:', 'La ficha oficial indica entrega en el mismo día a destinos nacionales.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Burofax Premium, plazo', 'entregas en el mismo día a destinos nacionales.', null, '20ff5d83879d7d74e0eda64e8031f22b217c0c1e49d82db5c3c9254928b80755', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '20ff5d83879d7d74e0eda64e8031f22b217c0c1e49d82db5c3c9254928b80755')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en un mes.', false), ('B', 'En el mismo día a destinos nacionales.', true), ('C', 'Únicamente al día siguiente en el extranjero.', false), ('D', 'Sin plazo definido y sin firma.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio de carta de Correos puede usarse:', 'La web oficial indica envíos online o en oficinas.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Carta, canal', 'envíos online o a través de nuestras oficinas, sin trámites innecesarios.', null, '71b7f123c1d66efcedcc9eab649df17cc74761d80ecda952fc4639a2fccfd0ab', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '71b7f123c1d66efcedcc9eab649df17cc74761d80ecda952fc4639a2fccfd0ab')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en ventanilla, nunca online.', false), ('B', 'Online o a través de las oficinas, sin trámites innecesarios.', true), ('C', 'Únicamente mediante Citypaq de Canarias.', false), ('D', 'Solo para paquetería de 30 kg.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para devolver un paquete, Correos indica que hay que:', 'La página oficial de Enviar lo explica así.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Devoluciones, portal', 'Espera a recibir la confirmación de devolución y después accede a nuestro portal de devoluciones para iniciar el proceso.', null, 'ccceb8cf3cbc63108e94d5cb9e62e978e3f3ca745ba383b049852fd780fc71f4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ccceb8cf3cbc63108e94d5cb9e62e978e3f3ca745ba383b049852fd780fc71f4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dejarlo en cualquier buzón sin código.', false), ('B', 'Esperar la confirmación de devolución y acceder al portal de devoluciones.', true), ('C', 'Entregarlo al primer viandante.', false), ('D', 'Enviarlo sin embalaje.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-l43-amp-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío postal incluye, además de la correspondencia:', 'El art. 3.2 enumera esos objetos, cualquiera que sea su peso.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 párrafo 1 Ley 43/2010', 'Además de los envíos de correspondencia incluirá la publicidad directa, los libros, catálogos, diarios, publicaciones periódicas y los paquetes postales que contengan mercancías con o sin valor comercial, cualquiera que sea su peso.', null, 'f8e0ec753063e0d163857f27c04a1b2fd6bc455b7f91a22f32ca5868975eccba', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f8e0ec753063e0d163857f27c04a1b2fd6bc455b7f91a22f32ca5868975eccba')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo telegramas.', false), ('B', 'Publicidad directa, libros, catálogos, diarios, publicaciones periódicas y paquetes con o sin valor comercial.', true), ('C', 'Únicamente dinero en efectivo sin embalaje.', false), ('D', 'Solo mercancías peligrosas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío de correspondencia, según la Ley 43/2010, es:', 'El art. 3.3 define la correspondencia y excluye publicidad, libros y publicaciones periódicas.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.3 definición Ley 43/2010', '«Envío de correspondencia»: la comunicación materializada en forma escrita sobre un soporte físico de cualquier naturaleza, que se transportará y entregará en la dirección indicada por el remitente sobre el propio envío o sobre su envoltorio.', null, 'b44095c3aa600eaa20fcc24ef69a3130279a4b2290052d10e33da7a9d336983c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b44095c3aa600eaa20fcc24ef69a3130279a4b2290052d10e33da7a9d336983c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier paquete sin dirección.', false), ('B', 'La comunicación escrita sobre un soporte físico que se entrega en la dirección indicada por el remitente.', true), ('C', 'Solo un telegrama.', false), ('D', 'Un giro postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio de envío certificado, previo pago a tanto alzado:', 'El art. 3.4 define esa garantía y la prueba a petición del remitente.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.4 Ley 43/2010', 'comporta una garantía fija contra los riesgos de pérdida, robo o deterioro, y que facilita al remitente, en su caso y a petición de éste, una prueba de depósito del envío postal o de su entrega al destinatario.', null, 'd0cfad010503392986168d3f584ac2e300f497d1ff5330bb9d23010b5836a74d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd0cfad010503392986168d3f584ac2e300f497d1ff5330bb9d23010b5836a74d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No ofrece ninguna garantía.', false), ('B', 'Comporta una garantía fija contra pérdida, robo o deterioro y puede facilitar prueba de depósito o de entrega.', true), ('C', 'Solo sirve para publicidad sin dirección.', false), ('D', 'Obliga a declarar el valor exacto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En el valor declarado, el aseguramiento se hace:', 'El art. 3.5 vincula el seguro al valor declarado.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.5 contraste Ley 43/2010', 'aquel que permite asegurar el envío por el valor declarado por el remitente, en caso de pérdida, robo o deterioro.', null, '1e864b162feabaab130c2f76cf3f3aa6160f29b46d8900c105bb692b10efa26f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1e864b162feabaab130c2f76cf3f3aa6160f29b46d8900c105bb692b10efa26f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por una cantidad fija igual para todos los envíos.', false), ('B', 'Por el valor que declara el remitente.', true), ('C', 'Sin ningún valor.', false), ('D', 'Por el peso volumétrico únicamente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los supuestos de envíos prohibidos se concretan:', 'El art. 3.2 remite al reglamento.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 reglamento prohibidos Ley 43/2010', 'Reglamentariamente se determinarán los supuestos constitutivos de envíos prohibidos.', null, '8ee943271d2fe810c2490783aef694cc0fcfa8a1956576d0b6bc324d42ead090', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8ee943271d2fe810c2490783aef694cc0fcfa8a1956576d0b6bc324d42ead090')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por cada destinatario.', false), ('B', 'Reglamentariamente.', true), ('C', 'Por el cartero en cada reparto.', false), ('D', 'No se concretan nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-paq-amp-v1 (9 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Envíos nacionales (particulares)', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Estándar, según Correos, cubre envíos:', 'La ficha oficial de envíos nacionales indica esos destinos.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, destinos', 'para envíos nacionales, Andorra y Portugal peninsular.', null, '3d96b5f403d2010322ef10b4aee2752a6ac566755a7a311cbdeea2b60e247b42', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3d96b5f403d2010322ef10b4aee2752a6ac566755a7a311cbdeea2b60e247b42')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a Canarias.', false), ('B', 'Nacionales, Andorra y Portugal peninsular.', true), ('C', 'Únicamente a Ceuta.', false), ('D', 'Solo internacionales fuera de Europa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Estándar permite entregas:', 'La web oficial enumera esas tres modalidades.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, lugares de entrega', 'En cualquier lugar: entregas en domicilio, oficinas de Correos y taquillas Citypaq.', null, 'b504f91c4534d5cdbdf7a9cb169b31fe03b0973ff0fa928d88764d8c7ec018c7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b504f91c4534d5cdbdf7a9cb169b31fe03b0973ff0fa928d88764d8c7ec018c7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en el domicilio, sin alternativas.', false), ('B', 'En domicilio, oficinas de Correos y taquillas Citypaq.', true), ('C', 'Únicamente en aduanas.', false), ('D', 'Solo en apartados postales de otro país.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Tarifa Plana de Correos se caracteriza porque el precio:', 'La ficha oficial lo presenta como precio fijo según embalaje.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Tarifa Plana, precio', 'precio sujeto al embalaje que elijas sin importar el peso del envío.', null, '4f28d543d31baa77f6188efeef19a4501d09c8ab441ee5481a405fafcef989ce', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4f28d543d31baa77f6188efeef19a4501d09c8ab441ee5481a405fafcef989ce')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Depende siempre del peso exacto al gramo.', false), ('B', 'Está sujeto al embalaje elegido, sin importar el peso del envío.', true), ('C', 'Lo fija el destinatario al recogerlo.', false), ('D', 'Solo existe para cartas internacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Tarifa Plana incluye, según Correos:', 'La web oficial indica dos intentos y comprobante digital.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Tarifa Plana, intentos', 'dos intentos de entrega con comprobante digital en tiempo real.', null, '358f96d573b63a8d999054375085cd8af68f74ec449608001323c17181c3a368', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '358f96d573b63a8d999054375085cd8af68f74ec449608001323c17181c3a368')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un único intento sin comprobante.', false), ('B', 'Dos intentos de entrega con comprobante digital en tiempo real.', true), ('C', 'Entrega solo en Citypaq de Canarias.', false), ('D', 'Sin seguimiento.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Paquete Azul, según Correos, la entrega:', 'La ficha oficial exige prueba de entrega.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paquete Azul, prueba de entrega', 'la entrega solo se realiza con prueba de entrega.', null, '2114fea6b56591a3767199659668a1b749d2cddd613f77cac5b1283dc032fc85', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2114fea6b56591a3767199659668a1b749d2cddd613f77cac5b1283dc032fc85')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se deja siempre sin identificar a nadie.', false), ('B', 'Solo se realiza con prueba de entrega.', true), ('C', 'No admite seguimiento.', false), ('D', 'Se hace únicamente en Citypaq.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no puede entregarse un Paquete Azul, Correos indica que se podrá recoger:', 'La web oficial prevé la recogida en la oficina más cercana.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paquete Azul, imposibilidad', 'En caso de imposibilidad de entrega, podrás recoger tu envío en la oficina de Correos más cercana.', null, 'd870d6d92927566f4290c4675bee7dba98a9e0e3087b06b025245f9c7efb88d2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd870d6d92927566f4290c4675bee7dba98a9e0e3087b06b025245f9c7efb88d2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En cualquier estanco.', false), ('B', 'En la oficina de Correos más cercana.', true), ('C', 'Solo en el domicilio del remitente.', false), ('D', 'Únicamente en aduana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Servicio Especial de Paquetería publica, para hasta 2 kg, una dimensión de:', 'Así figura en la página oficial de envíos nacionales.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Servicio Especial, 2 kg', 'Hasta 2 kg Dimensión: 30x20x20', null, '4b45533fac56c303fec477634f45e5341dada98d2052894837ed183168eb6396', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4b45533fac56c303fec477634f45e5341dada98d2052894837ed183168eb6396')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '100x100x100.', false), ('B', '30x20x20.', true), ('C', '10x10x10.', false), ('D', '55x55x39.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la página de envíos nacionales, Paq Premium ofrece entrega:', 'La ficha de envíos nacionales indica 24-48 horas.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Premium, plazo ficha nacional', 'envíos de hasta 30 kg con entrega entre 24 y 48 horas, dependiendo del origen y destino.', null, 'd3275d334cce7649f0f6fbcdce6964f1173baeb648e63c3f74b3cf8871becc23', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd3275d334cce7649f0f6fbcdce6964f1173baeb648e63c3f74b3cf8871becc23')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En 10 a 15 días.', false), ('B', 'Entre 24 y 48 horas, según origen y destino.', true), ('C', 'Solo en un mes.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Antes de preparar un envío, Correos remite a consultar:', 'Las páginas de envío enlazan esa información.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Artículos prohibidos', 'Consulta aquí los artículos que no puedes enviar.', null, 'dbf0e3881cacb3b3f2cacc3f57108ffd5fc50fccccb75e04eab5b7c39f7be179', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'dbf0e3881cacb3b3f2cacc3f57108ffd5fc50fccccb75e04eab5b7c39f7be179')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el parte meteorológico.', false), ('B', 'Los artículos prohibidos y las mercancías peligrosas.', true), ('C', 'Únicamente el convenio colectivo.', false), ('D', 'El listado de oposiciones.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-premium-amp-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium admite, según Correos, un peso real máximo de:', 'La ficha oficial indica 30 kg de peso real.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, peso', '¡Y que no supere los 30 kg de peso real!', null, 'bb69835da3dbbe4943edbdd804328d34a51eb29b40a4dd16bdc184651e686daa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bb69835da3dbbe4943edbdd804328d34a51eb29b40a4dd16bdc184651e686daa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2 kg.', false), ('B', '30 kg.', true), ('C', '100 kg.', false), ('D', '500 g.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Modify, según la ficha de Paq Premium, está disponible:', 'La ficha oficial extiende Modify a esos envíos.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, Modify alcance', 'Esta opción está disponible para todos los envíos de paquetería nacional con entrega domiciliaria.', null, '730c9f595b7a8c783566cd3043a5667f4fe8ce23b800c3c9237c03ac97db72a9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '730c9f595b7a8c783566cd3043a5667f4fe8ce23b800c3c9237c03ac97db72a9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo para telegramas.', false), ('B', 'Para la paquetería nacional con entrega domiciliaria.', true), ('C', 'Únicamente en envíos sin destinatario.', false), ('D', 'Solo en aduana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La entrega exclusiva al destinatario implica que el envío:', 'La ficha oficial de Paq Premium lo detalla, con opción de dos destinatarios.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, entrega exclusiva', 'El envío solo puede entregarse al destinatario, y siempre tras haber identificado su identidad. No se admite la entrega a entidades o empresas ni a terceras personas, pese a contar con autorización firmada.', null, '24f4600dce58ef7ee7683d710b3ddeec33576e213e0976919b0362e9993397f5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '24f4600dce58ef7ee7683d710b3ddeec33576e213e0976919b0362e9993397f5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede recogerlo cualquier persona del domicilio.', false), ('B', 'Solo puede entregarse al destinatario, identificado, sin admitir terceros aunque tengan autorización firmada.', true), ('C', 'Se deja siempre en el buzón.', false), ('D', 'Se entrega solo en Citypaq.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio de reembolso de Correos permite:', 'Así lo describe la página oficial de Paq Premium.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, reembolso', 'Desde Correos te reembolsamos la cantidad abonada previamente por el destinatario y que aparece en el envío.', null, 'bbafd8ecd10b9dc8e78520c6354d1c52c2c0d9408b54ef115ec720c7d63e9623', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bbafd8ecd10b9dc8e78520c6354d1c52c2c0d9408b54ef115ec720c7d63e9623')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que el destinatario no pague nada nunca.', false), ('B', 'Reembolsar al remitente la cantidad abonada previamente por el destinatario y que aparece en el envío.', true), ('C', 'Cobrar dos veces el franqueo.', false), ('D', 'Enviar dinero sin identificar al interviniente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 4 del programa oficial menciona, entre otras materias:', 'El Anexo III de 14/10/2022 lo titula así.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 4 detalle', 'Servicios Financieros. Soluciones Digitales. Filatelia', null, 'e429b93d91913051be2b6540d8ba82633053040a71ccee4b28f127afe003d095', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e429b93d91913051be2b6540d8ba82633053040a71ccee4b28f127afe003d095')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el Código Penal.', false), ('B', 'Servicios financieros, soluciones digitales y filatelia.', true), ('C', 'Únicamente aduanas.', false), ('D', 'Solo la Ley de Aguas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-enviar-amp-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los sobres y embalajes de Correos se presentan como productos:', 'La página de Enviar lo describe así.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Sobres, cierre autoadhesivo', 'siempre sobre seguro con nuestros embalajes de alta calidad y cierre autoadhesivo.', null, 'c9941fb1c5aa4c7209e6491b77c64fb97972f0fd4a4ceebf0af1021e30344ffc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c9941fb1c5aa4c7209e6491b77c64fb97972f0fd4a4ceebf0af1021e30344ffc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin cierre.', false), ('B', 'De alta calidad y cierre autoadhesivo.', true), ('C', 'Solo de uso interno.', false), ('D', 'Prohibidos al público.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los embalajes prefranqueados, según Correos, permiten:', 'La web oficial lo describe así.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Embalajes prefranqueados', 'Compra tu embalaje por un precio cerrado y en Correos nos encargamos de lo demás.', null, '8679232d0bab3c0ce59c3b79c1a8f4239892e595b0d16dc3133b34111d5d76ee', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8679232d0bab3c0ce59c3b79c1a8f4239892e595b0d16dc3133b34111d5d76ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Enviar sin identificar al operador.', false), ('B', 'Comprar el embalaje por un precio cerrado y que Correos se encargue del resto.', true), ('C', 'Evitar cualquier norma de admisión.', false), ('D', 'Enviar objetos prohibidos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Línea Bosques de Correos es:', 'La página oficial la presenta como embalajes sostenibles.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Línea Bosques', 'nuestra gama de embalajes sostenibles.', null, '8d0365ffbed47c883119ef8d56df6fa3dcd8386066e7458449312933439a2e22', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8d0365ffbed47c883119ef8d56df6fa3dcd8386066e7458449312933439a2e22')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un servicio de telegramas.', false), ('B', 'Una gama de embalajes sostenibles.', true), ('C', 'Un tipo de giro postal.', false), ('D', 'Un apartado internacional.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-l43-amp-v1 (16 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los sellos de correos, con efecto liberatorio, solo puede utilizarlos:', 'El art. 3.7 reserva ese efecto liberatorio al operador designado.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 sellos Ley 43/2010', 'los sellos de correos, que solo puede utilizar el operador designado con efecto liberatorio', null, '69c27c0bac5b4624405356f236d070acd9d9caebb9b88c397d2ce45a504532c2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '69c27c0bac5b4624405356f236d070acd9d9caebb9b88c397d2ce45a504532c2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier operador postal.', false), ('B', 'El operador designado.', true), ('C', 'Cualquier destinatario.', false), ('D', 'Solo las empresas de mensajería urgente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También son medios de franqueo, entre otros:', 'El art. 3.7 enumera esos medios.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 otros medios Ley 43/2010', 'los sobres; las tarjetas y cartas-sobres con sellos o signos distintivos previamente estampados; las impresiones de máquinas de franquear; y las estampillas de franqueo expedidas por distribuidoras automáticas instaladas por el operador designado', null, 'd0607158d963c02d88e2c5f8a2ab02c9c1a2d679f5d3e3d2e6094f3730ab83c0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd0607158d963c02d88e2c5f8a2ab02c9c1a2d679f5d3e3d2e6094f3730ab83c0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El DNI del destinatario.', false), ('B', 'Los sobres, tarjetas y cartas-sobres con sellos o signos previamente estampados, y las impresiones de máquinas de franquear.', true), ('C', 'Cualquier papel sin signo de pago.', false), ('D', 'Solo el dinero en efectivo dentro del sobre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los escritos a las Administraciones Públicas pueden presentarse, a estos efectos, únicamente a través de:', 'El art. 14 atribuye esa recepción al operador designado, con carácter preferente.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 párrafo 1 Ley 43/2010', 'únicamente a través de las oficinas del operador designado para la prestación del servicio postal universal, que deberá recibirlos y dirigirlos al destinatario con carácter preferente', null, '63a0bda9a56a0db09dbe7955609bbe0bb859bd26822db4df72c971d6b4f02f37', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '63a0bda9a56a0db09dbe7955609bbe0bb859bd26822db4df72c971d6b4f02f37')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier comercio.', false), ('B', 'Las oficinas del operador designado para el servicio postal universal.', true), ('C', 'Solo el registro electrónico de un ayuntamiento.', false), ('D', 'Cualquier buzón privado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los escritos administrativos recibidos por el operador designado se dirigen al destinatario:', 'El art. 14 impone esa preferencia.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 preferencia Ley 43/2010', 'que deberá recibirlos y dirigirlos al destinatario con carácter preferente', null, '938f117baee2d1a8c9a159ddc5feed0a40b5a5ce2d6b9fbec2bbc5133aaf8908', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '938f117baee2d1a8c9a159ddc5feed0a40b5a5ce2d6b9fbec2bbc5133aaf8908')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún orden de preferencia.', false), ('B', 'Con carácter preferente.', true), ('C', 'Solo una vez al año.', false), ('D', 'Nunca, porque no se reciben.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las exenciones de precio del artículo 34.3 se aplican a servicios prestados por:', 'El art. 34.3 limita esas exenciones al operador designado.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.3 sujeto Ley 43/2010', 'Estarán exentos del pago del precio los siguientes servicios prestados por el operador designado para la prestación del servicio postal universal:', null, 'c896647bbd90bc95a0a3afbc88789e33258be22c28c7992a3c3730f414920c0c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c896647bbd90bc95a0a3afbc88789e33258be22c28c7992a3c3730f414920c0c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier comercio.', false), ('B', 'El operador designado para el servicio postal universal.', true), ('C', 'Solo mensajerías privadas.', false), ('D', 'El destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los precios con obligaciones de servicio público deben fijarse teniendo en cuenta:', 'El art. 34.1 exige atender a los costes reales.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.1 costes Ley 43/2010', 'fijarse teniendo en cuenta los costes reales del servicio, de modo que ofrezcan incentivos para la prestación eficiente del mismo.', null, '3f32daf037504c5910e4260a58fe0436410177d91ff80627313ca228fa8fb6f2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3f32daf037504c5910e4260a58fe0436410177d91ff80627313ca228fa8fb6f2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el criterio del destinatario.', false), ('B', 'Los costes reales del servicio, para incentivar una prestación eficiente.', true), ('C', 'Únicamente el precio de un operador extranjero.', false), ('D', 'Ningún coste.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores deben informar a los usuarios de:', 'El art. 9.1 exige información completa, veraz y puntual.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.1 información Ley 43/2010', 'pondrán a su disposición toda la información relativa a las condiciones de acceso, precio, nivel de calidad, e indemnizaciones y plazo en el que serán satisfechas', null, '4b3ac6946334b121a2e89e7c189ebd36fb28101f04305ccb4e4ebf242abb3006', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4b3ac6946334b121a2e89e7c189ebd36fb28101f04305ccb4e4ebf242abb3006')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el horario de una oficina.', false), ('B', 'Condiciones de acceso, precio, calidad, indemnizaciones y procedimientos de reclamación.', true), ('C', 'Únicamente datos de otros usuarios.', false), ('D', 'El contenido de los envíos ajenos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además de identificar al operador, la cubierta del envío debe indicar:', 'El art. 15 exige operador y fecha.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 15 fecha Ley 43/2010', 'así como la fecha en que se produce.', null, '75dbfb5838acd03baedfbdc2fc1290be7648ba5fe077b3e105990d851852c65e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '75dbfb5838acd03baedfbdc2fc1290be7648ba5fe077b3e105990d851852c65e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El contenido interno.', false), ('B', 'La fecha en que el operador se hace cargo del envío.', true), ('C', 'El DNI de todos los empleados.', false), ('D', 'Los datos de otros usuarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al presentar una reclamación postal, el interesado tiene derecho a:', 'El art. 10.2 exige el recibo.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 recibo ampliación Ley 43/2010', 'de la que el prestador del servicio deberá dar siempre recibo al interesado.', null, '61d227cf3860d2ca45cd3fdb9d09e58845712be4cae67fc62b8f9a112fdf3acc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '61d227cf3860d2ca45cd3fdb9d09e58845712be4cae67fc62b8f9a112fdf3acc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna constancia.', false), ('B', 'Que el prestador le dé siempre recibo.', true), ('C', 'Que se publique su reclamación.', false), ('D', 'Pagar una tasa obligatoria.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La accesibilidad de las oficinas postales para personas con discapacidad incluye:', 'El art. 19 cita esas barreras.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 19 barreras Ley 43/2010', 'la eliminación de barreras arquitectónicas y de comunicación de las oficinas donde se presta el servicio', null, '27cd8a51379e8b85cf798fd92219507952722fb1485ca16bfa3dbe04f23fe513', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '27cd8a51379e8b85cf798fd92219507952722fb1485ca16bfa3dbe04f23fe513')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La prohibición de reclamar.', false), ('B', 'La eliminación de barreras arquitectónicas y de comunicación.', true), ('C', 'La entrega sin identificación.', false), ('D', 'El cierre de las oficinas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los sistemas de pago que puede acordar el operador designado figura:', 'El art. 36 cita el franqueo en destino.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 36 franqueo destino Ley 43/2010', 'tales como el pago diferido, el franqueo en destino y el prepago', null, 'e521192ccb59a92f5609c99915e1c8e5af1d377b1ab2cb901ffcf515fea718ca', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e521192ccb59a92f5609c99915e1c8e5af1d377b1ab2cb901ffcf515fea718ca')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el trueque.', false), ('B', 'El franqueo en destino.', true), ('C', 'La gratuidad obligatoria de todos los envíos.', false), ('D', 'El pago exclusivo en aduana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También se rigen por la Ley 43/2010 los servicios de giro mediante los cuales:', 'El art. 1.3.b incluye el giro a través de la red postal pública.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.3.b Ley 43/2010 (giro)', 'Los servicios de giro mediante los cuales se ordenan pagos a personas físicas o jurídicas por cuenta y encargo de otras, a través de la red postal pública', null, '901eb5d7067e7f0e13aa9a97705b542ff5930adf7146f86ce385d7d6615f927f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '901eb5d7067e7f0e13aa9a97705b542ff5930adf7146f86ce385d7d6615f927f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se transportan solo paquetes sin pago.', false), ('B', 'Se ordenan pagos a personas físicas o jurídicas por cuenta y encargo de otras, a través de la red postal pública.', true), ('C', 'Se prestan únicamente servicios de mensajería urgente privada.', false), ('D', 'Se alquilan vehículos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El resguardo de admisión de un certificado debe hacer constar:', 'El art. 16 exige fecha y hora.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 hora Ley 43/2010', 'donde conste la fecha y hora de su presentación', null, '3333637d0aec65c381bfc298b73dd7dc4f1a71f3b182db23c04a57f40c0ec40c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3333637d0aec65c381bfc298b73dd7dc4f1a71f3b182db23c04a57f40c0ec40c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El contenido interno.', false), ('B', 'La fecha y hora de presentación.', true), ('C', 'Los datos de otros usuarios.', false), ('D', 'Solo el color del sobre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La exención de precio ligada a la Unión Postal Universal se aplica:', 'El art. 34.3.b remite a esos instrumentos.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.3.b alcance Ley 43/2010', 'con el alcance establecido en los instrumentos internacionales que hayan sido ratificados por España.', null, 'b3cc42ff451d6547fe584550a8eada087eb7ccd76463c8dc77726e412e0c22ed', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b3cc42ff451d6547fe584550a8eada087eb7ccd76463c8dc77726e412e0c22ed')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A cualquier envío comercial.', false), ('B', 'Con el alcance de los instrumentos internacionales ratificados por España.', true), ('C', 'Solo a paquetes de 30 kg.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además de la web de la Comisión, el operador puede publicar la información de servicios:', 'El art. 9.2 permite esa publicación adicional.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.2 web operador Ley 43/2010', 'los operadores podrán publicarla en su propia web o en las oficinas o puntos de atención al usuario.', null, '43bc364651f9de3d1b38b9dc740d68c14296cd917ea2f6f9079b609ea2c5eadc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '43bc364651f9de3d1b38b9dc740d68c14296cd917ea2f6f9079b609ea2c5eadc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en un periódico extranjero.', false), ('B', 'En su propia web o en oficinas y puntos de atención.', true), ('C', 'Nunca.', false), ('D', 'Únicamente en un boletín interno secreto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También pueden presentarse escritos a las Administraciones a través de operadores distintos del designado:', 'El art. 14 párrafo final lo admite en esos términos.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 otros operadores Ley 43/2010', 'a través de operadores postales distintos al operador designado para prestar el servicio postal universal en los términos que establece el artículo 38.4.e) de la Ley 30/1992', null, '6777c14619770752fa6af2cc9daee93231108fb101934c9086c2452e21bb3ef1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6777c14619770752fa6af2cc9daee93231108fb101934c9086c2452e21bb3ef1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún requisito legal.', false), ('B', 'En los términos de la normativa de procedimiento administrativo citada por la ley.', true), ('C', 'Solo si el escrito es un paquete comercial.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-lbc-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 10/2010, de prevención del blanqueo de capitales y de la financiación del terrorismo (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Ley 10/2010 se aplica, entre otros sujetos obligados, a:', 'El art. 2.1.j incluye expresamente esos servicios postales.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 2.1.j Ley 10/2010', 'Los servicios postales respecto de las actividades de giro o transferencia.', null, '421a1b21b55e25a61c628f39927ef95bc3e8c5bfd3bd6e23fe2d7e79cfa6df8a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '421a1b21b55e25a61c628f39927ef95bc3e8c5bfd3bd6e23fe2d7e79cfa6df8a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier particular que envíe una carta ordinaria.', false), ('B', 'Los servicios postales respecto de las actividades de giro o transferencia.', true), ('C', 'Solo las oficinas de turismo.', false), ('D', 'Únicamente los clubs deportivos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-premium-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para enviar un Paq Premium, Correos admite el pago:', 'La ficha oficial enumera esos medios.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Pago en oficina', 'Realiza el pago con tarjeta bancaria, PayPal, a través de una de nuestras oficinas, mediante un contrato con Correos o enviando el paquete en un sobre prepagado.', null, '36059c8d6b17d3d7074a824c921062bba4eac9b52c36ae51e628cbdafaa87828', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '36059c8d6b17d3d7074a824c921062bba4eac9b52c36ae51e628cbdafaa87828')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en criptomonedas.', false), ('B', 'Con tarjeta, PayPal, en oficina, mediante contrato o con sobre prepagado.', true), ('C', 'Únicamente en metálico al destinatario.', false), ('D', 'Sin ningún medio de pago.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-recibir-amp-v1 (8 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El apartado postal, según Correos, permite recibir correspondencia:', 'La página oficial de Recibir lo describe así.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal, domicilio', 'recibe tu correspondencia en cualquier parte del país, sin necesidad de tener domicilio o empadronamiento allí.', null, '2bf0a8bd0d942c2b38497473d89525be95972b2f83dbb04b138ec4b642b3a024', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2bf0a8bd0d942c2b38497473d89525be95972b2f83dbb04b138ec4b642b3a024')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo si se está empadronado en esa localidad.', false), ('B', 'En cualquier parte del país, sin necesidad de domicilio o empadronamiento allí.', true), ('C', 'Únicamente en el extranjero.', false), ('D', 'Solo para empresas públicas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un apartado postal admite, según Correos:', 'La ficha oficial fija el máximo de cinco titulares.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal, titulares', 'hasta un máximo de 5 titulares por Apartado, tanto personas físicas como jurídicas.', null, '30a5a4bf61ad7d26461233249cdc4125a95b17c0144e6b8894fc3da7ac0ff414', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '30a5a4bf61ad7d26461233249cdc4125a95b17c0144e6b8894fc3da7ac0ff414')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un único titular siempre.', false), ('B', 'Hasta un máximo de 5 titulares, personas físicas o jurídicas.', true), ('C', 'Un número ilimitado de titulares.', false), ('D', 'Solo personas jurídicas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un apartado postal, según Correos, puede usarse:', 'La ficha oficial lo permite en cualquier parte del país.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal, sin empadronamiento', 'sin necesidad de tener domicilio o empadronamiento allí.', null, '306d1bd5131125a262cf881e5faa5cd7a4f624fc5e47fb380bca0c5e893149c1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '306d1bd5131125a262cf881e5faa5cd7a4f624fc5e47fb380bca0c5e893149c1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo con empadronamiento en esa localidad.', false), ('B', 'Sin necesidad de domicilio o empadronamiento en ese lugar.', true), ('C', 'Únicamente por empresas públicas.', false), ('D', 'Solo en el extranjero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La suscripción del apartado postal es, según Correos:', 'La ficha oficial indica suscripción trimestral.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal, suscripción', 'suscripción trimestral al mejor precio.', null, 'aa63d9ebde549afdf89053de6173396205eaa85755e0dfec2cdad5ff93a13399', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'aa63d9ebde549afdf89053de6173396205eaa85755e0dfec2cdad5ff93a13399')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Diaria.', false), ('B', 'Trimestral.', true), ('C', 'Por horas.', false), ('D', 'Vitalicia sin renovación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El buzón de vacaciones puede contratarse, según Correos:', 'La página oficial indica de 1 a 14 semanas.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Buzón de vacaciones, duración', 'desde 1 a 14 semanas.', null, '59a336f4ce7738686bf16e8b68e1a9c34ed499f3f3739c3b321276f2148c4676', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '59a336f4ce7738686bf16e8b68e1a9c34ed499f3f3739c3b321276f2148c4676')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por un día.', false), ('B', 'Desde 1 a 14 semanas.', true), ('C', 'Únicamente por un año.', false), ('D', 'Solo en agosto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El buzón de vacaciones debe comenzar, según Correos:', 'La web oficial exige 72 horas.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Buzón de vacaciones, inicio', 'solo necesitamos que sea 72 horas después de la contratación.', null, '039ae6bcab20728ac8d01c2d234a49ee4dc810ecfb13bf0270521005c477c35e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '039ae6bcab20728ac8d01c2d234a49ee4dc810ecfb13bf0270521005c477c35e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el mismo instante de contratarlo.', false), ('B', '72 horas después de la contratación.', true), ('C', 'Un mes después.', false), ('D', 'Cuando lo decida el cartero sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre las oficinas, Correos indica que se pueden consultar:', 'La página de Recibir remite a esa información.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Oficinas de Correos', 'consulta las direcciones, teléfonos y horarios de la que estás buscando.', null, 'e92d8ecdf5975b598829bc3c5d6f75533d8a94ee36040bdb24040d187dd91c4a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e92d8ecdf5975b598829bc3c5d6f75533d8a94ee36040bdb24040d187dd91c4a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el nombre comercial.', false), ('B', 'Direcciones, teléfonos y horarios.', true), ('C', 'Únicamente el número de empleados.', false), ('D', 'Los datos de todos los apartados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Mientras dura el buzón de vacaciones, Correos indica que se pueden:', 'La ficha oficial lo permite durante el servicio.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Buzón de vacaciones, recogida ocasional', 'puedes recoger tus envíos ocasionalmente mientras el servicio está disponible.', null, 'e4ff237e4077c512614eb6eda2680584482809b3d99f8ddb0e2f1609c16dd83f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e4ff237e4077c512614eb6eda2680584482809b3d99f8ddb0e2f1609c16dd83f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir los envíos de otros usuarios.', false), ('B', 'Recoger los envíos ocasionalmente.', true), ('C', 'Cambiar el destinatario sin trámite.', false), ('D', 'Anular el secreto postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-citypaq-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Citypaq se presenta como solución para:', 'La página oficial de Citypaq lo define así.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, e-commerce', 'recoger, enviar o devolver tus paquetes a través de nuestras taquillas inteligentes.', null, '46074466618d881553c5ef24afd21f470cbc7452834ef2614ab0806a10df3ade', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '46074466618d881553c5ef24afd21f470cbc7452834ef2614ab0806a10df3ade')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo telegramas.', false), ('B', 'Recoger, enviar o devolver paquetes en taquillas inteligentes.', true), ('C', 'Únicamente giros postales.', false), ('D', 'Solo correo interno.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-enviar-amp-v1 (14 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío en frío de Correos, según su web:', 'La página oficial de Enviar lo describe así.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío en frío, control', 'controlamos a tiempo real la cadena de frío.', null, '84ded47721605bc01cc46d2c5d3f81ca4b3893599f51f8c760c00e58e90fe38f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '84ded47721605bc01cc46d2c5d3f81ca4b3893599f51f8c760c00e58e90fe38f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No controla la temperatura.', false), ('B', 'Controla a tiempo real la cadena de frío del envío.', true), ('C', 'Solo sirve para documentos.', false), ('D', 'Es un servicio exclusivo de Citypaq.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Maleta, según Correos, permite enviar:', 'La web oficial indica cinco bultos y más de 230 destinos.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Maleta, bultos', 'envía hasta cinco bultos entre más de 230 destinos nacionales, tanto equipaje convencional como especial.', null, '4c7728bcb068fd188d22c9090e37a851a2c0f05e76acda0cb5b743ca5b1f764a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4c7728bcb068fd188d22c9090e37a851a2c0f05e76acda0cb5b743ca5b1f764a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un solo sobre de documentos.', false), ('B', 'Hasta cinco bultos entre más de 230 destinos nacionales.', true), ('C', 'Únicamente bicicletas.', false), ('D', 'Solo envíos internacionales fuera de Europa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Maleta entrega el equipaje, según Correos:', 'La ficha oficial indica 24-48 horas.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Maleta, plazo', 'te hacemos entrega de tu equipaje entre las 24 - 48 horas siguientes a su admisión.', null, '9c996a6ac284284a8fd8940c278e5ebc1e7319d0509619c05b206721f397b1b4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9c996a6ac284284a8fd8940c278e5ebc1e7319d0509619c05b206721f397b1b4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En 10 a 15 días.', false), ('B', 'Entre las 24 y 48 horas siguientes a su admisión.', true), ('C', 'Solo en un mes.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Con Paq Maleta, Correos indica que:', 'La web oficial destaca la recogida a domicilio.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Maleta, recogida', 'podemos recoger tus pertenencias donde quieras.', null, 'f2839059bb7d0661d5b1b43491e2f12ff25e39fbf2d143c65688df3a0ed5f06c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f2839059bb7d0661d5b1b43491e2f12ff25e39fbf2d143c65688df3a0ed5f06c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Hay que llevar siempre el equipaje a una oficina.', false), ('B', 'Pueden recoger las pertenencias donde el cliente quiera.', true), ('C', 'Solo se admite en aeropuertos.', false), ('D', 'No hay recogida.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Bicicleta, según Correos:', 'La ficha oficial lo indica.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Bicicleta, oficinas', 'desde Correos la recogemos y entregamos en cualquiera de nuestras oficinas.', null, 'd1f404e5123fcf04a6e4dcaad8b7d30d58e00ba902fe0e871daaa65b818440ed', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd1f404e5123fcf04a6e4dcaad8b7d30d58e00ba902fe0e871daaa65b818440ed')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo entrega en Citypaq de Canarias.', false), ('B', 'Recoge y entrega la bicicleta en cualquiera de sus oficinas.', true), ('C', 'No admite embalaje.', false), ('D', 'Es un servicio solo internacional.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Bicicleta puede enviarse, según Correos:', 'La web oficial indica destinos nacionales y embalajes especializados.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Bicicleta, destinos', 'puedes enviarla a todos los destinos nacionales con total garantía con nuestros embalajes especializados', null, '444ffd9c6dab620991c12913d5c0a429e3b5a43434afe50b4ef84527147bfd92', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '444ffd9c6dab620991c12913d5c0a429e3b5a43434afe50b4ef84527147bfd92')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a una provincia.', false), ('B', 'A todos los destinos nacionales, con embalajes especializados.', true), ('C', 'Únicamente al extranjero.', false), ('D', 'Solo dentro de la misma ciudad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La web de Correos agrupa los envíos internacionales, entre otras opciones, en:', 'La página de Enviar muestra esas tres modalidades.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envíos internacionales, rapidez', 'Envío rápido. Envíos a cualquier parte del mundo en el menor tiempo posible.', null, 'c6d43f4c28c77679bfcb8abcb092bbd66b12cab2786757feb9acf1ba670a5a5b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c6d43f4c28c77679bfcb8abcb092bbd66b12cab2786757feb9acf1ba670a5a5b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo telegramas.', false), ('B', 'Envío rápido, envío económico y envío ligero.', true), ('C', 'Únicamente valija diplomática.', false), ('D', 'Solo correo interno de empresa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para exportar mercancías, Correos remite a información sobre:', 'La página de Enviar incluye ese apartado para empresas y autónomos.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Gestión aduanera empresas', 'Infórmate aquí de todo lo que necesitas para la gestión de aduanas durante la exportación de mercancías.', null, 'd8930e8d3a976c40a839e5ec9d6108642b5099c9439c6735a2c1b590f0609a0c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd8930e8d3a976c40a839e5ec9d6108642b5099c9439c6735a2c1b590f0609a0c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el permiso de conducir.', false), ('B', 'La gestión de aduanas durante la exportación.', true), ('C', 'Únicamente el convenio colectivo.', false), ('D', 'El temario de Mossos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Maleta admite, según Correos:', 'La web oficial menciona ambos tipos de equipaje.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Maleta, equipaje especial', 'tanto equipaje convencional como especial.', null, '279c6bf54826ac6da172595fd81256cb7ce19c03d8f741b0ed600527ed0fd7f9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '279c6bf54826ac6da172595fd81256cb7ce19c03d8f741b0ed600527ed0fd7f9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo cartas.', false), ('B', 'Equipaje convencional y especial.', true), ('C', 'Únicamente documentos sin embalaje.', false), ('D', 'Solo mercancías peligrosas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para devolver un paquete, Correos pide:', 'La página de Enviar lo indica.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Devoluciones, confirmación', 'Espera a recibir la confirmación de devolución y después accede a nuestro portal de devoluciones para iniciar el proceso.', null, '265f87b430b6a7bcfe77833009e9f84790d724401e798d459b0d22fcbb72317a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '265f87b430b6a7bcfe77833009e9f84790d724401e798d459b0d22fcbb72317a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dejarlo en cualquier portal.', false), ('B', 'Esperar la confirmación de devolución antes de iniciar el proceso en el portal.', true), ('C', 'Enviarlo sin código.', false), ('D', 'Entregarlo al destinatario original.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La web de Correos permite consultar:', 'La página de Enviar ofrece esa consulta.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Zonas internacionales, consulta ampliación', '¿Quieres conocer a qué zona internacional corresponde el destino de tu envío?', null, 'ffcc648e2ae1ab78fc73f21df7d7dbb9769a593d6e94515dd8111f80def88c6a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ffcc648e2ae1ab78fc73f21df7d7dbb9769a593d6e94515dd8111f80def88c6a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los datos de todos los usuarios.', false), ('B', 'A qué zona internacional corresponde el destino de un envío.', true), ('C', 'El contenido de envíos ajenos.', false), ('D', 'Las claves de Citypaq de terceros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre documentos internacionales, Correos indica que se puede elegir:', 'La página de Enviar lo indica.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Documentos internacionales, necesidades', 'Elige la opción que más se adapte a tus necesidades.', null, 'ae4d909c04eb3db9fd33ac061c97e64fbdda527003bd6bc32b39ca98c90087e3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ae4d909c04eb3db9fd33ac061c97e64fbdda527003bd6bc32b39ca98c90087e3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo un producto sin alternativas.', false), ('B', 'La opción que más se adapte a las necesidades del envío.', true), ('C', 'Únicamente el envío sin dirección.', false), ('D', 'Solo el giro postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre los paquetes, la página de Enviar destaca:', 'La web oficial resume esas características.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paquetes, flexibilidad', 'Económicos: Envíos al mejor precio. Rápidos: Decide cuándo quieres que te llegue. Flexible: Gran variedad de productos.', null, '3da7af2be4f7dfa4c124afae786211b680b8ec499df2e44bef7a65f3f12ecaa9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3da7af2be4f7dfa4c124afae786211b680b8ec499df2e44bef7a65f3f12ecaa9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un único producto sin opciones.', false), ('B', 'Envíos económicos, la posibilidad de decidir cuándo llega y variedad de productos.', true), ('C', 'Solo envíos sin seguimiento.', false), ('D', 'Únicamente cartas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío económico internacional, según Correos, permite llegar:', 'La página de Enviar lo indica.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío económico internacional', 'A cualquier lugar a bajo precio', null, 'e5290675ae958ebf58a6e915780eb131bcded8143e52a2ffa0249b5368f202c4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e5290675ae958ebf58a6e915780eb131bcded8143e52a2ffa0249b5368f202c4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a una provincia española.', false), ('B', 'A cualquier lugar a bajo precio.', true), ('C', 'Únicamente a Andorra.', false), ('D', 'Solo a capitales de provincia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-l43-amp-v1 (10 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También es correo transfronterizo el que tiene origen o destino:', 'El art. 3.6 incluye Estados de la UE y países terceros.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.6 país tercero Ley 43/2010', 'un país tercero.', null, '65d39122cdfbe5add2ff682fe9ee918f3d67d2b6d32caede3107ce0b5922fbb5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '65d39122cdfbe5add2ff682fe9ee918f3d67d2b6d32caede3107ce0b5922fbb5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En otra provincia española.', false), ('B', 'En un país tercero.', true), ('C', 'Solo en la misma oficina.', false), ('D', 'En un apartado de la misma ciudad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las actividades del servicio postal universal se prestan, según el artículo 21.1:', 'El art. 21.1 habla de régimen ordinario.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.1 régimen ordinario Ley 43/2010', 'en régimen ordinario de:', null, '4eae9d379e024fd16dcde6cd9101dacaafc2096b9b0af967aac00a6339e1cbd3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4eae9d379e024fd16dcde6cd9101dacaafc2096b9b0af967aac00a6339e1cbd3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo de forma ocasional.', false), ('B', 'En régimen ordinario.', true), ('C', 'Únicamente bajo petición judicial.', false), ('D', 'Solo en días festivos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las inspecciones aduaneras y de blanqueo se mantienen para:', 'El art. 6.4 fija esa finalidad.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.4 productos prohibidos Ley 43/2010', 'con el fin de detectar la presencia de productos prohibidos.', null, 'c4ffeaac62b2c2b66b8ed10de8cfbe29895d7680893e7b1bb7ff0a7df8478a6f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c4ffeaac62b2c2b66b8ed10de8cfbe29895d7680893e7b1bb7ff0a7df8478a6f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Publicar el contenido de las cartas.', false), ('B', 'Detectar la presencia de productos prohibidos.', true), ('C', 'Anular el secreto postal en todo caso.', false), ('D', 'Entregar envíos a cualquier persona.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El incumplimiento de los objetivos de plazos del servicio universal:', 'El art. 25 prevé esa sanción.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 25 sanción plazos Ley 43/2010', 'el incumplimiento en los objetivos fijados podrá ser sancionado de conformidad con lo previsto en el Título VII de la presente ley.', null, 'e28a7068ca56b4a545e109585610e4b88937f655cf7d486334b599fc0aab4e82', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e28a7068ca56b4a545e109585610e4b88937f655cf7d486334b599fc0aab4e82')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No tiene ninguna consecuencia.', false), ('B', 'Puede sancionarse conforme al título VII de la ley.', true), ('C', 'Solo lo decide el destinatario.', false), ('D', 'Obliga a cerrar la red.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además del servicio universal, el objeto de la Ley 43/2010 incluye:', 'El art. 1.1 cita la libre competencia.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.1 libre competencia Ley 43/2010', 'y de asegurar la libre competencia en el sector', null, 'f6992a1dfffec535a3e4a279ad7519573fb8052a034741996c67ea55a6ae49fe', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f6992a1dfffec535a3e4a279ad7519573fb8052a034741996c67ea55a6ae49fe')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Suprimir toda competencia.', false), ('B', 'Asegurar la libre competencia en el sector.', true), ('C', 'Crear un monopolio municipal.', false), ('D', 'Eliminar los derechos de los usuarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio postal universal incluye también:', 'El art. 21.1 último párrafo incluye esos accesorios.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.1 certificado Ley 43/2010', 'El servicio postal universal incluirá, igualmente, la prestación de los servicios de certificado y valor declarado, accesorios de los envíos contemplados en este apartado.', null, 'f99779e7277e1e7ddbd7f4df3cad84d2c9027911cd209de05c716eb50f51a636', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f99779e7277e1e7ddbd7f4df3cad84d2c9027911cd209de05c716eb50f51a636')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la venta de sellos.', false), ('B', 'Los servicios de certificado y valor declarado, accesorios de los envíos del artículo 21.1.', true), ('C', 'Únicamente el giro internacional.', false), ('D', 'El transporte de viajeros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Pueden admitirse en el servicio universal los envíos cuya circulación:', 'El art. 21.2 exige que la circulación no esté prohibida.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.2 circulación Ley 43/2010', 'y los restantes cuya circulación no esté prohibida', null, 'ff7244e23ad471163c30d9bbc3acbf09bb788b616a91b6be0ae2ae07b29ea6e8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ff7244e23ad471163c30d9bbc3acbf09bb788b616a91b6be0ae2ae07b29ea6e8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Esté prohibida.', false), ('B', 'No esté prohibida, en las modalidades del artículo 21.1.', true), ('C', 'No tenga destinatario.', false), ('D', 'Solo sea interna de una empresa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las dimensiones de los envíos admisibles se toman de normas que:', 'Los arts. 3.2 y 23 remiten a esa incorporación.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 UPU Derecho español Ley 43/2010', 'las establecidas en las normas que incorporen al Derecho español las aprobadas por la Unión Postal Universal.', null, '781da492d6d954f6ca5e6935bad0fdecca5954a607a230976d2ee04bd7673d67', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '781da492d6d954f6ca5e6935bad0fdecca5954a607a230976d2ee04bd7673d67')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Fija cada destinatario.', false), ('B', 'Incorporan al Derecho español las aprobadas por la Unión Postal Universal.', true), ('C', 'Decide el cartero cada día.', false), ('D', 'No existen.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los paquetes postales son envío postal:', 'El art. 3.2 no limita el peso en la definición de envío postal.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 peso Ley 43/2010', 'los paquetes postales que contengan mercancías con o sin valor comercial, cualquiera que sea su peso.', null, '7e553074e9ed3949d46c37c4e1a4addb0dbf2b1ab8d951ca21005772059ccef7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7e553074e9ed3949d46c37c4e1a4addb0dbf2b1ab8d951ca21005772059ccef7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo si pesan menos de 2 kg.', false), ('B', 'Cualquiera que sea su peso.', true), ('C', 'Solo si superan 20 kg.', false), ('D', 'Nunca si contienen mercancías.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Gobierno puede imponer obligaciones de servicio público al operador designado para:', 'El art. 22.5 cita expresamente los procesos electorales.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.5 procesos electorales', 'o sea necesario para salvaguardar el normal desarrollo de los procesos electorales, de conformidad con lo dispuesto en la normativa que regula el régimen electoral general.', null, '46535020dbf4a56d5fa53f15fbd1622f484bb2e2de85f17a0297bc61522e736e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '46535020dbf4a56d5fa53f15fbd1622f484bb2e2de85f17a0297bc61522e736e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Favorecer a un competidor.', false), ('B', 'Salvaguardar el normal desarrollo de los procesos electorales.', true), ('C', 'Cerrar la red rural.', false), ('D', 'Eliminar el servicio universal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-paq-amp-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Envíos nacionales (particulares)', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Tarifa Plana cubre, según Correos:', 'La ficha oficial lo indica.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Tarifa Plana, destinos', 'Flexible: envíos nacionales y Portugal.', null, 'c38617c3a951c2653a4328f7c1c04e94b007532a8e5340fce3b1ca922d44eb1f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c38617c3a951c2653a4328f7c1c04e94b007532a8e5340fce3b1ca922d44eb1f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Andorra.', false), ('B', 'Envíos nacionales y Portugal.', true), ('C', 'Únicamente Canarias.', false), ('D', 'Solo Ceuta y Melilla.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Servicio Especial de Paquetería publica, para hasta 20 kg, una dimensión de:', 'Así figura en la página oficial de envíos nacionales.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Servicio Especial, 20 kg', 'Hasta 20 kg Dimensión: 55x55x39', null, '26439942c1b272e5bc94fd6667285e312ae9a5ec3a179fa1a00bac3b02f02e20', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '26439942c1b272e5bc94fd6667285e312ae9a5ec3a179fa1a00bac3b02f02e20')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '30x20x20.', false), ('B', '55x55x39.', true), ('C', '10x10x10.', false), ('D', '120x120x120.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Estándar, según Correos, permite tener el envío:', 'La ficha oficial destaca el seguimiento.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, seguimiento', 'tu envío localizado en todo momento.', null, '7ab23b156f800f0a208d610b45c52371277c7b79a29bf4f7cff179f9038ebbe9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7ab23b156f800f0a208d610b45c52371277c7b79a29bf4f7cff179f9038ebbe9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ninguna localización.', false), ('B', 'Localizado en todo momento.', true), ('C', 'Solo localizado en aduana.', false), ('D', 'Localizado únicamente al año siguiente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-premium-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium, según su ficha, cubre:', 'La ficha oficial indica esos destinos.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, destinos nacionales', 'para envíos nacionales, Andorra y Portugal (peninsular).', null, '75ec8f4edad90907b6daad78f44af7d79c816e33396f2aaf3b07756fb1c0e49e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '75ec8f4edad90907b6daad78f44af7d79c816e33396f2aaf3b07756fb1c0e49e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Ceuta.', false), ('B', 'Envíos nacionales, Andorra y Portugal peninsular.', true), ('C', 'Únicamente Asia.', false), ('D', 'Solo envíos sin dirección.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si Correos no cumple los plazos de Paq Premium, la ficha oficial indica que:', 'La ficha de Paq Premium lo garantiza.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, plazos incumplidos', 'Si no cumplimos los plazos, te devolvemos la tarifa abonada.', null, '2022eca41d913722c4ccd31ff8056e4be894a8841b9fae244b771af6ee4ff65f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2022eca41d913722c4ccd31ff8056e4be894a8841b9fae244b771af6ee4ff65f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No hay ninguna consecuencia.', false), ('B', 'Se devuelve la tarifa abonada.', true), ('C', 'Se duplica el precio.', false), ('D', 'Se anula el secreto postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-bases-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El programa oficial dedica un tema específico a:', 'El Anexo III de 14/10/2022 incluye ese tema 11.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 11 título', 'Internacionalización y Aduanas', null, 'b3d002f96444320c59bc6e07c703a63e9eb6d945ee44f8a2cdf2a0039106fb45', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b3d002f96444320c59bc6e07c703a63e9eb6d945ee44f8a2cdf2a0039106fb45')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo filatelia.', false), ('B', 'Internacionalización y aduanas.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo el Código de Circulación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 12 del programa oficial incluye, además de protección de datos:', 'El Anexo III de 14/10/2022 cita esos contenidos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 12 ciberseguridad', 'Seguridad de la Información y Ciberseguridad', null, '4e19176ae32817c913f1836f267c5b8876ebb64d4a8c759a39ef9f7fba0687bd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4e19176ae32817c913f1836f267c5b8876ebb64d4a8c759a39ef9f7fba0687bd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo filatelia.', false), ('B', 'Seguridad de la información y ciberseguridad.', true), ('C', 'Únicamente aduanas.', false), ('D', 'Solo el Código de Circulación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-citypaq-amp-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para depositar el envío en Citypaq, el usuario:', 'La página oficial describe ambos modos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, código lector', 'Pasa el código de tu móvil por el lector de la taquilla o introdúcelo de forma manual.', null, 'c19567e4160f06403b20d9eb75ca0cd5f36e20e7eb6dd8258f9aa8692a328708', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c19567e4160f06403b20d9eb75ca0cd5f36e20e7eb6dd8258f9aa8692a328708')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Deja el paquete fuera de la taquilla.', false), ('B', 'Pasa el código del móvil por el lector o lo introduce de forma manual.', true), ('C', 'Entrega el paquete a cualquier persona.', false), ('D', 'Espera a que se abra sin código.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la pantalla de Citypaq se pueden encontrar:', 'La FAQ oficial de Citypaq lo indica.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, 9 caracteres', 'en la pantalla de Citypaq podrás encontrar los 9 caracteres que necesitas para guardarlos como favorito.', null, '5bbb035a7f5b2b4138abf9d34468a6b4b608b72a423b2fcf8dbc6f5ecd09701c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5bbb035a7f5b2b4138abf9d34468a6b4b608b72a423b2fcf8dbc6f5ecd09701c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El DNI de todos los usuarios.', false), ('B', 'Los 9 caracteres para guardar la taquilla como favorita.', true), ('C', 'Las claves de otros envíos.', false), ('D', 'El contenido de los paquetes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para determinar las medidas en Citypaq, Correos pide:', 'La página oficial lo indica.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, embalaje previo', 'no olvides embalar antes el paquete', null, '0ed5a8646cb76e9dc61e883a6891e90734e85b6f7a5c8a8e4de6269fb7cb43fc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0ed5a8646cb76e9dc61e883a6891e90734e85b6f7a5c8a8e4de6269fb7cb43fc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Medir el objeto sin embalar.', false), ('B', 'Embalar antes el paquete.', true), ('C', 'No usar embalaje.', false), ('D', 'Medir solo el peso volumétrico del destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Una vez Correos tiene el paquete de Citypaq, la web oficial indica que se puede:', 'La página de Citypaq lo indica.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, seguimiento app', 'podrás hacer seguimiento a través de la web y la app de Correos.', null, '75197b4210681eac6fb05735cd0a518cac1928873124737fc7f8f7e9c06c59a2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '75197b4210681eac6fb05735cd0a518cac1928873124737fc7f8f7e9c06c59a2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo esperar sin información.', false), ('B', 'Hacer seguimiento a través de la web y la app de Correos.', true), ('C', 'Abrir el paquete en la taquilla ajena.', false), ('D', 'Cambiar el destinatario sin trámite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para Citypaq, al enviar, Correos indica que solo está disponible:', 'La página oficial lo indica al elegir tipo de entrega.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, entrega Paq', 'para Citypaq solo está disponible la entrega con Paq.', null, '5246869a7461ea26ba1f0e714bd012fd51bfa8493573d104139cbe25e52ed414', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5246869a7461ea26ba1f0e714bd012fd51bfa8493573d104139cbe25e52ed414')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier producto internacional.', false), ('B', 'La entrega con Paq.', true), ('C', 'Solo el telegrama.', false), ('D', 'Únicamente el giro postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-enviar-amp-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información de gestión aduanera de Correos se dirige, según la web:', 'La página de Enviar lo plantea así.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Exportación, autónomos', '¿Eres una empresa o autónomo y vas a realizar un envío al extranjero?', null, '6eedbde8992f6d6881e240c96357eb4e97268a79fb55e492efb2fabd2443075e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6eedbde8992f6d6881e240c96357eb4e97268a79fb55e492efb2fabd2443075e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a particulares sin actividad.', false), ('B', 'A empresas o autónomos que envían mercancías al extranjero.', true), ('C', 'Únicamente a empleados de Correos.', false), ('D', 'Solo a destinatarios nacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Antes de enviar, Correos recomienda revisar:', 'Las páginas de envío enlazan la guía de peso y medidas.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Guía de peso y medidas', 'revisa aquí que cumpla con las medidas y pesos adecuados.', null, '4f79a96264b699c37910082a36ea5aaba8f494bb8e2cf4c953384ddd59b1eced', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4f79a96264b699c37910082a36ea5aaba8f494bb8e2cf4c953384ddd59b1eced')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el parte meteorológico.', false), ('B', 'Que el envío cumpla las medidas y pesos adecuados.', true), ('C', 'Únicamente el convenio colectivo.', false), ('D', 'El listado de oposiciones.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si hay dudas sobre cómo preparar el paquete, Correos ofrece:', 'Las páginas de envío incluyen esos consejos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Embalaje, consejos', 'Aquí te contamos todo para que consigas un embalaje perfecto.', null, '996b82cfc7dc5c2b6ed78c0ca4d90fd69b9fb66eeac5a96e7d98427c7b1c0871', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '996b82cfc7dc5c2b6ed78c0ca4d90fd69b9fb66eeac5a96e7d98427c7b1c0871')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna orientación.', false), ('B', 'Consejos para un buen embalaje.', true), ('C', 'Solo un número de cuenta.', false), ('D', 'La obligación de usar un único sobre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Correos ofrece consultar:', 'Las páginas de envío enlazan esa información.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Coberturas y garantías', 'Aquí podrás consultar las garantías y coberturas que incluye tu envío.', null, 'ca0619dceb2e40a5fb48ab0259a9739da2b0dce633669ca4884ed705cc21fe57', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ca0619dceb2e40a5fb48ab0259a9739da2b0dce633669ca4884ed705cc21fe57')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el horario de una oficina.', false), ('B', 'Las coberturas y garantías que incluye el envío.', true), ('C', 'Únicamente el convenio colectivo.', false), ('D', 'Los datos de otros clientes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-l43-amp-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Son puntos de acceso a la red postal, entre otros:', 'El art. 3.13 enumera esas instalaciones del operador designado.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.13 Ley 43/2010', 'tales como los centros de admisión masiva, las oficinas, estafetas y buzones a disposición del público.', null, 'd61c9dcc95a5fbaff5df85f15db134d00bc58906e27337dac3b88ff274b73653', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd61c9dcc95a5fbaff5df85f15db134d00bc58906e27337dac3b88ff274b73653')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier comercio sin convenio.', false), ('B', 'Oficinas, estafetas y buzones a disposición del público, y centros de admisión masiva.', true), ('C', 'Solo los domicilios particulares.', false), ('D', 'Únicamente las aduanas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El límite de peso de los paquetes del servicio postal universal es:', 'El art. 21.1.b fija veinte kilogramos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.1.b peso universal Ley 43/2010', 'de hasta veinte kilogramos de peso.', null, 'ac9a3a35011b99bf8c16d71e37fecf1607656bb18487f07bcab40b11ff7dc72d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ac9a3a35011b99bf8c16d71e37fecf1607656bb18487f07bcab40b11ff7dc72d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2 kg.', false), ('B', '20 kg.', true), ('C', '100 kg.', false), ('D', 'No hay límite en la ley.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La prohibición de facilitar datos postales alcanza a:', 'El art. 7.1 enumera esos datos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 7.1 existencia Ley 43/2010', 'ningún dato relativo a la existencia del envío postal, a su clase, a sus circunstancias exteriores, a la identidad del remitente y del destinatario, ni a sus direcciones.', null, '75bfcb22834df8767db4d2e17e9db4c9044a296015424a196d53c10974a437c6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '75bfcb22834df8767db4d2e17e9db4c9044a296015424a196d53c10974a437c6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el precio del sello.', false), ('B', 'La existencia del envío, su clase y las direcciones de remitente y destinatario.', true), ('C', 'El horario publicado de la oficina.', false), ('D', 'Los productos de la web pública.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El artículo 5 de la Ley 43/2010 cita, además de la Constitución:', 'El art. 5 remite a ese precepto.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 5 LECrim Ley 43/2010', 'y en el artículo 579 de la Ley de Enjuiciamiento Criminal.', null, 'e70bba12ec045a43dd6b912cf64bc35708b9d93975b4806c1dcc8f3b4ecfa43a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e70bba12ec045a43dd6b912cf64bc35708b9d93975b4806c1dcc8f3b4ecfa43a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Código de Circulación.', false), ('B', 'El artículo 579 de la Ley de Enjuiciamiento Criminal.', true), ('C', 'Solo un convenio privado.', false), ('D', 'La Ley de Aguas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La recogida mínima en puntos de acceso se exige:', 'El art. 23.a fija esa frecuencia.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.a laborables Ley 43/2010', 'todos los días laborables, de lunes a viernes', null, '563ad0fde2a836548c94549cb5aa30f1e3f4c300ae16ffd4251be465cebd591d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '563ad0fde2a836548c94549cb5aa30f1e3f4c300ae16ffd4251be465cebd591d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una vez al mes.', false), ('B', 'Todos los días laborables, de lunes a viernes.', true), ('C', 'Solo en festivos.', false), ('D', 'Únicamente en capitales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También son medios de franqueo las estampillas expedidas por:', 'El art. 3.7 las incluye.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 estampillas Ley 43/2010', 'las estampillas de franqueo expedidas por distribuidoras automáticas instaladas por el operador designado', null, '4cd504b1642eab369d2cae3b30a784d2a48c1e86a5249746c95695ce1e0a7dd0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4cd504b1642eab369d2cae3b30a784d2a48c1e86a5249746c95695ce1e0a7dd0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier particular.', false), ('B', 'Distribuidoras automáticas instaladas por el operador designado.', true), ('C', 'Solo el destinatario.', false), ('D', 'Cualquier comercio sin relación con Correos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-premium-amp-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium, según su ficha, incluye destinos en:', 'La ficha oficial cita Portugal peninsular.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, Portugal peninsular', 'Cerca de ti: para envíos nacionales, Andorra y Portugal peninsular.', null, 'dcd0a147f0bb616eadbe89c40c2079a71a386eb8f9ad6bad851d0f46b070d9c1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'dcd0a147f0bb616eadbe89c40c2079a71a386eb8f9ad6bad851d0f46b070d9c1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Asia.', false), ('B', 'Portugal peninsular, además de España y Andorra.', true), ('C', 'Únicamente América.', false), ('D', 'Solo Ceuta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Correos calcula el peso volumétrico con la fórmula:', 'La ficha oficial de Paq Premium publica esa fórmula y el criterio 167 kg/m3.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Peso volumétrico, fórmula', 'largo x alto x ancho en cm / 6.000.', null, 'ab3a6a72911439f69ffeac408126e78d75739c2f7cedc8c9808b5543d6d9c3dc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ab3a6a72911439f69ffeac408126e78d75739c2f7cedc8c9808b5543d6d9c3dc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Peso real × 2.', false), ('B', 'Largo × alto × ancho en cm / 6.000.', true), ('C', 'Solo el peso real, sin medidas.', false), ('D', 'El código postal dividido por 10.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Como máximo, una caja de Paq Premium debe cumplir:', 'La ficha oficial fija esas medidas.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Medidas máximas caja', 'Caja: Largo + Alto + Ancho = 240 cm, sin que ninguna supere los 120 cm.', null, '487cca51d2a01890e9f8a187915fe8d3aa501ed3f5824e31538bb85bb10613e9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '487cca51d2a01890e9f8a187915fe8d3aa501ed3f5824e31538bb85bb10613e9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier medida sin límite.', false), ('B', 'Largo + alto + ancho = 240 cm, sin que ninguna supere los 120 cm.', true), ('C', 'Solo 10 cm de lado.', false), ('D', 'Un metro cúbico exacto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Como mínimo, una caja de Paq Premium debe medir:', 'La ficha oficial indica 10 x 14,5 cm.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Medidas mínimas caja', 'Caja: 10 x 14,5 cm.', null, '925869dfc1aaa1f801ac7546ffa2b7e7bf9f620dc76f4561f4e2be81ed11d5a6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '925869dfc1aaa1f801ac7546ffa2b7e7bf9f620dc76f4561f4e2be81ed11d5a6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '1 x 1 cm.', false), ('B', '10 x 14,5 cm.', true), ('C', '50 x 50 cm.', false), ('D', 'No hay mínimo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En un rollo o tubo de Paq Premium, el largo no puede superar:', 'La ficha oficial fija esas medidas.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Rollo o tubo', 'el largo no puede superar los 120 cm y el diámetro 30 cm.', null, '8fc9f0fde514c7afaca1d7aa4bc22d893de8860f40e60bfa2ad5bf83e0ac7bf9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8fc9f0fde514c7afaca1d7aa4bc22d893de8860f40e60bfa2ad5bf83e0ac7bf9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '10 cm.', false), ('B', '120 cm, y el diámetro 30 cm.', true), ('C', '5 metros.', false), ('D', 'No hay límite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium permite elegir franja horaria, por ejemplo:', 'La ficha oficial enumera esas franjas, con disponibilidad limitada a ciertas poblaciones.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Franjas horarias', 'De 9:00 a 12:00', null, '5a712bf906adfa5516fe7d01f14eadbbde09c238835f2915a61bee3ca4cdbecb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5a712bf906adfa5516fe7d01f14eadbbde09c238835f2915a61bee3ca4cdbecb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo de madrugada.', false), ('B', 'De 9:00 a 12:00, de 12:00 a 15:00, de 15:00 a 18:00 o de 18:00 a 21:00.', true), ('C', 'Únicamente un día a la semana.', false), ('D', 'Sin ninguna franja.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La prueba de entrega electrónica de Paq Premium es:', 'La ficha oficial describe el PDF con firma y sello de tiempo.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'PEE', 'Justificante de la entrega certificado, firmado electrónicamente con sello de tiempo y con el detalle de la firma del destinatario, enviado mediante un archivo PDF.', null, '7d35c7931a0dfaa8f8692700c74bb76911c3834edf23bdec2407dd23be3a134d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7d35c7931a0dfaa8f8692700c74bb76911c3834edf23bdec2407dd23be3a134d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un SMS sin valor.', false), ('B', 'Un justificante digital de la entrega certificada, firmado electrónicamente con sello de tiempo.', true), ('C', 'Una autorización para abrir el envío.', false), ('D', 'Un sello de franqueo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-recibir-amp-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre el IVA de importación de compras fuera de la UE, Correos:', 'La página de Recibir lo advierte y remite a más información.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'IVA importación, más información', '¿Quieres saber más sobre esta normativa?', null, '55e70df40074005d1b36fcfad99111bb255a5ccaa884105ee1e8a224cc52c0bc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '55e70df40074005d1b36fcfad99111bb255a5ccaa884105ee1e8a224cc52c0bc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Niega que exista.', false), ('B', 'Invita a consultar la normativa en su web de recibir.', true), ('C', 'Obliga a pagar en el buzón.', false), ('D', 'Lo aplica solo a cartas nacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El reenvío postal, según Correos:', 'La ficha oficial indica reenvíos diarios.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío, frecuencia', 'realizamos reenvíos a diario para que dispongas de tu correspondencia cuando la necesitas.', null, '6fad0ea0a118a37a9c2cddb5298b6e489c1a4ccfc99f5552410e7131478f23df', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6fad0ea0a118a37a9c2cddb5298b6e489c1a4ccfc99f5552410e7131478f23df')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se hace una vez al año.', false), ('B', 'Se realiza a diario.', true), ('C', 'Solo se hace en agosto.', false), ('D', 'No incluye correspondencia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El aviso de llegada, según Correos, es:', 'La FAQ oficial de Recibir lo define así.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Aviso de llegada, definición', 'El Aviso de Llegada es un documento informativo para el destinatario de un envío.', null, '0bc4047d1bfcad8d85f49c1ea7b8549b065576bca36bc636ea7ffffa2bb19c5c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0bc4047d1bfcad8d85f49c1ea7b8549b065576bca36bc636ea7ffffa2bb19c5c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una factura del destinatario.', false), ('B', 'Un documento informativo que el cartero deposita en el buzón si no encuentra al destinatario.', true), ('C', 'Una autorización judicial.', false), ('D', 'Un sello de franqueo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En el aviso de llegada figuran, entre otros datos:', 'La FAQ oficial enumera esos datos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Aviso de llegada, datos', 'se encuentra el número de envío, cuál es su origen, quién es el remitente y la fecha en la que se ha intentado realizar la entrega.', null, 'ed358415df97b3563411e76b8719bfa2a3505c268c59705ce95fa31adb0376ed', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ed358415df97b3563411e76b8719bfa2a3505c268c59705ce95fa31adb0376ed')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el color del sobre.', false), ('B', 'El número de envío, el origen, el remitente y la fecha del intento de entrega.', true), ('C', 'El contenido interno.', false), ('D', 'Los datos de todos los vecinos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El SMS o email de aviso de llegada:', 'La FAQ oficial lo indica.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'SMS de aviso', 'Este SMS o email sustituye al Aviso de Llegada tradicional', null, '5cb463cb60f31c8874077b31ce28b43d0e32233e6f8ef83ab93e8f0fae9d1a90', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5cb463cb60f31c8874077b31ce28b43d0e32233e6f8ef83ab93e8f0fae9d1a90')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sustituye al DNI.', false), ('B', 'Sustituye al aviso de llegada tradicional cuando no ha sido posible la entrega.', true), ('C', 'Anula el envío.', false), ('D', 'Permite abrir el paquete.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no se va a estar en la dirección de entrega, Correos ofrece:', 'La página de Recibir remite a Modify.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Modify, gestión', 'ahora puedes gestionar la entrega de tu envío. Conoce todas las posibilidades que ponemos a tu alcance con Correos Modify.', null, '792b77da3fea63b6e9d02ab6dba8d9a9916e715c215942dc1cfe5466ce6e04fb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '792b77da3fea63b6e9d02ab6dba8d9a9916e715c215942dc1cfe5466ce6e04fb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dejar el paquete en cualquier portal.', false), ('B', 'Gestionar la entrega con Correos Modify.', true), ('C', 'Anular siempre el envío.', false), ('D', 'Publicar la dirección en Internet.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 7 del Anexo III se dedica a:', 'El Anexo III de 14/10/2022 incluye el tema 7 de admisión.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 7 título', 'Procesos operativos I: Admisión', null, '244d4a2dbd8ff056dc5b2ebf294ca9aed1af3720b4b8db3c2adc5bc13f599ae9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '244d4a2dbd8ff056dc5b2ebf294ca9aed1af3720b4b8db3c2adc5bc13f599ae9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo filatelia.', false), ('B', 'Los procesos operativos de admisión.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo transparencia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-citypaq-amp-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Desde Citypaq se puede enviar, según Correos:', 'La página oficial excluye Ceuta y Melilla y limita Canarias si hay aduana.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, destinos envío', 'Puedes enviar a cualquier punto de la península, Baleares y Canarias', null, 'fd254771cba70bc910f0f2032bc8fefae5e768cfe5dcb4cc7cf60320f6be4d0b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fd254771cba70bc910f0f2032bc8fefae5e768cfe5dcb4cc7cf60320f6be4d0b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a la misma ciudad.', false), ('B', 'A cualquier punto de la península, Baleares y Canarias, con exclusiones aduaneras.', true), ('C', 'Únicamente al extranjero.', false), ('D', 'Solo a Ceuta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En envíos desde Citypaq quedan excluidas, según Correos:', 'La página oficial lo indica.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, Ceuta y Melilla', 'Ceuta y Melilla quedan excluidas por la existencia de trámites aduaneros.', null, '2aa1c45b432cef28bb31b457565075dee7d242323a2345d0c1855aeac608c513', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2aa1c45b432cef28bb31b457565075dee7d242323a2345d0c1855aeac608c513')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todas las capitales.', false), ('B', 'Ceuta y Melilla, por trámites aduaneros.', true), ('C', 'Solo Madrid.', false), ('D', 'Ninguna zona.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Una vez el cartero recoge el envío depositado en Citypaq:', 'La página oficial lo indica.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, aviso tras recogida', 'Una vez lo recoja el cartero, nosotros te avisaremos.', null, 'd10a8989e4d84d99d67de81ec7182a8d68aeada59e3f9017f7b3fa1ff5f65883', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd10a8989e4d84d99d67de81ec7182a8d68aeada59e3f9017f7b3fa1ff5f65883')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No hay ningún aviso.', false), ('B', 'Correos avisa al usuario.', true), ('C', 'El envío se anula.', false), ('D', 'Hay que volver a pagar.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al enviar desde Citypaq, tras las medidas, la app pide:', 'La página oficial describe ese orden.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, datos remitente', 'A continuación, introduce los datos del remitente y datos de contacto.', null, '1421aca12a66bfe74443a571f206d1bc6e0823e3783d5ace0ab8fd90bfa48063', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1421aca12a66bfe74443a571f206d1bc6e0823e3783d5ace0ab8fd90bfa48063')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el color del paquete.', false), ('B', 'Los datos del remitente y de contacto, y después los del destinatario.', true), ('C', 'Una autorización judicial.', false), ('D', 'El IBAN del cartero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras elegir la entrega en Citypaq, el usuario:', 'La página oficial describe ese orden.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, pago previo', 'Por último, realizas el pago, y se te proporciona un código de Citypaq', null, '53cbcb91f9203d98c6b5da296e1317220c8ae623985e62b05d37ca4b15a53b64', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '53cbcb91f9203d98c6b5da296e1317220c8ae623985e62b05d37ca4b15a53b64')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Deposita el paquete sin pagar.', false), ('B', 'Realiza el pago y recibe el código de Citypaq.', true), ('C', 'Espera a que pague el destinatario siempre.', false), ('D', 'No recibe ningún código.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-enviar-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Antes de enviar, Correos pide consultar:', 'Las páginas de envío remiten a esa consulta.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Artículos prohibidos admisión', 'Consulta aquí los artículos que no puedes enviar.', null, 'bc08689b37d694aa347f7715cb021188ca846ea3e36ecd7ab45ad939b32e656c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bc08689b37d694aa347f7715cb021188ca846ea3e36ecd7ab45ad939b32e656c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el tiempo.', false), ('B', 'Los artículos que no se pueden enviar.', true), ('C', 'Únicamente el temario.', false), ('D', 'Los datos de otros clientes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Antes de realizar el envío, Correos pide revisar:', 'La página de Enviar remite a la guía.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Peso y medidas admisión', 'revisa aquí que cumpla con las medidas y pesos adecuados.', null, '5201335b98ec04c1af78a4be9dbe6b3c56f871f7a7c118397e152ebfebe1e3e3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5201335b98ec04c1af78a4be9dbe6b3c56f871f7a7c118397e152ebfebe1e3e3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el color del sobre.', false), ('B', 'Que cumpla las medidas y pesos adecuados.', true), ('C', 'Únicamente el DNI del cartero.', false), ('D', 'El convenio colectivo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-l43-amp-v1 (17 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La accesibilidad de los puntos de acceso debe garantizarse también a:', 'El art. 23.b cita a esas personas.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.b movilidad Ley 43/2010', 'así como de las personas con movilidad reducida', null, '2a962b4ce8649a93a71642c3398cf3c53d05c7a427e7553b6fc099338aa7c0cc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2a962b4ce8649a93a71642c3398cf3c53d05c7a427e7553b6fc099338aa7c0cc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo empleados.', false), ('B', 'Personas con movilidad reducida.', true), ('C', 'Únicamente vehículos oficiales.', false), ('D', 'Nadie más.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para que no pueda denegarse la admisión, además de los requisitos reglamentarios, debe:', 'El art. 23.c exige requisitos y precio.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.c precio Ley 43/2010', 'y se satisfaga el precio correspondiente.', null, '0b50be196fce01c4e0e540e390df9ca0a27feb6e2aa6d8ad8c1d503f55031382', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0b50be196fce01c4e0e540e390df9ca0a27feb6e2aa6d8ad8c1d503f55031382')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pagar el destinatario al año siguiente.', false), ('B', 'Satisfacerse el precio correspondiente.', true), ('C', 'Abrirse el envío.', false), ('D', 'Publicarse el contenido.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las dimensiones máximas y mínimas de los envíos admisibles en la red postal:', 'El art. 23 último párrafo lo establece.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23 UPU admisión Ley 43/2010', 'Las dimensiones máximas y mínimas de los envíos postales admisibles en la red postal serán las establecidas en las normas que incorporen al Derecho español las aprobadas por la Unión Postal Universal.', null, '9ac210665f87721eb0d9ff70b0f39d60642b8a8bff805ab5301e3238394dd0ff', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9ac210665f87721eb0d9ff70b0f39d60642b8a8bff805ab5301e3238394dd0ff')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Las fija cada destinatario.', false), ('B', 'Son las de las normas que incorporan las aprobadas por la Unión Postal Universal.', true), ('C', 'Las decide el cartero.', false), ('D', 'No existen.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La titularidad postal del remitente se entiende:', 'El art. 13 salva los derechos de terceros.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 13 terceros Ley 43/2010', 'y sin perjuicio de los derechos de terceros sobre el contenido de los mismos.', null, 'd636d6d935a89f015ffe369bdaca2d61ee154fdcc87f4fa1e0e8e4be9c46d7ac', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd636d6d935a89f015ffe369bdaca2d61ee154fdcc87f4fa1e0e8e4be9c46d7ac')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún límite.', false), ('B', 'Sin perjuicio de los derechos de terceros sobre el contenido.', true), ('C', 'Solo durante una hora.', false), ('D', 'Después de la entrega al destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tampoco pueden admitirse como envío postal los objetos cuyo tráfico:', 'El art. 3.2 incluye el tráfico delictivo.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 delito Ley 43/2010', 'o sea delito, de acuerdo con las leyes y convenios internacionales en vigor en España.', null, '74d66dce0f6b54ae0dcc54b7cd5a76ea60e1f777aba6c86abd94bb54a20f6ea8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '74d66dce0f6b54ae0dcc54b7cd5a76ea60e1f777aba6c86abd94bb54a20f6ea8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sea legal.', false), ('B', 'Sea delito, de acuerdo con las leyes y convenios internacionales vigentes en España.', true), ('C', 'Esté permitido.', false), ('D', 'No tenga destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El remitente puede, mediante el pago correspondiente:', 'El art. 13 reconoce esa facultad antes de la entrega.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 13 recuperación Ley 43/2010', 'quien podrá, mediante el pago del precio correspondiente, recuperarlos o modificar su dirección, salvo en los supuestos de imposibilidad material', null, 'fa0d28237b433b7b3378d3da5d1d94e2708f37c69adf4cbf1a270ab36f1cdb02', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fa0d28237b433b7b3378d3da5d1d94e2708f37c69adf4cbf1a270ab36f1cdb02')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir el envío del destinatario.', false), ('B', 'Recuperar el envío o modificar su dirección, salvo imposibilidad material.', true), ('C', 'Anular el secreto postal.', false), ('D', 'Cambiar el contenido ya entregado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La ley exige que, al presentar una reclamación, el prestador:', 'El art. 10.2 lo impone.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 ampliación recibo admisión', 'deberá dar siempre recibo al interesado.', null, '4928176aec020dbd39e26f015b92e6fb89940f7103e75718c987f3d8b8135204', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4928176aec020dbd39e26f015b92e6fb89940f7103e75718c987f3d8b8135204')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No deje rastro.', false), ('B', 'Dé siempre recibo al interesado.', true), ('C', 'Publique la reclamación.', false), ('D', 'Cobre una tasa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si un operador distinto del designado ofrece voluntariamente servicios certificados:', 'El art. 16 párrafo 2 lo exige.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 otros operadores Ley 43/2010', 'El resto de los operadores, cuando de forma voluntaria ofrezcan servicios certificados a los usuarios deberán hacerlo en las condiciones establecidas en el párrafo anterior.', null, '4fa04f91485ce60a4916d5058fb05097d0c50e12b7494ab8f90db18e79433178', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4fa04f91485ce60a4916d5058fb05097d0c50e12b7494ab8f90db18e79433178')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede hacerlo sin ninguna condición.', false), ('B', 'Debe hacerlo en las condiciones del artículo 16.', true), ('C', 'Está prohibido en todo caso.', false), ('D', 'Solo puede hacerlo en el extranjero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las oficinas del operador designado deben recibir escritos a Administraciones y:', 'El art. 14 exige esa acreditación.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 recepción Ley 43/2010', 'acreditar, a solicitud del interesado, tanto su presentación en las citadas oficinas como su entrega en destino, con expresa mención de la fecha y hora en que se produzcan ambos eventos.', null, '364f4be7effbbba13af2c7998ad7d573cdba1e7895514b68b1ca1bea2a59df03', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '364f4be7effbbba13af2c7998ad7d573cdba1e7895514b68b1ca1bea2a59df03')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Retrasarlos siempre.', false), ('B', 'Acreditar, a solicitud del interesado, la presentación y la entrega, con fecha y hora.', true), ('C', 'Abrirlos antes de enviarlos.', false), ('D', 'Publicar su contenido.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el envío se presenta con los medios de franqueo de la ley, el operador designado:', 'El art. 36 impone la admisión.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 36 admisión legal Ley 43/2010', 'El operador designado deberá admitir todos los envíos si se presentan con los medios de franqueo descritos en la presente Ley.', null, '725cd4b5aabd68c31fd28dfef416b327f82df9c7b0ec3c9738bdd3e4df17d5b1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '725cd4b5aabd68c31fd28dfef416b327f82df9c7b0ec3c9738bdd3e4df17d5b1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede rechazarlo libremente.', false), ('B', 'Debe admitir todos esos envíos.', true), ('C', 'Debe abrirlos.', false), ('D', 'Debe devolverlos sin trámite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La recogida de envíos se realiza:', 'El art. 3.12.a lo indica.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.a Ley 43/2010', 'La recogida de los envíos postales en los puntos de acceso de todo el territorio nacional.', null, '243d862f19a868cb2ff248eacce680e520792eba23bde81f7dd21e5d9b9912dd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '243d862f19a868cb2ff248eacce680e520792eba23bde81f7dd21e5d9b9912dd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en un punto nacional.', false), ('B', 'En los puntos de acceso de todo el territorio nacional.', true), ('C', 'Únicamente en aduanas.', false), ('D', 'Solo a petición judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La clasificación conduce los envíos:', 'El art. 3.12.c lo indica.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.c destino Ley 43/2010', 'hasta el centro de distribución.', null, '82bef6fdc55fe60c1ce58db73f1bc7a3af6857f6cb7b3320aaa4e758e800d0dc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '82bef6fdc55fe60c1ce58db73f1bc7a3af6857f6cb7b3320aaa4e758e800d0dc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Directamente al domicilio sin centros.', false), ('B', 'Hasta el centro de distribución.', true), ('C', 'Solo a aduanas.', false), ('D', 'Únicamente al remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un envío postal es todo objeto destinado a ser expedido:', 'El art. 3.2 define el envío postal.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 definición envío Ley 43/2010', 'todo objeto destinado a ser expedido a la dirección indicada por el remitente sobre el objeto mismo o sobre su envoltorio, una vez presentado en la forma definitiva en la cual debe ser recogido, transportado y entregado.', null, 'c9d7934df89bb247e91dbadf812a46e31a67e8763df308ff00e89145db0b27e4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c9d7934df89bb247e91dbadf812a46e31a67e8763df308ff00e89145db0b27e4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin dirección.', false), ('B', 'A la dirección indicada por el remitente, una vez presentado en la forma definitiva.', true), ('C', 'Solo si es una carta de menos de 20 g.', false), ('D', 'Únicamente si lo envía una Administración.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El usuario tiene derecho a que en la cubierta conste:', 'El art. 15 lo reconoce.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 15 identificación admisión', 'se identifique el operador postal que se hace cargo del mismo, así como la fecha en que se produce.', null, '78d167bc6a2d40d4ddc6ac5c3dee0d6d549083721b512fbb99b147770b28b984', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '78d167bc6a2d40d4ddc6ac5c3dee0d6d549083721b512fbb99b147770b28b984')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El contenido interno.', false), ('B', 'El operador que se hace cargo del envío y la fecha.', true), ('C', 'El DNI de todos los empleados.', false), ('D', 'La ruta completa del vehículo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las zonas a las que se refiere la recogida diaria se definen:', 'El art. 23.a remite al reglamento.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.a zonas Ley 43/2010', 'Reglamentariamente se definirán todas las zonas a que se refiere el párrafo anterior.', null, 'b16c8206fd6fa5b54bf411a5f26d18f1f559e5d8fb51d7b4579dc932ff76a6a1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b16c8206fd6fa5b54bf411a5f26d18f1f559e5d8fb51d7b4579dc932ff76a6a1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por cada destinatario.', false), ('B', 'Reglamentariamente.', true), ('C', 'Por el cartero cada mañana.', false), ('D', 'No se definen nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio postal universal se presta según el título III, y el Estado garantiza:', 'El art. 8 cierra con esa garantía estatal.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 garantía admisión', 'el adecuado cumplimiento de las obligaciones de servicio público del servicio postal universal.', null, '6555529cdd3073e09608c198b0d0680501206f42fdbb721f716f99d5887fc499', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6555529cdd3073e09608c198b0d0680501206f42fdbb721f716f99d5887fc499')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que no haya operador designado.', false), ('B', 'El adecuado cumplimiento de las obligaciones de servicio público.', true), ('C', 'La gratuidad de todos los paquetes.', false), ('D', 'La apertura libre de envíos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La recogida forma parte de:', 'El art. 3.1 enumera las seis fases.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.1 recogida Ley 43/2010', 'cualesquiera servicios consistentes en la recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales.', null, '146c173df42b797fb317f0578eade0abb45874b5e3ebfcfcec087f90d66bb599', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '146c173df42b797fb317f0578eade0abb45874b5e3ebfcfcec087f90d66bb599')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los servicios financieros.', false), ('B', 'Los servicios postales, junto con admisión, clasificación, transporte, distribución y entrega.', true), ('C', 'Únicamente la filatelia.', false), ('D', 'Los procesos judiciales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-premium-amp-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Durante la admisión, el personal de Correos:', 'La ficha de Paq Premium lo indica en las condiciones de deterioro.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Admisión, asesoramiento embalaje', 'Durante la admisión, nuestro personal puede asesorarte sobre cómo preparar tu envío y ofrecerte el embalaje más adecuado.', null, '6b5851caced1725a86b1aee8fa5c3fef5c3530c7e1482dba071b21edb0351e88', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6b5851caced1725a86b1aee8fa5c3fef5c3530c7e1482dba071b21edb0351e88')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No puede orientar sobre el embalaje.', false), ('B', 'Puede asesorar sobre cómo preparar el envío y ofrecer el embalaje más adecuado.', true), ('C', 'Debe abrir siempre el contenido.', false), ('D', 'Solo admite envíos sin embalaje.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para agilizar el trámite de admisión, Correos indica que se puede:', 'La ficha de Paq Premium lo recomienda.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Pago y etiqueta en admisión', 'puedes generar la etiqueta y pagar el envío para agilizar el trámite.', null, 'a9b6bc6d56770a9fa8d329e3192ec87732ae1d013c67e7633113eacb5d394b7c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a9b6bc6d56770a9fa8d329e3192ec87732ae1d013c67e7633113eacb5d394b7c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Omitir el destinatario.', false), ('B', 'Generar la etiqueta y pagar el envío.', true), ('C', 'Enviar sin embalaje.', false), ('D', 'No identificar al operador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los plazos de entrega de Paq Premium se cumplen, según Correos, si:', 'La ficha oficial lo condiciona así.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Condicionado de admisión', 'Los plazos de entrega solo se cumplirán si la admisión se ha realizado según lo establecido en el Condicionado de paquetería nacional.', null, '834d6c4a19e50e965bc3cbe59988849814244e7aa92fb523f7e9b5b4089c61d0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '834d6c4a19e50e965bc3cbe59988849814244e7aa92fb523f7e9b5b4089c61d0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El destinatario está siempre en casa.', false), ('B', 'La admisión se ha realizado según el Condicionado de paquetería nacional.', true), ('C', 'El envío no tiene etiqueta.', false), ('D', 'No hay seguimiento.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al admitir un Paq Premium, Correos pide que los datos:', 'La ficha oficial lo exige.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Datos visibles admisión', 'tus datos y los del destinatario estén en un lugar visible sobre el embalaje.', null, 'fe8d52c1ff04f24c329098d23872aa782abc5ca27083149b32141ad58dae867a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fe8d52c1ff04f24c329098d23872aa782abc5ca27083149b32141ad58dae867a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Vayan solo dentro del paquete.', false), ('B', 'Estén visibles sobre el embalaje.', true), ('C', 'No se indiquen.', false), ('D', 'Los ponga el destinatario al recoger.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-recibir-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras un aviso de llegada, el envío estará disponible en la oficina:', 'La FAQ oficial lo indica.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Disponibilidad oficina día siguiente', 'El envío estará disponible en la oficina a partir del siguiente día laborable.', null, '09afc59e023158acf52691f8ec014ecc2d36ec62ec5a4b4d96b0fd9530bde1cd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '09afc59e023158acf52691f8ec014ecc2d36ec62ec5a4b4d96b0fd9530bde1cd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el mismo instante.', false), ('B', 'A partir del siguiente día laborable.', true), ('C', 'Al mes siguiente.', false), ('D', 'Nunca en oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 8 del Anexo III se dedica a:', 'El Anexo III de 14/10/2022 incluye el tema 8.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 8 título', 'Procesos operativos II: Tratamiento y Transporte', null, 'a550708d1890c5323ef4ae2f0fa602b5157560260883e5e37ae9bb94b91f7e14', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a550708d1890c5323ef4ae2f0fa602b5157560260883e5e37ae9bb94b91f7e14')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo igualdad.', false), ('B', 'Tratamiento y transporte.', true), ('C', 'Únicamente filatelia.', false), ('D', 'Solo el Código Civil.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-citypaq-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los paquetes en Citypaq pueden ser entregados, según Correos:', 'La FAQ oficial lo indica.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, operadores', 'Los paquetes pueden ser entregados por Correos y Correos Express.', null, '0e8ba11496238a1c329dbd9cb4109b3db66dda5850680d3b71fe75abd5ead01a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0e8ba11496238a1c329dbd9cb4109b3db66dda5850680d3b71fe75abd5ead01a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por el destinatario.', false), ('B', 'Por Correos y Correos Express.', true), ('C', 'Únicamente por aduanas.', false), ('D', 'Por cualquier viandante.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-l43-amp-v1 (24 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El transporte postal puede efectuarse:', 'El art. 3.12.d no limita el medio.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.d medios Ley 43/2010', 'por cualquier tipo de medios hasta su distribución final.', null, '5a3b9f0911748d09b67ddf312d1d83dec7da117bc7771ba414ea72dc18145dc9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5a3b9f0911748d09b67ddf312d1d83dec7da117bc7771ba414ea72dc18145dc9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a pie.', false), ('B', 'Por cualquier tipo de medios hasta la distribución final.', true), ('C', 'Únicamente en días festivos.', false), ('D', 'Solo por el destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El deber de fidelidad de los operadores se refiere a:', 'El art. 6.1 impone ese deber.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.1 custodia Ley 43/2010', 'el deber de fidelidad en la custodia y gestión de los envíos postales.', null, 'd50ed186708fec481c132a243672ed459d9d1e25fe2378df39724d04ecdf7f1e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd50ed186708fec481c132a243672ed459d9d1e25fe2378df39724d04ecdf7f1e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La publicidad comercial.', false), ('B', 'La custodia y gestión de los envíos postales.', true), ('C', 'La apertura diaria de cartas.', false), ('D', 'La entrega a cualquier persona.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También incumple el deber de fidelidad:', 'El art. 6.1 cita el curso anormal intencionado.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.1 curso anormal Ley 43/2010', 'el intencionado curso anormal', null, '756cd730a7b06e9d21ddcaf5ed946d0716554fb69b59cce5b1dfd15b02718fd3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '756cd730a7b06e9d21ddcaf5ed946d0716554fb69b59cce5b1dfd15b02718fd3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entregar el envío al destinatario.', false), ('B', 'El intencionado curso anormal del envío.', true), ('C', 'Dejar un aviso de llegada.', false), ('D', 'Pedir el DNI en un certificado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La apertura de un envío por la autoridad judicial requiere:', 'El art. 6.2 exige resolución motivada.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.2 resolución motivada Ley 43/2010', 'por resolución motivada de la autoridad judicial conforme a la ley.', null, '0ac2335232a3b555e7eada5e4e7a8faf5419e1fc03dd4e02acfa23c6bc5421e8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0ac2335232a3b555e7eada5e4e7a8faf5419e1fc03dd4e02acfa23c6bc5421e8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una llamada del destinatario.', false), ('B', 'Una resolución motivada conforme a la ley.', true), ('C', 'El permiso del cartero.', false), ('D', 'La petición de un vecino.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La inspección postal puede intervenir un envío cuando:', 'El art. 6.3 limita la intervención a esos supuestos.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.3 sospechas Ley 43/2010', 'cuando existan sospechas fundadas de que contienen un objeto prohibido o que no se ajusten al contenido declarado', null, '5d9bd5fe43de57222aba1ba33f043834c09b95966fc604fe905bdbb8766579de', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5d9bd5fe43de57222aba1ba33f043834c09b95966fc604fe905bdbb8766579de')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Lo pida cualquier particular.', false), ('B', 'Haya sospechas fundadas de objeto prohibido o de contenido distinto del declarado, si la declaración es preceptiva.', true), ('C', 'El envío sea una carta ordinaria sin más.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre las inspecciones que no quedan desplazadas por el secreto postal figuran:', 'El art. 6.4 cita la seguridad.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.4 seguridad Ley 43/2010', 'o de seguridad o cualesquiera otras establecidas en la normativa sectorial', null, '58e118a6e392253d28ce19043aa15ecdf5a4b5711e6590d9e17f445ef76a822f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '58e118a6e392253d28ce19043aa15ecdf5a4b5711e6590d9e17f445ef76a822f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Las de cualquier particular.', false), ('B', 'Las de seguridad previstas en la normativa sectorial.', true), ('C', 'Las de un vecino.', false), ('D', 'Ninguna.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Esa intervención de inspección queda limitada:', 'El art. 6.3 limita el alcance y exige destruir las imágenes.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.3 alcance Ley 43/2010', 'quedará limitado al reconocimiento externo, visual o mediante máquinas, tanto de los envíos como de la documentación que los acompañe, y no afectará en ningún caso al secreto e inviolabilidad de los envíos postales.', null, 'cdec54e83d7d927dc5e2bd455cb6104c18d42a23190af37897e5546a23e4c5a1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cdec54e83d7d927dc5e2bd455cb6104c18d42a23190af37897e5546a23e4c5a1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A la lectura del contenido personal.', false), ('B', 'Al reconocimiento externo, visual o mediante máquinas, sin afectar al secreto e inviolabilidad.', true), ('C', 'A la destrucción del envío.', false), ('D', 'A la publicación del contenido.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores no facilitarán datos sobre las circunstancias exteriores:', 'El art. 5 párrafo 2 incluye esas circunstancias.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 5 circunstancias Ley 43/2010', 'a sus circunstancias exteriores', null, 'c46412206780c5814cde83735b989fc2c252679172a5c4c34506d8e4939dac9d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c46412206780c5814cde83735b989fc2c252679172a5c4c34506d8e4939dac9d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Del horario de la oficina.', false), ('B', 'Del envío postal.', true), ('C', 'De los productos de la web.', false), ('D', 'Del precio publicado del sello.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La protección de datos postales incluye la protección de:', 'El art. 7.2 cita la intimidad.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 7.2 intimidad Ley 43/2010', 'y la protección de la intimidad.', null, '7fd5918ffd827c14ccee875a659e4191aca91b315f5c0e3114f2fac3ac67e153', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7fd5918ffd827c14ccee875a659e4191aca91b315f5c0e3114f2fac3ac67e153')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el precio del sello.', false), ('B', 'La intimidad.', true), ('C', 'Los datos de todos los usuarios en abierto.', false), ('D', 'El contenido publicado de las cartas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La continuidad del servicio universal solo admite interrupción:', 'El art. 22.1.c fija esa excepción.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.c fuerza mayor Ley 43/2010', 'salvo en casos de fuerza mayor y previa comunicación a la Comisión Nacional del Sector Postal', null, '38fb6b8367bb36a29013ba1d6f84e3efb4f526dd97a1f2c5da6e24337b11befa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '38fb6b8367bb36a29013ba1d6f84e3efb4f526dd97a1f2c5da6e24337b11befa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cuando lo decida un competidor.', false), ('B', 'En casos de fuerza mayor y previa comunicación a la Comisión Nacional del Sector Postal.', true), ('C', 'Cualquier día sin comunicación.', false), ('D', 'Solo en festivos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La distribución se sitúa:', 'El art. 3.12.e lo indica.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.e previa Ley 43/2010', 'de forma inmediatamente previa a su entrega final al destinatario del mismo.', null, '0b1493627b42fdce686c5bf333c298e2477b55c62b7250cd2fedbce17b2507c6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0b1493627b42fdce686c5bf333c298e2477b55c62b7250cd2fedbce17b2507c6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Antes de la admisión.', false), ('B', 'De forma inmediatamente previa a la entrega final al destinatario.', true), ('C', 'Después de la destrucción del envío.', false), ('D', 'Solo en aduanas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las reglas de envíos no entregados ni devueltos incluyen:', 'El art. 18 remite a esas reglas reglamentarias.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 18 depósito Ley 43/2010', 'eventual depósito temporal, reclamación y destrucción de los envíos.', null, '33aebb8e58fbd2e3d1ee532049481dac23496f8c207bbb23f18ea15da0912810', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '33aebb8e58fbd2e3d1ee532049481dac23496f8c207bbb23f18ea15da0912810')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La publicación del contenido.', false), ('B', 'El eventual depósito temporal, reclamación y destrucción.', true), ('C', 'La entrega a cualquier vecino.', false), ('D', 'La apertura libre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El derecho a indemnización por certificado o valor declarado cede:', 'El art. 12.1 exceptúa la fuerza mayor.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 12.1 fuerza mayor Ley 43/2010', 'salvo caso de fuerza mayor', null, 'c1fb3b8614a7cfbc6bbbc03b3aca04235125ba6d2c75becaed20d1bb873154b2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c1fb3b8614a7cfbc6bbbc03b3aca04235125ba6d2c75becaed20d1bb873154b2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre.', false), ('B', 'Salvo caso de fuerza mayor.', true), ('C', 'Nunca.', false), ('D', 'Solo si el envío es ordinario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La presunción de veracidad del operador designado alcanza a notificaciones:', 'El art. 22.4 incluye ambos medios.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.4 telemáticos Ley 43/2010', 'tanto las realizadas por medios físicos, como telemáticos', null, 'd8171c1aef5c2627e96f3a1b68c37b8a82fc6c6fb23553a8793814ae9c064c96', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd8171c1aef5c2627e96f3a1b68c37b8a82fc6c6fb23553a8793814ae9c064c96')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo comerciales.', false), ('B', 'Tanto físicas como telemáticas.', true), ('C', 'Únicamente publicitarias.', false), ('D', 'De ningún tipo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El proceso postal legal comprende, entre otras fases:', 'El art. 3.1 enumera esas fases.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.1 fases Ley 43/2010', 'la clasificación, el transporte', null, '64d18c52854a55795ac04b11a463cf997c2c27c339c753fc214c83f7cfe6a2e8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '64d18c52854a55795ac04b11a463cf997c2c27c339c753fc214c83f7cfe6a2e8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la venta de sellos.', false), ('B', 'Clasificación y transporte.', true), ('C', 'Únicamente la filatelia.', false), ('D', 'Los procesos judiciales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La entrega en las direcciones indicadas admite:', 'El art. 3.12.f prevé esas salvedades.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.f salvedades Ley 43/2010', 'con las salvedades que se establezcan reglamentariamente.', null, '8ff9df255fdce34cedc778bad54ae6104bac66de8a94ea14f1fd67a1885bef1a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8ff9df255fdce34cedc778bad54ae6104bac66de8a94ea14f1fd67a1885bef1a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna regla.', false), ('B', 'Las salvedades que se establezcan reglamentariamente.', true), ('C', 'La entrega a cualquier persona siempre.', false), ('D', 'La apertura del envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores deben prestar el servicio con plena garantía:', 'El art. 5 remite a los arts. 18.3 y 55.2 CE.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 5 párrafo 1 Ley 43/2010', 'con plena garantía del secreto de las comunicaciones postales', null, '1e56b00203c0f194e6fd17e1fa4e86464411d19adb8feded6508e5cec0ce44fa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1e56b00203c0f194e6fd17e1fa4e86464411d19adb8feded6508e5cec0ce44fa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De publicidad del contenido.', false), ('B', 'Del secreto de las comunicaciones postales.', true), ('C', 'De apertura diaria de los envíos.', false), ('D', 'De entrega a cualquier persona.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las imágenes tomadas en la inspección postal:', 'El art. 6.3 lo exige.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.3 destrucción imágenes Ley 43/2010', 'Se garantizará la destrucción inmediata de las imágenes tomadas.', null, 'c55e9ecbc6f9fb477dd73ef3866c1f09e765d348aef09216abea20a1340ad431', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c55e9ecbc6f9fb477dd73ef3866c1f09e765d348aef09216abea20a1340ad431')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se publican en la web.', false), ('B', 'Deben destruirse de inmediato.', true), ('C', 'Se entregan al destinatario siempre.', false), ('D', 'Se conservan sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores no pueden facilitar datos sobre la existencia del envío, conforme a:', 'El art. 7.1 remite a la normativa de protección de datos.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 7.1 Ley 43/2010', 'los operadores que presten servicios postales no podrían facilitar ningún dato relativo a la existencia del envío postal', null, 'f79e5dc07cf4f725a690388f7214e5dc01501185bb75c0412ea0cb7b25d445eb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f79e5dc07cf4f725a690388f7214e5dc01501185bb75c0412ea0cb7b25d445eb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna norma.', false), ('B', 'La normativa de protección de datos citada por la ley.', true), ('C', 'Solo el criterio del cartero.', false), ('D', 'La petición de cualquier vecino.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Deben existir cuentas separadas, como mínimo:', 'El art. 26.1 lo exige.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 26.1 mínimo cuentas Ley 43/2010', 'Existirán cuentas separadas, como mínimo, para cada uno de los servicios incluidos en el ámbito del servicio postal universal.', null, '52e9c41c40b4035575dde72180bc205b66bd0187e9312029658a573a22b3e8c9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '52e9c41c40b4035575dde72180bc205b66bd0187e9312029658a573a22b3e8c9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo para filatelia.', false), ('B', 'Para cada uno de los servicios incluidos en el servicio postal universal.', true), ('C', 'Únicamente para envíos internacionales.', false), ('D', 'Para ningún servicio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El artículo 1.3.a somete a la ley los servicios de:', 'El art. 1.3.a enumera esas fases.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.3.a fases Ley 43/2010', 'Los servicios de recogida, admisión, clasificación, transporte, distribución y entrega de envíos postales.', null, '7aca7050c11a25bbe81372191f17347866466535bc23391c2acea85b8e59e923', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7aca7050c11a25bbe81372191f17347866466535bc23391c2acea85b8e59e923')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo banca.', false), ('B', 'Recogida, admisión, clasificación, transporte, distribución y entrega de envíos postales.', true), ('C', 'Únicamente transporte de viajeros.', false), ('D', 'Telefonía móvil.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La cuantía mínima y máxima de indemnización por certificados del operador designado se fija:', 'El art. 12.2 atribuye esa fijación al ministro competente.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 12.2 Ley 43/2010', 'Por orden del Ministro de Fomento se fijará, para el operador designado para la prestación del servicio postal universal, la cuantía mínima y máxima de la indemnización', null, '1836da5457f40c88981aff99dff260147507b739b65f66c53327e3ab3371102b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1836da5457f40c88981aff99dff260147507b739b65f66c53327e3ab3371102b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por cada cartero.', false), ('B', 'Por orden ministerial, y el operador determina la indemnización dentro de esos límites.', true), ('C', 'Por el destinatario al recoger.', false), ('D', 'No se fija nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La equidad exige ofrecer a usuarios en condiciones similares:', 'El art. 22.1.a lo define así.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.a Ley 43/2010 en tratamiento', 'ofrecer a los usuarios que estén en condiciones similares el mismo tratamiento y prestaciones idénticas.', null, 'fdbfb6e186e983029d2ef5badfdc69453f82acd91aec78ae7cfd2e3ed6e8d9a1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fdbfb6e186e983029d2ef5badfdc69453f82acd91aec78ae7cfd2e3ed6e8d9a1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un trato distinto según su ideología.', false), ('B', 'El mismo tratamiento y prestaciones idénticas.', true), ('C', 'Solo atención telefónica.', false), ('D', 'Ninguna prestación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La entrega del servicio universal se practica:', 'El art. 24 impone la dirección de la cubierta.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 cubierta Ley 43/2010', 'en la dirección postal que figure en su cubierta.', null, '3824d97e9284bf6342da1bc06177ae0120a13bcbf0d079945d1c0e6409026e08', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3824d97e9284bf6342da1bc06177ae0120a13bcbf0d079945d1c0e6409026e08')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En la dirección que elija el cartero.', false), ('B', 'En la dirección postal que figure en la cubierta.', true), ('C', 'Solo en la oficina central.', false), ('D', 'Únicamente al remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-premium-amp-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium, según Correos, incluye aviso de llegada:', 'La ficha oficial lo indica.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Seguimiento Paq Premium', 'incluye aviso de llegada vía APP de Correos, email y/o SMS a los destinatarios.', null, '1beddaa4d5a07062cb7e053d1a6ddb70315a8e5e5b2008ca4ce4e416996e7550', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1beddaa4d5a07062cb7e053d1a6ddb70315a8e5e5b2008ca4ce4e416996e7550')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por carta certificada al año siguiente.', false), ('B', 'Vía app de Correos, email y/o SMS a los destinatarios.', true), ('C', 'Únicamente en persona.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El seguro estándar de paquetería nacional cubre, según Correos:', 'La ficha de Paq Premium enumera esas coberturas.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Seguro estándar', 'cobertura de pérdidas, robos en reparto, mercancía dañada o faltas de contenido.', null, 'f426ac6acb4f3348287ce3803c53ba66e9b99111726440d2300030e5845c38f4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f426ac6acb4f3348287ce3803c53ba66e9b99111726440d2300030e5845c38f4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el retraso de un minuto.', false), ('B', 'Pérdidas, robos en reparto, mercancía dañada o faltas de contenido.', true), ('C', 'Únicamente el cambio de domicilio.', false), ('D', 'Nada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El valor declarado de paquetería, según Correos, supone una indemnización máxima de:', 'La ficha oficial indica 6.000 €.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Valor declarado máximo', 'Supone una indemnización máxima de 6.000€, según la cantidad asegurada.', null, 'e1f268e506c7d2eaf5b92bd97854540e20393ecf5f2bb0ca79fcac6f1d7a0f91', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e1f268e506c7d2eaf5b92bd97854540e20393ecf5f2bb0ca79fcac6f1d7a0f91')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '40 €.', false), ('B', '6.000 €, según la cantidad asegurada.', true), ('C', '1 €.', false), ('D', 'Sin máximo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-recibir-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La página de Recibir permite:', 'La web oficial lo presenta así.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Seguimiento del envío', 'Consulta su estado y mantente informado en cada momento de dónde se encuentra.', null, '4dca99a83709517f4bad5dc9ee7ad7788240d92630678a893442741fe25a0fc9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4dca99a83709517f4bad5dc9ee7ad7788240d92630678a893442741fe25a0fc9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir envíos ajenos.', false), ('B', 'Consultar el estado del envío y saber dónde se encuentra.', true), ('C', 'Cambiar el secreto postal.', false), ('D', 'Ver los datos de todos los usuarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 9 del Anexo III se dedica a:', 'El Anexo III de 14/10/2022 incluye el tema 9.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 9 título', 'Procesos operativos III: Distribución y Entrega', null, '81907a375151b74134a86990edf2d446546c1e18797857bcaa834ec3b9267e4e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '81907a375151b74134a86990edf2d446546c1e18797857bcaa834ec3b9267e4e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo filatelia.', false), ('B', 'Distribución y entrega.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo aduanas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-citypaq-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Una ventaja publicada de Citypaq es que los paquetes:', 'La página oficial lo destaca.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, espera recogida', 'tus paquetes te esperarán hasta que puedas ir a recogerlos.', null, 'a71de6342b0290f9a50d3f132c0fc88d1d34e435d0a7e05b023bf64d0bc24206', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a71de6342b0290f9a50d3f132c0fc88d1d34e435d0a7e05b023bf64d0bc24206')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se destruyen en una hora.', false), ('B', 'Esperan hasta que el destinatario pueda recogerlos.', true), ('C', 'Solo se recogen con cita judicial.', false), ('D', 'Se entregan a cualquier usuario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-l43-amp-v1 (15 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si la dirección incompleta permite identificar al destinatario, la ley exige:', 'El art. 24 obliga a procurar esa entrega.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 identificar Ley 43/2010', 'permita la identificación del destinatario.', null, '3b6d33ab7bf2786b899daad44cc92327592538a1663770625e001f3a4c3502be', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3b6d33ab7bf2786b899daad44cc92327592538a1663770625e001f3a4c3502be')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Destruir el envío.', false), ('B', 'Procurar la entrega.', true), ('C', 'Devolverlo siempre sin intento.', false), ('D', 'Publicarlo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La entrega diaria laborable puede exceptuarse:', 'El art. 24 prevé esa excepción.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 geográficas Ley 43/2010', 'salvo en el caso de concurrir circunstancias o condiciones geográficas especiales', null, '0ca09c372f03493eb8d84f7b571eaa020243d21bc68232e077713eaa2f8fb6ed', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0ca09c372f03493eb8d84f7b571eaa020243d21bc68232e077713eaa2f8fb6ed')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cuando lo pida un vecino.', false), ('B', 'Si concurren circunstancias o condiciones geográficas especiales.', true), ('C', 'Siempre.', false), ('D', 'Nunca, ni en fuerza mayor.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre las condiciones reglamentarias de los casilleros debe figurar:', 'El art. 24 exige esa reserva.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 devoluciones casillero Ley 43/2010', 'la reserva de uno de ellos, en cada domicilio postal, para las devoluciones de los envíos postales.', null, 'bd54075a06521b848ceee26cd0c0085d002d638e374462faf134a7e60cb3682e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bd54075a06521b848ceee26cd0c0085d002d638e374462faf134a7e60cb3682e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La prohibición de usarlos.', false), ('B', 'La reserva de uno, en cada domicilio, para las devoluciones.', true), ('C', 'La publicación de las direcciones.', false), ('D', 'La apertura de los envíos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La persona presente en el domicilio no se entiende autorizada a recibir envíos si:', 'El art. 24 salva esa oposición.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 oposición Ley 43/2010', 'excepto que haya oposición expresa del destinatario por escrito dirigida al operador designado', null, 'b7aca480a959cfc1a56c66e279497e50881dafbfe7e49472f332a56152ded8b2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b7aca480a959cfc1a56c66e279497e50881dafbfe7e49472f332a56152ded8b2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Hace constar su identidad.', false), ('B', 'Hay oposición expresa y escrita del destinatario dirigida al operador designado.', true), ('C', 'Se hace cargo del envío.', false), ('D', 'Está en el domicilio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el tipo de envío, este se entrega:', 'El art. 24 enumera esas modalidades.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 modalidades Ley 43/2010', 'se entregarán al destinatario o a la persona que este autorice o serán depositados en los casilleros postales o en los buzones domiciliarios, individuales o colectivos.', null, 'c43c059729a09f4a6971dfa40618003276d762f845e16336cda1107f660c1e91', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c43c059729a09f4a6971dfa40618003276d762f845e16336cda1107f660c1e91')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre a cualquier vecino.', false), ('B', 'Al destinatario o a la persona que este autorice, o se deposita en casilleros o buzones.', true), ('C', 'Solo en aduana.', false), ('D', 'Únicamente en Citypaq.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el destinatario rehúsa el envío antes de abrirlo, el operador:', 'El art. 17 exige constancia e información.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 constancia Ley 43/2010', 'de lo que el operador dejará constancia por escrito e informará al remitente', null, '7e10c10930da0a8cb22e4f95862b520f03b465d0bc539780c35255e3af7c056f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7e10c10930da0a8cb22e4f95862b520f03b465d0bc539780c35255e3af7c056f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No deja constancia.', false), ('B', 'Deja constancia por escrito e informa al remitente.', true), ('C', 'Publica el contenido.', false), ('D', 'Lo entrega a un vecino.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para reexpedir un envío, el destinatario:', 'El art. 17 exige el pago.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 pago reexpedición Ley 43/2010', 'mediante el pago de la contraprestación económica que corresponda', null, '1736b62a169df43d417be4fa576648c2a1682a09ae89164970060ea25f1ca2d1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1736b62a169df43d417be4fa576648c2a1682a09ae89164970060ea25f1ca2d1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No paga nunca.', false), ('B', 'Debe pagar la contraprestación que corresponda.', true), ('C', 'Necesita autorización judicial siempre.', false), ('D', 'Debe abrir antes el envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Reexpedición y rehúse no se atienden:', 'El art. 17 excluye la imposibilidad material.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 imposibilidad material Ley 43/2010', 'no serán atendidos en los supuestos de imposibilidad material.', null, 'c8af8ebb5c425139651acb379c8277b81cf7db66a8ff7df266ca68ac347d5d23', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c8af8ebb5c425139651acb379c8277b81cf7db66a8ff7df266ca68ac347d5d23')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca.', false), ('B', 'En supuestos de imposibilidad material.', true), ('C', 'Si el envío es una carta.', false), ('D', 'Si el destinatario paga.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Plan de Prestación fija al operador designado, además de los plazos:', 'El art. 25 incluye esas consecuencias.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 25 consecuencias Ley 43/2010', 'así como las consecuencias económicas de su incumplimiento.', null, '2524f23bd0c5e029e9a1d95ebe0e2c6d5348c16b29ea46506f289a5fbf0add26', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2524f23bd0c5e029e9a1d95ebe0e2c6d5348c16b29ea46506f289a5fbf0add26')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna consecuencia.', false), ('B', 'Las consecuencias económicas de su incumplimiento.', true), ('C', 'La obligación de abrir envíos.', false), ('D', 'El cierre de oficinas rurales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'A petición y previo pago, el operador designado facilita resguardo de:', 'El art. 16 incluye la prueba de recepción.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 recepción certificado Ley 43/2010', 'y asimismo de su recepción por el destinatario de su envío.', null, 'e6cb8c3efa2bd81268b78968e1379fde00512a4444dd45bac6366c5d55e7c660', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e6cb8c3efa2bd81268b78968e1379fde00512a4444dd45bac6366c5d55e7c660')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la venta de sellos.', false), ('B', 'La recepción por el destinatario del envío certificado.', true), ('C', 'El contenido interno.', false), ('D', 'Los datos de otros usuarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información que los operadores dan a los usuarios debe ser, entre otras notas:', 'El art. 9.1 exige información completa, veraz y puntual.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.1 puntual Ley 43/2010', 'de manera completa, veraz y puntual', null, '583f3f5a5d115c0be6df043f984616e71378f83a83a59e9347b2899229c6f9ee', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '583f3f5a5d115c0be6df043f984616e71378f83a83a59e9347b2899229c6f9ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Tardía.', false), ('B', 'Puntual.', true), ('C', 'Secreta.', false), ('D', 'Solo verbal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Puede realizarse una entrega en instalaciones distintas al domicilio:', 'El art. 24 exige esa autorización.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 entrega alternativa Ley 43/2010', 'se realizará una entrega en instalaciones apropiadas distintas al domicilio postal, previa autorización de la Comisión Nacional del Sector Postal', null, '142b9bffc19c34bec56e208f86e09ad9e9f3d47ccea4e9c2198de727a3297d8b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '142b9bffc19c34bec56e208f86e09ad9e9f3d47ccea4e9c2198de727a3297d8b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cuando lo decida cualquier vecino.', false), ('B', 'Previa autorización de la Comisión Nacional del Sector Postal, si concurren las condiciones reglamentarias.', true), ('C', 'Siempre, sin autorización.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador puede reclamar del remitente:', 'El art. 17 último párrafo lo permite.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 gastos Ley 43/2010', 'el operador tendrá derecho a reclamar del remitente el pago de los gastos ocasionados.', null, 'd0df9ad430d22ac80e1b2fa9bd3ecee0cd362e5fa14074979a75e28e15d2aa67', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd0df9ad430d22ac80e1b2fa9bd3ecee0cd362e5fa14074979a75e28e15d2aa67')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nada nunca.', false), ('B', 'El pago de los gastos ocasionados por reexpedición o rehúse.', true), ('C', 'El DNI del destinatario.', false), ('D', 'Una sanción penal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La entrega es la fase en que el envío llega:', 'El art. 3.12.f lo define.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.f entrega Ley 43/2010', 'La entrega en las direcciones indicadas en los envíos, con las salvedades que se establezcan reglamentariamente.', null, '49011e5101a1d99930de303f4886624c9fe18f2862a98dbddfc87b7ccc71f3b5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '49011e5101a1d99930de303f4886624c9fe18f2862a98dbddfc87b7ccc71f3b5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al centro de clasificación.', false), ('B', 'A las direcciones indicadas, con las salvedades reglamentarias.', true), ('C', 'Solo al remitente.', false), ('D', 'A aduanas siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las zonas de muy baja densidad de población se definen reglamentariamente y no incluyen:', 'El art. 24 lo dice expresamente.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 zonas baja densidad Ley 43/2010', 'entre las que no se incluirán las zonas rurales.', null, 'badb3e72a6447bde27a0b9a6d34fe291b21fee5321b83eec5c956ea286297b06', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'badb3e72a6447bde27a0b9a6d34fe291b21fee5321b83eec5c956ea286297b06')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna zona rural.', false), ('B', 'Las zonas rurales, según el propio artículo 24.', true), ('C', 'Todas las capitales.', false), ('D', 'Solo las islas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-premium-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no puede entregarse un Paq Premium a domicilio, el envío:', 'La ficha oficial indica 15 días.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, 15 días oficina', 'estará disponible durante 15 días en la oficina más cercana.', null, '49cf7b970b65508421ea649e65025978f08935b3ebeb47ca415a5471eb16c7aa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '49cf7b970b65508421ea649e65025978f08935b3ebeb47ca415a5471eb16c7aa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se destruye al día siguiente.', false), ('B', 'Queda disponible 15 días en la oficina más cercana, con aviso en el buzón.', true), ('C', 'Se entrega a cualquier vecino.', false), ('D', 'Vuelve sin aviso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si se elige entrega en oficina, el envío permanece disponible:', 'La ficha de Paq Premium indica 15 días.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Oficina elegida, 15 días', 'donde estará disponible durante 15 días.', null, '547c67e5f7ce21439801439dd9d8b98e4df6bbea0f1493246141dd657b47a540', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '547c67e5f7ce21439801439dd9d8b98e4df6bbea0f1493246141dd657b47a540')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '1 hora.', false), ('B', '15 días, con aviso por app, email y/o SMS.', true), ('C', 'Sin plazo.', false), ('D', 'Solo el mismo día.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-recibir-amp-v1 (11 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El reenvío postal puede contratarse, según Correos:', 'La ficha oficial indica ambos canales.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío, oficinas u online', 'a través de nuestras oficinas, u online con 72 horas de antelación.', null, 'eabd37687e19ae4670be3d6dd78ca3f65c4200f17c009fa9d4e75be1081b9e9f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'eabd37687e19ae4670be3d6dd78ca3f65c4200f17c009fa9d4e75be1081b9e9f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por teléfono sin datos.', false), ('B', 'En oficinas u online.', true), ('C', 'Únicamente en aduana.', false), ('D', 'Nunca online.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las notificaciones se reenvían:', 'La ficha oficial lo condiciona así.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío, acuerdo remitente', 'siempre y cuando el remitente no haya acordado lo contrario con Correos.', null, 'c6209f8f6c50c58c8d611e96abd505c59acc23dae6b84fc0b90493bc5242d7c1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c6209f8f6c50c58c8d611e96abd505c59acc23dae6b84fc0b90493bc5242d7c1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca.', false), ('B', 'Salvo que el remitente haya acordado lo contrario con Correos.', true), ('C', 'Solo si el destinatario las abre.', false), ('D', 'Únicamente al extranjero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La dirección nueva de un reenvío:', 'La web oficial lo permite.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío, ámbito dirección', 'nacional e internacional.', null, '26a9ba6521425d3011e0657dcdda39ca530e1b50f3b0a3c050866fa3facc6f5a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '26a9ba6521425d3011e0657dcdda39ca530e1b50f3b0a3c050866fa3facc6f5a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo puede ser la misma calle.', false), ('B', 'Puede ser nacional o internacional.', true), ('C', 'Debe ser siempre extranjera.', false), ('D', 'No puede indicarse.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si otra persona recoge el envío en oficina, además de la autorización debe presentar:', 'Las FAQ oficiales lo exigen.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Recogida, fotocopia', 'la persona autorizada debe presentar su DNI y una fotocopia del destinatario.', null, '846c70e85b7c82a2a716551572f500b3a9256f5aea0024fa87231ff1b31cbb7a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '846c70e85b7c82a2a716551572f500b3a9256f5aea0024fa87231ff1b31cbb7a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nada más.', false), ('B', 'Su DNI y una fotocopia del DNI del destinatario.', true), ('C', 'Solo el nombre de pila.', false), ('D', 'Una autorización judicial siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras el SMS de recogida en oficina, el envío está disponible:', 'La FAQ oficial lo indica.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Plazo 15 días, disponibilidad', 'estará disponible a partir del día siguiente a la recepción del SMS.', null, '05dc17e333a517b9c6e1fa480ad0acec9f5933c47410ffad57bef98b9a307499', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '05dc17e333a517b9c6e1fa480ad0acec9f5933c47410ffad57bef98b9a307499')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el mismo instante del SMS.', false), ('B', 'A partir del día siguiente a la recepción del SMS, durante 15 días.', true), ('C', 'Al mes siguiente.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el envío incluye dos intentos y falla el primero, Correos informa de:', 'La FAQ oficial lo indica.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Segundo intento', 'recibirás otro SMS para informarte de un segundo intento de entrega en tu domicilio en un plazo de 24 horas.', null, '4b12018f03f3822f84624ee76b0c8052e4f1eb5c52a19a096bf0f242bb8a488d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4b12018f03f3822f84624ee76b0c8052e4f1eb5c52a19a096bf0f242bb8a488d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La destrucción inmediata.', false), ('B', 'Un segundo intento en un plazo de 24 horas.', true), ('C', 'La entrega a cualquier vecino.', false), ('D', 'El cierre de la oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no se recoge un envío en oficina, Correos envía recordatorios cuando quedan:', 'La FAQ oficial indica 10 y 5 días.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Entrega en oficina, recordatorios', 'te enviaremos un recordatorio cuando queden 10 y 5 días de plazo', null, '1e4d36ed5c0b9be201c17fbc95fcdcbca6e2b2b724656d6dc2d3e061ddaa0553', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1e4d36ed5c0b9be201c17fbc95fcdcbca6e2b2b724656d6dc2d3e061ddaa0553')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '100 y 90 días.', false), ('B', '10 y 5 días de plazo.', true), ('C', 'Solo el último minuto.', false), ('D', 'Ningún recordatorio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La autorización para que otra persona recoja el envío:', 'La FAQ oficial excluye la entrega exclusiva.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Autorización, entrega exclusiva', 'Esta autorización será válida en todas las modalidades de entrega excepto en la de Entrega Exclusiva al Destinatario.', null, '64d584484db5b5f6fa47e9467dfdad90d86390470fb75dff50a463704da69ab0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '64d584484db5b5f6fa47e9467dfdad90d86390470fb75dff50a463704da69ab0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Vale siempre, incluso en entrega exclusiva.', false), ('B', 'Es válida en todas las modalidades excepto en la entrega exclusiva al destinatario.', true), ('C', 'No existe.', false), ('D', 'Solo vale para cartas ordinarias.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un SMS de entrega en domicilio significa que el envío:', 'La FAQ oficial lo explica.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'SMS entrega domicilio', 'será entregado en tu domicilio entre 24 y 72 horas más tarde, según los plazos del producto.', null, '08ab299c6247c933a0ffcc44e4b8d33bbbbfd4a676e35d3b77625927846864dc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '08ab299c6247c933a0ffcc44e4b8d33bbbbfd4a676e35d3b77625927846864dc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ya ha sido destruido.', false), ('B', 'Será entregado en el domicilio entre 24 y 72 horas más tarde, según el producto.', true), ('C', 'Debe recogerse en aduana siempre.', false), ('D', 'No tiene destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El reenvío postal online requiere, según Correos:', 'La ficha oficial indica 72 horas.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío, antelación online', 'online con 72 horas de antelación.', null, '573a35663d9974fd8a88301dc96cf200679d26bfc5894189ab2c188f8a3ae5f6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '573a35663d9974fd8a88301dc96cf200679d26bfc5894189ab2c188f8a3ae5f6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna antelación.', false), ('B', '72 horas de antelación.', true), ('C', 'Un mes de antelación.', false), ('D', 'Una autorización judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En el buzón de vacaciones, Correos permite elegir:', 'La ficha oficial ofrece ambas opciones.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Buzón de vacaciones, modalidad', 'elige si te llevamos tus envíos a casa o si prefieres recogerlos en tu Buzón.', null, 'd0b8d21572a1a6c000810478f53d722842c1ed00195d36f528f5fc846c74bff3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd0b8d21572a1a6c000810478f53d722842c1ed00195d36f528f5fc846c74bff3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la destrucción de envíos.', false), ('B', 'Si se llevan los envíos a casa o se recogen en el buzón.', true), ('C', 'La apertura de envíos ajenos.', false), ('D', 'El cambio de destinatario sin trámite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-bases-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 10 del programa oficial une la atención al cliente con:', 'El Anexo III de 14/10/2022 lo titula así.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 10 calidad', 'Atención al cliente y calidad. Protocolos de Ventas', null, '4d174a2dfaeb8b412fb4a975f353e2b7530be297f38c41de14516b6e818113fb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4d174a2dfaeb8b412fb4a975f353e2b7530be297f38c41de14516b6e818113fb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el transporte aéreo.', false), ('B', 'La calidad y los protocolos de ventas.', true), ('C', 'Únicamente el blanqueo.', false), ('D', 'Solo la Ley de Aguas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 10 del programa oficial menciona expresamente:', 'El Anexo III de 14/10/2022 titula así el tema 10.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, protocolos de ventas', 'Protocolos de Ventas', null, 'a66f081dc7af1e754aa3f111f190b8acc91a8bb3aa3ca7aad48859d8bc5ccf9b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a66f081dc7af1e754aa3f111f190b8acc91a8bb3aa3ca7aad48859d8bc5ccf9b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el transporte aéreo.', false), ('B', 'Los protocolos de ventas, junto con la atención al cliente y la calidad.', true), ('C', 'Únicamente la prevención de blanqueo.', false), ('D', 'Solo la Ley de Aguas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-enviar-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El control de la cadena de frío, según Correos, se hace:', 'La web oficial lo indica.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío en frío, tiempo real', 'controlamos a tiempo real la cadena de frío', null, '4f8dd9c173696b40fd50eb1b5a0076b7ae855f804878279c61de7865d95dc5e4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4f8dd9c173696b40fd50eb1b5a0076b7ae855f804878279c61de7865d95dc5e4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una vez al año.', false), ('B', 'A tiempo real.', true), ('C', 'Solo al año siguiente.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-l43-amp-v1 (20 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También cabe reclamar por:', 'El art. 10.1 incluye la calidad.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.1 calidad Ley 43/2010', 'o incumplimiento de las normas de calidad del servicio', null, '26a3715ffcd581c7f0fe3116db2fead65dff369a8f43289a97d967b75efe2c33', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '26a3715ffcd581c7f0fe3116db2fead65dff369a8f43289a97d967b75efe2c33')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El color del sobre.', false), ('B', 'El incumplimiento de las normas de calidad del servicio.', true), ('C', 'El cambio de domicilio sin más.', false), ('D', 'Una opinión sin relación con el servicio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los procedimientos de reclamación se basan en:', 'El art. 10.2 cita esos principios.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 celeridad Ley 43/2010', 'basados en los principios de proporcionalidad y celeridad.', null, 'a6c861e24d563e537f6b64f9510d923f6871dccdb13baa34e105082bcddb89d0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a6c861e24d563e537f6b64f9510d923f6871dccdb13baa34e105082bcddb89d0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La dilación.', false), ('B', 'Los principios de proporcionalidad y celeridad.', true), ('C', 'El secreto.', false), ('D', 'La discriminación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información para reclamar debe exhibirse en las oficinas:', 'El art. 10.2 lo exige.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 visible Ley 43/2010', 'de forma visible y detallada', null, '745dfc582870ef693ce4942bf9e8fdce0433bc8f485c6bd3a819a466dce256df', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '745dfc582870ef693ce4942bf9e8fdce0433bc8f485c6bd3a819a466dce256df')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De forma oculta.', false), ('B', 'De forma visible y detallada.', true), ('C', 'Nunca.', false), ('D', 'Solo a empleados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las Juntas Arbitrales de Consumo pueden conocer controversias postales:', 'El art. 10.3 remite a esa normativa.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.3 consumo Ley 43/2010', 'con arreglo al Real Decreto Legislativo 1/2007, de 16 de noviembre', null, 'e8aef8e46dce71858ac8759c1b0831209a7d9d98b6fc874ae89c0b147811dc72', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e8aef8e46dce71858ac8759c1b0831209a7d9d98b6fc874ae89c0b147811dc72')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca.', false), ('B', 'Con arreglo a la normativa de consumidores citada por la ley.', true), ('C', 'Solo si lo pide un vecino.', false), ('D', 'Únicamente en envíos internacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Comisión conoce controversias del servicio universal:', 'El art. 10.4 establece esa subsidiariedad.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 subsidiariedad Ley 43/2010', 'siempre y cuando no hayan sido sometidas a las Juntas Arbitrales de Consumo.', null, '35929643094cd2125454d255acf5694692aa95f5011db89bc66599cad8345990', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '35929643094cd2125454d255acf5694692aa95f5011db89bc66599cad8345990')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Aunque ya se hayan sometido a consumo.', false), ('B', 'Siempre que no se hayan sometido a las Juntas Arbitrales de Consumo.', true), ('C', 'Nunca.', false), ('D', 'Solo si lo pide el operador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El plazo máximo para resolver la reclamación ante la Comisión es:', 'El art. 10.4 fija tres meses.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 tres meses Ley 43/2010', 'en el plazo máximo de tres meses desde su presentación.', null, 'e034395c46991e078faf9e0bddf79c3f217131079d8bec17c18aba85ae6f0a54', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e034395c46991e078faf9e0bddf79c3f217131079d8bec17c18aba85ae6f0a54')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un día.', false), ('B', 'Tres meses desde su presentación.', true), ('C', 'Diez años.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La denuncia por incumplimiento de información o reclamación se presenta:', 'El art. 11 lo establece.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 11 título VII Ley 43/2010', 'ante la Comisión Nacional del Sector Postal a los efectos previstos en el Título VII de esta ley.', null, '718bbf91174627e7f6e159be29be29647360d64116e49942af6d0dccbe8896cb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '718bbf91174627e7f6e159be29be29647360d64116e49942af6d0dccbe8896cb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ante cualquier comercio.', false), ('B', 'Ante la Comisión Nacional del Sector Postal, a efectos del título VII.', true), ('C', 'Solo ante el destinatario.', false), ('D', 'Ante ningún órgano.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En el valor declarado, la indemnización es:', 'El art. 12.1 lo indica.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 12.1 proporcional Ley 43/2010', 'y de una cantidad proporcional a la declarada por el remitente, en el segundo.', null, '82d7b4c4a418f3c42e60af0201dae283f44f47aca3e48e546c6174c10a950279', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '82d7b4c4a418f3c42e60af0201dae283f44f47aca3e48e546c6174c10a950279')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre cero.', false), ('B', 'Proporcional a la cantidad declarada por el remitente.', true), ('C', 'Fijada por el destinatario al recoger.', false), ('D', 'Igual al peso del envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La equidad exige prestaciones:', 'El art. 22.1.a lo define.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.a idénticas Ley 43/2010', 'el mismo tratamiento y prestaciones idénticas.', null, 'f4394c1543f601393ded14e0a7edc46bcb4e99853d6a00e921a94ba6fc00ad11', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f4394c1543f601393ded14e0a7edc46bcb4e99853d6a00e921a94ba6fc00ad11')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Distintas según la ideología.', false), ('B', 'Idénticas para usuarios en condiciones similares.', true), ('C', 'Solo telefónicas.', false), ('D', 'Ninguna.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La no discriminación postal incluye especialmente las diferencias derivadas de:', 'El art. 22.1.b cita la discapacidad.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.b discapacidad Ley 43/2010', 'o de discapacidad.', null, '8a0c44010adbb3c14ed412d69abda90aa50ebbf025fdad35d96cde9f6da73e2c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8a0c44010adbb3c14ed412d69abda90aa50ebbf025fdad35d96cde9f6da73e2c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El peso del envío.', false), ('B', 'Discapacidad, entre otras consideraciones personales.', true), ('C', 'El color del embalaje.', false), ('D', 'El día de la semana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La no discriminación del servicio universal alcanza a cualquier circunstancia:', 'El art. 8 lo indica.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 geográfica Ley 43/2010', 'personal, social o geográfica', null, '18da6514835b369e35c098591cec1c8e1d2aad111116c14d1dbe647f636c13e6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '18da6514835b369e35c098591cec1c8e1d2aad111116c14d1dbe647f636c13e6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo económica.', false), ('B', 'Personal, social o geográfica.', true), ('C', 'Únicamente laboral interna.', false), ('D', 'Ninguna.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'A petición de los usuarios, la información de servicios:', 'El art. 9.2 lo exige.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.2 petición Ley 43/2010', 'A petición de los usuarios de los servicios la mencionada información será facilitada, por escrito o a través de cualquier otro medio que reglamentariamente se establezca.', null, '4d7470cb82b7967a9f0e93555fb32904909066614ebc54460db2979f74c29480', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4d7470cb82b7967a9f0e93555fb32904909066614ebc54460db2979f74c29480')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No se facilita nunca.', false), ('B', 'Se facilita por escrito o por el medio que se establezca reglamentariamente.', true), ('C', 'Solo se da de palabra y sin precio.', false), ('D', 'Se cobra siempre como un envío certificado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La reclamación ante la Comisión puede efectuarse en el plazo de:', 'El art. 10.4 fija un mes.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 plazo reclamación CNSP Ley 43/2010', 'La reclamación podrá efectuarse en el plazo de un mes desde la respuesta del operador o desde la finalización del plazo para responder', null, '9bf42cfeb8d82ccc47d460f426f0345d02b96e02607adfe702d379c6ef288c62', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9bf42cfeb8d82ccc47d460f426f0345d02b96e02607adfe702d379c6ef288c62')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Diez años.', false), ('B', 'Un mes desde la respuesta del operador o desde el fin del plazo para responder.', true), ('C', 'Un día.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no se paga una indemnización reconocida, la Comisión puede:', 'El art. 12.3 lo prevé.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 12.3 Ley 43/2010', 'podrá dar lugar, a instancia de parte, a que por la Comisión Nacional del Sector Postal se proceda a la incoación de un expediente sancionador', null, 'c8a9b070a0d144169d33369e84086c27c732fb2aa0a23f576c641ec7a708d034', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c8a9b070a0d144169d33369e84086c27c732fb2aa0a23f576c641ec7a708d034')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ignorarlo siempre.', false), ('B', 'Incoar, a instancia de parte, un expediente sancionador contra el operador.', true), ('C', 'Abrir el envío.', false), ('D', 'Sancionar al destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La accesibilidad de las personas con discapacidad incluye:', 'El art. 19 lo incluye expresamente.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 19 accesibilidad web Ley 43/2010', 'así como la accesibilidad universal de las páginas o sitios de Internet.', null, 'be16e82cc9288f338e14f50a749bfbeb1c3279b670b4cb4c5e84245371b3ebb3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'be16e82cc9288f338e14f50a749bfbeb1c3279b670b4cb4c5e84245371b3ebb3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el acceso físico, nunca Internet.', false), ('B', 'La accesibilidad universal de las páginas o sitios de Internet.', true), ('C', 'La prohibición de reclamar.', false), ('D', 'La entrega sin identificación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las relaciones de los usuarios con el operador designado se rigen también por:', 'El art. 22.1 enumera esos principios.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1 buena fe Ley 43/2010', 'equidad, no discriminación, continuidad, buena fe, y adaptación a las necesidades de los usuarios.', null, 'be9f4d0bf91da0f432f3f85c4b0c5619b05d176623e14f54a1eb9769c1170c9a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'be9f4d0bf91da0f432f3f85c4b0c5619b05d176623e14f54a1eb9769c1170c9a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La arbitrariedad.', false), ('B', 'La buena fe y la adaptación a las necesidades de los usuarios.', true), ('C', 'Solo el precio más alto.', false), ('D', 'La exclusión de reclamaciones.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Contra la resolución de la Comisión en esa reclamación cabe:', 'El art. 10.4 lo indica.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 recurso Ley 43/2010', 'Contra la resolución que se dicte podrá interponerse recurso contencioso-administrativo.', null, 'c5652c6862decc2c9eb010166d4c11cc637f017918b1dc259228a1d4e8016be4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c5652c6862decc2c9eb010166d4c11cc637f017918b1dc259228a1d4e8016be4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ningún recurso.', false), ('B', 'Recurso contencioso-administrativo.', true), ('C', 'Solo una queja verbal al cartero.', false), ('D', 'Un recurso ante el destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los usuarios tienen derecho a un servicio postal universal:', 'El art. 8 lo reconoce.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 calidad Ley 43/2010', 'un servicio postal universal de calidad prestado de forma permanente, en todo el territorio nacional y a precios asequibles.', null, '022f6183996ef4a802ebd2d59aa9a9036b735d932ca47d77e8fcef4b83777f84', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '022f6183996ef4a802ebd2d59aa9a9036b735d932ca47d77e8fcef4b83777f84')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Intermitente y caro.', false), ('B', 'De calidad, permanente, en todo el territorio y a precios asequibles.', true), ('C', 'Solo en capitales.', false), ('D', 'Sin derecho a reclamar.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores también deben informar de:', 'El art. 9.1 lo incluye.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.1 reclamación información Ley 43/2010', 'Asimismo informarán de los procedimientos y medios de reclamación que tengan establecidos, y de los recursos que procedan.', null, 'c5cc5810391764b588464f89b2c8db7d046d7b82eab4c10c590379075b0032e2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c5cc5810391764b588464f89b2c8db7d046d7b82eab4c10c590379075b0032e2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los datos de otros usuarios.', false), ('B', 'Los procedimientos y medios de reclamación y los recursos que procedan.', true), ('C', 'Solo el color de los buzones.', false), ('D', 'El contenido de los envíos ajenos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Comisión pone a disposición de los usuarios:', 'El art. 10.4 lo indica.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 formularios Ley 43/2010', 'la Comisión Nacional del Sector Postal pondrá a disposición de los usuarios los formularios adecuados.', null, '97a0e1aa28b77f403b3e4019c8b1bf03216d285c7706ff49ff7f8e78a4843faa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '97a0e1aa28b77f403b3e4019c8b1bf03216d285c7706ff49ff7f8e78a4843faa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los datos de todos los envíos.', false), ('B', 'Los formularios adecuados para reclamar.', true), ('C', 'Las claves de Citypaq ajenas.', false), ('D', 'El contenido de las cartas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-premium-amp-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para reclamar por demora un Paq Premium, Correos indica un máximo de:', 'La ficha oficial fija 21 días.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Reclamación por demora', 'El cliente tendrá un máximo de 21 días a contar desde el primer intento de entrega.', null, 'af2740f4d45b99f148d4e4b2fc0287b957c5bc74b908b918acc477e9c669da23', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'af2740f4d45b99f148d4e4b2fc0287b957c5bc74b908b918acc477e9c669da23')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '1 día.', false), ('B', '21 días desde el primer intento de entrega.', true), ('C', '10 años.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El deterioro debe ponerse de manifiesto:', 'La ficha oficial fija ese plazo.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Reclamación por deterioro', 'se deberá poner de manifiesto en el momento de la entrega o dentro de los siguientes 7 días naturales a la entrega.', null, '713072f935619dcf43a1a5451a7d80eee64c0d9f13db0d9ffa3811e77ce3f10d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '713072f935619dcf43a1a5451a7d80eee64c0d9f13db0d9ffa3811e77ce3f10d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al año siguiente.', false), ('B', 'En el momento de la entrega o dentro de los 7 días naturales siguientes.', true), ('C', 'Nunca.', false), ('D', 'Solo si lo pide un vecino.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La reclamación por extravío de Paq Premium puede presentarse:', 'La ficha oficial fija ese intervalo.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Reclamación por extravío', 'mínimo 3 días y máximo 1 año, desde la fecha de admisión del envío.', null, 'ace51a8c720ffebbfd8a8e04201e44f198b7b5240ebeeca0655a7ec1a2802576', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ace51a8c720ffebbfd8a8e04201e44f198b7b5240ebeeca0655a7ec1a2802576')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el mismo día.', false), ('B', 'Con un mínimo de 3 días y un máximo de 1 año desde la admisión.', true), ('C', 'Sin ningún plazo.', false), ('D', 'Solo a los diez años.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La indemnización mínima de 40 €, según Correos, aplica:', 'La ficha oficial lo limita así.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Indemnización mínima Premium', 'La indemnización mínima es de 40€ solo para el Paq Premium y clientes sin contrato.', null, 'e46f2a2da8fdd4d8fc972cb86186a8d7e69624c83bb8e343a5574a57f611af6d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e46f2a2da8fdd4d8fc972cb86186a8d7e69624c83bb8e343a5574a57f611af6d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A todos los productos sin excepción.', false), ('B', 'Solo al Paq Premium y a clientes sin contrato.', true), ('C', 'Nunca.', false), ('D', 'Solo a cartas ordinarias.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-recibir-amp-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para incidencias de entrega, la web de Correos ofrece:', 'La página de Recibir remite a ese servicio.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Atención al cliente, canal', 'Te ayudamos a resolver las incidencias con tu envío.', null, '66154955fb84be2427fcafc559dbe61771ba2bfa88e487c3065d32dc4c5dc2cd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '66154955fb84be2427fcafc559dbe61771ba2bfa88e487c3065d32dc4c5dc2cd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ningún canal.', false), ('B', 'El contacto con Atención al Cliente.', true), ('C', 'La apertura del envío.', false), ('D', 'La publicación en redes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si ha ocurrido algo con el envío, Correos invita a consultar:', 'La página de Recibir lo indica.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Coberturas, consulta', 'Consulta las coberturas y garantías para tu tranquilidad.', null, 'e2e0fa09f4845db507a205d6d2d5ed918a6dbbd5d6900d203c907e080d6d012b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e2e0fa09f4845db507a205d6d2d5ed918a6dbbd5d6900d203c907e080d6d012b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el horario de una oficina.', false), ('B', 'Las coberturas y garantías del envío.', true), ('C', 'Los datos de otros clientes.', false), ('D', 'El convenio colectivo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Con Modify, según Correos, se puede gestionar la entrega:', 'La página de Recibir lo presenta así.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Modify, destinatario', 'Si estás esperando un paquete y no vas a estar en la dirección indicada, ahora puedes gestionar la entrega de tu envío.', null, '861f86e57e6f53adcb54c94d5f0d446ecfa7e6c7f0ae08430bd209095bdee042', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '861f86e57e6f53adcb54c94d5f0d446ecfa7e6c7f0ae08430bd209095bdee042')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo después de destruir el envío.', false), ('B', 'Si no se va a estar en la dirección indicada.', true), ('C', 'Únicamente en aduana.', false), ('D', 'Sin ningún dato del envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 5 del Anexo III se dedica a:', 'El Anexo III de 14/10/2022 incluye el tema 5.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 5 título', 'Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios', null, 'c62cc62c594ff69a0c302aa643645fbe38b8fc2adf917b9ff46eb8a355835c2e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c62cc62c594ff69a0c302aa643645fbe38b8fc2adf917b9ff46eb8a355835c2e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo filatelia.', false), ('B', 'Nuevas líneas de negocio, como Correos Logística y Correos Frío.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo el Código Penal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-citypaq-amp-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las taquillas Citypaq de Canarias, según Correos:', 'La página oficial de Citypaq lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Canarias y aduana', 'las taquillas de Citypaq de Canarias no admiten envíos cuyo contenido de mercancías esté sujeta a tratamientos o pago de importes aduaneros.', null, '7c45e53db6cade2047ba9ff884921fcf54bd9a7e7b808782ddabbf1410201f4f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7c45e53db6cade2047ba9ff884921fcf54bd9a7e7b808782ddabbf1410201f4f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Admiten cualquier mercancía sujeta a aduana.', false), ('B', 'No admiten envíos cuyo contenido esté sujeto a tratamientos o pago de importes aduaneros.', true), ('C', 'Solo admiten cartas sin dirección.', false), ('D', 'Están cerradas siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Desde Citypaq se puede enviar, según Correos, a:', 'La página oficial delimita esos destinos.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, destinos nacionales ampliación', 'Puedes enviar a cualquier punto de la península, Baleares y Canarias', null, 'a5440d10d8282c8455834d9bbaec7828e393e500f1b1f475096122e9a58eb10b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a5440d10d8282c8455834d9bbaec7828e393e500f1b1f475096122e9a58eb10b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la misma ciudad.', false), ('B', 'Cualquier punto de la península, Baleares y Canarias, con las exclusiones aduaneras publicadas.', true), ('C', 'Únicamente países terceros.', false), ('D', 'Solo Ceuta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al preparar un envío Citypaq, la app pide primero:', 'La página oficial indica ese primer paso.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, peso y medidas app', 'debes establecer las medidas y peso de tu envío.', null, '4e18ee6f926cbd632525a182fa2d950f6d2f2a7980d3d2bdf598fb7bfefaf0ae', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4e18ee6f926cbd632525a182fa2d950f6d2f2a7980d3d2bdf598fb7bfefaf0ae')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El color del paquete.', false), ('B', 'Las medidas y el peso del envío.', true), ('C', 'El IBAN del destinatario.', false), ('D', 'Una autorización judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Con Citypaq renting, Correos indica que se puede comprar en tiendas:', 'La FAQ oficial lo delimita.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq renting, UE', 'comprar en todas aquellas que se encuentren dentro de la Unión Europea, salvo las que pertenezcan a territorios con régimen fiscal distinto al IVA.', null, '7053449eea26680ac51c1182ac2eaf7aa5919d09b1fbacd3afb2970963f630c0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7053449eea26680ac51c1182ac2eaf7aa5919d09b1fbacd3afb2970963f630c0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De cualquier territorio sin límite.', false), ('B', 'De la Unión Europea, salvo territorios con régimen fiscal distinto al IVA.', true), ('C', 'Solo de fuera de Europa.', false), ('D', 'Únicamente nacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre las excepciones de Citypaq por trámites aduaneros figuran:', 'La FAQ oficial las cita.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, excepciones fiscales', 'Entre estas excepciones están también Ceuta, Melilla y Canarias debido a las necesidades de trámites aduaneros.', null, '5e191606deca85f6b705de92bc836fe0d684c4edab978abb46b48b3663e1f9f4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5e191606deca85f6b705de92bc836fe0d684c4edab978abb46b48b3663e1f9f4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todas las capitales de provincia.', false), ('B', 'Ceuta, Melilla y Canarias.', true), ('C', 'Solo Madrid.', false), ('D', 'Ninguna.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-enviar-amp-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío ligero internacional se presenta como:', 'La página de Enviar lo describe así.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío ligero, precio', 'Hasta 2 kg al mejor precio a cualquier lugar del mundo', null, 'd3b10baa0548330b1aabf56a196dc299def2d0dc8668991dbb64634c90566c70', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd3b10baa0548330b1aabf56a196dc299def2d0dc8668991dbb64634c90566c70')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El más caro siempre.', false), ('B', 'Hasta 2 kg al mejor precio a cualquier lugar del mundo.', true), ('C', 'Solo nacional.', false), ('D', 'Sin límite de peso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En cartas y documentos internacionales, Correos indica que se puede enviar:', 'La página de Enviar lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Documentos, sobre', 'Envía cualquier tipo de documento o sobre.', null, '5fd55e0ba863c0491e9d2d08c87126f972e8e95a550ad8376168494ce7f160f8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5fd55e0ba863c0491e9d2d08c87126f972e8e95a550ad8376168494ce7f160f8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo paquetes de 30 kg.', false), ('B', 'Cualquier tipo de documento o sobre.', true), ('C', 'Únicamente dinero sin embalaje.', false), ('D', 'Nada fuera de España.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío rápido internacional, según Correos, llega:', 'La página de Enviar lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío rápido internacional', 'Envíos a cualquier parte del mundo en el menor tiempo posible.', null, 'f4db3680b96d52a722b575bd5b283a7ee37f4567d6d6b9eaae525605528de3a8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f4db3680b96d52a722b575bd5b283a7ee37f4567d6d6b9eaae525605528de3a8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a una provincia.', false), ('B', 'A cualquier parte del mundo en el menor tiempo posible.', true), ('C', 'Únicamente a Portugal.', false), ('D', 'Solo a capitales españolas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre paquetes internacionales, Correos indica que:', 'La página de Enviar lo presenta así.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paquetes internacionales', 'Tus paquetes llegarán donde quieras y cuando quieras, con Correos estarán seguros.', null, '4926587b84fb8d7b4d1ebcde80a54d80366dc75170c432cecedd316500735e5e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4926587b84fb8d7b4d1ebcde80a54d80366dc75170c432cecedd316500735e5e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No se pueden enviar paquetes fuera de España.', false), ('B', 'Los paquetes llegarán donde y cuando se necesite.', true), ('C', 'Solo se envían documentos.', false), ('D', 'Únicamente hay envíos nacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío ligero internacional admite, según Correos:', 'La página oficial indica 2 kg.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío ligero, 2 kg', 'Hasta 2 kg al mejor precio a cualquier lugar del mundo', null, '9c29ed46ffd06ee713263f84cbaf128b7705438b8d1826ad1b6220a2bf8998d2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9c29ed46ffd06ee713263f84cbaf128b7705438b8d1826ad1b6220a2bf8998d2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Hasta 30 kg.', false), ('B', 'Hasta 2 kg.', true), ('C', 'Hasta 100 kg.', false), ('D', 'Solo documentos sin peso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para saber a qué zona internacional corresponde un destino, Correos invita a:', 'La página de Enviar lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Zonas, consulta', '¿Quieres conocer a qué zona internacional corresponde el destino de tu envío? ¡Consúltalo aquí!', null, '5d2bdd29d89ff26969391f46ff1dca4c55d5d727fbaa9a1707e8def01ba06b27', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5d2bdd29d89ff26969391f46ff1dca4c55d5d727fbaa9a1707e8def01ba06b27')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No consultar nada.', false), ('B', 'Consultarlo en su web.', true), ('C', 'Preguntar solo al destinatario.', false), ('D', 'Usar un listado no oficial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-l43-amp-v1 (10 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Libros y publicaciones se admiten en el servicio universal si:', 'El art. 21.2 lo condiciona así.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.2 modalidades Ley 43/2010', 'siempre que éste se lleve a cabo con arreglo a alguna de las modalidades previstas en el apartado anterior.', null, 'cbeac2cd3beaf0d7f3a0ec310db3074970240197eef3bd5144665500111bfc1e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cbeac2cd3beaf0d7f3a0ec310db3074970240197eef3bd5144665500111bfc1e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No tienen destinatario.', false), ('B', 'Se remiten con arreglo a alguna modalidad del artículo 21.1.', true), ('C', 'Están prohibidos.', false), ('D', 'Solo van por mensajería privada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los servicios incluidos en el servicio postal universal se delimitan:', 'El art. 37.2.a remite al art. 21.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 37.2.a remisión Ley 43/2010', 'de conformidad con lo establecido en el artículo 21 de la presente ley.', null, 'bd6974427aaa744973d7ad45a25f86c2deb3e502cdc4a1ebc985841d40b5a288', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bd6974427aaa744973d7ad45a25f86c2deb3e502cdc4a1ebc985841d40b5a288')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por cada oficina.', false), ('B', 'Conforme al artículo 21 de la ley.', true), ('C', 'Por el destinatario.', false), ('D', 'Sin ninguna norma.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los servicios universales con obligaciones de servicio público se encomiendan:', 'El art. 2 párrafo 2 lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 2 DA primera Ley 43/2010', 'encomendados al operador designado conforme a la disposición adicional primera', null, '58740c2b486c9603d051133a2075a2e2ac6e449229687f14e173385c5049b342', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '58740c2b486c9603d051133a2075a2e2ac6e449229687f14e173385c5049b342')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A cualquier comercio.', false), ('B', 'Al operador designado conforme a la disposición adicional primera.', true), ('C', 'Solo a ayuntamientos.', false), ('D', 'A ningún operador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los medios de franqueo son efectos o signos que acreditan:', 'El art. 3.7 los define así.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 pago Ley 43/2010', 'aquellos efectos o signos que acreditan el pago de los servicios postales', null, 'ceb70c586a1a11f47e1e4050fb8c9f6174667ca1d52a1ab965d246a6ae6fcc4a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ceb70c586a1a11f47e1e4050fb8c9f6174667ca1d52a1ab965d246a6ae6fcc4a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La identidad del destinatario.', false), ('B', 'El pago de los servicios postales del ámbito universal.', true), ('C', 'El contenido del envío.', false), ('D', 'Una autorización judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La recogida de la red postal se realiza:', 'El art. 3.12.a lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.a territorio Ley 43/2010', 'en los puntos de acceso de todo el territorio nacional.', null, '4efd3ae787aa0ecd61b72a009a0624ff49bc00c789561a7a11cd6b97df2388df', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4efd3ae787aa0ecd61b72a009a0624ff49bc00c789561a7a11cd6b97df2388df')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En un solo punto nacional.', false), ('B', 'En los puntos de acceso de todo el territorio nacional.', true), ('C', 'Solo en aduanas.', false), ('D', 'Únicamente a petición judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las señas del domicilio en la dirección postal contienen:', 'El art. 3.15 lo detalla.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.15 vía Ley 43/2010', 'el nombre de la vía y el número de la finca', null, 'dcfe2f7af7cbe03ed3b384cf5ccfb24f289cb3c5ad6f5f6158d64c019fc1e69f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'dcfe2f7af7cbe03ed3b384cf5ccfb24f289cb3c5ad6f5f6158d64c019fc1e69f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el teléfono.', false), ('B', 'El nombre de la vía y el número de la finca.', true), ('C', 'Únicamente el DNI.', false), ('D', 'El IBAN.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Están exentos de precio, en el operador designado, los envíos a los que:', 'El art. 34.3.b lo establece.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.3.b UPU Ley 43/2010', 'Los envíos a los que la Unión Postal Universal confiera tal derecho, con el alcance establecido en los instrumentos internacionales que hayan sido ratificados por España.', null, 'b9b7b7218ef29ddebc92376bfb5d28e0263bf19e8e4e598ec82dd8ec6f02c013', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b9b7b7218ef29ddebc92376bfb5d28e0263bf19e8e4e598ec82dd8ec6f02c013')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier particular otorgue gratuidad.', false), ('B', 'La Unión Postal Universal confiera tal derecho, según los instrumentos ratificados por España.', true), ('C', 'El destinatario no quiera pagar.', false), ('D', 'Nadie, porque no hay exenciones.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El resguardo de un certificado se facilita:', 'El art. 16 exige petición y pago.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 petición Ley 43/2010', 'a petición del mismo y previo pago del importe que corresponda', null, '0047c3616aa4f3fd3d37030c8ea416a6db884e6b43394c084bdf44a2c5a49c3c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0047c3616aa4f3fd3d37030c8ea416a6db884e6b43394c084bdf44a2c5a49c3c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre de oficio y gratis en todo caso.', false), ('B', 'A petición del remitente y previo pago del importe que corresponda.', true), ('C', 'Solo al destinatario.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Pueden prestar servicios postales en España, entre otros:', 'El art. 38.2 fija esas condiciones y el establecimiento permanente.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 38.2 nacionalidad Ley 43/2010', 'las personas naturales con la nacionalidad de un Estado miembro de la Unión Europea o cualquier persona jurídica de las contempladas en el artículo 48 del Tratado de la Comunidad Europea y establecida en un Estado miembro', null, '7d314a7b1cf449e66b98e5dd3166005cbd685c84ecdb5ff686696d9d16ba3910', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7d314a7b1cf449e66b98e5dd3166005cbd685c84ecdb5ff686696d9d16ba3910')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo personas sin establecimiento.', false), ('B', 'Personas naturales nacionales de un Estado miembro de la UE o personas jurídicas establecidas en un Estado miembro.', true), ('C', 'Únicamente el operador designado.', false), ('D', 'Cualquier persona sin comunicar datos al Registro.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un envío con origen en otro Estado miembro de la UE es:', 'El art. 3.6 lo califica así.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.6 UE Ley 43/2010', '«Correo transfronterizo»: correo con origen o destino en otro Estado miembro de la Unión Europea o un país tercero.', null, 'fda2bc937dd8ff6dcc64c57c568dd85ba2b886ace4901de924952c956415c6a1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fda2bc937dd8ff6dcc64c57c568dd85ba2b886ace4901de924952c956415c6a1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Correo interno de una oficina.', false), ('B', 'Correo transfronterizo.', true), ('C', 'Un envío sin dirección.', false), ('D', 'Un giro postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-paq-amp-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Envíos nacionales (particulares)', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El límite de peso publicado de Paq Estándar es:', 'La ficha oficial indica 30 kg.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, 30 kg ficha', 'envíos de hasta 30 kg', null, 'cbade12f4b4385d3794165bcea791fa9d64b3332035355a2a30e5ad939907105', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cbade12f4b4385d3794165bcea791fa9d64b3332035355a2a30e5ad939907105')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2 kg.', false), ('B', '30 kg.', true), ('C', '100 kg.', false), ('D', '200 g.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El plazo publicado de Paq Estándar es:', 'La ficha oficial indica 48-72 horas.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, 48-72', 'entre 48 y 72 horas, dependiendo del origen y el destino.', null, '07b19185f0f5014d12af32e0c6cfcf94d0173c2a92a79e173b81bc8ca2cd053b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '07b19185f0f5014d12af32e0c6cfcf94d0173c2a92a79e173b81bc8ca2cd053b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El mismo día siempre.', false), ('B', 'Entre 48 y 72 horas, según origen y destino.', true), ('C', 'Un mes.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Estándar cubre, según Correos:', 'La ficha oficial indica esos destinos.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, Andorra y Portugal', 'para envíos nacionales, Andorra y Portugal peninsular.', null, '98ae48e8b01241225863c8bcee63c93193a7c059c7cc8a4a49f073caf0ae1122', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '98ae48e8b01241225863c8bcee63c93193a7c059c7cc8a4a49f073caf0ae1122')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Ceuta.', false), ('B', 'Envíos nacionales, Andorra y Portugal peninsular.', true), ('C', 'Únicamente Asia.', false), ('D', 'Solo envíos sin dirección.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-premium-amp-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En envíos con origen o destino en Andorra, Canarias, Ceuta y Melilla:', 'La ficha de Paq Premium lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Aduana y plazos', 'no se contabilizará el tiempo destinado a la tramitación aduanera.', null, '9f4250ad8a0eefe5ce42f92d2bfbf997887ea9d11356cbec3af20d4026a212ba', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9f4250ad8a0eefe5ce42f92d2bfbf997887ea9d11356cbec3af20d4026a212ba')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No hay ningún trámite.', false), ('B', 'No se contabiliza el tiempo destinado a la tramitación aduanera.', true), ('C', 'Se duplica siempre el plazo.', false), ('D', 'Se anula el envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Paq Premium, los datos de remitente y destinatario deben ir:', 'La ficha oficial lo exige.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, visible ampliación', 'en un lugar visible sobre el embalaje.', null, '9c8ffb7d599eeaf5b50b87dd2e847714a4cd117e59a404d32bdbf3fdedea7268', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9c8ffb7d599eeaf5b50b87dd2e847714a4cd117e59a404d32bdbf3fdedea7268')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ocultos dentro del paquete.', false), ('B', 'En un lugar visible sobre el embalaje.', true), ('C', 'Solo en un SMS.', false), ('D', 'Sin indicarse.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para agilizar el trámite, Correos indica que se puede:', 'La ficha de Paq Premium lo recomienda.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, agilizar', 'generar la etiqueta y pagar el envío para agilizar el trámite.', null, 'dafab1b8819c42d94772b95009b877c3ea02458fb725b94d49f6d77072495078', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'dafab1b8819c42d94772b95009b877c3ea02458fb725b94d49f6d77072495078')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Omitir el destinatario.', false), ('B', 'Generar la etiqueta y pagar el envío.', true), ('C', 'Enviar sin embalaje.', false), ('D', 'No identificar al operador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-recibir-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las mercancías internacionales, incluso compradas por internet:', 'La página de Recibir lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Tramitación aduanera', 'todas las mercancías, incluso las compradas por internet, pueden estar sujetas a restricciones y al pago de importes aduaneros y de gestión por parte de Correos', null, 'aeac8ab836d04c0346507f14f5da8e27c66ec320cd855635404667cfc57d66c1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'aeac8ab836d04c0346507f14f5da8e27c66ec320cd855635404667cfc57d66c1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca pasan control.', false), ('B', 'Pueden estar sujetas a restricciones y al pago de importes aduaneros y de gestión.', true), ('C', 'Se entregan siempre sin trámite.', false), ('D', 'Solo las controla el destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si se espera un envío internacional o de algún territorio especial, Correos advierte de:', 'La página de Recibir lo indica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Territorios especiales', 'Si estás esperando un envío internacional o de algún territorio especial', null, '911e15d1ce8b1ee1bfcc82e0798c85e9ae03f033218f4e08403dd3a7d89ad1ad', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '911e15d1ce8b1ee1bfcc82e0798c85e9ae03f033218f4e08403dd3a7d89ad1ad')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que no hay ningún trámite.', false), ('B', 'Posibles restricciones e importes aduaneros y de gestión.', true), ('C', 'La gratuidad automática.', false), ('D', 'La entrega sin identificación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-bases-amp-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 6 del Anexo III se dedica a:', 'El Anexo III de 14/10/2022 incluye el tema 6.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 6 título', 'Herramientas. Funciones y utilidad', null, 'f2dad31cc5e74a8c1a84d3cf3c32829dc97148e33080c598e0cfa85fb0491ab5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f2dad31cc5e74a8c1a84d3cf3c32829dc97148e33080c598e0cfa85fb0491ab5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo aduanas.', false), ('B', 'Herramientas, sus funciones y utilidad.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo el Código Civil.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-l43-amp-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La admisión obligatoria del operador designado se produce si el envío:', 'El art. 36 lo condiciona a esos medios.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 36 medios ley Ley 43/2010', 'si se presentan con los medios de franqueo descritos en la presente Ley.', null, '2663b9a19d21cfa2066b9f8f291c08d3ee627f7e3239e297e7c4e60bf7301625', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2663b9a19d21cfa2066b9f8f291c08d3ee627f7e3239e297e7c4e60bf7301625')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No lleva ningún dato.', false), ('B', 'Se presenta con los medios de franqueo descritos en la ley.', true), ('C', 'Va sin destinatario.', false), ('D', 'Contiene objetos prohibidos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras la admisión, el operador:', 'El art. 3.12.b lo indica.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.b responsable Ley 43/2010', 'y del que se hace responsable.', null, '20df5c3e5c23e0841b46dccf9cfaac6ce77d4a8d1e717adfb817a81bd2bae76d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '20df5c3e5c23e0841b46dccf9cfaac6ce77d4a8d1e717adfb817a81bd2bae76d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Deja de responder.', false), ('B', 'Se hace responsable del proceso postal integral.', true), ('C', 'Puede abrir el envío.', false), ('D', 'Debe destruirlo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-lbc-amp-v1 (8 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 10/2010, de prevención del blanqueo de capitales y de la financiación del terrorismo (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los sujetos obligados identificarán a quienes pretendan:', 'El art. 3.1 impone la identificación formal.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 3.1 Ley 10/2010', 'Los sujetos obligados identificarán a cuantas personas físicas o jurídicas pretendan establecer relaciones de negocio o intervenir en cualesquiera operaciones.', null, 'beab477f17ee4727b97e75f4c7ef6114c834f603c933079196086532ba4d453b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'beab477f17ee4727b97e75f4c7ef6114c834f603c933079196086532ba4d453b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo consultar un horario.', false), ('B', 'Establecer relaciones de negocio o intervenir en cualesquiera operaciones.', true), ('C', 'Únicamente recoger una carta ordinaria.', false), ('D', 'Nada, porque no hay identificación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Queda prohibida, en particular:', 'El art. 3.1 lo prohíbe expresamente.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 3.1 prohibición Ley 10/2010', 'Queda prohibida, en particular, la apertura, contratación o mantenimiento de cuentas, libretas de ahorro, cajas de seguridad, activos o instrumentos numerados, cifrados, anónimos o con nombres ficticios.', null, '9aeaac7996f3332ddabff3fb0b89b9ead1551d48d428115c87eecfe880c17a0d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9aeaac7996f3332ddabff3fb0b89b9ead1551d48d428115c87eecfe880c17a0d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La identificación con documentos fehacientes.', false), ('B', 'La apertura o mantenimiento de cuentas o instrumentos numerados, cifrados, anónimos o con nombres ficticios.', true), ('C', 'La conservación de documentos.', false), ('D', 'La formación de empleados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La identidad de los intervinientes se comprueba:', 'El art. 3.2 lo exige.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 3.2 Ley 10/2010', 'los sujetos obligados comprobarán la identidad de los intervinientes mediante documentos fehacientes.', null, 'acf671e0b5632109a84f9dc7ad47d6b81d8c11d157e454d300791fd3d72f972a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'acf671e0b5632109a84f9dc7ad47d6b81d8c11d157e454d300791fd3d72f972a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún documento.', false), ('B', 'Mediante documentos fehacientes, con carácter previo a la relación u operación.', true), ('C', 'Solo después de diez años.', false), ('D', 'Únicamente de palabra.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los sujetos obligados deben identificar:', 'El art. 4.1 lo impone.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 4.1 Ley 10/2010', 'Los sujetos obligados identificarán al titular real y adoptarán medidas adecuadas a fin de comprobar su identidad', null, 'c4e583c84368a2e57c395d93498da927c6e0f9f61068a190487fbebc6942d336', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c4e583c84368a2e57c395d93498da927c6e0f9f61068a190487fbebc6942d336')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo al destinatario de una carta ordinaria.', false), ('B', 'Al titular real, y comprobar su identidad antes de la relación u operación.', true), ('C', 'A nadie.', false), ('D', 'Únicamente al cartero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Es titular real, entre otros:', 'El art. 4.2.a lo define.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 4.2.a Ley 10/2010', 'La persona o personas físicas por cuya cuenta se pretenda establecer una relación de negocios o intervenir en cualesquiera operaciones.', null, '4d779251c2d7054438ed9ce35131d237b206aea941ff91c9678e5e67d7a81dec', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4d779251c2d7054438ed9ce35131d237b206aea941ff91c9678e5e67d7a81dec')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier empleado de la oficina.', false), ('B', 'La persona física por cuya cuenta se pretenda establecer una relación de negocios o intervenir en una operación.', true), ('C', 'Solo el operador postal.', false), ('D', 'El destinatario de un aviso de llegada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La financiación del terrorismo es, según la ley:', 'El art. 1.3 la define.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 1.3 Ley 10/2010', 'el suministro, el depósito, la distribución o la recogida de fondos o bienes, por cualquier medio, de forma directa o indirecta, con la intención de utilizarlos o con el conocimiento de que serán utilizados, íntegramente o en parte, para la comisión de cualquiera de los delitos de terrorismo', null, '67a793e2dca357586b4282576830068d3ade0adc4bd1e2364a2d05ba889c0282', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '67a793e2dca357586b4282576830068d3ade0adc4bd1e2364a2d05ba889c0282')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier envío postal.', false), ('B', 'El suministro, depósito, distribución o recogida de fondos o bienes para delitos de terrorismo.', true), ('C', 'La venta de sellos.', false), ('D', 'El reenvío de correspondencia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si un envío postal contiene medios de pago no acompañados por importe igual o superior a 10.000 euros:', 'El art. 34.2 regula esa declaración.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 34.2 Ley 10/2010', 'por importe igual o superior a 10.000 euros o su contravalor en moneda extranjera, deberá presentarse declaración', null, 'ff255930cbffcc30fe8f1055c2332d68de1f12bbb3a1d9595259964a08bd707c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ff255930cbffcc30fe8f1055c2332d68de1f12bbb3a1d9595259964a08bd707c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No hay ninguna obligación.', false), ('B', 'Debe presentarse declaración en el plazo legal, a cargo del remitente o del destinatario según el sentido del movimiento.', true), ('C', 'Basta con un aviso verbal.', false), ('D', 'Solo se declara si el envío es certificado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los sujetos obligados de la Ley 10/2010 figuran:', 'El art. 2.1.j los incluye.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 2.1.j sujetos Ley 10/2010', 'Los servicios postales respecto de las actividades de giro o transferencia.', null, '0c0a285415bf2134b8a3ec2da3adc5aead81bc568c3eaed0b03a8359ce3ef52e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0c0a285415bf2134b8a3ec2da3adc5aead81bc568c3eaed0b03a8359ce3ef52e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier destinatario de una carta.', false), ('B', 'Los servicios postales respecto de las actividades de giro o transferencia.', true), ('C', 'Solo los clubes deportivos.', false), ('D', 'Únicamente los particulares sin actividad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-lopdgdd-amp-v1 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley Orgánica 3/2018, de Protección de Datos Personales y garantía de los derechos digitales (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Conforme al RGPD, los datos personales serán:', 'El art. 4.1 de la LOPDGDD remite al art. 5.1.d RGPD.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 4.1 LOPDGDD', 'los datos serán exactos y, si fuere necesario, actualizados.', null, '0a1f13a99cb6bccc399b55b6f1df5d778415612c3ea441109f69ec18b1daf64c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0a1f13a99cb6bccc399b55b6f1df5d778415612c3ea441109f69ec18b1daf64c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Inexactos si así se decide.', false), ('B', 'Exactos y, si fuere necesario, actualizados.', true), ('C', 'Públicos siempre.', false), ('D', 'Conservados sin finalidad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tratamiento fundado en una obligación legal exige:', 'El art. 8.1 lo exige.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 8.1 LOPDGDD', 'cuando así lo prevea una norma de Derecho de la Unión Europea o una norma con rango de ley', null, '37a9b55ec860cfe8eb98518b0dc16c651e27f9e3c064271489de47841cca7ae7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '37a9b55ec860cfe8eb98518b0dc16c651e27f9e3c064271489de47841cca7ae7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el criterio del encargado.', false), ('B', 'Una norma de Derecho de la Unión o una norma con rango de ley.', true), ('C', 'La petición de cualquier tercero.', false), ('D', 'Ninguna base jurídica.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para tratar datos cuya finalidad principal sea identificar ideología, afiliación sindical, religión u orientación sexual:', 'El art. 9.1 refuerza la protección de esas categorías.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 9.1 LOPDGDD', 'el solo consentimiento del afectado no bastará para levantar la prohibición del tratamiento de datos cuya finalidad principal sea identificar su ideología, afiliación sindical, religión, orientación sexual, creencias u origen racial o étnico.', null, 'f812c269da2ed8c2bb63cbfe664292f84f24371ba530e0f0287e2a36ecd3b9a7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f812c269da2ed8c2bb63cbfe664292f84f24371ba530e0f0287e2a36ecd3b9a7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Basta siempre el consentimiento.', false), ('B', 'El solo consentimiento del afectado no basta para levantar la prohibición, sin perjuicio de otros supuestos del art. 9.2 RGPD.', true), ('C', 'No hace falta ninguna base.', false), ('D', 'Puede hacerlo cualquier empleado sin límite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información básica al afectado debe contener, al menos:', 'El art. 11.2 enumera esos mínimos.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 11.2 LOPDGDD', 'La identidad del responsable del tratamiento y de su representante, en su caso.', null, '2defa50e6755c9930531a8605a7d351fd935193c290a8d8edbb2a99da1260ccf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2defa50e6755c9930531a8605a7d351fd935193c290a8d8edbb2a99da1260ccf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el logotipo de la empresa.', false), ('B', 'La identidad del responsable, la finalidad y la posibilidad de ejercer los derechos.', true), ('C', 'Los datos de todos los demás afectados.', false), ('D', 'Nada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los derechos de los artículos 15 a 22 RGPD pueden ejercerse:', 'El art. 12.1 lo permite.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 12.1 LOPDGDD', 'podrán ejercerse directamente o por medio de representante legal o voluntario.', null, 'de26450806b7f036c9e5893613ada6fa9ec7418005c77f95b1f77c8539ee0f36', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'de26450806b7f036c9e5893613ada6fa9ec7418005c77f95b1f77c8539ee0f36')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por un abogado obligatorio.', false), ('B', 'Directamente o por medio de representante legal o voluntario.', true), ('C', 'Únicamente por el responsable.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La prueba de haber respondido a una solicitud de derechos recae sobre:', 'El art. 12.4 lo establece.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 12.4 LOPDGDD', 'La prueba del cumplimiento del deber de responder a la solicitud de ejercicio de sus derechos formulado por el afectado recaerá sobre el responsable.', null, '07cc59018d6e93ba658037bd8d20d18059a57b56c49046b98442a7cbff6b5a69', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '07cc59018d6e93ba658037bd8d20d18059a57b56c49046b98442a7cbff6b5a69')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El afectado siempre.', false), ('B', 'El responsable del tratamiento.', true), ('C', 'Cualquier tercero.', false), ('D', 'Nadie.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las actuaciones para atender el ejercicio de derechos serán, como regla:', 'El art. 12.7 parte de la gratuidad.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 12.7 LOPDGDD', 'Serán gratuitas las actuaciones llevadas a cabo por el responsable del tratamiento para atender las solicitudes de ejercicio de estos derechos', null, 'a29182e590946707413e8fb66c0ec77b2123c3bf32ad03431f2259a86551eeec', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a29182e590946707413e8fb66c0ec77b2123c3bf32ad03431f2259a86551eeec')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre de pago.', false), ('B', 'Gratuitas, sin perjuicio de las excepciones del RGPD y de la propia ley.', true), ('C', 'Solo para empresas.', false), ('D', 'Prohibidas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Puede considerarse repetitivo el ejercicio del derecho de acceso:', 'El art. 13.3 fija ese plazo.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 13.3 LOPDGDD', 'se podrá considerar repetitivo el ejercicio del derecho de acceso en más de una ocasión durante el plazo de seis meses, a menos que exista causa legítima para ello.', null, 'd049e808491aa042d91bb6fb61b3f084a21f5e7b254d661b0395b4bf919ce958', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd049e808491aa042d91bb6fb61b3f084a21f5e7b254d661b0395b4bf919ce958')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Si se pide una sola vez.', false), ('B', 'En más de una ocasión durante seis meses, salvo causa legítima.', true), ('C', 'Nunca.', false), ('D', 'Solo si lo pide un menor.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al ejercer la rectificación, el afectado debe indicar:', 'El art. 14 exige esa concreción y, si procede, documentación.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 14 LOPDGDD', 'el afectado deberá indicar en su solicitud a qué datos se refiere y la corrección que haya de realizarse.', null, '145cb888005d0eef3e51db78e6d9dc2aa25eaaa4705e9d4054df0382f0096685', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '145cb888005d0eef3e51db78e6d9dc2aa25eaaa4705e9d4054df0382f0096685')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo su nombre.', false), ('B', 'A qué datos se refiere y la corrección que haya de realizarse.', true), ('C', 'Los datos de otros usuarios.', false), ('D', 'Nada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el tratamiento está limitado, ello debe:', 'El art. 16.2 lo exige.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 16.2 LOPDGDD', 'El hecho de que el tratamiento de los datos personales esté limitado debe constar claramente en los sistemas de información del responsable.', null, 'c3bb21fa61de5bbdbbbf2b8f849e7954f65d2a965090bc627e703a35c94c240a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c3bb21fa61de5bbdbbbf2b8f849e7954f65d2a965090bc627e703a35c94c240a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ocultarse al sistema.', false), ('B', 'Constar claramente en los sistemas de información del responsable.', true), ('C', 'Publicarse en Internet.', false), ('D', 'Comunicarse a todos los clientes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tratamiento de datos de menores de catorce años basado en el consentimiento:', 'El art. 7.2 lo condiciona así.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 7.2 LOPDGDD', 'solo será lícito si consta el del titular de la patria potestad o tutela, con el alcance que determinen los titulares de la patria potestad o tutela.', null, 'cd8e2b4e4bbe4dc23989fb51dfecb8d3ec35a333967ad34b47db1073ec416d6a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cd8e2b4e4bbe4dc23989fb51dfecb8d3ec35a333967ad34b47db1073ec416d6a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es siempre lícito sin más.', false), ('B', 'Solo es lícito si consta el del titular de la patria potestad o tutela.', true), ('C', 'Está prohibido en todo caso.', false), ('D', 'Lo decide el encargado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El deber de confidencialidad se vincula a:', 'El art. 5.1 de la LOPDGDD remite a ese precepto.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 5.1 RGPD LOPDGDD', 'estarán sujetas al deber de confidencialidad al que se refiere el artículo 5.1.f) del Reglamento (UE) 2016/679.', null, '7b004d76cce378b088531329a366b651e2d31c197b4d03d5921e2018e37f37aa', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7b004d76cce378b088531329a366b651e2d31c197b4d03d5921e2018e37f37aa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ninguna norma europea.', false), ('B', 'El artículo 5.1.f del Reglamento (UE) 2016/679.', true), ('C', 'Solo un código interno no publicado.', false), ('D', 'El Código de Circulación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-ltrans-amp-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 19/2013, de transparencia, acceso a la información pública y buen gobierno (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los sujetos obligados publicarán de forma periódica y actualizada:', 'El art. 5.1 impone publicidad activa.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 5.1 Ley 19/2013', 'publicarán de forma periódica y actualizada la información cuyo conocimiento sea relevante para garantizar la transparencia de su actividad relacionada con el funcionamiento y control de la actuación pública.', null, 'e0d70f4cb79a2b83c03b132b87eb132370ea4d1ffadab1b2ca0919b5c0018911', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e0d70f4cb79a2b83c03b132b87eb132370ea4d1ffadab1b2ca0919b5c0018911')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los datos personales de todos los usuarios postales.', false), ('B', 'La información relevante para garantizar la transparencia de su actividad pública.', true), ('C', 'El contenido de las cartas.', false), ('D', 'Nada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información sujeta a transparencia se publica:', 'El art. 5.4 lo exige.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 5.4 Ley 19/2013', 'será publicada en las correspondientes sedes electrónicas o páginas web y de una manera clara, estructurada y entendible para los interesados', null, 'ad5aef2049a565a74b752e5d567acd498837cb261500c104cf834f516de81309', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ad5aef2049a565a74b752e5d567acd498837cb261500c104cf834f516de81309')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en papel y de forma incomprensible.', false), ('B', 'En sedes electrónicas o páginas web, de manera clara, estructurada y entendible.', true), ('C', 'Únicamente a petición judicial.', false), ('D', 'Nunca en Internet.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Todas las personas tienen derecho a:', 'El art. 12 reconoce el derecho de acceso.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 12 Ley 19/2013', 'Todas las personas tienen derecho a acceder a la información pública, en los términos previstos en el artículo 105.b) de la Constitución Española, desarrollados por esta Ley.', null, '88bb47e938c63b41b0e49f88caa89621ad1e9c238812f81753061163dfe127eb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '88bb47e938c63b41b0e49f88caa89621ad1e9c238812f81753061163dfe127eb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir envíos ajenos.', false), ('B', 'Acceder a la información pública, en los términos de la Constitución y de la ley.', true), ('C', 'Conocer el contenido de cualquier carta.', false), ('D', 'Obtener datos de salud de terceros sin límite.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Es información pública:', 'El art. 13 la define.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 13 Ley 19/2013', 'los contenidos o documentos, cualquiera que sea su formato o soporte, que obren en poder de alguno de los sujetos incluidos en el ámbito de aplicación de este título y que hayan sido elaborados o adquiridos en el ejercicio de sus funciones.', null, 'b8f939d74bd15198bb6351fa1d47966f8b2a3c63e2860c8a4a9d16c0756dda62', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b8f939d74bd15198bb6351fa1d47966f8b2a3c63e2860c8a4a9d16c0756dda62')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier dato privado de un particular sin relación con funciones públicas.', false), ('B', 'Los contenidos o documentos que obren en poder de los sujetos de la ley y se hayan elaborado o adquirido en el ejercicio de sus funciones.', true), ('C', 'Solo los secretos comerciales.', false), ('D', 'El contenido de los envíos postales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El derecho de acceso puede limitarse si acceder supone un perjuicio, entre otros, para:', 'El art. 14.1 enumera esos límites.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 14.1 Ley 19/2013', 'El derecho de acceso podrá ser limitado cuando acceder a la información suponga un perjuicio para:', null, '82b8d2a57cdfec753e7c7ace2452b049712903f08c16f8c774533c03a5774493', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '82b8d2a57cdfec753e7c7ace2452b049712903f08c16f8c774533c03a5774493')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La curiosidad de un particular.', false), ('B', 'La seguridad nacional, la defensa, la seguridad pública o la protección de datos, entre otros límites legales.', true), ('C', 'Cualquier petición, siempre.', false), ('D', 'Ningún interés.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También se aplica el título de transparencia a:', 'El art. 2.1.g incluye esas sociedades.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 2.1.g Ley 19/2013', 'Las sociedades mercantiles en cuyo capital social la participación, directa o indirecta, de las entidades previstas en este artículo sea superior al 50 por 100.', null, '81307a3a01d8c38c99f22ddd2ee5512b988cf0c18d1e5f65f98bb9c18d854d46', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '81307a3a01d8c38c99f22ddd2ee5512b988cf0c18d1e5f65f98bb9c18d854d46')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier particular sin vínculo público.', false), ('B', 'Las sociedades mercantiles con participación pública directa o indirecta superior al 50 por 100.', true), ('C', 'Solo a clubes deportivos privados.', false), ('D', 'Únicamente a Correos Express como marca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Toda la información de transparencia será:', 'El art. 5.5 lo exige.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 5.5 Ley 19/2013', 'Toda la información será comprensible, de acceso fácil y gratuito y estará a disposición de las personas con discapacidad', null, '2c3ebd47914b2dd212b93cd2cf4c9cae23ebd336d312613393dcf5fedb4b12d2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2c3ebd47914b2dd212b93cd2cf4c9cae23ebd336d312613393dcf5fedb4b12d2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De pago y de difícil acceso.', false), ('B', 'Comprensible, de acceso fácil y gratuito, y accesible para personas con discapacidad.', true), ('C', 'Solo verbal.', false), ('D', 'Secreta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');

-- Simulacro original: mismo formato, ahora limitado al tramo 0 de 5.
update public.products
   set config = config || '{"bank_slice":{"index":0,"of":5}}'::jsonb,
       title = 'Correos · Simulacro del test nº 1 (formato de la última convocatoria)',
       title_ca = 'Correus · Simulacre del test núm. 1 (format de l''última convocatòria)'
 where slug = 'correos-simulacro-2022';

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select v.slug, 'mock_exam', 'draft', v.title, v.title_ca, v.descr, v.descr_ca,
       b.id, false, true, v.config::jsonb
  from (values
    ('correos-simulacro-2022-2',
     'Correos · Simulacro del test nº 2 (formato de la última convocatoria)',
     'Correus · Simulacre del test núm. 2 (format de l''última convocatòria)',
     '100 preguntas de temario en 110 minutos, sin penalización. Banco distinto del simulacro nº 1 para no repetir preguntas.',
     '100 preguntes de temari en 110 minuts, sense penalització. Banc diferent del simulacre núm. 1.',
     '{"questions":100,"minutes":110,"penalty":0,"pass_mark":5.5,"max_mark":10,"topic_prefix":"correos-","locale":"es","bank_slice":{"index":1,"of":5}}'),
    ('correos-simulacro-2022-3',
     'Correos · Simulacro del test nº 3 (formato de la última convocatoria)',
     'Correus · Simulacre del test núm. 3 (format de l''última convocatòria)',
     '100 preguntas de temario en 110 minutos, sin penalización. Banco distinto de los simulacros nº 1 y 2.',
     '100 preguntes de temari en 110 minuts, sense penalització. Banc diferent dels simulacres núm. 1 i 2.',
     '{"questions":100,"minutes":110,"penalty":0,"pass_mark":5.5,"max_mark":10,"topic_prefix":"correos-","locale":"es","bank_slice":{"index":2,"of":5}}'),
    ('correos-simulacro-2022-4',
     'Correos · Simulacro del test nº 4 (formato de la última convocatoria)',
     'Correus · Simulacre del test núm. 4 (format de l''última convocatòria)',
     '100 preguntas de temario en 110 minutos, sin penalización. Banco distinto de los simulacros anteriores.',
     '100 preguntes de temari en 110 minuts, sense penalització. Banc diferent dels simulacres anteriors.',
     '{"questions":100,"minutes":110,"penalty":0,"pass_mark":5.5,"max_mark":10,"topic_prefix":"correos-","locale":"es","bank_slice":{"index":3,"of":5}}'),
    ('correos-simulacro-2022-5',
     'Correos · Simulacro del test nº 5 (formato de la última convocatoria)',
     'Correus · Simulacre del test núm. 5 (format de l''última convocatòria)',
     '100 preguntas de temario en 110 minutos, sin penalización. Banco distinto de los simulacros anteriores.',
     '100 preguntes de temari en 110 minuts, sense penalització. Banc diferent dels simulacres anteriors.',
     '{"questions":100,"minutes":110,"penalty":0,"pass_mark":5.5,"max_mark":10,"topic_prefix":"correos-","locale":"es","bank_slice":{"index":4,"of":5}}')
  ) as v(slug, title, title_ca, descr, descr_ca, config)
  cross join public.exam_bodies b
 where b.slug = 'correos-personal-laboral'
on conflict (slug) do update set config = excluded.config, title = excluded.title,
                                 title_ca = excluded.title_ca, description = excluded.description,
                                 description_ca = excluded.description_ca;

-- El simulacro de psicotécnicos incorpora tipos verbales ya existentes en el registro.
update public.products
   set config = '{"questions":10,"minutes":15,"penalty":0,"pass_mark":0,"max_mark":10,"item_types":{"series":2,"numeric":2,"analogies":1,"attention":1,"synonyms":1,"antonyms":1,"spelling":1,"letters":1},"locale":"es"}'::jsonb
 where slug = 'correos-simulacro-psicotecnicos-2022';

do $$
declare
  v_owner uuid;
  v_slug text;
  v_q int := 0;
  v_n int := 0;
begin
  select id into v_owner from public.profiles
   where role = 'owner' and status = 'active' order by created_at limit 1;
  if v_owner is null then
    raise notice 'No hay persona titular: las preguntas nuevas quedan en borrador.';
    return;
  end if;
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_owner, 'role', 'authenticated')::text, true);
  perform set_config('app.review_comment', 'Lote: ampliación Correos personal laboral (28/12/2026)', true);
  for v_slug in select slug from public.topics where slug like 'correos-%' order by slug loop
    perform public.review_topic_batch(v_slug, 'approved', true);
    v_q := v_q + public.review_topic_batch(v_slug, 'published', true);
  end loop;
  perform public.log_admin_action('content.publish_exam', 'exam_bodies', 'correos-personal-laboral',
    jsonb_build_object('questions', v_q,
                       'motivo', 'Ampliación del banco a 600 preguntas (28/12/2026)'));
  perform set_config('app.review_comment', '', true);
  perform set_config('request.jwt.claims', '', true);
  raise notice 'Correos ampliación: % preguntas publicadas', v_q;
end $$;

update public.products
   set status = 'published', published_at = coalesce(published_at, now())
 where slug in ('correos-temario-test-2022', 'correos-simulacro-2022',
                'correos-simulacro-2022-2', 'correos-simulacro-2022-3',
                'correos-simulacro-2022-4', 'correos-simulacro-2022-5',
                'correos-simulacro-psicotecnicos-2022', 'correos-10-simulacros',
                'correos-10-psicotecnicos')
   and status <> 'published'
   and exists (select 1 from public.questions q
                 join public.topics t on t.id = q.topic_id
                where t.slug like 'correos-%' and q.status = 'published');

commit;
