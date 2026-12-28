-- Correos · Personal laboral (28/12/2026).
-- Pasa correos-personal-laboral de coming_soon a available: 12 temas del Anexo III
-- (primer desarrollo de 14/10/2022), 240 preguntas y fichas, productos y simulacro.
-- Última convocatoria de referencia: 7.757 puestos (bases 27/05/2022; examen 07/05/2023).
-- A 28/12/2026 no hay bases nuevas publicadas: no se inventan plazas ni fechas.
-- Idempotente. Las preguntas entran en borrador y se publican al final si hay titular.
begin;

-- El seed crea la ficha después de las migraciones en una BD nueva: hay que asegurarla aquí.
insert into public.regions (slug, name, level)
values ('espana', 'España', 'estatal')
on conflict (slug) do nothing;

insert into public.organizations (slug, name, scope, region_id)
select 'correos', 'Correos', 'estatal', r.id from public.regions r where r.slug = 'espana'
on conflict (slug) do nothing;

insert into public.exam_bodies
  (slug, organization_id, name, name_ca, short_description, short_description_ca, category,
   availability, is_published, sort_order)
select 'correos-personal-laboral', o.id, 'Correos · Personal laboral', 'Correus · Personal laboral',
       'Ingreso de personal laboral fijo.', 'Ingrés de personal laboral fix.',
       'correos', 'available', true, 120
  from public.organizations o where o.slug = 'correos'
on conflict (slug) do update set availability = 'available', is_published = true;


update public.exam_bodies
   set availability = 'available', is_published = true
 where slug = 'correos-personal-laboral';

update public.user_exam_targets u set follow_only = false
  from public.exam_bodies b
 where u.exam_body_id = b.id and b.slug = 'correos-personal-laboral' and u.follow_only;

insert into public.sources (title, url, kind, publisher, published_on)
values
  ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)',
   'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf',
   'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14'),
  ('Correos · Personas y talento',
   'https://www.correos.com/personas-y-talento/',
   'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null),
  ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)',
   'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139',
   'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null)
on conflict (url) do nothing;

insert into public.exam_body_sources (exam_body_id, source_id)
select b.id, s.id from public.exam_bodies b, public.sources s
 where b.slug = 'correos-personal-laboral'
   and s.url in (
     'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf',
     'https://www.correos.com/personas-y-talento/',
     'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139')
on conflict do nothing;

insert into public.calls (exam_body_id, year, title, status, vacancies, application_start, application_end,
                          exam_date, source_id, is_published)
select b.id, 2022,
       'Ingreso de personal laboral fijo, Grupo IV (7.757 puestos; examen 07/05/2023)',
       'finished', 7757, null, null, '2023-05-07', s.id, true
  from public.exam_bodies b, public.sources s
 where b.slug = 'correos-personal-laboral'
   and s.url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'
   and not exists (select 1 from public.calls c where c.exam_body_id = b.id and c.year = 2022);

-- Correos personal laboral: preguntas en BORRADOR con cita literal de la fuente oficial y fichas de estudio.
-- Generado: bash scripts/content/preview-sql.sh content/correos-personal-laboral /tmp/correos-temario.sql. Idempotente.
-- Lote correos-01-marco-normativo-bases-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-01-marco-normativo', 'Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-01-marco-normativo' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 1 del programa oficial de la última convocatoria incluye:', 'Así figura el tema 1 en el Anexo III del primer desarrollo de 14/10/2022.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 1', 'TEMA 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios.', null, '02e7e4a064679e9c76372f4096737bbec4a0cc76d0241d745c1974a936158dc2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '02e7e4a064679e9c76372f4096737bbec4a0cc76d0241d745c1974a936158dc2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo ofimática.', false), ('B', 'Marco normativo postal, naturaleza jurídica, organismos reguladores, organizaciones postales internacionales y organización del Grupo Correos.', true), ('C', 'Únicamente el Código Civil.', false), ('D', 'Solo la Ley de Contratos del Sector Público.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el primer desarrollo de 14/10/2022, la convocatoria se publica:', 'Las bases indican correos.com y administracion.gob.es.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Publicación de la convocatoria', 'será expuesta en la página web de Correos, www.correos.com, en el punto de acceso general www.administracion.gob.es', null, '2c5fd784fbbfe835c50fafd7467b3441975ca77b49369c462e4459346554af97', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2c5fd784fbbfe835c50fafd7467b3441975ca77b49369c462e4459346554af97')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en el BOE.', false), ('B', 'En la web de Correos y en administracion.gob.es.', true), ('C', 'Únicamente en el DOGC.', false), ('D', 'Solo en el tablón de cada oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-01-marco-normativo-l43-v1 (18 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-01-marco-normativo', 'Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-01-marco-normativo' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el artículo 1.1 de la Ley 43/2010, el objeto de la ley es:', 'El art. 1.1 fija tres fines: servicio postal universal, comunicación postal y libre competencia.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.1 Ley 43/2010', 'El objeto de la presente ley es la regulación de los servicios postales con el fin de garantizar la prestación del servicio postal universal, de satisfacer las necesidades de comunicación postal dentro de España y de España con el extranjero, y de asegurar la libre competencia en el sector', null, 'f46c7e4fd2ec42b6acc6a205875fe2f8b6c1552ed68ff07f1e51f027cda40c55', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f46c7e4fd2ec42b6acc6a205875fe2f8b6c1552ed68ff07f1e51f027cda40c55')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Regular solo el régimen funcionarial de Correos.', false), ('B', 'Regular los servicios postales para garantizar el servicio postal universal, atender la comunicación postal y asegurar la libre competencia.', true), ('C', 'Liberalizar el servicio postal universal sin operador designado.', false), ('D', 'Atribuir a las comunidades autónomas la designación del operador postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'De acuerdo con el artículo 2 de la Ley 43/2010, los servicios postales:', 'El art. 2 declara el interés económico general y la libre competencia.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 2 Ley 43/2010', 'Los servicios postales son servicios de interés económico general que se prestan en régimen de libre competencia.', null, 'd6f93712046331df428fc2c40dd38517cd791cc040f425a3f0d3669669eeabd5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd6f93712046331df428fc2c40dd38517cd791cc040f425a3f0d3669669eeabd5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Son un monopolio estatal sin competencia.', false), ('B', 'Son servicios de interés económico general que se prestan en régimen de libre competencia.', true), ('C', 'Solo pueden prestarlos las oficinas de Correos.', false), ('D', 'Quedan fuera del interés general.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el artículo 3.1 de la Ley 43/2010, los servicios postales consisten en:', 'La definición legal enumera las seis fases del proceso postal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.1 Ley 43/2010', '«Servicios postales»: cualesquiera servicios consistentes en la recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales.', null, '69f3d54bc4b432dcd1c13e420d195f3980c364ef1c8172bdb0b7b4a89b5a73ee', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '69f3d54bc4b432dcd1c13e420d195f3980c364ef1c8172bdb0b7b4a89b5a73ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la venta de sellos.', false), ('B', 'La recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales.', true), ('C', 'Únicamente el transporte aéreo de mercancías.', false), ('D', 'La gestión de cuentas bancarias.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El «operador designado», según el artículo 3.9 de la Ley 43/2010, es:', 'El operador designado tiene encomendado el servicio postal universal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.9 Ley 43/2010', '«Operador designado»: el operador al que el Estado ha encomendado la prestación del servicio postal universal, de acuerdo con lo dispuesto en la presente ley.', null, '8403b82e65cf32f374c897189d98ddfd5d64da4fcd508775d2c3a5693b846b88', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8403b82e65cf32f374c897189d98ddfd5d64da4fcd508775d2c3a5693b846b88')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier empresa con autorización singular.', false), ('B', 'El operador al que el Estado ha encomendado la prestación del servicio postal universal.', true), ('C', 'La Comisión Nacional del Sector Postal.', false), ('D', 'El destinatario del envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según la disposición adicional primera de la Ley 43/2010, el operador designado es:', 'La DA 1.ª designa a Correos como operador del servicio postal universal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'DA 1.ª Ley 43/2010', 'La Sociedad Estatal Correos y Telégrafos, S.A., S.M.E., tiene la condición de operador designado por el Estado para prestar el servicio postal universal', null, '791ba7135a4bb0924e17d15e11557fd45c1072f06da29a5bbd7bfa134f4e8be0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '791ba7135a4bb0924e17d15e11557fd45c1072f06da29a5bbd7bfa134f4e8be0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier operador con declaración responsable.', false), ('B', 'La Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', true), ('C', 'La Unión Postal Universal.', false), ('D', 'Cada ayuntamiento en su término.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio postal universal, según el artículo 20, se presta:', 'El art. 20 exige permanencia, todo el territorio y precio asequible.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 20 Ley 43/2010', 'prestados en régimen ordinario y permanente en todo el territorio nacional y a precio asequible para todos los usuarios.', null, '1ffe27e0d2ab3644232e0ff269c7563d6f31a5068b829f4e9967b9b5c6a79eb6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1ffe27e0d2ab3644232e0ff269c7563d6f31a5068b829f4e9967b9b5c6a79eb6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en capitales de provincia.', false), ('B', 'En régimen ordinario y permanente en todo el territorio nacional y a precio asequible.', true), ('C', 'Únicamente bajo demanda de grandes clientes.', false), ('D', 'Solo para envíos internacionales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En el servicio postal universal, las cartas y tarjetas postales se incluyen hasta:', 'El art. 21.1.a fija dos kilogramos para cartas y tarjetas.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.1.a Ley 43/2010', 'Cartas y tarjetas postales que contengan comunicaciones escritas en cualquier tipo de soporte de hasta dos kilogramos de peso.', null, 'a2a35e25cde39596b97876edae176390bcd07a68a2d5b40e5120e1d3a4a0868f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a2a35e25cde39596b97876edae176390bcd07a68a2d5b40e5120e1d3a4a0868f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '500 gramos.', false), ('B', 'Dos kilogramos de peso.', true), ('C', 'Diez kilogramos.', false), ('D', 'Veinte kilogramos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los paquetes postales del servicio postal universal llegan hasta:', 'El art. 21.1.b incluye paquetes de hasta veinte kilogramos.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.1.b Ley 43/2010', 'Paquetes postales, con o sin valor comercial, de hasta veinte kilogramos de peso.', null, '564f22b4c0f839a803839c7748819c87e7fe50aeb1e01a45b4e2afcd35400efb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '564f22b4c0f839a803839c7748819c87e7fe50aeb1e01a45b4e2afcd35400efb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dos kilogramos.', false), ('B', 'Diez kilogramos.', false), ('C', 'Veinte kilogramos de peso.', true), ('D', 'Treinta kilogramos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El artículo 5 de la Ley 43/2010 obliga a prestar el servicio:', 'El secreto postal se vincula a los arts. 18.3 y 55.2 CE.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 5 Ley 43/2010', 'Los operadores postales deberán realizar la prestación de los servicios con plena garantía del secreto de las comunicaciones postales', null, '162cc6569f5c55946917ad86f9d3ea428a27320161a25468b1ed2945062345bf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '162cc6569f5c55946917ad86f9d3ea428a27320161a25468b1ed2945062345bf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin deber de secreto.', false), ('B', 'Con plena garantía del secreto de las comunicaciones postales.', true), ('C', 'Solo si el remitente lo pide por escrito.', false), ('D', 'Únicamente en envíos certificados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El derecho al servicio postal universal implica un servicio:', 'El art. 8 reconoce calidad, permanencia, territorio nacional y precio asequible.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 Ley 43/2010', 'Los usuarios tendrán derecho a la prestación de un servicio postal universal de calidad prestado de forma permanente, en todo el territorio nacional y a precios asequibles.', null, 'e91684cc9a6594ad6460de877c688f3975ce438a78424ef071a4c860fff3b826', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e91684cc9a6594ad6460de877c688f3975ce438a78424ef071a4c860fff3b826')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ocasional y solo urbano.', false), ('B', 'De calidad, permanente, en todo el territorio nacional y a precios asequibles.', true), ('C', 'Gratuito para todos los envíos.', false), ('D', 'Limitado a personas jurídicas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tienen la consideración de Autoridad Nacional de Reglamentación:', 'La ley atribuye esa condición al Gobierno, al ministerio competente y a la Comisión Nacional del Sector Postal.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.16 Ley 43/2010', '«Autoridad Nacional de Reglamentación»: el Gobierno, los órganos superiores y directivos del Ministerio de Fomento y la Comisión Nacional del Sector Postal', null, 'eed3c7c0220b2cf1b08708b1317fdc566684e005e6b66423cd96731a987dd70f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'eed3c7c0220b2cf1b08708b1317fdc566684e005e6b66423cd96731a987dd70f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Correos.', false), ('B', 'El Gobierno, los órganos competentes del ministerio y la Comisión Nacional del Sector Postal.', true), ('C', 'Únicamente las comunidades autónomas.', false), ('D', 'La Unión Postal Universal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Quedan excluidos del ámbito de la Ley 43/2010:', 'El art. 4 excluye la autoprestación y los envíos sin dirección.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 4 Ley 43/2010', 'Quedan excluidos del ámbito de aplicación de esta ley los servicios realizados en régimen de autoprestación, así como los servicios relativos a los envíos sin dirección postal del destinatario.', null, '5d089271a8e443c8292a1452f9133ca1bf77b39c9be0e023770057e60b6dea11', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5d089271a8e443c8292a1452f9133ca1bf77b39c9be0e023770057e60b6dea11')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todos los paquetes con valor comercial.', false), ('B', 'Los servicios en régimen de autoprestación y los envíos sin dirección postal del destinatario.', true), ('C', 'Las cartas de hasta dos kilogramos.', false), ('D', 'Los envíos certificados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los principios del servicio postal universal, según el artículo 22.1, son:', 'El art. 22.1 enumera esos cinco principios.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1 Ley 43/2010', 'se regirán por los principios de equidad, no discriminación, continuidad, buena fe, y adaptación a las necesidades de los usuarios.', null, '3c08c6f800a677fd9ca54274db637bf338fc26a5ca0a6b640e095d2393f068a5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3c08c6f800a677fd9ca54274db637bf338fc26a5ca0a6b640e095d2393f068a5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Rentabilidad, exclusividad y secreto comercial.', false), ('B', 'Equidad, no discriminación, continuidad, buena fe y adaptación a las necesidades de los usuarios.', true), ('C', 'Solo la libre competencia.', false), ('D', 'Gratuidad y universalidad lingüística.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Son puntos de acceso a la red postal:', 'La definición incluye centros de admisión masiva, oficinas, estafetas y buzones.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.13 Ley 43/2010', 'tales como los centros de admisión masiva, las oficinas, estafetas y buzones a disposición del público.', null, '67768d52c0735c9889b9b6a5c6f5a6a2d58e5dd21ca1d8fd722e810817981a90', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '67768d52c0735c9889b9b6a5c6f5a6a2d58e5dd21ca1d8fd722e810817981a90')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los domicilios de los destinatarios.', false), ('B', 'Centros de admisión masiva, oficinas, estafetas y buzones, entre otras instalaciones físicas.', true), ('C', 'Únicamente los aeropuertos.', false), ('D', 'Las sedes de los reguladores.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El artículo 1.2 reconoce a remitentes y destinatarios:', 'El derecho se reconoce a remitentes y destinatarios.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.2 Ley 43/2010', 'Todos los usuarios remitentes o destinatarios de envíos postales tienen derecho a un servicio postal universal de calidad y a precios asequibles', null, 'bca37b178341c0335a0e795a3a2bb260e3d669611c733cca5f5ec8ef5c20f6c9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bca37b178341c0335a0e795a3a2bb260e3d669611c733cca5f5ec8ef5c20f6c9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El derecho a un empleo fijo en Correos.', false), ('B', 'El derecho a un servicio postal universal de calidad y a precios asequibles.', true), ('C', 'La gratuidad de todos los certificados.', false), ('D', 'La obligación de usar solo el operador designado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El correo transfronterizo es el correo:', 'La definición cubre UE y países terceros.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.6 Ley 43/2010', '«Correo transfronterizo»: correo con origen o destino en otro Estado miembro de la Unión Europea o un país tercero.', null, '2a965ea7cf7e4be702ec12a5b243a18549ae9c88bb3d871b0b6a93ff4628d3e9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2a965ea7cf7e4be702ec12a5b243a18549ae9c88bb3d871b0b6a93ff4628d3e9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entre dos provincias españolas.', false), ('B', 'Con origen o destino en otro Estado miembro de la UE o un país tercero.', true), ('C', 'Solo el dirigido a Andorra.', false), ('D', 'El depositado en un buzón urbano.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La prestación de servicios postales se realiza:', 'El título IV parte de la libre competencia.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 37.1 Ley 43/2010', 'La prestación de servicios postales se realizará en régimen de libre competencia sin más limitaciones que las establecidas en esta ley y su normativa de desarrollo.', null, '8ccfaeec02dcff432e84de77fa2c22da4002a91b8f5b5d90ea5ebbdb3e4ca8af', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8ccfaeec02dcff432e84de77fa2c22da4002a91b8f5b5d90ea5ebbdb3e4ca8af')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En régimen de monopolio.', false), ('B', 'En régimen de libre competencia, sin más limitaciones que las de la ley y su desarrollo.', true), ('C', 'Solo mediante concesión municipal.', false), ('D', 'Exclusivamente por funcionarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un operador postal es:', 'La definición no se limita al operador designado.', 'correos_01_marco_normativo', (select id from public.topics where slug = 'correos-01-marco-normativo'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.8 Ley 43/2010', '«Operador postal»: la persona natural o jurídica que, con arreglo a esta ley, presta uno o varios servicios postales.', null, 'c5feaff667911a361a64aeb461d7bdb3ccd7d23efd735c3c45fe5609ab53ff99', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c5feaff667911a361a64aeb461d7bdb3ccd7d23efd735c3c45fe5609ab53ff99')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Correos.', false), ('B', 'La persona natural o jurídica que presta uno o varios servicios postales con arreglo a la ley.', true), ('C', 'Cualquier transportista de mercancías peligrosas.', false), ('D', 'El destinatario del envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-02-personas-igualdad-prl-bases-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 2 del programa oficial incluye, entre otras materias:', 'Así figura en el Anexo III del primer desarrollo de 14/10/2022.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 2', 'TEMA 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación', null, '35b824128497d0f87445435c1534609e4955f6fa389fa24a66d95d5ebf7a8891', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '35b824128497d0f87445435c1534609e4955f6fa389fa24a66d95d5ebf7a8891')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo filatelia.', false), ('B', 'Diversidad, inclusión e igualdad, prevención de riesgos, RSC, ODS y sostenibilidad.', true), ('C', 'Únicamente aduanas.', false), ('D', 'Solo el Código Penal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-02-personas-igualdad-prl-loi-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley Orgánica 3/2007, para la igualdad efectiva de mujeres y hombres (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Ley Orgánica 3/2007 tiene por objeto:', 'El art. 1.1 fija ese objeto, en desarrollo de los arts. 9.2 y 14 CE.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 1.1 LO 3/2007', 'Esta Ley tiene por objeto hacer efectivo el derecho de igualdad de trato y de oportunidades entre mujeres y hombres, en particular mediante la eliminación de la discriminación de la mujer', null, '11d6944314102446a30d2a577b135556b28a2a02383ed8bd04cc4757004f38fe', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '11d6944314102446a30d2a577b135556b28a2a02383ed8bd04cc4757004f38fe')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Regular solo el permiso de paternidad.', false), ('B', 'Hacer efectivo el derecho de igualdad de trato y de oportunidades entre mujeres y hombres.', true), ('C', 'Sustituir el Estatuto de los Trabajadores.', false), ('D', 'Crear un cuerpo de igualdad en Correos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El principio de igualdad de trato entre mujeres y hombres supone:', 'El art. 3 menciona especialmente maternidad, obligaciones familiares y estado civil.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 3 LO 3/2007', 'El principio de igualdad de trato entre mujeres y hombres supone la ausencia de toda discriminación, directa o indirecta, por razón de sexo, y, especialmente, las derivadas de la maternidad, la asunción de obligaciones familiares y el estado civil.', null, '314292314b77a5998cf13fc0000d740df34ea0f9fe170c991b7aed60668b8337', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '314292314b77a5998cf13fc0000d740df34ea0f9fe170c991b7aed60668b8337')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un trato preferente automático en todo proceso selectivo.', false), ('B', 'La ausencia de toda discriminación, directa o indirecta, por razón de sexo.', true), ('C', 'La igualdad solo en el acceso al empleo público funcionarial.', false), ('D', 'La prohibición de planes de igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En las empresas de cincuenta o más trabajadores, las medidas de igualdad deben dirigirse a:', 'El art. 45.2, en la redacción vigente, exige plan de igualdad a partir de 50 trabajadores.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 45.2 LO 3/2007', 'En el caso de las empresas de cincuenta o más trabajadores, las medidas de igualdad a que se refiere el apartado anterior deberán dirigirse a la elaboración y aplicación de un plan de igualdad', null, '4accc40406128579a117ce5eb1da34cf4db64c70475d25e7a1a40c16efce49cc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4accc40406128579a117ce5eb1da34cf4db64c70475d25e7a1a40c16efce49cc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un código ético voluntario sin diagnóstico.', false), ('B', 'La elaboración y aplicación de un plan de igualdad.', true), ('C', 'La creación de un comité paritario europeo.', false), ('D', 'La reducción de jornada de todas las mujeres.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los planes de igualdad de las empresas son:', 'El art. 46.1 define el plan y exige diagnóstico previo.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 46.1 LO 3/2007', 'Los planes de igualdad de las empresas son un conjunto ordenado de medidas, adoptadas después de realizar un diagnóstico de situación, tendentes a alcanzar en la empresa la igualdad de trato y de oportunidades entre mujeres y hombres y a eliminar la discriminación por razón de sexo.', null, '2930e1d162d4d52c0c51a585f97b1ac6009502edd9e547dda1183f3fdcbfde6c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2930e1d162d4d52c0c51a585f97b1ac6009502edd9e547dda1183f3fdcbfde6c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un listado de sanciones.', false), ('B', 'Un conjunto ordenado de medidas, adoptadas después de un diagnóstico de situación, para alcanzar la igualdad y eliminar la discriminación por razón de sexo.', true), ('C', 'Un convenio colectivo nuevo.', false), ('D', 'Una auditoría de cuentas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los derechos derivados del principio de igualdad de trato:', 'El art. 2.1 es de aplicación general.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 2.1 LO 3/2007', 'Todas las personas gozarán de los derechos derivados del principio de igualdad de trato y de la prohibición de discriminación por razón de sexo.', null, '0c19afd1433de181fbb4be5d6b11ec0ce841ebf0ea7fb194b35ed5650c74a05f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0c19afd1433de181fbb4be5d6b11ec0ce841ebf0ea7fb194b35ed5650c74a05f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo se aplican a funcionarios.', false), ('B', 'Los gozan todas las personas.', true), ('C', 'Solo se aplican en empresas de más de 250 trabajadores.', false), ('D', 'Quedan limitados al ámbito educativo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las empresas están obligadas a respetar la igualdad de trato y, con esa finalidad:', 'El art. 45.1 impone medidas negociadas con la representación legal.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2007-6115'), 'Art. 45.1 LO 3/2007', 'Las empresas están obligadas a respetar la igualdad de trato y de oportunidades en el ámbito laboral y, con esta finalidad, deberán adoptar medidas dirigidas a evitar cualquier tipo de discriminación laboral entre mujeres y hombres', null, '6a3e6dc740af0bf034c628fb1004605032fb7ad95708cc036e33bc86236a8d62', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6a3e6dc740af0bf034c628fb1004605032fb7ad95708cc036e33bc86236a8d62')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pueden ignorar a la representación legal.', false), ('B', 'Deberán adoptar medidas dirigidas a evitar cualquier tipo de discriminación laboral entre mujeres y hombres.', true), ('C', 'Solo deben publicar un anuncio.', false), ('D', 'Quedan exentas si tienen menos de 10 trabajadores en todo caso, sin más matices.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-02-personas-igualdad-prl-lprl-v1 (13 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 31/1995, de Prevención de Riesgos Laborales (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el artículo 14.1 de la Ley 31/1995, los trabajadores tienen derecho a:', 'El derecho a protección eficaz implica el deber correlativo del empresario.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 14.1 Ley 31/1995', 'Los trabajadores tienen derecho a una protección eficaz en materia de seguridad y salud en el trabajo.', null, '924faf0df5900e8866617feda27b089b49c463d2af9555864c7b9810fd03e2d8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '924faf0df5900e8866617feda27b089b49c463d2af9555864c7b9810fd03e2d8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Elegir libremente no usar los equipos de protección.', false), ('B', 'Una protección eficaz en materia de seguridad y salud en el trabajo.', true), ('C', 'Fijar ellos mismos la evaluación de riesgos.', false), ('D', 'Quedar exentos de formación preventiva.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En cumplimiento del deber de protección, el empresario debe:', 'El art. 14.2 exige integrar la prevención y adoptar las medidas necesarias.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 14.2 Ley 31/1995', 'el empresario deberá garantizar la seguridad y la salud de los trabajadores a su servicio en todos los aspectos relacionados con el trabajo.', null, 'f4570f31ad7fc5a7e22da2083ca9be26af97b2ff968b783b63f6287961388323', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f4570f31ad7fc5a7e22da2083ca9be26af97b2ff968b783b63f6287961388323')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Delegar toda la prevención en el trabajador.', false), ('B', 'Garantizar la seguridad y la salud de los trabajadores en todos los aspectos relacionados con el trabajo.', true), ('C', 'Limitarse a contratar un seguro.', false), ('D', 'Actuar solo si hay un accidente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El coste de las medidas de seguridad y salud en el trabajo:', 'El art. 14.5 prohíbe repercutir ese coste a los trabajadores.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 14.5 Ley 31/1995', 'El coste de las medidas relativas a la seguridad y la salud en el trabajo no deberá recaer en modo alguno sobre los trabajadores.', null, 'fa3ee3279defef09756c54fd6bbe26fd3c4f42d1093eb3b915145ea110e30fdb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fa3ee3279defef09756c54fd6bbe26fd3c4f42d1093eb3b915145ea110e30fdb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede descontarse de la nómina.', false), ('B', 'No deberá recaer en modo alguno sobre los trabajadores.', true), ('C', 'Lo asume siempre el servicio de prevención ajeno.', false), ('D', 'Solo lo pagan los trabajadores temporales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El primer principio de la acción preventiva del artículo 15.1 es:', 'El art. 15.1.a sitúa en primer lugar evitar los riesgos.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.a Ley 31/1995', 'a) Evitar los riesgos.', null, '45c341bb5512808523ba33cf2b9dc818b3354cf368fd400a3d1f83edc53cb438', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '45c341bb5512808523ba33cf2b9dc818b3354cf368fd400a3d1f83edc53cb438')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Evaluar los riesgos.', false), ('B', 'Evitar los riesgos.', true), ('C', 'Sustituir lo peligroso.', false), ('D', 'Formar a los mandos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si un riesgo no se puede evitar, el empresario debe:', 'El segundo principio es evaluar los riesgos inevitables.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.b Ley 31/1995', 'b) Evaluar los riesgos que no se puedan evitar.', null, '7b1cf5db1b7f71c9953d6837c5cbfcc5b2c76f2e3f2fcab4eff1cc5c273090e3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7b1cf5db1b7f71c9953d6837c5cbfcc5b2c76f2e3f2fcab4eff1cc5c273090e3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ignorarlo si es poco frecuente.', false), ('B', 'Evaluar los riesgos que no se puedan evitar.', true), ('C', 'Trasladarlo al trabajador.', false), ('D', 'Cerrar el centro de trabajo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Corresponde a cada trabajador:', 'El art. 29.1 impone al trabajador un deber de cuidado propio y ajeno.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 29.1 Ley 31/1995', 'Corresponde a cada trabajador velar, según sus posibilidades y mediante el cumplimiento de las medidas de prevención que en cada caso sean adoptadas, por su propia seguridad y salud en el trabajo y por la de aquellas otras personas a las que pueda afectar su actividad profesional', null, '375dce81e22026978ea1bfb921c718dbd25706e3d7edae940c285cff3e30c3f7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '375dce81e22026978ea1bfb921c718dbd25706e3d7edae940c285cff3e30c3f7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Elaborar el plan de prevención de la empresa.', false), ('B', 'Velar, según sus posibilidades, por su propia seguridad y salud y por la de las personas a las que pueda afectar su actividad.', true), ('C', 'Sancionar a sus compañeros.', false), ('D', 'Designar al servicio de prevención.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El trabajador debe utilizar correctamente:', 'El art. 29.2.2.º exige usar correctamente los EPI facilitados.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 29.2.2.º Ley 31/1995', 'Utilizar correctamente los medios y equipos de protección facilitados por el empresario, de acuerdo con las instrucciones recibidas de éste.', null, 'a4b93e2364d298769307930c9b75649fa97330561198f39e201e4debf67c8d40', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a4b93e2364d298769307930c9b75649fa97330561198f39e201e4debf67c8d40')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo las herramientas propias.', false), ('B', 'Los medios y equipos de protección facilitados por el empresario.', true), ('C', 'Únicamente el uniforme comercial.', false), ('D', 'Los equipos de otros compañeros sin instrucción.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el trabajador aprecia una situación de riesgo, debe:', 'El art. 29.2.4.º exige información inmediata.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 29.2.4.º Ley 31/1995', 'Informar de inmediato a su superior jerárquico directo, y a los trabajadores designados para realizar actividades de protección y de prevención o, en su caso, al servicio de prevención, acerca de cualquier situación que, a su juicio, entrañe, por motivos razonables, un riesgo para la seguridad y la salud de los trabajadores.', null, '4c2fa60758f004efdf7489ef781eaa0425ea579f8211323fced41a4f2768182d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4c2fa60758f004efdf7489ef781eaa0425ea579f8211323fced41a4f2768182d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Esperar a la inspección anual.', false), ('B', 'Informar de inmediato a su superior jerárquico directo y a quienes tengan funciones preventivas.', true), ('C', 'Publicarlo en redes sociales.', false), ('D', 'Abandonar el puesto sin avisar.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Otro principio de la acción preventiva es:', 'El art. 15.1.c ordena combatir los riesgos en su origen.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.c Ley 31/1995', 'c) Combatir los riesgos en su origen.', null, '4deea82eec701982bc4a6183d6984b305521de7b9bb5076f9b83d1752fbc7323', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4deea82eec701982bc4a6183d6984b305521de7b9bb5076f9b83d1752fbc7323')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Combatir los riesgos en su origen.', true), ('B', 'Aplazar la prevención hasta el accidente.', false), ('C', 'Priorizar el ritmo de producción sobre la salud.', false), ('D', 'Eliminar la formación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los principios preventivos figura:', 'El art. 15.1.f recoge ese principio.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 15.1.f Ley 31/1995', 'f) Sustituir lo peligroso por lo que entrañe poco o ningún peligro.', null, '69265b577e0560b4d490395b27ae4b7e079a25a0f3a9bf05b23c931213338827', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '69265b577e0560b4d490395b27ae4b7e079a25a0f3a9bf05b23c931213338827')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sustituir lo peligroso por lo que entrañe poco o ningún peligro.', true), ('B', 'Mantener lo peligroso si es más barato.', false), ('C', 'Delegar la sustitución en el cliente.', false), ('D', 'Aplicarlo solo en oficinas centrales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El trabajador debe usar adecuadamente:', 'El art. 29.2.1.º enumera esos medios.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 29.2.1.º Ley 31/1995', 'Usar adecuadamente, de acuerdo con su naturaleza y los riesgos previsibles, las máquinas, aparatos, herramientas, sustancias peligrosas, equipos de transporte y, en general, cualesquiera otros medios con los que desarrollen su actividad.', null, 'fb92ffcf8d81faee5209646b06add1ef47cdb1ac302ac5a2e9763c5b081f92ac', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fb92ffcf8d81faee5209646b06add1ef47cdb1ac302ac5a2e9763c5b081f92ac')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el vehículo particular.', false), ('B', 'Máquinas, aparatos, herramientas, sustancias peligrosas y equipos de transporte, entre otros medios de su actividad.', true), ('C', 'Únicamente el material de oficina.', false), ('D', 'Los equipos sin atender a los riesgos previsibles.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El deber de protección frente a los riesgos laborales es también:', 'El art. 14.1 extiende el deber a las Administraciones respecto de su personal.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 14.1 párrafo 2 Ley 31/1995', 'Este deber de protección constituye, igualmente, un deber de las Administraciones públicas respecto del personal a su servicio.', null, 'e0754efe1dde9f862d358ba4b5e44d03e2244ea91f9aa73c3c16ff1f2b219c0a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e0754efe1dde9f862d358ba4b5e44d03e2244ea91f9aa73c3c16ff1f2b219c0a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un deber exclusivo de los trabajadores.', false), ('B', 'Un deber de las Administraciones públicas respecto del personal a su servicio.', true), ('C', 'Un deber solo de las mutuas.', false), ('D', 'Un deber de los clientes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El incumplimiento por el trabajador de sus obligaciones preventivas:', 'El art. 29.3 remite al art. 58.1 ET o al régimen disciplinario aplicable.', 'correos_02_personas_igualdad_prl', (select id from public.topics where slug = 'correos-02-personas-igualdad-prl'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'Art. 29.3 Ley 31/1995', 'El incumplimiento por los trabajadores de las obligaciones en materia de prevención de riesgos a que se refieren los apartados anteriores tendrá la consideración de incumplimiento laboral', null, '707a07d9ee647182d3be4589035391c85181102a5ff3b1017c2abd6bf54a14f5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '707a07d9ee647182d3be4589035391c85181102a5ff3b1017c2abd6bf54a14f5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No tiene consecuencia laboral.', false), ('B', 'Tiene la consideración de incumplimiento laboral a los efectos del Estatuto de los Trabajadores.', true), ('C', 'Solo se sanciona si hay daños a terceros.', false), ('D', 'Se resuelve siempre en vía penal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-bases-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 3 del programa oficial incluye:', 'Así figura en el Anexo III.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 3', 'TEMA 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq.', null, 'e10c4399547d51ee2f37c4729625639792db7a8894174a6084f36313b3351554', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e10c4399547d51ee2f37c4729625639792db7a8894174a6084f36313b3351554')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo prevención de riesgos.', false), ('B', 'Comunicación, paquetería de Correos y de Correos Express, e-commerce y Citypaq.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo el IRPF.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-citypaq-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Citypaq, según Correos, es:', 'La página oficial describe las taquillas inteligentes Citypaq.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, definición', 'Citypaq es la solución rápida y sencilla de Correos para recoger, enviar o devolver tus paquetes a través de nuestras taquillas inteligentes.', null, '91df8a09b66dc956a850477c9c80a6ebabbc2adf7e01274c2ad022a8bcda7fe0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '91df8a09b66dc956a850477c9c80a6ebabbc2adf7e01274c2ad022a8bcda7fe0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un tipo de carta certificada.', false), ('B', 'La solución de Correos para recoger, enviar o devolver paquetes en taquillas inteligentes.', true), ('C', 'Un servicio de giro postal.', false), ('D', 'Un apartado postal trimestral.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para enviar desde Citypaq, según Correos, el código de la taquilla:', 'La página oficial indica que el código estará activo durante 24 h.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, envío', 'Por último, realizas el pago, y se te proporciona un código de Citypaq que estará activo durante 24h.', null, 'a51a946a8eb0794ae7b6b5e012e33d6eca9479724ee6d050cbb5964bf606e15b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a51a946a8eb0794ae7b6b5e012e33d6eca9479724ee6d050cbb5964bf606e15b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No caduca.', false), ('B', 'Estará activo durante 24 horas.', true), ('C', 'Dura 15 días.', false), ('D', 'Solo vale en oficinas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según Correos, en envíos desde Citypaq quedan excluidas por trámites aduaneros:', 'La página oficial excluye Ceuta y Melilla por trámites aduaneros.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, destinos excluidos', 'Ceuta y Melilla quedan excluidas por la existencia de trámites aduaneros', null, 'e3ab5b8c4910a3a46dad1b233047388b8a7ed0776049817846548c220e82f38c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e3ab5b8c4910a3a46dad1b233047388b8a7ed0776049817846548c220e82f38c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Baleares.', false), ('B', 'Canarias.', false), ('C', 'Ceuta y Melilla.', true), ('D', 'Andorra.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Desde Citypaq, para depositar un envío, Correos indica que solo está disponible:', 'La página oficial dice que para Citypaq solo está disponible la entrega con Paq.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, envío disponible', 'para Citypaq solo está disponible la entrega con Paq.', null, '1bf15ba431ecbc374e47f5b402b1e3785463e40e1683255a8c6d2a7a2235665c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1bf15ba431ecbc374e47f5b402b1e3785463e40e1683255a8c6d2a7a2235665c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Paq Premium.', false), ('B', 'La entrega con Paq.', true), ('C', 'El giro postal.', false), ('D', 'El telegrama.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-enviar-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Burofax Premium, según Correos, ofrece:', 'La web oficial destaca la entrega bajo firma con validez legal.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Burofax Premium', 'Seguridad: entrega bajo firma con validez legal frente a terceros.', null, '8f57e642d1216e0b50fb2ef67079e5e23efe83314907157483701ede43d6824f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8f57e642d1216e0b50fb2ef67079e5e23efe83314907157483701ede43d6824f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entrega sin firma.', false), ('B', 'Entrega bajo firma con validez legal frente a terceros.', true), ('C', 'Solo entrega en Citypaq.', false), ('D', 'Envíos sin destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre el servicio de carta, Correos indica:', 'La web oficial describe sencillez, rapidez y garantías del servicio de carta.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Carta', 'Sencillez: envíos online o a través de nuestras oficinas, sin trámites innecesarios.', null, 'a2ddc65b4c651448b790dc52e23297b8ec1556d4734556edb9211a1e135901ab', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a2ddc65b4c651448b790dc52e23297b8ec1556d4734556edb9211a1e135901ab')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que solo se admite en Citypaq.', false), ('B', 'Envíos online o en oficinas, con entregas de un día para otro.', true), ('C', 'Que no tiene garantías.', false), ('D', 'Que solo sirve para paquetería de 30 kg.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-l43-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'No tienen la consideración de envíos de correspondencia:', 'El art. 3.3 excluye esos envíos de la correspondencia.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.3 Ley 43/2010', 'La publicidad directa, los libros, catálogos, diarios y publicaciones periódicas no tendrán la consideración de envíos de correspondencia.', null, '81f3cfabf7c05d383427723bce93b2a7e4edb190ba847485421f8a970db0e201', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '81f3cfabf7c05d383427723bce93b2a7e4edb190ba847485421f8a970db0e201')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Las cartas personales.', false), ('B', 'La publicidad directa, los libros, catálogos, diarios y publicaciones periódicas.', true), ('C', 'Las tarjetas postales.', false), ('D', 'Los escritos en cualquier soporte.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio de envío certificado comporta:', 'Así lo define el art. 3.4.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.4 Ley 43/2010', '«Servicio de envío certificado»: aquel que, previo pago de una cantidad predeterminada a tanto alzado, comporta una garantía fija contra los riesgos de pérdida, robo o deterioro, y que facilita al remitente, en su caso y a petición de éste, una prueba de depósito del envío postal o de su entrega al destinatario.', null, '932b7e3f09fd6f71780c9b6812d57019dcdeb4f69b0990f5d3855e386a180c8d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '932b7e3f09fd6f71780c9b6812d57019dcdeb4f69b0990f5d3855e386a180c8d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo un precio más bajo.', false), ('B', 'Una garantía fija contra pérdida, robo o deterioro y, a petición del remitente, prueba de depósito o de entrega.', true), ('C', 'La apertura del envío en destino.', false), ('D', 'La exención de franqueo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'No se consideran envío postal ni pueden admitirse:', 'El art. 3.2 excluye objetos prohibidos o delictivos.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 Ley 43/2010', 'No se considerarán envío postal ni se podrán admitir como tales los envíos que contengan objetos cuyo tráfico o circulación esté prohibido o sea delito', null, '7d4af201cf8723dd8ee70130d556fe090d78994fb25438c4aabdad203aafc6a0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7d4af201cf8723dd8ee70130d556fe090d78994fb25438c4aabdad203aafc6a0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los paquetes con valor comercial.', false), ('B', 'Los envíos que contengan objetos cuyo tráfico esté prohibido o sea delito.', true), ('C', 'Los libros.', false), ('D', 'La publicidad directa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío con valor declarado permite:', 'Así lo define el art. 3.5.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.5 Ley 43/2010', '«Servicio de envío con valor declarado»: aquel que permite asegurar el envío por el valor declarado por el remitente, en caso de pérdida, robo o deterioro.', null, '7348012089d572ddd0748806dca0fbeef27b015c416697cebb6ea10474b094ad', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7348012089d572ddd0748806dca0fbeef27b015c416697cebb6ea10474b094ad')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Evitar el franqueo.', false), ('B', 'Asegurar el envío por el valor declarado por el remitente en caso de pérdida, robo o deterioro.', true), ('C', 'Abrir el envío en tránsito.', false), ('D', 'Cambiar el destinatario sin coste.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-paq-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Envíos nacionales (particulares)', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según la web oficial de Correos, Paq Estándar está pensado para:', 'La ficha oficial lo describe como envío no urgente, hasta 30 kg, en 48-72 horas según origen y destino.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar', 'Para aquellos envíos que no son urgentes.', null, 'eaf3dd21de2265f99d23fa3d76ab84e1445263d10bbbe2f02732ec7923f15206', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'eaf3dd21de2265f99d23fa3d76ab84e1445263d10bbbe2f02732ec7923f15206')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Envíos urgentes en el mismo día.', false), ('B', 'Envíos que no son urgentes, con entrega en domicilio, oficinas y Citypaq.', true), ('C', 'Solo cartas ordinarias.', false), ('D', 'Únicamente envíos internacionales fuera de Europa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Estándar ofrece, según Correos, entrega:', 'El plazo publicado es 48-72 horas según origen y destino.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, plazo', 'Flexible: envíos de hasta 30 kg con entrega entre 48 y 72 horas, dependiendo del origen y el destino.', null, 'a0abad72f835bc015c4b6a92efdbb1bb309d2cd403dbe3ea973a02c9afaa9f40', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a0abad72f835bc015c4b6a92efdbb1bb309d2cd403dbe3ea973a02c9afaa9f40')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre en el mismo día.', false), ('B', 'Entre 48 y 72 horas, dependiendo del origen y el destino.', true), ('C', 'En 10 días hábiles fijos.', false), ('D', 'Solo los sábados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paquete Azul, según Correos, se caracteriza porque:', 'La ficha oficial exige prueba de entrega.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paquete Azul', 'Garantía: la entrega solo se realiza con prueba de entrega.', null, 'eabbe88db594295d1e3d23187f72f4e8e7443a007db17f6305c5ce956b1b436b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'eabbe88db594295d1e3d23187f72f4e8e7443a007db17f6305c5ce956b1b436b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No tiene seguimiento.', false), ('B', 'La entrega solo se realiza con prueba de entrega.', true), ('C', 'Solo se entrega en Citypaq.', false), ('D', 'No admite recogida en oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Estándar admite, según Correos, envíos de hasta:', 'La ficha oficial indica hasta 30 kg.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Estándar, peso', 'Flexible: envíos de hasta 30 kg con entrega entre 48 y 72 horas, dependiendo del origen y el destino.', null, 'd5f4ec420ee891eee308269124873f70fa73ffb3c28c2e15e351232b79c682f9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd5f4ec420ee891eee308269124873f70fa73ffb3c28c2e15e351232b79c682f9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2 kg.', false), ('B', '10 kg.', false), ('C', '20 kg.', false), ('D', '30 kg.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-03-comunicacion-paqueteria-premium-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium, según la web oficial, ofrece entrega:', 'La ficha oficial indica 24-48 horas según origen y destino.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, plazo', 'Flexible: envíos de hasta 30 kg con entrega entre 24 y 48 horas, dependiendo del origen y destino.', null, 'd3de13e11e9b2fabcaec7b10c3549bf2c710ff4d214b97dca1bd1d1820566abe', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd3de13e11e9b2fabcaec7b10c3549bf2c710ff4d214b97dca1bd1d1820566abe')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entre 5 y 7 días.', false), ('B', 'Entre 24 y 48 horas, dependiendo del origen y destino.', true), ('C', 'Solo en 72 horas.', false), ('D', 'Sin plazo publicado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium, según Correos, cubre:', 'La ficha oficial limita el producto a esos destinos.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, destinos', 'Cerca de ti: para envíos nacionales, Andorra y Portugal peninsular.', null, 'ba6500c5b762cc75c68260a476bd0851f2a1cae3f7b99161c30cabcdb88a8a2f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ba6500c5b762cc75c68260a476bd0851f2a1cae3f7b99161c30cabcdb88a8a2f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo capitales de provincia.', false), ('B', 'Envíos nacionales, Andorra y Portugal peninsular.', true), ('C', 'Únicamente Canarias.', false), ('D', 'Solo envíos a América.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El peso real máximo publicado de Paq Premium es:', 'La ficha oficial indica que no supere los 30 kg de peso real.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, peso', '¡Y que no supere los 30 kg de peso real!', null, 'be9a06ff589a7eca6565a2433d4b7c9c1e87d2977b89f4665442b2a2e18bc62a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'be9a06ff589a7eca6565a2433d4b7c9c1e87d2977b89f4665442b2a2e18bc62a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2 kg.', false), ('B', '10 kg.', false), ('C', '20 kg.', false), ('D', '30 kg.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En entrega a domicilio, Paq Premium incluye, según Correos:', 'La ficha oficial indica dos intentos con prueba de entrega.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, intentos', 'Con garantías: dos intentos de entrega en domicilio con prueba de entrega y en plazo garantizado.', null, '68978ea5b41a2561b4f1c69f997c1a9a4ea56dfabc045f89a9a574f616584909', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '68978ea5b41a2561b4f1c69f997c1a9a4ea56dfabc045f89a9a574f616584909')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un solo intento sin aviso.', false), ('B', 'Dos intentos de entrega en domicilio con prueba de entrega.', true), ('C', 'Cinco intentos.', false), ('D', 'Ningún intento: solo oficina.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no puede entregarse un Paq Premium, Correos indica que el envío:', 'La ficha oficial habla de aviso en el buzón y 15 días en oficina.', 'correos_03_comunicacion_paqueteria', (select id from public.topics where slug = 'correos-03-comunicacion-paqueteria'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, oficina', 'Si no puede realizarse, dejaremos un aviso en el buzón con la oficina indicada para recogerlo durante 15 días.', null, '2cdefe80fede453611a0a313fccc89e0fa9d37d660e5446ee94bab4c7e6ca26a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2cdefe80fede453611a0a313fccc89e0fa9d37d660e5446ee94bab4c7e6ca26a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se destruye al día siguiente.', false), ('B', 'Queda disponible 15 días en la oficina indicada en el aviso.', true), ('C', 'Se reenvía gratis al extranjero.', false), ('D', 'Pasa a un apartado postal automático.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-bases-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 4 del programa oficial incluye:', 'Así figura en el Anexo III.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 4', 'TEMA 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia', null, '24e86c3f3bbc8d108520c240dac8e27e5963f2136b489e328fe1bdc53c31d85f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '24e86c3f3bbc8d108520c240dac8e27e5963f2136b489e328fe1bdc53c31d85f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo admisión masiva.', false), ('B', 'Productos en oficinas, servicios financieros, soluciones digitales y filatelia.', true), ('C', 'Únicamente transporte.', false), ('D', 'Solo psicotécnicos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la última convocatoria, la titulación exigida era:', 'Así lo recogen las bases del primer desarrollo.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Requisito de titulación', 'Estar en posesión del título de Enseñanza Secundaria Obligatoria, Graduado Escolar, titulación oficial que lo sustituya, o conocimiento, experiencia y aptitudes, adquiridos en el desempeño de su profesión, equivalentes a esta titulación', null, 'b1399e6d92a00c52bfeefd55393f2e449b3dcf8c242648d1bde1a659968f5def', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b1399e6d92a00c52bfeefd55393f2e449b3dcf8c242648d1bde1a659968f5def')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo un grado universitario.', false), ('B', 'ESO, Graduado Escolar o equivalente, o conocimientos y experiencia equivalentes según el convenio.', true), ('C', 'Bachillerato obligatorio.', false), ('D', 'Un máster.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-enviar-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los productos de oficina, Correos ofrece:', 'La web oficial de envíos muestra sobres, sellos y embalajes.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Sellos y embalajes', 'Sobres, sellos y embalajes', null, '6b23870bd6885c124f9488471106cb6f5e1e23655cd52d44ffc90a059e2def33', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6b23870bd6885c124f9488471106cb6f5e1e23655cd52d44ffc90a059e2def33')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo mobiliario.', false), ('B', 'Sobres, sellos y embalajes, incluidos embalajes prefranqueados.', true), ('C', 'Únicamente vehículos.', false), ('D', 'Solo seguros de vida.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-l43-v1 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los usuarios pueden presentar escritos a las Administraciones Públicas, a estos efectos,', 'El art. 14 regula la presentación en oficinas del operador designado.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 Ley 43/2010', 'únicamente a través de las oficinas del operador designado para la prestación del servicio postal universal', null, '021767db4b6cc4dfefb46c28da3d53ff576fc1e4fab3222959ca88cdb1b61b34', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '021767db4b6cc4dfefb46c28da3d53ff576fc1e4fab3222959ca88cdb1b61b34')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En cualquier comercio.', false), ('B', 'A través de las oficinas del operador designado, entre otros cauces legales.', true), ('C', 'Solo por correo electrónico privado.', false), ('D', 'Únicamente en el registro de la CNMC.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los sellos de correos, como medio de franqueo con efecto liberatorio,', 'El art. 3.7 reserva ese efecto liberatorio al operador designado.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 Ley 43/2010', 'los sellos de correos, que solo puede utilizar el operador designado con efecto liberatorio', null, '19517bf6d55b0883df07967262cc43143b09612b90d2b4dbefdb1e102877834a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '19517bf6d55b0883df07967262cc43143b09612b90d2b4dbefdb1e102877834a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede usarlos cualquier operador.', false), ('B', 'Solo puede utilizarlos el operador designado.', true), ('C', 'Los emite cada oficina.', false), ('D', 'No acreditan el pago.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También se rigen por la Ley 43/2010:', 'El art. 1.3.b incluye los giros postales.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.3.b Ley 43/2010', 'Los servicios de giro mediante los cuales se ordenan pagos a personas físicas o jurídicas por cuenta y encargo de otras, a través de la red postal pública', null, 'e8fc9484ef523ec314c3e999f988567d876f855882e798d9d490b86f6158e54e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e8fc9484ef523ec314c3e999f988567d876f855882e798d9d490b86f6158e54e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los servicios de giro mediante los cuales se ordenan pagos a través de la red postal pública.', true), ('B', 'Solo el transporte de viajeros.', false), ('C', 'La venta de lotería.', false), ('D', 'El suministro eléctrico.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe admitir los envíos si se presentan:', 'El art. 36 obliga a admitir envíos con los medios de franqueo legales.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 36 Ley 43/2010', 'El operador designado deberá admitir todos los envíos si se presentan con los medios de franqueo descritos en la presente Ley.', null, '221717b227b4a69eb7892a95a756bb60b969abc09cd5671936b99ed80b7d99fc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '221717b227b4a69eb7892a95a756bb60b969abc09cd5671936b99ed80b7d99fc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún medio de pago.', false), ('B', 'Con los medios de franqueo descritos en la ley.', true), ('C', 'Solo con tarjeta de un banco concreto.', false), ('D', 'Únicamente en metálico y en mano del cartero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Están exentos del pago del precio, en el operador designado:', 'El art. 34.3.a exonera los cecogramas.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.3.a Ley 43/2010', 'Los envíos de cecogramas.', null, '1f251a6ec204943f174f3cee010b1cafd8c9aea9acac2446ae7fee0cf70a1961', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1f251a6ec204943f174f3cee010b1cafd8c9aea9acac2446ae7fee0cf70a1961')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todos los paquetes comerciales.', false), ('B', 'Los envíos de cecogramas.', true), ('C', 'Las cartas urgentes.', false), ('D', 'Los giros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores postales deben informar a los usuarios de:', 'El art. 9.1 exige información completa, veraz y puntual.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.1 Ley 43/2010', 'deberán informar a los usuarios, de manera completa, veraz y puntual, de los servicios postales que presten', null, '83aebd2e96a063cebd7676ede6a31e3252804d86f9b3bcb53086cbeefde99562', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '83aebd2e96a063cebd7676ede6a31e3252804d86f9b3bcb53086cbeefde99562')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el horario de apertura.', false), ('B', 'Condiciones de acceso, precio, calidad, indemnizaciones y procedimientos de reclamación.', true), ('C', 'Únicamente el nombre del cartero.', false), ('D', 'Los datos de otros clientes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la cubierta del envío debe identificarse:', 'El art. 15 reconoce el derecho a esa identificación.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 15 Ley 43/2010', 'Los usuarios tendrán derecho a que, en la cubierta del envío, se identifique el operador postal que se hace cargo del mismo, así como la fecha en que se produce.', null, '1648726140d76fb4cc63b697522d003fde9c245e246f1c0f4385a5d4595cecd7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1648726140d76fb4cc63b697522d003fde9c245e246f1c0f4385a5d4595cecd7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el destinatario.', false), ('B', 'El operador postal que se hace cargo y la fecha.', true), ('C', 'El precio de coste interno.', false), ('D', 'El DNI del cartero.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los precios de los servicios con obligaciones de servicio público deben ser:', 'El art. 34.1 fija esos tres rasgos.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.1 Ley 43/2010', 'deberán ser asequibles, transparentes y no discriminatorios', null, 'fd94caa9e08e8b2bc89fd8c8b4374ebb84169aa1cd53e3ce85eea1f719da81cb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fd94caa9e08e8b2bc89fd8c8b4374ebb84169aa1cd53e3ce85eea1f719da81cb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Secretos y discriminatorios.', false), ('B', 'Asequibles, transparentes y no discriminatorios.', true), ('C', 'Libres sin comunicación al regulador.', false), ('D', 'Iguales a los de cualquier mensajería privada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las reclamaciones de usuarios deben resolverse y notificarse en un plazo máximo de:', 'El art. 10.2 fija un mes y exige recibo.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 Ley 43/2010', 'las reclamaciones deberán ser resueltas conforme a derecho y notificadas a los interesados en el plazo máximo de un mes desde la fecha de su presentación', null, '7a107fca3f637e7abeafcde9a546277d31072bd0bb65577d159cc70382145abd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7a107fca3f637e7abeafcde9a546277d31072bd0bb65577d159cc70382145abd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siete días.', false), ('B', 'Un mes desde su presentación.', true), ('C', 'Seis meses.', false), ('D', 'Un año.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También son medios de franqueo:', 'El art. 3.7 enumera esos medios.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 Ley 43/2010', 'las impresiones de máquinas de franquear; y las estampillas de franqueo expedidas por distribuidoras automáticas instaladas por el operador designado', null, '07830a0b8311c4afe01241d2cfce9f814e430f4f996ee3064e63fd00c2d2bf84', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '07830a0b8311c4afe01241d2cfce9f814e430f4f996ee3064e63fd00c2d2bf84')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier ticket de compra.', false), ('B', 'Impresiones de máquinas de franquear y estampillas de distribuidoras automáticas del operador designado.', true), ('C', 'Solo el pago en destino.', false), ('D', 'Los sellos de otros países sin convenio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los derechos de información y reclamación de las personas con discapacidad deben ser:', 'El art. 19 exige accesibilidad de oficinas y webs.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 19 Ley 43/2010', 'sean plenamente accesibles a dichas personas, lo que incluye, especialmente, la eliminación de barreras arquitectónicas y de comunicación de las oficinas', null, '3cd5f067aad9cc05bd1199ebd61afbc3d7ef698d4a3c41aaca98027ad7391701', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3cd5f067aad9cc05bd1199ebd61afbc3d7ef698d4a3c41aaca98027ad7391701')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Opcionales para el operador.', false), ('B', 'Plenamente accesibles, incluida la eliminación de barreras de las oficinas.', true), ('C', 'Solo digitales.', false), ('D', 'Ejercitables únicamente por representante legal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La presentación de escritos en oficinas del operador designado:', 'El art. 14 equipara esa presentación al registro administrativo.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 Ley 43/2010', 'Esta presentación surtirá los mismos efectos que en el registro del órgano administrativo al que se dirijan.', null, 'ad28363b4afaa7f2bd7e01dd62c196bbe3d5e539c8cc530349e7c30b62af7d29', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ad28363b4afaa7f2bd7e01dd62c196bbe3d5e539c8cc530349e7c30b62af7d29')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No tiene efectos de registro.', false), ('B', 'Surte los mismos efectos que en el registro del órgano administrativo destinatario.', true), ('C', 'Solo vale si el escrito es certificado urgente.', false), ('D', 'Requiere autorización judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-lbc-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 10/2010, de prevención del blanqueo de capitales y de la financiación del terrorismo (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Son sujetos obligados de la Ley 10/2010:', 'El art. 2.1.j incluye los servicios postales en giro o transferencia.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 2.1.j Ley 10/2010', 'j) Los servicios postales respecto de las actividades de giro o transferencia.', null, 'b0ae222de56f22f70ab997cf53106bfaebbf716df8f7357583049b7addde042a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b0ae222de56f22f70ab997cf53106bfaebbf716df8f7357583049b7addde042a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todos los peatones.', false), ('B', 'Los servicios postales respecto de las actividades de giro o transferencia.', true), ('C', 'Solo los casinos.', false), ('D', 'Únicamente los notarios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-04-oficinas-financieros-recibir-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El apartado postal, según Correos,', 'La web oficial destaca que no hace falta domicilio ni empadronamiento en ese lugar.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal', 'Práctico: recibe tu correspondencia en cualquier parte del país, sin necesidad de tener domicilio o empadronamiento allí.', null, 'ab0441d276e0a10240a8c8f947e5b5948d764b30cf912e76a2b851fe7ac64c33', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ab0441d276e0a10240a8c8f947e5b5948d764b30cf912e76a2b851fe7ac64c33')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Exige empadronamiento en la localidad.', false), ('B', 'Permite recibir correspondencia sin necesidad de domicilio o empadronamiento allí.', true), ('C', 'Solo admite un titular.', false), ('D', 'Sustituye al DNI.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un apartado postal admite, según Correos,', 'La web oficial fija un máximo de 5 titulares.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal, titulares', 'Flexible: hasta un máximo de 5 titulares por Apartado, tanto personas físicas como jurídicas.', null, '3693b634c39e39bb8e38012856da0578367af257ea8e01b9c10698357cb8d078', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3693b634c39e39bb8e38012856da0578367af257ea8e01b9c10698357cb8d078')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un solo titular.', false), ('B', 'Hasta un máximo de 5 titulares, personas físicas o jurídicas.', true), ('C', 'Solo empresas.', false), ('D', 'Titulares ilimitados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre el apartado postal, Correos garantiza:', 'La web oficial garantiza el secreto de la titularidad.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Apartado postal, secreto', 'Confidencial: Correos garantiza el secreto de la titularidad del Apartado.', null, 'c10a670c3fd6f346706d865ccaf77a2616fd91fe87f93c990783f516f68f61c6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c10a670c3fd6f346706d865ccaf77a2616fd91fe87f93c990783f516f68f61c6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La publicación de los titulares.', false), ('B', 'El secreto de la titularidad del apartado.', true), ('C', 'El acceso libre de terceros.', false), ('D', 'La gratuidad permanente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El buzón de vacaciones, según Correos, puede contratarse:', 'La web oficial indica de 1 a 14 semanas.', 'correos_04_oficinas_financieros', (select id from public.topics where slug = 'correos-04-oficinas-financieros'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Buzón de vacaciones', 'Flexible: contrátalo online o en cualquiera de nuestras oficinas, desde 1 a 14 semanas.', null, 'f8f3672f188c12990f3bfc2818c2ab5cf1ffe595ab2495dc538b06b9af4bb0ee', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f8f3672f188c12990f3bfc2818c2ab5cf1ffe595ab2495dc538b06b9af4bb0ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por un día.', false), ('B', 'Desde 1 a 14 semanas.', true), ('C', 'Únicamente un año.', false), ('D', 'Solo en Navidad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-bases-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 5 del programa oficial se titula:', 'Así figura en el Anexo III.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 5', 'TEMA 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios.', null, 'c3f5585e9660b648ede7875aa0eece679c8202874316274db5bde0f5317a5265', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c3f5585e9660b648ede7875aa0eece679c8202874316274db5bde0f5317a5265')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo Constitución.', false), ('B', 'Nuevas líneas de negocio: Correos Logística, Correos Frío y otros negocios.', true), ('C', 'Únicamente filatelia.', false), ('D', 'Solo igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La última convocatoria de ingreso cubría puestos de:', 'Las bases distinguen las pruebas de Reparto/Agente y de Atención al Cliente.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Puestos de la convocatoria', 'Prueba conjunta para los puestos de trabajo de Reparto 1 (motorizado), Reparto 2 (a pie) y Agente de Clasificación.', null, '92a528a47f832ec471cd63925ea84a763ff47cf7d1bb1b88dcfaac9f966f6ea2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '92a528a47f832ec471cd63925ea84a763ff47cf7d1bb1b88dcfaac9f966f6ea2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo personal directivo.', false), ('B', 'Reparto, agente de clasificación y atención al cliente, del Grupo IV.', true), ('C', 'Únicamente informáticos.', false), ('D', 'Solo personal funcionario de carrera.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El sistema de selección de la última convocatoria fue:', 'El primer desarrollo fija el concurso-oposición.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Sistema de selección', 'el sistema de selección, que será el de concurso-oposición (fases, pruebas y valoración)', null, 'efc5326bbb7647dccd64faafb3a60a57ee6ec21d30bb972d63f9b76634abaa0d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'efc5326bbb7647dccd64faafb3a60a57ee6ec21d30bb972d63f9b76634abaa0d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo concurso de méritos.', false), ('B', 'Concurso-oposición.', true), ('C', 'Libre designación.', false), ('D', 'Oposición sin méritos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-enviar-v1 (9 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío en frío de Correos, según su web,', 'La web oficial describe el control en tiempo real de la cadena de frío.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío en frío', 'Nuestro nuevo servicio de transporte en el que controlamos a tiempo real la cadena de frío.', null, '026cb253d35d88e3a64fc8b55458678c225d753d5584029672cc93c8f4b67457', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '026cb253d35d88e3a64fc8b55458678c225d753d5584029672cc93c8f4b67457')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No controla la temperatura.', false), ('B', 'Controla a tiempo real la cadena de frío del envío.', true), ('C', 'Solo sirve para cartas.', false), ('D', 'Sustituye al servicio postal universal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Maleta, según Correos,', 'La web oficial indica recogida flexible y hasta cinco bultos.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Maleta', 'Flexible: envía hasta cinco bultos entre más de 230 destinos nacionales, tanto equipaje convencional como especial.', null, '1fd7d8aebb419accc707a434215b0829c32bfc5178fea66a6acbd7c8299a400b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1fd7d8aebb419accc707a434215b0829c32bfc5178fea66a6acbd7c8299a400b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo admite un bulto y recogida en oficina.', false), ('B', 'Recoge y entrega el equipaje donde se prefiera, hasta cinco bultos.', true), ('C', 'Es un servicio de giro.', false), ('D', 'Solo opera en una provincia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Maleta entrega el equipaje, según Correos,', 'La web oficial indica 24-48 horas desde la admisión.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Maleta, plazo', 'Rápido: te hacemos entrega de tu equipaje entre las 24 - 48 horas siguientes a su admisión.', null, 'bb5cb947967813b1219961a075a590cd86b015fa2eb6e8f97540b3e249cf8b4a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bb5cb947967813b1219961a075a590cd86b015fa2eb6e8f97540b3e249cf8b4a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En 7 días.', false), ('B', 'Entre las 24 y 48 horas siguientes a su admisión.', true), ('C', 'En el mismo momento.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Bicicleta, según Correos,', 'La web oficial describe recogida y entrega en oficinas.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Bicicleta', 'Cómodo: olvídate de cargar con tu bicicleta, desde Correos la recogemos y entregamos en cualquiera de nuestras oficinas.', null, 'c9a5353b8ef33580ab0c557eeb62fbfc587b3759d57b3e8e00edf494ddfa6cb9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c9a5353b8ef33580ab0c557eeb62fbfc587b3759d57b3e8e00edf494ddfa6cb9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo se entrega a domicilio sin oficina.', false), ('B', 'Recoge y entrega la bicicleta en oficinas, con embalajes especializados.', true), ('C', 'No cubre destinos nacionales.', false), ('D', 'Es un servicio de filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para devolver un paquete, Correos indica:', 'La web oficial describe ese procedimiento.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Devoluciones', 'Espera a recibir la confirmación de devolución y después accede a nuestro portal de devoluciones para iniciar el proceso.', null, '412d87cba32ac5e39df0f131be93eb527071d05dc0c4bea27043e8ed446a78b8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '412d87cba32ac5e39df0f131be93eb527071d05dc0c4bea27043e8ed446a78b8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dejarlo en cualquier buzón sin trámite.', false), ('B', 'Esperar la confirmación de devolución y usar el portal de devoluciones.', true), ('C', 'Llamar solo al remitente.', false), ('D', 'Enviarlo sin etiqueta ni código.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Bicicleta, según Correos, puede enviarse:', 'La web oficial indica todos los destinos nacionales.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Paq Bicicleta, destinos', 'Flexible: puedes enviarla a todos los destinos nacionales con total garantía con nuestros embalajes especializados', null, '97f0fc74964311d419d6b9833e64d9856af3bd57c846614593b8e9b61eefec15', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '97f0fc74964311d419d6b9833e64d9856af3bd57c846614593b8e9b61eefec15')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo dentro de una ciudad.', false), ('B', 'A todos los destinos nacionales.', true), ('C', 'Únicamente al extranjero.', false), ('D', 'Solo a Canarias.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La web de Correos agrupa los destinos internacionales:', 'La web oficial explica las zonas internacionales.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envíos internacionales', 'Las zonas internacionales agrupan por sectores los diferentes países a los que puedes realizar envíos con Correos.', null, 'aaf21a43a562f6ffba4120aa2497af1a1117bfadd05c2fb1018f1a5220aa1969', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'aaf21a43a562f6ffba4120aa2497af1a1117bfadd05c2fb1018f1a5220aa1969')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin ningún criterio.', false), ('B', 'En zonas internacionales por sectores de países.', true), ('C', 'Solo por código postal español.', false), ('D', 'Únicamente por peso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El envío ligero internacional, según Correos, llega:', 'La web oficial indica hasta 2 kg.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Envío ligero internacional', 'Hasta 2 kg al mejor precio a cualquier lugar del mundo', null, 'a3eec894d0990f98fb642b1fb7a5493fd7e26dd849cd2763b41fc2c6a1b42092', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a3eec894d0990f98fb642b1fb7a5493fd7e26dd849cd2763b41fc2c6a1b42092')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Hasta 20 kg.', false), ('B', 'Hasta 2 kg.', true), ('C', 'Hasta 30 kg.', false), ('D', 'Sin límite de peso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para envíos de mercancías al extranjero, Correos remite a información sobre:', 'La web oficial tiene un apartado de gestión aduanera y regulación.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Gestión aduanera empresas', 'Infórmate aquí de todo lo que necesitas para la gestión de aduanas durante la exportación de mercancías.', null, '9b7c87fde61461c335aa5cfa264e4d0dc03e04036299bd20959c39bc45985726', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9b7c87fde61461c335aa5cfa264e4d0dc03e04036299bd20959c39bc45985726')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el color del embalaje.', false), ('B', 'La gestión de aduanas durante la exportación.', true), ('C', 'Únicamente el IVA de cartas nacionales.', false), ('D', 'El convenio colectivo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-l43-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Publicidad directa, libros, catálogos y publicaciones periódicas:', 'El art. 21.2 los admite en las modalidades del apartado 1.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.2 Ley 43/2010', 'serán admitidos para su remisión en régimen de servicio postal universal, siempre que éste se lleve a cabo con arreglo a alguna de las modalidades previstas en el apartado anterior.', null, '2ac93e40f7fd44c5e4ab5cb4df6a45cf86ebe02801bea06d3ce3de59ac647966', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2ac93e40f7fd44c5e4ab5cb4df6a45cf86ebe02801bea06d3ce3de59ac647966')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca se admiten.', false), ('B', 'Se admiten en el servicio postal universal si se envían como carta o paquete de ese ámbito.', true), ('C', 'Solo circulan como telegrama.', false), ('D', 'Quedan fuera de toda red postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además de correspondencia, el envío postal incluye:', 'El art. 3.2 amplía el concepto de envío postal.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 Ley 43/2010', 'Además de los envíos de correspondencia incluirá la publicidad directa, los libros, catálogos, diarios, publicaciones periódicas y los paquetes postales que contengan mercancías con o sin valor comercial, cualquiera que sea su peso.', null, '1b61123784abb0d08ac3231efa658668e66978045b003c93e42cee6c2d7600d5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1b61123784abb0d08ac3231efa658668e66978045b003c93e42cee6c2d7600d5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo dinero en efectivo sin embalaje.', false), ('B', 'Publicidad directa, libros, catálogos, diarios, publicaciones periódicas y paquetes con o sin valor comercial.', true), ('C', 'Únicamente telegramas.', false), ('D', 'Solo documentos judiciales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Una categoría de servicios postales es:', 'El art. 37.2 clasifica los servicios según las condiciones exigibles.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 37.2.a Ley 43/2010', 'Servicios incluidos en el ámbito del servicio postal universal, de conformidad con lo establecido en el artículo 21 de la presente ley.', null, '42a014556549ce2b4b4d6558eebe793af55f9aa8b19f57d9b52bba9cc31de8b1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '42a014556549ce2b4b4d6558eebe793af55f9aa8b19f57d9b52bba9cc31de8b1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los servicios ajenos a toda regulación.', false), ('B', 'Los incluidos en el ámbito del servicio postal universal.', true), ('C', 'Solo los bancarios.', false), ('D', 'Los de transporte de viajeros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Están sometidos a obligaciones de servicio público:', 'El art. 2 vincula esas obligaciones al operador designado.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 2 párrafo 2 Ley 43/2010', 'Están sometidos a obligaciones de servicio público los servicios incluidos en el servicio postal universal encomendados al operador designado', null, 'de9629ca66a8fca0121fa2fe9ba90cb2d89acd1a373afb0fde608ac0435639a9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'de9629ca66a8fca0121fa2fe9ba90cb2d89acd1a373afb0fde608ac0435639a9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todos los comercios.', false), ('B', 'Los servicios del servicio postal universal encomendados al operador designado.', true), ('C', 'Solo los envíos urgentes privados.', false), ('D', 'Los servicios de autoprestación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Gobierno puede imponer al operador designado otras obligaciones de servicio público:', 'El art. 22.5 prevé esas obligaciones y su compensación.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.5 Ley 43/2010', 'La imposición de obligaciones adicionales de servicio público deberá ser objeto de compensación.', null, 'ce522b7b03b617fb9a0d2d13421d7326cc0bf78f545c9b5f84820e57b6867648', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ce522b7b03b617fb9a0d2d13421d7326cc0bf78f545c9b5f84820e57b6867648')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin compensación.', false), ('B', 'Cuando lo exijan razones de interés general o de cohesión, con compensación.', true), ('C', 'Solo a petición de un competidor.', false), ('D', 'Únicamente en elecciones municipales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-05-nuevos-negocios-paq-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Envíos nacionales (particulares)', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre el envío en frío, Correos indica que se asegura de que:', 'La ficha de envíos nacionales lo vincula al estado del contenido.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Envío en frío, ficha', 'nos aseguramos de que el contenido llegue en perfecto estado.', null, '6a35bc1f1841aca72523563bcf7477d5709ad9f2a3c488a0423f95797aa1f865', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6a35bc1f1841aca72523563bcf7477d5709ad9f2a3c488a0423f95797aa1f865')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El envío llegue sin seguimiento.', false), ('B', 'El contenido llegue en perfecto estado.', true), ('C', 'Solo se entregue en buzón.', false), ('D', 'No haya cadena de frío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Tarifa Plana de Correos, según su web,', 'La ficha oficial vincula el precio al embalaje, no al peso.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Tarifa Plana', 'Sin sorpresas: precio sujeto al embalaje que elijas sin importar el peso del envío.', null, 'c5b8a7b8a3f999d6416812151bdb5819d9e429b29f8a654f933813ab88c6227f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c5b8a7b8a3f999d6416812151bdb5819d9e429b29f8a654f933813ab88c6227f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cobra siempre por kilo.', false), ('B', 'Tiene un precio sujeto al embalaje elegido, sin importar el peso del envío.', true), ('C', 'Solo existe para cartas.', false), ('D', 'No permite seguimiento.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium incluye Modify, que permite:', 'La ficha oficial describe Modify para ajustar la entrega.', 'correos_05_nuevos_negocios', (select id from public.topics where slug = 'correos-05-nuevos-negocios'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'Paq Premium, Modify', 'Incluye Modify: modifica fácilmente la entrega de tu envío desde un ordenador o móvil', null, '122a6c17454568f3c5010c06d626790f19076f9bd661a7f9d41e0687d576bef9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '122a6c17454568f3c5010c06d626790f19076f9bd661a7f9d41e0687d576bef9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir el paquete en tránsito.', false), ('B', 'Modificar la entrega desde un ordenador o móvil.', true), ('C', 'Cambiar el contenido declarado.', false), ('D', 'Anular el secreto postal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-bases-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 6 del programa oficial es:', 'Así figura en el Anexo III.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 6', 'TEMA 6. Herramientas. Funciones y utilidad.', null, '97911bc9068adda15ae34e32dd3453f7dbf2eaf38f53ddc6e75972d3e239988b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '97911bc9068adda15ae34e32dd3453f7dbf2eaf38f53ddc6e75972d3e239988b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo aduanas.', false), ('B', 'Herramientas. Funciones y utilidad.', true), ('C', 'Únicamente igualdad.', false), ('D', 'Solo el Código Civil.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las bases anunciaron un documento de referencia del temario que:', 'El Anexo III anunció esa publicación gratuita.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Documento de referencia', 'Este documento de referencia se publicará en la Web de Correos, a lo largo del mes de noviembre de 2022, de forma gratuita', null, 'd63e6a01276d718164935550c1b07b6fe7372884d22486b06664a8597cffa16f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd63e6a01276d718164935550c1b07b6fe7372884d22486b06664a8597cffa16f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se vendería solo en academias.', false), ('B', 'Se publicaría en la web de Correos de forma gratuita.', true), ('C', 'Sería secreto.', false), ('D', 'Sustituiría a las bases.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-citypaq-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para abrir la taquilla Citypaq al enviar, el usuario:', 'La página oficial describe esas dos formas.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, código', 'Pasa el código de tu móvil por el lector de la taquilla o introdúcelo de forma manual.', null, '66f00cae50c97ae204b76087a5588931b6ab3fc2b9e659554d12462a6a27d9c5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '66f00cae50c97ae204b76087a5588931b6ab3fc2b9e659554d12462a6a27d9c5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Usa solo el DNI.', false), ('B', 'Pasa el código del móvil por el lector o lo introduce a mano.', true), ('C', 'Llama al destinatario.', false), ('D', 'Deja el paquete fuera.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Antes de enviar desde Citypaq, la app pide:', 'La página oficial indica establecer medidas y peso.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, medidas', 'En primer lugar, debes establecer las medidas y peso de tu envío.', null, 'a9a39d659645794bdbecba83cc84712607f3cb69d9b7b0d8cdce4f1d679e2897', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a9a39d659645794bdbecba83cc84712607f3cb69d9b7b0d8cdce4f1d679e2897')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el color del paquete.', false), ('B', 'Medidas y peso, para asignar un espacio acorde.', true), ('C', 'El DNI del destinatario siempre.', false), ('D', 'Una foto del contenido abierto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al enviar desde Citypaq, Correos indica que:', 'La página oficial lo explica así.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, etiquetado', 'Recuerda que no es necesario que escribas la dirección del destinatario en tu paquete, ya lo has hecho en la web.', null, 'edf47f3d318ec806d157b33950806b803b616e9514ed59487d1e994b79bc2b9f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'edf47f3d318ec806d157b33950806b803b616e9514ed59487d1e994b79bc2b9f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Hay que escribir siempre la dirección a mano en el paquete.', false), ('B', 'No es necesario escribir la dirección del destinatario: el cartero etiqueta al recogerlo.', true), ('C', 'No hace falta embalar.', false), ('D', 'El destinatario debe ir a la taquilla de origen.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-enviar-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Correos recuerda que se puede:', 'La ficha de Paq Premium lo indica.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Etiqueta y pago', 'Y recuerda que puedes generar la etiqueta y pagar el envío para agilizar el trámite.', null, '6ebc5d469c104ea2beafc2d44ec47ed1aa1cd5b8850044510bc9f13706f447d6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6ebc5d469c104ea2beafc2d44ec47ed1aa1cd5b8850044510bc9f13706f447d6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Enviar sin datos.', false), ('B', 'Generar la etiqueta y pagar el envío para agilizar el trámite.', true), ('C', 'Omitir siempre el destinatario.', false), ('D', 'Usar cualquier papel como sello.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-l43-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los medios de franqueo acreditan:', 'Así los define el art. 3.7.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.7 Ley 43/2010', '«Medios de franqueo»: aquellos efectos o signos que acreditan el pago de los servicios postales a los operadores postales que presten servicios incluidos en el servicio postal universal.', null, '9347ebe2305494cdbe1cffadbfca88ee7e7b7c6e0a7e2139c596749c79c8ad52', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9347ebe2305494cdbe1cffadbfca88ee7e7b7c6e0a7e2139c596749c79c8ad52')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La identidad del destinatario.', false), ('B', 'El pago de los servicios postales del ámbito del servicio postal universal.', true), ('C', 'La apertura del envío.', false), ('D', 'La exención de aduana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además de los medios legales de franqueo, el operador designado puede acordar:', 'El art. 36 permite otros sistemas de pago.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 36 Ley 43/2010', 'podrá acordar con sus clientes cualesquiera otros sistemas de pago, tales como el pago diferido, el franqueo en destino y el prepago, así como cualquier otro medio admitido en derecho.', null, '2b2141932b6be1c1ba3e095e6f21769f0e4d3149fa4d59728ab91d58bea629fc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2b2141932b6be1c1ba3e095e6f21769f0e4d3149fa4d59728ab91d58bea629fc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el trueque.', false), ('B', 'Pago diferido, franqueo en destino y prepago, entre otros medios admitidos en derecho.', true), ('C', 'La gratuidad general.', false), ('D', 'El pago exclusivo en sellos extranjeros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe facilitar, a petición y previo pago, resguardo de admisión del certificado donde conste:', 'El art. 16 exige fecha y hora en el resguardo.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 Ley 43/2010', 'resguardo acreditativo de su admisión, donde conste la fecha y hora de su presentación', null, '15018ccf6ef672df4dbf3de2cd006f334f6351ed048a346e7e9d21c914a8ea3f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '15018ccf6ef672df4dbf3de2cd006f334f6351ed048a346e7e9d21c914a8ea3f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el peso.', false), ('B', 'La fecha y hora de presentación.', true), ('C', 'El DNI del cartero.', false), ('D', 'El contenido abierto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La red postal permite, entre otras funciones:', 'El art. 3.12 describe esas funciones de la red.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12 Ley 43/2010', 'La recogida de los envíos postales en los puntos de acceso de todo el territorio nacional.', null, '65d7d2c7a9812427e23c83f0a9f9ab2709580bcc1c500b12559eb3d8992d5fb7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '65d7d2c7a9812427e23c83f0a9f9ab2709580bcc1c500b12559eb3d8992d5fb7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo vender sellos.', false), ('B', 'Recogida, admisión, clasificación, transporte, distribución y entrega.', true), ('C', 'Únicamente el giro.', false), ('D', 'Solo la atención telefónica.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La dirección postal incluye, entre otros datos:', 'El art. 3.15 detalla esos elementos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.15 Ley 43/2010', 'así como las señas de un domicilio, que contendrá el nombre de la vía y el número de la finca', null, 'e70d38224bd6ecca3e496eb77d1b17d4b1379d8a4f255814feb160b8e26cdc16', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e70d38224bd6ecca3e496eb77d1b17d4b1379d8a4f255814feb160b8e26cdc16')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el código de barras interno.', false), ('B', 'Nombre o razón social y las señas del domicilio, como vía y número.', true), ('C', 'Únicamente el teléfono.', false), ('D', 'El IBAN del destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe llevar:', 'El art. 26.1 exige contabilidad analítica y separación de cuentas.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 26.1 Ley 43/2010', 'El operador designado deberá llevar una contabilidad analítica, que permita conocer el coste de la prestación de los diferentes servicios.', null, '775565bc7f47b2c3d09d48fca9bc0b98fea5ef839c5a81d8fc8ccabb237ce6a5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '775565bc7f47b2c3d09d48fca9bc0b98fea5ef839c5a81d8fc8ccabb237ce6a5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo una caja única.', false), ('B', 'Una contabilidad analítica y cuentas separadas del servicio universal y del resto.', true), ('C', 'Ninguna contabilidad específica.', false), ('D', 'Solo un inventario de sellos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La prueba de depósito o de entrega del certificado se facilita:', 'El art. 3.4 condiciona esa prueba a la petición del remitente.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.4 Ley 43/2010', 'facilita al remitente, en su caso y a petición de éste, una prueba de depósito del envío postal o de su entrega al destinatario.', null, 'ca376a6b96d89312b1efcaef26cb59e40820cb9ab9cab1260961392815d32811', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ca376a6b96d89312b1efcaef26cb59e40820cb9ab9cab1260961392815d32811')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre de oficio y gratis en todos los casos, sin petición.', false), ('B', 'En su caso y a petición del remitente.', true), ('C', 'Solo al destinatario anónimo.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-premium-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium incluye aviso de llegada:', 'La ficha oficial enumera esos canales.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Aviso de llegada digital', 'incluye aviso de llegada vía APP de Correos, email y/o SMS a los destinatarios.', null, '410390c7336e52da1f88b8765f8c7c16d80e74886b56955c44caf217085ddff9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '410390c7336e52da1f88b8765f8c7c16d80e74886b56955c44caf217085ddff9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo por carta ordinaria.', false), ('B', 'Vía app de Correos, email y/o SMS.', true), ('C', 'Únicamente en persona.', false), ('D', 'Sin ningún aviso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Paq Premium, el peso volumétrico:', 'La ficha oficial dice que el peso volumétrico lo calcula Correos.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Peso volumétrico', 'El peso volumétrico ya lo calculamos nosotros.', null, '293986c29cb50fcf219d92a33966721d70611eb86b1b43ce58d1f8b8c46623cd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '293986c29cb50fcf219d92a33966721d70611eb86b1b43ce58d1f8b8c46623cd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Lo calcula siempre el cliente a mano.', false), ('B', 'Lo calcula Correos.', true), ('C', 'No se aplica nunca.', false), ('D', 'Sustituye al peso real en todos los casos sin más regla.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-06-herramientas-recibir-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la web de recibir, Correos invita a:', 'La página oficial de recibir destaca el seguimiento.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Seguimiento', 'Consulta su estado y mantente informado en cada momento de dónde se encuentra.', null, '2ba439cb61512d1e0e6a91e8e226959d9e136233aaec84a8f7f5b9bf3e1c1adc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2ba439cb61512d1e0e6a91e8e226959d9e136233aaec84a8f7f5b9bf3e1c1adc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No consultar el estado.', false), ('B', 'Consultar el estado del envío y mantenerse informado.', true), ('C', 'Abrir el envío en oficina sin DNI.', false), ('D', 'Cambiar el remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Correos Modify permite, según la web oficial:', 'La página de recibir presenta Modify para gestionar la entrega.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Modify', 'Si estás esperando un paquete y no vas a estar en la dirección indicada, ahora puedes gestionar la entrega de tu envío.', null, '4416ac7c7ec63aa7bebd33562afa3b988a5263e843897a98f33ab4abd710b1df', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4416ac7c7ec63aa7bebd33562afa3b988a5263e843897a98f33ab4abd710b1df')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cambiar el contenido del paquete.', false), ('B', 'Gestionar la entrega si no se va a estar en la dirección.', true), ('C', 'Anular el franqueo.', false), ('D', 'Evitar la aduana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El aviso de llegada es:', 'La FAQ oficial lo define así.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Aviso de llegada', 'El Aviso de Llegada es un documento informativo para el destinatario de un envío.', null, '82cf08fb5e10149d61e6ee51aab35f63b60172c5f5bbadd9bddf23305924389c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '82cf08fb5e10149d61e6ee51aab35f63b60172c5f5bbadd9bddf23305924389c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La factura del envío.', false), ('B', 'Un documento informativo para el destinatario cuando no se pudo entregar.', true), ('C', 'Un contrato laboral.', false), ('D', 'Un sello de franqueo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras un aviso de llegada, el envío estará en oficina:', 'La FAQ oficial indica el siguiente día laborable.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Aviso, disponibilidad', 'El envío estará disponible en la oficina a partir del siguiente día laborable.', null, 'fecbadaf9e62ff6ed696a5881987ee058382b053401b7b503adf456a8c53527c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fecbadaf9e62ff6ed696a5881987ee058382b053401b7b503adf456a8c53527c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el mismo momento.', false), ('B', 'A partir del siguiente día laborable.', true), ('C', 'A los 15 días.', false), ('D', 'Nunca: solo a domicilio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un SMS de entrega en domicilio indica, según Correos, que el envío:', 'La FAQ oficial da ese plazo orientativo según producto.', 'correos_06_herramientas', (select id from public.topics where slug = 'correos-06-herramientas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'SMS de entrega', 'será entregado en tu domicilio entre 24 y 72 horas más tarde, según los plazos del producto.', null, 'f8ed84141a3b8c17394a84d9baf1035a7e0a33deaec115f8475ad3d7fc8b4dbd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f8ed84141a3b8c17394a84d9baf1035a7e0a33deaec115f8475ad3d7fc8b4dbd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ya se ha devuelto.', false), ('B', 'Será entregado en domicilio entre 24 y 72 horas más tarde, según el producto.', true), ('C', 'Debe recogerse ese mismo minuto.', false), ('D', 'Ha sido destruido.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-bases-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la última convocatoria, los errores del test:', 'Los anexos I.1 y I.2 dicen que los errores no puntúan negativamente.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Prueba, errores', 'Los errores no puntuarán negativamente.', null, 'fc926f468bf325233ffe3df90446f1e2a1103b7b56253265bf713fa2c06bdec6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fc926f468bf325233ffe3df90446f1e2a1103b7b56253265bf713fa2c06bdec6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Restaban un tercio.', false), ('B', 'No puntuaban negativamente.', true), ('C', 'Anulaban el examen.', false), ('D', 'Restaban un cuarto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 7 del programa oficial es:', 'Así figura en el Anexo III.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 7', 'TEMA 7. Procesos operativos I: Admisión', null, '0b8b7d02ad2360925922c422d9e7cbd4ca5724f7b9963befd1ff3f5d21118775', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0b8b7d02ad2360925922c422d9e7cbd4ca5724f7b9963befd1ff3f5d21118775')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Distribución y entrega.', false), ('B', 'Procesos operativos I: Admisión.', true), ('C', 'Solo igualdad.', false), ('D', 'Solo filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la última convocatoria, cada pregunta del test tenía:', 'Así lo fijan los anexos I.1 y I.2.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Prueba, 4 opciones', 'un cuestionario tipo test de 100 preguntas con cuatro opciones de respuesta, en la que sólo una respuesta será válida.', null, '28d8bae81d497ca8dc0ccd41db8b56c562dddd5bb881c090a01fa681adbeb9b5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '28d8bae81d497ca8dc0ccd41db8b56c562dddd5bb881c090a01fa681adbeb9b5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dos opciones.', false), ('B', 'Cuatro opciones, de las que solo una era válida.', true), ('C', 'Cinco opciones.', false), ('D', 'Respuesta abierta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-citypaq-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras depositar en Citypaq, Correos avisa:', 'La página oficial indica el aviso tras la recogida del cartero.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Admisión posterior', 'Una vez lo recoja el cartero, nosotros te avisaremos.', null, 'c1a6c858fcf1d3fe235a5ac8b16b3be4adb0ab4e708f4379fdcf7dc8f5a09a6f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c1a6c858fcf1d3fe235a5ac8b16b3be4adb0ab4e708f4379fdcf7dc8f5a09a6f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca.', false), ('B', 'Cuando el cartero recoja el paquete.', true), ('C', 'Solo al destinatario el mismo minuto.', false), ('D', 'Al cabo de un mes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-enviar-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Antes de enviar, Correos remite a:', 'La web oficial tiene ese apartado.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Artículos prohibidos', 'Consulta aquí los artículos que no puedes enviar.', null, 'da10fcccd7f53b930116ae4380154d6ccf7c45c999a60f4f042446a7091c0929', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'da10fcccd7f53b930116ae4380154d6ccf7c45c999a60f4f042446a7091c0929')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un listado interno secreto.', false), ('B', 'Los artículos prohibidos y mercancías peligrosas que no se pueden enviar.', true), ('C', 'Solo el precio.', false), ('D', 'El temario de oposiciones.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-l43-v1 (14 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado no puede denegar la admisión cuando:', 'El art. 23.c prohíbe denegar en ese caso.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.c Ley 43/2010', 'No denegar la admisión de los envíos cuando estos reúnan los requisitos reglamentarios y se satisfaga el precio correspondiente.', null, 'c94baeb31a04fa991aa8314ae3405a63e2d3018b307cd2c00d3c7069b9b05a73', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c94baeb31a04fa991aa8314ae3405a63e2d3018b307cd2c00d3c7069b9b05a73')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El envío no lleva dirección.', false), ('B', 'El envío reúne los requisitos reglamentarios y se satisface el precio.', true), ('C', 'El remitente no es cliente habitual.', false), ('D', 'El envío es un paquete.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe realizar, al menos:', 'El art. 23.a incluye zonas rurales.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.a Ley 43/2010', 'Realizar, al menos, una recogida en los puntos de acceso a la red postal todos los días laborables, de lunes a viernes, con independencia de la densidad de población e incluso en zonas rurales.', null, '92a6a88fe14900ffc7a59f62e7a84b1788ef3f14b412916b84538dc618b8e1d0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '92a6a88fe14900ffc7a59f62e7a84b1788ef3f14b412916b84538dc618b8e1d0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una recogida semanal.', false), ('B', 'Una recogida en los puntos de acceso todos los días laborables, de lunes a viernes.', true), ('C', 'Una recogida solo en capitales.', false), ('D', 'Ninguna recogida en zona rural.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La admisión es el acto por el que el operador:', 'Así lo describe el art. 3.12.b.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.b Ley 43/2010', 'La admisión por el operador postal de los envíos postales que le son confiados por el remitente para la realización del proceso postal integral y del que se hace responsable.', null, '5910504742f29c1fd87558351627de86d6cda2996d523c26b164fb41248e3908', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5910504742f29c1fd87558351627de86d6cda2996d523c26b164fb41248e3908')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entrega el envío al destinatario.', false), ('B', 'Acepta los envíos que le confía el remitente y se hace responsable del proceso postal.', true), ('C', 'Clasifica en destino.', false), ('D', 'Devuelve el envío.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El resguardo de admisión del certificado acredita:', 'El art. 16 exige fecha y hora de presentación.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 Ley 43/2010', 'donde conste la fecha y hora de su presentación', null, '7f6e570f5d88589128ebc067a4c633e8c69ecfd2cdec0a321d220ab8d39cdca9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7f6e570f5d88589128ebc067a4c633e8c69ecfd2cdec0a321d220ab8d39cdca9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La entrega final siempre.', false), ('B', 'La admisión, con fecha y hora de presentación.', true), ('C', 'El contenido interno.', false), ('D', 'El pago de aduanas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las dimensiones de los envíos admisibles serán las:', 'El art. 23 remite a las normas UPU incorporadas.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23 último párrafo', 'Las dimensiones máximas y mínimas de los envíos postales admisibles en la red postal serán las establecidas en las normas que incorporen al Derecho español las aprobadas por la Unión Postal Universal.', null, '2598ca78ecbc96866bdd6e1f00503c4f8b2e6a0feed02e029eb8339bd132ea6e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2598ca78ecbc96866bdd6e1f00503c4f8b2e6a0feed02e029eb8339bd132ea6e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que decida cada oficina.', false), ('B', 'Establecidas en las normas que incorporen al Derecho español las de la Unión Postal Universal.', true), ('C', 'De cada comunidad autónoma.', false), ('D', 'Del convenio colectivo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un envío con objetos de tráfico prohibido:', 'El art. 3.2 lo excluye.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 Ley 43/2010', 'No se considerarán envío postal ni se podrán admitir como tales los envíos que contengan objetos cuyo tráfico o circulación esté prohibido o sea delito', null, 'b070f5274a9db058b7b40d8a7c8a8707b73017006e5650ed96cb282f36451dd7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b070f5274a9db058b7b40d8a7c8a8707b73017006e5650ed96cb282f36451dd7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se admite si va certificado.', false), ('B', 'No se considera envío postal ni puede admitirse.', true), ('C', 'Se admite con recargo.', false), ('D', 'Se admite solo en Citypaq.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'A efectos postales, el envío es del remitente:', 'El art. 13 fija esa titularidad temporal.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 13 Ley 43/2010', 'Los envíos postales serán de titularidad del remitente a efectos postales en tanto no lleguen a poder del destinatario', null, '734f1c4f3ce1fdb02c483bd91da3554a672463f63a4d338073f8255b83e61f93', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '734f1c4f3ce1fdb02c483bd91da3554a672463f63a4d338073f8255b83e61f93')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Para siempre.', false), ('B', 'Mientras no llegue a poder del destinatario.', true), ('C', 'Solo el primer día.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el envío lleva los medios de franqueo legales, el operador designado:', 'El art. 36 impone la admisión.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 36 Ley 43/2010', 'El operador designado deberá admitir todos los envíos si se presentan con los medios de franqueo descritos en la presente Ley.', null, '72a8e0fe6189db184e836d6e2ebbc4aee798f4089685aa83913a58a494733a05', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '72a8e0fe6189db184e836d6e2ebbc4aee798f4089685aa83913a58a494733a05')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede rechazarlo libremente.', false), ('B', 'Deberá admitirlo.', true), ('C', 'Solo lo admite si es urgente.', false), ('D', 'Lo admite solo en capitales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El remitente es:', 'Así lo define el art. 3.18.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.18 Ley 43/2010', '«Remitente»: la persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales.', null, '5eb9c79ee76fb43551358c4c1e4f973a7a212de6cf56f00ff5f00bf6a2188982', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5eb9c79ee76fb43551358c4c1e4f973a7a212de6cf56f00ff5f00bf6a2188982')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Quien recibe el envío.', false), ('B', 'La persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales.', true), ('C', 'El cartero.', false), ('D', 'El regulador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe asegurar la accesibilidad de los puntos de acceso:', 'El art. 23.b lo exige.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 23.b Ley 43/2010', 'la accesibilidad a los citados puntos de las personas con discapacidad de cualquier tipo, así como de las personas con movilidad reducida', null, '7d75aab9c3b832f3993141f3f8b4bd73ca24cc0d2ae483183632f35d174bebb2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7d75aab9c3b832f3993141f3f8b4bd73ca24cc0d2ae483183632f35d174bebb2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo para empleados.', false), ('B', 'De las personas con discapacidad y con movilidad reducida.', true), ('C', 'Únicamente en Madrid.', false), ('D', 'Solo en horario nocturno.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las oficinas del operador designado deben recibir escritos a Administraciones:', 'El art. 14 exige esa acreditación a solicitud.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 14 Ley 43/2010', 'acreditar, a solicitud del interesado, tanto su presentación en las citadas oficinas como su entrega en destino, con expresa mención de la fecha y hora', null, 'ee7d734b7c93ba269708cae4b34929a7cf05bdf6c774259d3c9857490ae354c9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ee7d734b7c93ba269708cae4b34929a7cf05bdf6c774259d3c9857490ae354c9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sin acreditar nada nunca.', false), ('B', 'Y acreditar, a solicitud del interesado, la presentación y la entrega, con fecha y hora.', true), ('C', 'Solo si son certificados internacionales.', false), ('D', 'Únicamente en periodo electoral.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las dimensiones de los envíos postales se rigen por:', 'El art. 3.2 remite a la UPU.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 dimensiones', 'Las dimensiones mínimas y máximas de los envíos postales considerados serán las establecidas en las disposiciones pertinentes adoptadas por la Unión Postal Universal.', null, '33513df22b8f53afb0b9127d260e5fd746ee048ef0118f9b73a2a41a06419af6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '33513df22b8f53afb0b9127d260e5fd746ee048ef0118f9b73a2a41a06419af6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El criterio de cada usuario.', false), ('B', 'Las disposiciones de la Unión Postal Universal.', true), ('C', 'Cada oficina.', false), ('D', 'El destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al presentar una reclamación, el prestador:', 'El art. 10.2 exige recibo.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 Ley 43/2010', 'de la que el prestador del servicio deberá dar siempre recibo al interesado.', null, '3aff575ff43e3967a284e0282febc18e2dafef81c7b608429d409dfd357899a6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3aff575ff43e3967a284e0282febc18e2dafef81c7b608429d409dfd357899a6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No está obligado a acusar recibo.', false), ('B', 'Deberá dar siempre recibo al interesado.', true), ('C', 'Solo responde por teléfono.', false), ('D', 'Puede ignorarla un mes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Estado garantiza el servicio postal universal mediante:', 'El art. 8 lo establece.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 párrafo 3', 'el Estado garantizará, mediante la designación de un operador y el establecimiento de medios y garantías suficientes, el adecuado cumplimiento de las obligaciones de servicio público del servicio postal universal.', null, '86500aad4f73711396bc889ddb65c7fa7e9649de186fe86760d6aff88e274204', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '86500aad4f73711396bc889ddb65c7fa7e9649de186fe86760d6aff88e274204')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La supresión de Correos.', false), ('B', 'La designación de un operador y medios suficientes.', true), ('C', 'Solo el mercado libre sin designación.', false), ('D', 'Cada municipio por separado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-07-admision-premium-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Paq Premium, Correos pide que los datos de remitente y destinatario:', 'La ficha oficial lo exige.', 'correos_07_admision', (select id from public.topics where slug = 'correos-07-admision'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Datos visibles', 'Es importante que tus datos y los del destinatario estén en un lugar visible sobre el embalaje.', null, 'e0c42c70be61b2845d1801876eb740cbf9d1927a13f50bf9aa84055138f5f991', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e0c42c70be61b2845d1801876eb740cbf9d1927a13f50bf9aa84055138f5f991')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Vayan ocultos.', false), ('B', 'Estén en un lugar visible sobre el embalaje.', true), ('C', 'Solo figuren en la app.', false), ('D', 'Se omitan si hay seguimiento.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-bases-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 8 del programa oficial es:', 'Así figura en el Anexo III.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 8', 'TEMA 8. Procesos operativos II: Tratamiento y Transporte', null, '9d6fd0484d1cf8ca6ced5669d1f9f05e35aca6f94f820afa4834cb83e6f645b9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9d6fd0484d1cf8ca6ced5669d1f9f05e35aca6f94f820afa4834cb83e6f645b9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Admisión.', false), ('B', 'Procesos operativos II: Tratamiento y Transporte.', true), ('C', 'Solo atención al cliente.', false), ('D', 'Solo igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El agente de clasificación, en la última convocatoria, se examinaba:', 'Las bases unen esa prueba para Reparto y Agente.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Agente de clasificación', 'Prueba conjunta para los puestos de trabajo de Reparto 1 (motorizado), Reparto 2 (a pie) y Agente de Clasificación.', null, '8ad14247d60dcdb154936d714832bfe88b92c9319854fc3a4e2a9b9f16d15290', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8ad14247d60dcdb154936d714832bfe88b92c9319854fc3a4e2a9b9f16d15290')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo con atención al cliente.', false), ('B', 'En la prueba conjunta de Reparto/Agente de Clasificación.', true), ('C', 'Sin test.', false), ('D', 'Solo con méritos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Tras las pruebas, el órgano de selección:', 'Así lo dicen las bases.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Publicación de cuestionarios', 'el Órgano de Selección publicará los cuestionarios de las mismas y las plantillas de respuestas correctas en la página web de Correos.', null, 'e8ac6f62bfcf06b8fe7d0fc01bfae735952b7a6c2216f2917efc2f4a0a09198c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e8ac6f62bfcf06b8fe7d0fc01bfae735952b7a6c2216f2917efc2f4a0a09198c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Destruye los cuestionarios.', false), ('B', 'Publica los cuestionarios y las plantillas de respuestas correctas en la web de Correos.', true), ('C', 'Solo informa al sindicato.', false), ('D', 'No publica nada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-l43-v1 (16 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La clasificación, según la ley, lleva los envíos:', 'El art. 3.12.c define esa fase.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.c Ley 43/2010', 'La clasificación de estos envíos desde el punto de acceso a la red postal hasta el centro de distribución.', null, '1b814af0eae93a1b999889d61a2df82b7f6a6244abdc70b538d61d7be3b6d4f8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1b814af0eae93a1b999889d61a2df82b7f6a6244abdc70b538d61d7be3b6d4f8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Del domicilio al buzón del remitente.', false), ('B', 'Desde el punto de acceso hasta el centro de distribución.', true), ('C', 'Solo al extranjero.', false), ('D', 'Directamente al archivo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El transporte de los envíos:', 'El art. 3.12.d no limita el medio.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.d Ley 43/2010', 'El transporte de los envíos postales efectuado por cualquier tipo de medios hasta su distribución final.', null, '7873ae359c52f4feb83847cc9ad451e55304f19d55f1bc26f47d8f914eaac68a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7873ae359c52f4feb83847cc9ad451e55304f19d55f1bc26f47d8f914eaac68a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo puede ser a pie.', false), ('B', 'Puede efectuarse por cualquier tipo de medios hasta la distribución final.', true), ('C', 'Está prohibido por carretera.', false), ('D', 'Solo lo hace el destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores deben cumplir el deber de:', 'El art. 6.1 impone ese deber.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.1 Ley 43/2010', 'Los operadores postales deberán cumplir con el deber de fidelidad en la custodia y gestión de los envíos postales.', null, 'c64b59d8f3faaf472b2ccc1b26f9d55bd07a95742ca869243e159876adff43bd', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c64b59d8f3faaf472b2ccc1b26f9d55bd07a95742ca869243e159876adff43bd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Abrir todos los envíos.', false), ('B', 'Fidelidad en la custodia y gestión de los envíos postales.', true), ('C', 'Publicar el contenido.', false), ('D', 'Entregar sin dirección.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Es incumplimiento de ese deber, entre otros:', 'El art. 6.1 enumera esas conductas.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.1 incumplimientos', 'la apertura ilegal, la sustracción, la destrucción, la retención indebida y la ocultación de los citados envíos postales.', null, '760ce9de8f7b77c4ab8558088e53e4162153b38b3d74646143b2c944ca9209af', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '760ce9de8f7b77c4ab8558088e53e4162153b38b3d74646143b2c944ca9209af')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entregar en plazo.', false), ('B', 'La apertura ilegal, la sustracción, la destrucción o la retención indebida.', true), ('C', 'Pedir el DNI en oficina.', false), ('D', 'Dejar un aviso de llegada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los envíos solo pueden detenerse, interceptarse o abrirse:', 'El art. 6.2 exige resolución judicial motivada, sin perjuicio de inspecciones legales.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.2 Ley 43/2010', 'los envíos postales sólo podrán ser detenidos o interceptados y, en su caso, abiertos por resolución motivada de la autoridad judicial conforme a la ley.', null, 'a6117a3ee7422f8f9dfdb54be15a1ad6c53100c1c9844809cbaee2b914557965', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a6117a3ee7422f8f9dfdb54be15a1ad6c53100c1c9844809cbaee2b914557965')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por decisión del cartero.', false), ('B', 'Por resolución motivada de la autoridad judicial conforme a la ley.', true), ('C', 'Si el destinatario no está.', false), ('D', 'En cualquier control de tráfico.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El secreto postal se entiende sin perjuicio de:', 'El art. 6.4 salva esas inspecciones legales.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.4 Ley 43/2010', 'como las sanitarias, aduaneras, de prevención de blanqueo de dinero o de seguridad', null, '69cab6d9c9fddc335ce18ddd7d415ef1fbd0ca86d15190e6f8a1b9d86b810902', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '69cab6d9c9fddc335ce18ddd7d415ef1fbd0ca86d15190e6f8a1b9d86b810902')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La curiosidad de terceros.', false), ('B', 'Facultades de inspección sanitaria, aduanera, de blanqueo o de seguridad previstas en la normativa.', true), ('C', 'La apertura comercial rutinaria.', false), ('D', 'La publicación en web.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores no facilitarán datos sobre:', 'El art. 5 protege esos datos, sin perjuicio del art. 6.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 5 párrafo 2', 'no facilitarán ningún dato relativo a la existencia del envío postal, a su clase, a sus circunstancias exteriores, a la identidad del remitente y del destinatario ni a sus direcciones', null, 'ab87a8d5dee66bf14d815e59f6b671c17d4dff76a8095e916513ddeb398ba046', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ab87a8d5dee66bf14d815e59f6b671c17d4dff76a8095e916513ddeb398ba046')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sus tarifas públicas.', false), ('B', 'La existencia del envío, su clase, circunstancias exteriores, identidad y direcciones de remitente y destinatario.', true), ('C', 'El horario de oficinas.', false), ('D', 'Los puntos de acceso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Clasificación y transporte forman parte de:', 'La definición legal incluye ambas fases.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.1 Ley 43/2010', 'la recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales.', null, 'f22fa3b122fb6c329a0bfb9355f4d00f825de1babbab25d75d4d8b8b7fa36e2a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f22fa3b122fb6c329a0bfb9355f4d00f825de1babbab25d75d4d8b8b7fa36e2a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un servicio ajeno a la ley postal.', false), ('B', 'Los servicios postales definidos en el artículo 3.1.', true), ('C', 'Solo la actividad bancaria.', false), ('D', 'La filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Hay derecho a indemnización, salvo fuerza mayor, en certificados o valor declarado por:', 'El art. 12.1 enumera esos supuestos.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 12.1 Ley 43/2010', 'en caso de pérdida, robo, destrucción o deterioro de los envíos postales certificados o con valor declarado', null, '365a45f3525517aab118898f591cd304c534dbb91d94be965cbcf980f59840c5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '365a45f3525517aab118898f591cd304c534dbb91d94be965cbcf980f59840c5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un retraso de un minuto sin más.', false), ('B', 'Pérdida, robo, destrucción o deterioro.', true), ('C', 'Cambio de domicilio del destinatario.', false), ('D', 'Rehúse voluntario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La protección de datos en el servicio postal incluye:', 'El art. 7.2 lo detalla.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 7.2 Ley 43/2010', 'el deber de secreto de los de carácter personal, la confidencialidad de la información transmitida o almacenada y la protección de la intimidad.', null, '9d5ebf6cb8e6caabd14f842c5993115f89f7b80061381420e094a93168fca381', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9d5ebf6cb8e6caabd14f842c5993115f89f7b80061381420e094a93168fca381')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el precio.', false), ('B', 'El deber de secreto, la confidencialidad de la información y la protección de la intimidad.', true), ('C', 'La publicación de direcciones.', false), ('D', 'La apertura rutinaria.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La continuidad del servicio postal universal significa:', 'El art. 22.1.c define la continuidad.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.c Ley 43/2010', 'Continuidad: no interrumpir ni suspender el servicio, salvo en casos de fuerza mayor y previa comunicación a la Comisión Nacional del Sector Postal, que podrá denegarla.', null, 'ae921ef9a50351a4ac4105e506526438d462581e8df7913ff01183985ad0f2b2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ae921ef9a50351a4ac4105e506526438d462581e8df7913ff01183985ad0f2b2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Poder suspenderlo cada domingo sin más.', false), ('B', 'No interrumpir ni suspender el servicio, salvo fuerza mayor y previa comunicación al regulador postal.', true), ('C', 'Entregar solo un día al mes.', false), ('D', 'Cerrar oficinas rurales.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La distribución se realiza:', 'El art. 3.12.e sitúa la distribución antes de la entrega.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.e Ley 43/2010', 'La distribución realizada en los locales de destino del operador postal correspondiente a donde ha sido transportado el envío postal de forma inmediatamente previa a su entrega final al destinatario', null, 'd2efd666a8c52106f0b6a523c1095845dfad91b5246e69966f821cd848699b76', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd2efd666a8c52106f0b6a523c1095845dfad91b5246e69966f821cd848699b76')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el domicilio del remitente.', false), ('B', 'En los locales de destino del operador, de forma inmediatamente previa a la entrega.', true), ('C', 'En la sede del regulador.', false), ('D', 'En el buzón de origen.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si un envío no puede entregarse ni devolverse:', 'El art. 18 remite al reglamento.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 18 Ley 43/2010', 'Reglamentariamente se establecerán las reglas a seguir para los casos en que los envíos, por cualquier causa, no puedan, ser entregados al destinatario o devueltos al remitente.', null, 'af5d1a8d4d1dd2872eb3b64246a63825630a3ed7c4318c06338c8baa4ea0b0a8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'af5d1a8d4d1dd2872eb3b64246a63825630a3ed7c4318c06338c8baa4ea0b0a8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se tira de inmediato.', false), ('B', 'Se aplican las reglas reglamentarias de averiguación, depósito, reclamación y eventual destrucción.', true), ('C', 'Pasa a ser del cartero.', false), ('D', 'Se publica su contenido.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La inspección postal puede intervenir envíos, en los términos reglamentarios,', 'El art. 6.3 limita esa intervención.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.3 Ley 43/2010', 'cuando existan sospechas fundadas de que contienen un objeto prohibido o que no se ajusten al contenido declarado', null, '2bc100866d1cfc8bff9c73e3e28c94f1e79884654255387b2c4b589bede6b4bf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2bc100866d1cfc8bff9c73e3e28c94f1e79884654255387b2c4b589bede6b4bf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Por simple curiosidad.', false), ('B', 'Cuando haya sospechas fundadas de objeto prohibido o de discordancia con el contenido declarado, si esa declaración es preceptiva.', true), ('C', 'Siempre y abriendo el contenido.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Se rigen por la Ley 43/2010:', 'El art. 1.3.a enumera esas fases.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.3.a Ley 43/2010', 'Los servicios de recogida, admisión, clasificación, transporte, distribución y entrega de envíos postales.', null, '5b8b9ec47b2c4318c7e82c7703059780af4adfbffe56e08af0513dd5a828527b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5b8b9ec47b2c4318c7e82c7703059780af4adfbffe56e08af0513dd5a828527b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los giros.', false), ('B', 'La recogida, admisión, clasificación, transporte, distribución y entrega de envíos postales.', true), ('C', 'Únicamente la filatelia.', false), ('D', 'El transporte de viajeros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La actuación del operador designado goza de presunción de veracidad en:', 'El art. 22.4 reconoce esa presunción.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.4 Ley 43/2010', 'en la distribución, entrega y recepción o rehúse o imposibilidad de entrega de notificaciones de órganos administrativos y judiciales', null, '7ba47ecf1bdaa3b582bc36a640fc49e6fef12772fcbc0c435cfc4c0ba8fc46cb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7ba47ecf1bdaa3b582bc36a640fc49e6fef12772fcbc0c435cfc4c0ba8fc46cb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier contrato privado.', false), ('B', 'La distribución, entrega y recepción o rehúse de notificaciones administrativas y judiciales.', true), ('C', 'La venta de embalajes.', false), ('D', 'Los giros de particulares sin más.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-08-tratamiento-transporte-premium-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Paq Premium, según Correos, incluye:', 'La ficha oficial lo indica.', 'correos_08_tratamiento_transporte', (select id from public.topics where slug = 'correos-08-tratamiento-transporte'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Seguimiento Paq Premium', 'incluye aviso de llegada vía APP de Correos, email y/o SMS a los destinatarios.', null, '97fe2fba25aa0d2942bcde30daf07a86facf4d8d41f1eaab1b714994038cd2ca', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '97fe2fba25aa0d2942bcde30daf07a86facf4d8d41f1eaab1b714994038cd2ca')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ningún aviso.', false), ('B', 'Aviso de llegada por app, email y/o SMS.', true), ('C', 'Solo un telegrama.', false), ('D', 'Aviso únicamente al remitente anónimo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-bases-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 9 del programa oficial es:', 'Así figura en el Anexo III.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 9', 'TEMA 9. Procesos operativos III: Distribución y Entrega', null, 'bc8c5d734d3af27e7e4446bfc3435edcb2bdb7c317055a467c6a1d37c6a3051c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bc8c5d734d3af27e7e4446bfc3435edcb2bdb7c317055a467c6a1d37c6a3051c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Admisión.', false), ('B', 'Procesos operativos III: Distribución y Entrega.', true), ('C', 'Solo igualdad.', false), ('D', 'Solo herramientas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para Reparto 1 motorizado, las bases exigían:', 'Es el requisito específico de ese puesto.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Reparto 1, permiso', 'Disponer de los permisos habilitantes para la conducción del vehículo a motor empleado para el desempeño del puesto adjudicado.', null, '5c8ea9608ce46701595e98e534dd68bdfcebfc671dbf311abbb66b15bd02d7b2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5c8ea9608ce46701595e98e534dd68bdfcebfc671dbf311abbb66b15bd02d7b2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ningún permiso.', false), ('B', 'Los permisos habilitantes para conducir el vehículo a motor del puesto.', true), ('C', 'Solo el permiso de armas.', false), ('D', 'Un título universitario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-citypaq-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Citypaq, los paquetes:', 'La página oficial destaca la recogida cuando convenga al usuario.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, recogida', 'Recógelos cuándo tú puedas: tus paquetes te esperarán hasta que puedas ir a recogerlos.', null, 'cf6521570f17bbc81f96c7b01a99f47dd45fa83cf13669b8a1164b901e5adbac', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'cf6521570f17bbc81f96c7b01a99f47dd45fa83cf13669b8a1164b901e5adbac')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se devuelven al minuto.', false), ('B', 'Esperan hasta que el destinatario pueda recogerlos, según las condiciones del servicio.', true), ('C', 'Solo se recogen con el remitente.', false), ('D', 'Pasan a un apartado automático sin aviso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-l43-v1 (11 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe entregar los envíos:', 'El art. 24 exige la dirección de la cubierta y procurar entregar si la dirección incompleta permite identificar al destinatario.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 párrafo 1', 'deberá realizar la entrega de los envíos en la dirección postal que figure en su cubierta.', null, 'b6cf33e7294bce166e988f52cc65e90e549e8ebed1bee1f5c9fc9bb7460816ba', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b6cf33e7294bce166e988f52cc65e90e549e8ebed1bee1f5c9fc9bb7460816ba')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En cualquier dirección aproximada.', false), ('B', 'En la dirección postal que figure en su cubierta.', true), ('C', 'Solo en oficina.', false), ('D', 'Únicamente al remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las entregas se practicarán, al menos:', 'El art. 24 fija esa frecuencia mínima.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 párrafo 2', 'Las entregas se practicarán, al menos, todos los días laborables, de lunes a viernes, salvo en el caso de concurrir circunstancias o condiciones geográficas especiales', null, '3feaa6db6999ed964ced662c9efca0a001b8c4b21aaadac08678189039323283', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3feaa6db6999ed964ced662c9efca0a001b8c4b21aaadac08678189039323283')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una vez al mes.', false), ('B', 'Todos los días laborables, de lunes a viernes, salvo circunstancias geográficas especiales.', true), ('C', 'Solo los sábados.', false), ('D', 'Cuando el destinatario llame.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los envíos a domicilio se depositan en casilleros que:', 'El art. 24 remite al reglamento sobre casilleros.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 casilleros', 'serán depositados en los casilleros instalados al efecto, que deberán reunir las condiciones previstas reglamentariamente.', null, '9431e3a4744c2248c9da7fa372ee8abb61c5981f62431cdbfcc2357ed289d966', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9431e3a4744c2248c9da7fa372ee8abb61c5981f62431cdbfcc2357ed289d966')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pueden no existir.', false), ('B', 'Deben reunir las condiciones previstas reglamentariamente.', true), ('C', 'Son opcionales en todo caso.', false), ('D', 'Sustituyen siempre la entrega en mano de certificados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Se entiende autorizado para recibir envíos en el domicilio:', 'El art. 24 regula esa autorización presunta.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 autorización', 'cualquier persona que se encuentre en el mismo, haga constar su identidad y se haga cargo de ellos, excepto que haya oposición expresa del destinatario por escrito', null, 'b4d3c464da6dffc204fcc85cafb886e3524194670a8c4cb5fbc03d63f2dce0c9', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b4d3c464da6dffc204fcc85cafb886e3524194670a8c4cb5fbc03d63f2dce0c9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier viandante.', false), ('B', 'Cualquier persona que se encuentre en él, haga constar su identidad y se haga cargo, salvo oposición escrita del destinatario.', true), ('C', 'Solo el portero.', false), ('D', 'Nadie más que el titular.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El destinatario puede rehusar el envío:', 'El art. 17 exige el rehúse antes de abrir.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 Ley 43/2010', 'podrá rehusarlos antes de abrirlos, de lo que el operador dejará constancia por escrito e informará al remitente', null, '1a90f8af86a2982df9b95b418ab121a6cdf0a263ab45a3ca5833455d87440ed8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1a90f8af86a2982df9b95b418ab121a6cdf0a263ab45a3ca5833455d87440ed8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Después de abrirlo siempre.', false), ('B', 'Antes de abrirlo, dejando constancia el operador e informando al remitente.', true), ('C', 'Solo por teléfono anónimo.', false), ('D', 'Nunca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La reexpedición de envíos:', 'El art. 17 exige el pago correspondiente.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 reexpedición', 'El destinatario podrá solicitar la reexpedición de sus envíos postales mediante el pago de la contraprestación económica que corresponda', null, '846bcb5783332d8600aee0adb35c04904d7a54498f492721d733f03e72b42338', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '846bcb5783332d8600aee0adb35c04904d7a54498f492721d733f03e72b42338')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es siempre gratuita.', false), ('B', 'Puede solicitarla el destinatario pagando la contraprestación que corresponda.', true), ('C', 'La decide el cartero.', false), ('D', 'Está prohibida.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los plazos de entrega del servicio postal universal los fija:', 'El art. 25 remite al Plan de Prestación.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 25 Ley 43/2010', 'El Plan de Prestación al que se refiere el artículo 22.3 fijará al operador u operadores designados para prestar el servicio postal universal los objetivos de plazos de entrega', null, '656d84c2252e1386b9d25da0f70d94b526eb2fe105f6e880b04a4c2cedbf2404', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '656d84c2252e1386b9d25da0f70d94b526eb2fe105f6e880b04a4c2cedbf2404')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cada cartero.', false), ('B', 'El Plan de Prestación, incluidos los efectos económicos del incumplimiento.', true), ('C', 'El destinatario.', false), ('D', 'Cada oficina a diario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El operador designado debe facilitar, a petición, resguardo de:', 'El art. 16 incluye la prueba de recepción.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 16 entrega', 'y asimismo de su recepción por el destinatario de su envío.', null, '35f0eaf4dd40d0312f0cc363d2a8c34bedf3fc28262c932fdfbb1e7e722c0655', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '35f0eaf4dd40d0312f0cc363d2a8c34bedf3fc28262c932fdfbb1e7e722c0655')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la venta del sello.', false), ('B', 'La recepción por el destinatario del envío certificado.', true), ('C', 'El contenido interno.', false), ('D', 'La ruta del vehículo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si la dirección es incompleta pero permite identificar al destinatario, el operador:', 'El art. 24 impone ese deber de procurar la entrega.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 24 dirección incompleta', 'procurará la entrega de aquellos envíos postales cuya dirección aun siendo incompleta permita la identificación del destinatario.', null, '1a46d068726b7289b1799dd576d4f51522c49547a8dc94971eaa6337c2eff6b0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1a46d068726b7289b1799dd576d4f51522c49547a8dc94971eaa6337c2eff6b0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Devuelve siempre el envío.', false), ('B', 'Procurará la entrega.', true), ('C', 'Destruye el envío.', false), ('D', 'Lo publica en web.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La entrega se hace:', 'El art. 3.12.f lo establece.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.12.f Ley 43/2010', 'La entrega en las direcciones indicadas en los envíos, con las salvedades que se establezcan reglamentariamente.', null, '96a9a82735b30696021e4e96408884947eb4c74b04310a23416121b3c3828902', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '96a9a82735b30696021e4e96408884947eb4c74b04310a23416121b3c3828902')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En cualquier punto del país.', false), ('B', 'En las direcciones indicadas en los envíos, con las salvedades reglamentarias.', true), ('C', 'Solo en la oficina de origen.', false), ('D', 'Únicamente al remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los derechos de reexpedición y rehúse:', 'El art. 17 exceptúa la imposibilidad material.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 17 imposibilidad', 'Los derechos de reexpedición y de rehúse contemplados en este artículo no serán atendidos en los supuestos de imposibilidad material.', null, '3c346f0aaf92f6022ed53fed3d5a19ba3363256dfb8892b2312146eee16eb72c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3c346f0aaf92f6022ed53fed3d5a19ba3363256dfb8892b2312146eee16eb72c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Se atienden siempre, incluso si es materialmente imposible.', false), ('B', 'No se atienden en supuestos de imposibilidad material.', true), ('C', 'Solo existen para paquetes de 30 kg.', false), ('D', 'Requieren autorización judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-09-distribucion-entrega-recibir-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El reenvío postal, según Correos, puede contratarse:', 'La web oficial indica 1, 2 o 6 meses.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío postal, plazo', 'puedes contratar este servicio durante 1, 2 ó 6 meses', null, '2fe288ea2fb88ef5e9deb0a105cffe43cb210dd2f2607b3a6186d0c1aa886d2c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2fe288ea2fb88ef5e9deb0a105cffe43cb210dd2f2607b3a6186d0c1aa886d2c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo un día.', false), ('B', 'Durante 1, 2 o 6 meses.', true), ('C', 'Únicamente un año.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El reenvío postal incluye notificaciones:', 'La web oficial pone esa salvedad.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío, notificaciones', 'incluye el reenvío de notificaciones, siempre y cuando el remitente no haya acordado lo contrario con Correos.', null, '9dd8f28a318bd140ce7e582def62b966768927d6f4229f2a30ad4059055f0a96', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9dd8f28a318bd140ce7e582def62b966768927d6f4229f2a30ad4059055f0a96')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca.', false), ('B', 'Siempre que el remitente no haya acordado lo contrario con Correos.', true), ('C', 'Solo judiciales penales.', false), ('D', 'Solo si el destinatario las abre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para recoger un envío en oficina, Correos pide:', 'Las FAQ oficiales detallan esos requisitos.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Recogida en oficina', 'Solo tendrás que acercarte con tu DNI a la oficina de Correos que te indiquemos y te entregaremos tu envío.', null, 'f687620bafb76f934160d018777c32baf13b268352d266954678fbd7d96a0181', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f687620bafb76f934160d018777c32baf13b268352d266954678fbd7d96a0181')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nada.', false), ('B', 'Acudir con el DNI; si recoge otra persona, autorización y fotocopia del DNI del destinatario.', true), ('C', 'Solo el número de teléfono.', false), ('D', 'La presencia del remitente.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si no se puede entregar a domicilio un envío con dos intentos, Correos indica un plazo de recogida de:', 'La FAQ oficial indica 15 días.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Plazo en oficina, 15 días', 'dispondrás de un plazo de 15 días', null, 'b75c90d4a0add04adbabc1e60e66e66d45e9d83013c34d702ded7d3d1b2b922b', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'b75c90d4a0add04adbabc1e60e66e66d45e9d83013c34d702ded7d3d1b2b922b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2 días.', false), ('B', '15 días.', true), ('C', '60 días.', false), ('D', 'Sin plazo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El buzón de vacaciones debe contratarse, según Correos:', 'La web oficial exige 72 horas.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Buzón de vacaciones, inicio', 'solo necesitamos que sea 72 horas después de la contratación.', null, 'd6dab8276309e193401cfe69395b463e905df4775b53d0eea2407625c34d6084', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd6dab8276309e193401cfe69395b463e905df4775b53d0eea2407625c34d6084')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El mismo día del inicio.', false), ('B', 'Al menos 72 horas después de la contratación para el comienzo del servicio.', true), ('C', 'Con un mes de antelación siempre.', false), ('D', 'Sin antelación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El SMS de aviso de llegada sustituye:', 'La FAQ oficial lo explica.', 'correos_09_distribucion_entrega', (select id from public.topics where slug = 'correos-09-distribucion-entrega'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Aviso SMS', 'Este SMS o email sustituye al Aviso de Llegada tradicional', null, '23c271363898117bf3db7c068e7e32444d3889d344f323a30aad25b2f5c54be0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '23c271363898117bf3db7c068e7e32444d3889d344f323a30aad25b2f5c54be0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al DNI.', false), ('B', 'Al aviso de llegada tradicional, cuando no fue posible la entrega.', true), ('C', 'A la aduana.', false), ('D', 'Al franqueo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-bases-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 10 del programa oficial es:', 'Así figura en el Anexo III.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 10', 'TEMA 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas', null, '64cb602299150444c7bdbeaae33c1a9239f0ecbd59991926427b01a00f36663a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '64cb602299150444c7bdbeaae33c1a9239f0ecbd59991926427b01a00f36663a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo admisión.', false), ('B', 'El cliente: atención al cliente y calidad. Protocolos de ventas.', true), ('C', 'Únicamente transporte.', false), ('D', 'Solo igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la última convocatoria, para superar la prueba de Atención al Cliente hacían falta:', 'Las bases fijan 60 aciertos para Atención al Cliente.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Atención al cliente, mínimo', 'Para superar la prueba de Atención al Cliente/a será necesario haber contestado correctamente 60 o más preguntas', null, '9529e0f9fccc73e03b0a67560fe6ffc2b35924a5df8919bd19285c4635024eb4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9529e0f9fccc73e03b0a67560fe6ffc2b35924a5df8919bd19285c4635024eb4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '40 aciertos.', false), ('B', '60 o más preguntas correctas.', true), ('C', '100 aciertos.', false), ('D', 'Sin mínimo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para superar la prueba de Reparto/Agente hacían falta:', 'Las bases fijan 55 aciertos.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Reparto, mínimo', 'Para superar la prueba de Reparto/Agente de Clasificación será necesario haber contestado correctamente 55 o más preguntas', null, '7ee46f4f8b27684c6537ed82c9149c4955a18cf9bca246f369938dc233870273', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7ee46f4f8b27684c6537ed82c9149c4955a18cf9bca246f369938dc233870273')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '50 aciertos.', false), ('B', '55 o más preguntas correctas.', true), ('C', '70 aciertos.', false), ('D', 'Sin mínimo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En la última convocatoria, cada acierto valía:', 'Los anexos I.1 y I.2 fijan 0,60 puntos por acierto, hasta 60 en la prueba.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Puntuación por acierto', 'Cada pregunta acertada se valorará con 0,60 puntos', null, '9694506d5dba90dbca3d4587a8ab53f14e42a81f3fde3cf78c44fb964e130948', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9694506d5dba90dbca3d4587a8ab53f14e42a81f3fde3cf78c44fb964e130948')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '1 punto.', false), ('B', '0,60 puntos.', true), ('C', '0,25 puntos.', false), ('D', '2 puntos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La fase de prueba tenía un máximo de:', 'El proceso suma hasta 100: 60 de prueba y 40 de méritos.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Fase de prueba, máximo', 'un máximo de 60 puntos para la fase de prueba y un máximo de 40 puntos para la fase de méritos.', null, 'e0b5b762f750dd9c5c56aec902805762f8f895233df082ce80c23137bc7ac859', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e0b5b762f750dd9c5c56aec902805762f8f895233df082ce80c23137bc7ac859')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '40 puntos.', false), ('B', '60 puntos.', true), ('C', '100 puntos.', false), ('D', '10 puntos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La última convocatoria establecía:', 'Las bases distinguen ambas pruebas.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Dos pruebas', 'La convocatoria establece dos pruebas diferenciadas según el puesto de trabajo seleccionado', null, 'd7fe7282cc8f872c62d301d8aaf440e342e28a6c735b9efdf23f3383ce104665', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd7fe7282cc8f872c62d301d8aaf440e342e28a6c735b9efdf23f3383ce104665')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una sola prueba para todos los puestos.', false), ('B', 'Dos pruebas: Reparto/Agente y Atención al Cliente.', true), ('C', 'Solo una entrevista.', false), ('D', 'Solo méritos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-l43-v1 (13 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información al usuario debe ser:', 'El art. 9.1 exige esas tres notas.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.1 Ley 43/2010', 'de manera completa, veraz y puntual', null, 'ec4735a6f2ac129b66e98c256f07f38ff1d1113c378535e80b102a57653ffbc7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ec4735a6f2ac129b66e98c256f07f38ff1d1113c378535e80b102a57653ffbc7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Parcial y tardía.', false), ('B', 'Completa, veraz y puntual.', true), ('C', 'Solo verbal y sin precio.', false), ('D', 'Reservada al regulador.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores deben atender quejas y reclamaciones por:', 'El art. 10.1 enumera esos supuestos.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.1 Ley 43/2010', 'en los casos de pérdida, robo, destrucción, deterioro o incumplimiento de las normas de calidad del servicio', null, 'fa24b3a1ad473047e2e89cf1ed21fe5e5b42a423b947998d6f1641f172d844a7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fa24b3a1ad473047e2e89cf1ed21fe5e5b42a423b947998d6f1641f172d844a7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el precio de los sellos.', false), ('B', 'Pérdida, robo, destrucción, deterioro o incumplimiento de calidad, entre otros.', true), ('C', 'Únicamente el color del buzón.', false), ('D', 'Cuestiones ajenas al servicio.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los procedimientos de reclamación deben ser:', 'El art. 10.2 fija esos rasgos.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 Ley 43/2010', 'procedimientos sencillos, gratuitos y no discriminatorios, basados en los principios de proporcionalidad y celeridad.', null, '31ef87113d2e26354ef12298ea62b96e02715ce6baaaf5e27db5b195f5efbe67', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '31ef87113d2e26354ef12298ea62b96e02715ce6baaaf5e27db5b195f5efbe67')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Costosos y discriminatorios.', false), ('B', 'Sencillos, gratuitos y no discriminatorios.', true), ('C', 'Solo judiciales.', false), ('D', 'Secretos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las controversias con operadores pueden someterse a:', 'El art. 10.3 remite a las Juntas Arbitrales de Consumo.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.3 Ley 43/2010', 'al conocimiento de las Juntas Arbitrales de Consumo', null, 'd15ef38916b4e55d973a21b926796f205744602ee640066caaa4b457e463eef1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd15ef38916b4e55d973a21b926796f205744602ee640066caaa4b457e463eef1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo la vía penal.', false), ('B', 'Las Juntas Arbitrales de Consumo.', true), ('C', 'Únicamente el Parlamento.', false), ('D', 'Ningún órgano.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En el servicio postal universal, si no se ha acudido a consumo, conoce la controversia:', 'El art. 10.4 atribuye esa competencia.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 Ley 43/2010', 'La Comisión Nacional del Sector Postal conocerá de las controversias entre los usuarios y los operadores de los servicios postales en el ámbito del servicio postal universal', null, '6de1b75f976901ff12fbbc6ec954289dddb631008852770a66d56b5e2b2e4ca8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6de1b75f976901ff12fbbc6ec954289dddb631008852770a66d56b5e2b2e4ca8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El ayuntamiento.', false), ('B', 'La Comisión Nacional del Sector Postal.', true), ('C', 'El cartero.', false), ('D', 'La UPU.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El incumplimiento de los deberes de información y reclamación puede denunciarse ante:', 'El art. 11 prevé esa denuncia.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 11 Ley 43/2010', 'podrá ser denunciado por los usuarios interesados ante la Comisión Nacional del Sector Postal', null, '9936f33b45c936e1cd24ddba850788d1185792bfea2f77aa92678852793ca26c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9936f33b45c936e1cd24ddba850788d1185792bfea2f77aa92678852793ca26c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier comercio.', false), ('B', 'La Comisión Nacional del Sector Postal.', true), ('C', 'Solo el sindicato.', false), ('D', 'El destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La indemnización por certificado es:', 'El art. 12.1 distingue certificado y valor declarado.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 12.1 Ley 43/2010', 'mediante el pago de una cantidad predeterminada por el operador postal, en el primer caso', null, 'ce36fcbd3f4ebe7ec2396c43e666d29cd33b8fdd24ae57908421579aee5ed182', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ce36fcbd3f4ebe7ec2396c43e666d29cd33b8fdd24ae57908421579aee5ed182')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Siempre el valor sentimental.', false), ('B', 'Una cantidad predeterminada por el operador, salvo fuerza mayor.', true), ('C', 'Cero en todo caso.', false), ('D', 'El doble del franqueo siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La equidad, según la ley, es:', 'El art. 22.1.a define la equidad.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.a Ley 43/2010', 'Equidad: ofrecer a los usuarios que estén en condiciones similares el mismo tratamiento y prestaciones idénticas.', null, '455c90f42ec6db334cfa3e5cad6886f3b79b3309786baa7ca3a142e1a7123c78', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '455c90f42ec6db334cfa3e5cad6886f3b79b3309786baa7ca3a142e1a7123c78')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Tratar distinto a usuarios en condiciones similares.', false), ('B', 'Ofrecer a usuarios en condiciones similares el mismo tratamiento y prestaciones idénticas.', true), ('C', 'Priorizar a grandes clientes siempre.', false), ('D', 'Cobrar más en zona rural.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La no discriminación exige prestar el servicio:', 'El art. 22.1.b prohíbe diferenciaciones por motivos políticos, religiosos, etc.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 22.1.b Ley 43/2010', 'prestar el servicio sin diferenciación de ningún tipo entre los usuarios que se encuentren en condiciones análogas', null, 'bb2633e2f509c2155b6bfe8a5a69c110fb782ce4c6ee354fd5fd279dda53ca51', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bb2633e2f509c2155b6bfe8a5a69c110fb782ce4c6ee354fd5fd279dda53ca51')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Según ideología del usuario.', false), ('B', 'Sin diferenciación entre usuarios en condiciones análogas.', true), ('C', 'Solo a nacionales.', false), ('D', 'Solo en días pares.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En las oficinas debe exhibirse:', 'El art. 10.2 exige esa exhibición visible.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.2 exhibición', 'serán exhibidas, de forma visible y detallada, las informaciones que permitan conocer los trámites a seguir para ejercer el derecho a reclamar', null, 'f93dbdf45f50b2c221811ff4be4605f1beb3c9d2343a3324adb25067a1538fec', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f93dbdf45f50b2c221811ff4be4605f1beb3c9d2343a3324adb25067a1538fec')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La lista de empleados.', false), ('B', 'La información para conocer los trámites de reclamación.', true), ('C', 'El contenido de los envíos.', false), ('D', 'Los datos de otros clientes.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La información de servicios se publica en todo caso:', 'El art. 9.2 lo exige.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 9.2 Ley 43/2010', 'La información a la que se refiere este artículo se publicará en todo caso en el sitio web de la Comisión Nacional del Sector Postal.', null, '07c87da38ac2460bb88c466ddb57c24c9376041f313789129dba3a7d836ad3e0', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '07c87da38ac2460bb88c466ddb57c24c9376041f313789129dba3a7d836ad3e0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo en un tablón interno.', false), ('B', 'En el sitio web de la Comisión Nacional del Sector Postal.', true), ('C', 'Únicamente en prensa.', false), ('D', 'Nunca en internet.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio postal universal debe responder a principios de:', 'El art. 8 enumera esos principios.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 8 cohesión', 'deberán responder a los principios de cohesión social y territorial, no discriminación', null, '86f83d3798081532186979f0d6fba9e586d8b11062d9c1c494a3c2806be104c1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '86f83d3798081532186979f0d6fba9e586d8b11062d9c1c494a3c2806be104c1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo rentabilidad.', false), ('B', 'Cohesión social y territorial y no discriminación.', true), ('C', 'Exclusividad urbana.', false), ('D', 'Gratuidad total.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Comisión Nacional del Sector Postal debe resolver la reclamación del servicio universal en un máximo de:', 'El art. 10.4 fija tres meses.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 10.4 plazo', 'deberá resolverse en el plazo máximo de tres meses desde su presentación.', null, 'f666e4f3458becb9f677a57330926d9598d9144f6aec8e964a1f1795f58b1b28', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f666e4f3458becb9f677a57330926d9598d9144f6aec8e964a1f1795f58b1b28')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un mes.', false), ('B', 'Tres meses desde su presentación.', true), ('C', 'Un año.', false), ('D', 'Una semana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-10-cliente-calidad-recibir-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si hay una incidencia de entrega, Correos indica:', 'La página de recibir remite a Atención al Cliente.', 'correos_10_cliente_calidad', (select id from public.topics where slug = 'correos-10-cliente-calidad'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Atención al cliente, incidencias', '¿Necesitas ponerte en contacto con el servicio de Atención al Cliente? Te ayudamos a resolver las incidencias con tu envío.', null, '42d8c34010e42d4d867bda0cb85d9e09e6fb7767f1c6121fb107b7c5414f7e97', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '42d8c34010e42d4d867bda0cb85d9e09e6fb7767f1c6121fb107b7c5414f7e97')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que no hay canal.', false), ('B', 'Contactar con Atención al Cliente para resolverla.', true), ('C', 'Abrir el envío en la calle.', false), ('D', 'Esperar un año.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-bases-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 11 del programa oficial es:', 'Así figura en el Anexo III.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 11', 'TEMA 11. Internacionalización y Aduanas.', null, '6352145ad62501bb6a51da17d92300ac1b21f57e79bd5cee734bf874918c73ef', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6352145ad62501bb6a51da17d92300ac1b21f57e79bd5cee734bf874918c73ef')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo igualdad.', false), ('B', 'Internacionalización y Aduanas.', true), ('C', 'Únicamente admisión nacional.', false), ('D', 'Solo filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Entre los cursos valorables de la última convocatoria figuraba:', 'Los anexos de méritos incluyen ese curso, 0,75 puntos.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Mérito, gestión aduanera', 'Gestión aduanera para personal operativo 2022: 0,75 puntos', null, '15aca1d20dc7c1f65af3f068fda30ebe74abcefd75282db955e85b5fa08358f8', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '15aca1d20dc7c1f65af3f068fda30ebe74abcefd75282db955e85b5fa08358f8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un curso de cocina.', false), ('B', 'Gestión aduanera para personal operativo 2022.', true), ('C', 'Solo un máster.', false), ('D', 'Ningún curso.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-citypaq-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Citypaq', 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las taquillas Citypaq de Canarias, según Correos,', 'La página de Citypaq pone esa limitación.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Canarias y aduana', 'las taquillas de Citypaq de Canarias no admiten envíos cuyo contenido de mercancías esté sujeta a tratamientos o pago de importes aduaneros', null, '4c52db71450c18ac6f2de70511590fa4090beeb0b3b9780c61b4e1bda9b48784', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4c52db71450c18ac6f2de70511590fa4090beeb0b3b9780c61b4e1bda9b48784')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Admiten cualquier mercancía sujeta a aduana.', false), ('B', 'No admiten envíos cuyo contenido esté sujeto a tratamientos o pago de importes aduaneros.', true), ('C', 'No existen.', false), ('D', 'Solo admiten cartas sin dirección.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Desde Citypaq se puede enviar, según Correos,', 'La página oficial delimita esos destinos.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq'), 'Citypaq, destinos nacionales', 'Puedes enviar a cualquier punto de la península, Baleares y Canarias', null, '4a9011293c9d452607ff2e56a8a40a3d0ac57d14d4bdfaa0c95caddb79f476eb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4a9011293c9d452607ff2e56a8a40a3d0ac57d14d4bdfaa0c95caddb79f476eb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo a la misma ciudad.', false), ('B', 'A la península, Baleares y Canarias, con las limitaciones aduaneras indicadas.', true), ('C', 'Solo al extranjero.', false), ('D', 'Únicamente a Ceuta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-enviar-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las zonas internacionales de Correos:', 'La web oficial lo explica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Zonas internacionales', 'Las zonas internacionales agrupan por sectores los diferentes países a los que puedes realizar envíos con Correos.', null, 'e789fed3499dcaa239c96cb307c3c3de38b034289e5a6054ff612ab1d8edbddf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e789fed3499dcaa239c96cb307c3c3de38b034289e5a6054ff612ab1d8edbddf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Son provincias españolas.', false), ('B', 'Agrupan por sectores los países de destino.', true), ('C', 'Solo incluyen Andorra.', false), ('D', 'No existen.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sobre cartas y documentos internacionales, Correos indica que:', 'La web de enviar tiene ese apartado.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Cartas internacionales', 'Tus documentos llegarán donde nos digas. Envía cualquier tipo de documento o sobre.', null, '6dcb271bfb2ea8205446a316e489dff5ca15fb97fe979f481905598b4668136d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6dcb271bfb2ea8205446a316e489dff5ca15fb97fe979f481905598b4668136d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No se pueden enviar.', false), ('B', 'Los documentos llegan al destino indicado, con opciones según necesidad.', true), ('C', 'Solo se envían paquetes de 30 kg.', false), ('D', 'No hay envíos fuera de España.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para exportar mercancías, Correos ofrece información de:', 'La web de enviar tiene ese apartado.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'Exportación empresas', 'Gestión aduanera y regulación', null, 'a3befa7cf90567f835aad60f79ccf0e7f7632d7ebc100a2e0f6401c836327deb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a3befa7cf90567f835aad60f79ccf0e7f7632d7ebc100a2e0f6401c836327deb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el color de la caja.', false), ('B', 'Gestión aduanera y regulación.', true), ('C', 'Únicamente el convenio colectivo.', false), ('D', 'Solo filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-l43-v1 (9 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Hay correo transfronterizo cuando el origen o el destino está:', 'Así lo define el art. 3.6.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.6 Ley 43/2010', 'correo con origen o destino en otro Estado miembro de la Unión Europea o un país tercero.', null, '71a9bb5472baaee8da9a63b8a98005989aa7c5fc1a99ab4011f7629c202c7f0c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '71a9bb5472baaee8da9a63b8a98005989aa7c5fc1a99ab4011f7629c202c7f0c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En otra provincia.', false), ('B', 'En otro Estado de la UE o en un país tercero.', true), ('C', 'En el mismo municipio.', false), ('D', 'En un apartado nacional.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El servicio postal universal incluye envíos:', 'El art. 21.1 menciona nacionales y transfronterizos.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.1 Ley 43/2010', 'envíos postales nacionales y transfronterizos en régimen ordinario', null, '761318b5863abe8f336bf3b8df7091ad3fb01196be2dc37376c4786ef771c686', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '761318b5863abe8f336bf3b8df7091ad3fb01196be2dc37376c4786ef771c686')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo nacionales.', false), ('B', 'Nacionales y transfronterizos en régimen ordinario, dentro de los límites legales.', true), ('C', 'Solo locales.', false), ('D', 'Solo urgentes privados.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las facultades de inspección aduanera:', 'El art. 6.4 salva la inspección aduanera.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.4 Ley 43/2010', 'de control reconocidas legalmente a determinados funcionarios en el marco del ejercicio de sus funciones de inspección, como las sanitarias, aduaneras', null, '406372eb6a047a48f555a13b0ff291a08eb73cf89efe3db26ad19a960713a961', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '406372eb6a047a48f555a13b0ff291a08eb73cf89efe3db26ad19a960713a961')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Quedan anuladas por el secreto postal.', false), ('B', 'Pueden ejercerse para detectar productos prohibidos, sin perjuicio del secreto postal.', true), ('C', 'Solo las tiene el remitente.', false), ('D', 'No existen.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Para servicios transfronterizos intracomunitarios, tienen valor equivalente:', 'El art. 25 remite a las normas UE.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 25 párrafo 3', 'aquellos que figuren en las normas aprobadas en el ámbito de la Unión Europea para los servicios transfronterizos intracomunitarios.', null, '8e6885d57e96d58a257d7cc17471eb9c7a590ce65b1c4fbcdd988364c320a0a4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8e6885d57e96d58a257d7cc17471eb9c7a590ce65b1c4fbcdd988364c320a0a4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Los plazos que fije cada usuario.', false), ('B', 'Los parámetros de las normas aprobadas en el ámbito de la Unión Europea.', true), ('C', 'Solo los de cada oficina.', false), ('D', 'Ninguno.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La ley atiende las necesidades de comunicación postal:', 'El art. 1.1 incluye el extranjero.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 1.1 Ley 43/2010', 'de satisfacer las necesidades de comunicación postal dentro de España y de España con el extranjero', null, '50a8023bf6dbb92ce579605c89d0a21fdbd78c165c67a90bfafacff7890c088f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '50a8023bf6dbb92ce579605c89d0a21fdbd78c165c67a90bfafacff7890c088f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo dentro de un municipio.', false), ('B', 'Dentro de España y de España con el extranjero.', true), ('C', 'Solo con la UE.', false), ('D', 'Solo nacionales ordinarias.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'También están exentos de precio, en el operador designado:', 'El art. 34.3.b remite a la UPU.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 34.3.b Ley 43/2010', 'Los envíos a los que la Unión Postal Universal confiera tal derecho, con el alcance establecido en los instrumentos internacionales que hayan sido ratificados por España.', null, '9e2e9b694ed64b3154ae6e4544d62fd5e6598bb58e57981635e12d120ebfc16c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9e2e9b694ed64b3154ae6e4544d62fd5e6598bb58e57981635e12d120ebfc16c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todos los paquetes comerciales.', false), ('B', 'Los envíos a los que la UPU confiera ese derecho, según los instrumentos ratificados por España.', true), ('C', 'Las cartas urgentes.', false), ('D', 'Los giros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las dimensiones de los envíos se toman de:', 'El art. 3.2 remite a la UPU.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.2 UPU', 'las disposiciones pertinentes adoptadas por la Unión Postal Universal.', null, '842e71a73f2179b667b782ed8fe2c47b3287bf79fd8f6a5c06b95d35cf38e200', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '842e71a73f2179b667b782ed8fe2c47b3287bf79fd8f6a5c06b95d35cf38e200')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cada usuario.', false), ('B', 'La Unión Postal Universal.', true), ('C', 'Cada comunidad autónoma.', false), ('D', 'El destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los envíos transfronterizos de libros y publicaciones:', 'El art. 21.2 los incluye.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 21.2 Ley 43/2010', 'Los envíos nacionales y transfronterizos de publicidad directa, de libros, de catálogos, de publicaciones periódicas', null, '26bf69eaa6df6b3d578afa5dec6f7826aeccf7426b60545fb27f71214be3774a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '26bf69eaa6df6b3d578afa5dec6f7826aeccf7426b60545fb27f71214be3774a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Están prohibidos.', false), ('B', 'Pueden admitirse en el servicio postal universal en las modalidades legales.', true), ('C', 'Solo circulan como telegrama.', false), ('D', 'Requieren siempre valor declarado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Un paquete de 15 kg con destino a otro país de la UE:', '20 kg es el límite de paquetes del art. 21.1.b, también transfronterizos.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 3.6 y 21', 'Paquetes postales, con o sin valor comercial, de hasta veinte kilogramos de peso.', null, 'e4a9ec5af33d3b80384c3799730f36b3cb49e77831252b8201e47a6992916526', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e4a9ec5af33d3b80384c3799730f36b3cb49e77831252b8201e47a6992916526')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca es envío postal.', false), ('B', 'Puede estar en el ámbito del servicio postal universal, al no superar 20 kg.', true), ('C', 'Solo puede ir como carta de 2 kg.', false), ('D', 'Queda fuera de la Ley 43/2010.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-premium-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Paq Premium', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Además de España, Paq Premium cubre:', 'La ficha oficial lo limita así.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium'), 'Paq Premium, destinos extra', 'para envíos nacionales, Andorra y Portugal peninsular.', null, '859ea770a160745b2f3a53abb2042cc2d7d3db6caa62d6394a5eff5e91c46d25', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '859ea770a160745b2f3a53abb2042cc2d7d3db6caa62d6394a5eff5e91c46d25')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todo el mundo.', false), ('B', 'Andorra y Portugal peninsular.', true), ('C', 'Solo Ceuta.', false), ('D', 'Solo América.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-11-internacional-aduanas-recibir-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Recibir y gestionar la entrega', 'https://www.correos.es/es/es/particulares/recibir', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según Correos, las compras fuera de la Unión Europea:', 'La página de recibir lo advierte.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'IVA comercio electrónico', 'tus compras fuera de la Unión Europea estarán sujetas al pago del IVA de importación', null, '9c08831f7374c13af67468d54b92650f65609f79591c90b05477d95c6b671cf5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9c08831f7374c13af67468d54b92650f65609f79591c90b05477d95c6b671cf5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca pagan impuestos.', false), ('B', 'Están sujetas al pago del IVA de importación.', true), ('C', 'Solo pagan un sello.', false), ('D', 'Están exentas siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las mercancías internacionales, incluso compradas por internet,', 'La página oficial de recibir lo explica.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Tramitación aduanera', 'todas las mercancías, incluso las compradas por internet, pueden estar sujetas a restricciones y al pago de importes aduaneros y de gestión', null, '1dd8ec940d9c9572cd8e4e724ed83a906b668d4126bf73175a66b3821cb87d1d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1dd8ec940d9c9572cd8e4e724ed83a906b668d4126bf73175a66b3821cb87d1d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Nunca pasan aduana.', false), ('B', 'Pueden estar sujetas a restricciones y al pago de importes aduaneros y de gestión.', true), ('C', 'Solo pagan el franqueo nacional.', false), ('D', 'Se entregan sin control siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La nueva dirección de un reenvío postal:', 'La web oficial lo permite.', 'correos_11_internacional_aduanas', (select id from public.topics where slug = 'correos-11-internacional-aduanas'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/recibir'), 'Reenvío internacional', 'Flexible: la nueva dirección puede ser nacional e internacional.', null, 'eb6a60f097cf0443e5a4fae793fc09297de48750c8fbf69c1640e88a7d1a162e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'eb6a60f097cf0443e5a4fae793fc09297de48750c8fbf69c1640e88a7d1a162e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo puede ser nacional.', false), ('B', 'Puede ser nacional e internacional.', true), ('C', 'Solo puede ser un apartado.', false), ('D', 'Debe ser la misma siempre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-bases-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Primer desarrollo de las bases de ingreso de personal laboral fijo, Grupo IV (Correos, 14/10/2022)', 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', '2022-10-14') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tema 12 del programa oficial incluye:', 'Así figura en el Anexo III.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Anexo III, tema 12', 'TEMA 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad.', null, '6d809d32de5e39be8f8f4abfcda83289744e0e92f818bec85457cc98890b8efb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6d809d32de5e39be8f8f4abfcda83289744e0e92f818bec85457cc98890b8efb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo paquetería.', false), ('B', 'Protección de datos, blanqueo, ética y transparencia, seguridad de la información y ciberseguridad.', true), ('C', 'Únicamente reparto.', false), ('D', 'Solo igualdad.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Las bases de 2022 citan, al publicar la convocatoria,', 'El apartado de publicación menciona la normativa de protección de datos.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf'), 'Protección de datos, publicación', 'atendiendo a la naturaleza de la convocatoria y a la normativa de Protección de Datos.', null, 'af6295b4869f66ce89daa51f5e61a5643450ebfc29a5992d04d2c9cee6b39acb', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'af6295b4869f66ce89daa51f5e61a5643450ebfc29a5992d04d2c9cee6b39acb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que no hay datos personales.', false), ('B', 'La normativa de protección de datos.', true), ('C', 'Solo el convenio colectivo.', false), ('D', 'La Ley de Aguas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-l43-v1 (4 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los operadores postales no pueden facilitar datos sobre:', 'El art. 7.1 protege esos datos del envío.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 7.1 Ley 43/2010', 'los operadores que presten servicios postales no podrían facilitar ningún dato relativo a la existencia del envío postal', null, 'bf496f0001a035d09a177e0fca476152000020c326bc5e1e7f79e90b5ad4dd1c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'bf496f0001a035d09a177e0fca476152000020c326bc5e1e7f79e90b5ad4dd1c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sus tarifas públicas.', false), ('B', 'La existencia del envío, su clase, identidad y direcciones de remitente y destinatario.', true), ('C', 'El horario de oficinas.', false), ('D', 'Los productos a la venta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El secreto de las comunicaciones postales se conecta con:', 'El art. 5 cita esos preceptos constitucionales.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 5 Ley 43/2010', 'de conformidad con lo dispuesto en los artículos 18.3 y 55.2 de la Constitución Española', null, '88748c0ec686f505277f1cf47b2ca525fbe6a214341b9f15ea13fad19fbbb439', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '88748c0ec686f505277f1cf47b2ca525fbe6a214341b9f15ea13fad19fbbb439')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el Código de Comercio.', false), ('B', 'Los artículos 18.3 y 55.2 de la Constitución.', true), ('C', 'Únicamente el convenio colectivo.', false), ('D', 'La Ley de Marcas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La protección de datos postales incluye:', 'El art. 7.2 lo resume.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 7.2 Ley 43/2010', 'el deber de secreto de los de carácter personal, la confidencialidad de la información transmitida o almacenada y la protección de la intimidad.', null, '8efc6281cdcd65000571e50497f205ca75fdec5b92ebc8b5bdc362b0d7817dbf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8efc6281cdcd65000571e50497f205ca75fdec5b92ebc8b5bdc362b0d7817dbf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Publicar las direcciones.', false), ('B', 'Secreto, confidencialidad e intimidad.', true), ('C', 'Abrir los envíos.', false), ('D', 'Ceder datos a terceros sin base.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Abrir un envío postal, como regla, requiere:', 'El art. 6.2 exige resolución judicial, con las salvedades de inspección legal.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'Art. 6.2 Ley 43/2010', 'abiertos por resolución motivada de la autoridad judicial conforme a la ley.', null, '77f8469818b4525e525475a7af28584a55f87a03375cdb492ed92c195b6353af', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '77f8469818b4525e525475a7af28584a55f87a03375cdb492ed92c195b6353af')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La decisión del operador.', false), ('B', 'Resolución motivada de la autoridad judicial.', true), ('C', 'El permiso del cartero.', false), ('D', 'Una llamada del destinatario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-lbc-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 10/2010, de prevención del blanqueo de capitales y de la financiación del terrorismo (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Ley 10/2010 protege:', 'El art. 1.1 fija ese objeto.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 1.1 Ley 10/2010', 'la protección de la integridad del sistema financiero y de otros sectores de actividad económica mediante el establecimiento de obligaciones de prevención del blanqueo de capitales y de la financiación del terrorismo.', null, '6a9c4ef6b294a9493528ff8803245158fa0de082c38cb9dae9b43026dec156cc', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '6a9c4ef6b294a9493528ff8803245158fa0de082c38cb9dae9b43026dec156cc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el secreto postal.', false), ('B', 'La integridad del sistema financiero y de otros sectores, previniendo el blanqueo y la financiación del terrorismo.', true), ('C', 'Únicamente el IRPF.', false), ('D', 'Solo la filatelia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Los servicios postales son sujetos obligados:', 'El art. 2.1.j limita esa sujeción al giro o transferencia.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 2.1.j Ley 10/2010', 'Los servicios postales respecto de las actividades de giro o transferencia.', null, '11b0a04e45e69d75af586e14c08c5575cebc6541d6a65cf2b61619019acae0e1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '11b0a04e45e69d75af586e14c08c5575cebc6541d6a65cf2b61619019acae0e1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En toda su actividad, sin matices.', false), ('B', 'Respecto de las actividades de giro o transferencia.', true), ('C', 'Nunca.', false), ('D', 'Solo si venden sellos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Es blanqueo, entre otras conductas:', 'El art. 1.2.a describe esa conducta.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 1.2.a Ley 10/2010', 'La conversión o la transferencia de bienes, a sabiendas de que dichos bienes proceden de una actividad delictiva', null, '1c6e43d03cd7e3635fd86241ef3667c62297891b7798f321881c6a67436a90a4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '1c6e43d03cd7e3635fd86241ef3667c62297891b7798f321881c6a67436a90a4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ingresar el sueldo en cuenta.', false), ('B', 'Convertir o transferir bienes sabiendo que proceden de una actividad delictiva, para ocultar su origen ilícito.', true), ('C', 'Pagar un envío certificado.', false), ('D', 'Comprar un sello.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Hay blanqueo aunque las actividades delictivas de origen:', 'La ley lo dice expresamente.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 1.2 párrafo final', 'Se considerará que hay blanqueo de capitales aun cuando las actividades que hayan generado los bienes se hubieran desarrollado en el territorio de otro Estado.', null, 'c60a0476106344f2f141eb25ae0d07a0b22c635e908ab7ed56f57fd6f777980d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c60a0476106344f2f141eb25ae0d07a0b22c635e908ab7ed56f57fd6f777980d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sean posteriores al blanqueo.', false), ('B', 'Se hubieran desarrollado en otro Estado.', true), ('C', 'No existan.', false), ('D', 'Sean infracciones administrativas leves sin delito.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Por bienes procedentes de actividad delictiva se entiende:', 'La definición legal es amplia.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737'), 'Art. 1.2 bienes', 'todo tipo de activos cuya adquisición o posesión tenga su origen en un delito, tanto materiales como inmateriales, muebles o inmuebles, tangibles o intangibles', null, '4294436d6e764069866a0c1d000c4e877d003e50ba8826b27c41e41503de2109', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '4294436d6e764069866a0c1d000c4e877d003e50ba8826b27c41e41503de2109')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo el dinero en efectivo.', false), ('B', 'Todo tipo de activos de origen delictivo, materiales o inmateriales, incluidos documentos que acrediten su propiedad.', true), ('C', 'Únicamente inmuebles.', false), ('D', 'Solo criptomonedas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-lopdgdd-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley Orgánica 3/2018, de Protección de Datos Personales y garantía de los derechos digitales (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el artículo 5.1 de la LOPDGDD, están sujetos al deber de confidencialidad:', 'El art. 5.1 remite al art. 5.1.f RGPD.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 5.1 LOPDGDD', 'Los responsables y encargados del tratamiento de datos así como todas las personas que intervengan en cualquier fase de este estarán sujetas al deber de confidencialidad', null, 'c1c5ccd1159cc2f656c50b79d07251cf11ba8d703a2402d8ed9d742d242e10a4', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c1c5ccd1159cc2f656c50b79d07251cf11ba8d703a2402d8ed9d742d242e10a4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los jueces.', false), ('B', 'Responsables, encargados y todas las personas que intervengan en cualquier fase del tratamiento.', true), ('C', 'Únicamente los clientes.', false), ('D', 'Nadie en el ámbito laboral.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El deber de confidencialidad:', 'El art. 5.3 prolonga el deber.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 5.3 LOPDGDD', 'Las obligaciones establecidas en los apartados anteriores se mantendrán aun cuando hubiese finalizado la relación del obligado con el responsable o encargado del tratamiento.', null, '808aa6e7fe07b404f125c6f3bfdde365c857a41f4e8e3f1e2642a8dace2a07e2', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '808aa6e7fe07b404f125c6f3bfdde365c857a41f4e8e3f1e2642a8dace2a07e2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Termina al acabar el contrato.', false), ('B', 'Se mantiene aun cuando hubiese finalizado la relación con el responsable o encargado.', true), ('C', 'Solo dura un mes.', false), ('D', 'No existe si hay consentimiento.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El consentimiento del afectado es:', 'El art. 6.1 reproduce la definición del RGPD.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 6.1 LOPDGDD', 'toda manifestación de voluntad libre, específica, informada e inequívoca por la que este acepta, ya sea mediante una declaración o una clara acción afirmativa, el tratamiento de datos personales que le conciernen.', null, '78fa37d38075811ee37bfb1ef946fde17b7addf483b1a4dd5a932cec0a20ad76', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '78fa37d38075811ee37bfb1ef946fde17b7addf483b1a4dd5a932cec0a20ad76')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cualquier silencio.', false), ('B', 'Una manifestación de voluntad libre, específica, informada e inequívoca.', true), ('C', 'La mera navegación.', false), ('D', 'Un contrato de adhesión sin información.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El tratamiento basado en el consentimiento de un menor exige, como regla, que sea mayor de:', 'El art. 7.1 fija 14 años, con excepciones legales.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 7.1 LOPDGDD', 'únicamente podrá fundarse en su consentimiento cuando sea mayor de catorce años.', null, '5e051e2b2a788a61110832e124a68521cd1212614dbbb1f42563f5a8c40311ac', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5e051e2b2a788a61110832e124a68521cd1212614dbbb1f42563f5a8c40311ac')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '12 años.', false), ('B', '14 años.', true), ('C', '16 años.', false), ('D', '18 años.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'No puede supeditarse la ejecución del contrato a que el afectado consienta:', 'El art. 6.3 prohíbe ese consentimiento condicionado.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 6.3 LOPDGDD', 'No podrá supeditarse la ejecución del contrato a que el afectado consienta el tratamiento de los datos personales para finalidades que no guarden relación con el mantenimiento, desarrollo o control de la relación contractual.', null, 'ab96e2de8ca03f353b4dd40484e61100874e22f5f237a83b9fd2290a44fc6232', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ab96e2de8ca03f353b4dd40484e61100874e22f5f237a83b9fd2290a44fc6232')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El tratamiento necesario para el contrato.', false), ('B', 'Tratamientos para finalidades que no guarden relación con el mantenimiento, desarrollo o control de la relación contractual.', true), ('C', 'La identificación del cliente.', false), ('D', 'La facturación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El deber de confidencialidad es complementario de:', 'El art. 5.2 lo declara complementario.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 5.2 LOPDGDD', 'será complementaria de los deberes de secreto profesional de conformidad con su normativa aplicable.', null, 'e0bbfc32190da798c84b25155294f6aea752742c967e4e418462974d89df0dcf', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e0bbfc32190da798c84b25155294f6aea752742c967e4e418462974d89df0dcf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ningún otro deber.', false), ('B', 'Los deberes de secreto profesional según su normativa.', true), ('C', 'Solo el secreto postal.', false), ('D', 'La libertad de expresión absoluta.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si el consentimiento cubre varias finalidades:', 'El art. 6.2 exige especificidad.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'Art. 6.2 LOPDGDD', 'será preciso que conste de manera específica e inequívoca que dicho consentimiento se otorga para todas ellas.', null, '54b8cdffe26e3ad318b5e88b40217121791f41a10bd005e122fedb172e8b84b5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '54b8cdffe26e3ad318b5e88b40217121791f41a10bd005e122fedb172e8b84b5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Basta un consentimiento genérico.', false), ('B', 'Debe constar de manera específica e inequívoca que se otorga para todas ellas.', true), ('C', 'No hace falta informar.', false), ('D', 'Lo decide el encargado sin el afectado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Lote correos-12-cumplimiento-ltrans-v1 (2 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 19/2013, de transparencia, acceso a la información pública y buen gobierno (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'La Ley 19/2013 tiene por objeto:', 'El art. 1 enumera esos tres objetos.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 1 Ley 19/2013', 'ampliar y reforzar la transparencia de la actividad pública, regular y garantizar el derecho de acceso a la información relativa a aquella actividad y establecer las obligaciones de buen gobierno', null, '00f1b8ba764b9e956fd42702b412998c4d13eebd684053efe24369fdbdf2bbb3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '00f1b8ba764b9e956fd42702b412998c4d13eebd684053efe24369fdbdf2bbb3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Regular solo el BOE.', false), ('B', 'Ampliar y reforzar la transparencia, garantizar el acceso a la información pública y establecer obligaciones de buen gobierno.', true), ('C', 'Sustituir la LOPDGDD.', false), ('D', 'Crear Correos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El título de transparencia se aplica, entre otros, a:', 'El art. 2.1.a incluye esas administraciones.', 'correos_12_cumplimiento', (select id from public.topics where slug = 'correos-12-cumplimiento'), 2, 'es', true, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2013-12887'), 'Art. 2.1.a Ley 19/2013', 'La Administración General del Estado, las Administraciones de las Comunidades Autónomas y de las Ciudades de Ceuta y Melilla y las entidades que integran la Administración Local.', null, '0a000b9abe9b2bd89d83e37e5c09413e71ff46b8e0cd4ce15a7df462b6bfc00d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '0a000b9abe9b2bd89d83e37e5c09413e71ff46b8e0cd4ce15a7df462b6bfc00d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo empresas privadas sin vínculo público.', false), ('B', 'La Administración General del Estado y las administraciones autonómicas y locales.', true), ('C', 'Únicamente a particulares.', false), ('D', 'Solo a Correos Express.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('correos-personal-laboral');
-- Fichas de estudio (12) · generado por scripts/content/notes-to-sql.mjs
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-01-marco-normativo', 'Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-01-marco-normativo' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 1.1 Ley 43/2010"},{"n":"2","title":"Art. 2 Ley 43/2010"},{"n":"3","title":"Art. 3.1 Ley 43/2010"},{"n":"4","title":"Art. 3.9 Ley 43/2010"},{"n":"5","title":"DA 1.ª Ley 43/2010"},{"n":"6","title":"Art. 20 Ley 43/2010"},{"n":"7","title":"Art. 21.1.a Ley 43/2010"},{"n":"8","title":"Art. 21.1.b Ley 43/2010"},{"n":"9","title":"Art. 5 Ley 43/2010"},{"n":"10","title":"Art. 8 Ley 43/2010"},{"n":"11","title":"Art. 3.16 Ley 43/2010"},{"n":"12","title":"Art. 4 Ley 43/2010"}]'::jsonb, '["Art. 1.1 Ley 43/2010: «El objeto de la presente ley es la regulación de los servicios postales con el fin de garantizar la prestación del servicio postal universal, de satisfacer las necesidades de comunicación postal dentro de España y de España con el extranjero, y de asegurar la libre competencia en el sector»","Art. 2 Ley 43/2010: «Los servicios postales son servicios de interés económico general que se prestan en régimen de libre competencia.»","Art. 3.1 Ley 43/2010: ««Servicios postales»: cualesquiera servicios consistentes en la recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales.»","Art. 3.9 Ley 43/2010: ««Operador designado»: el operador al que el Estado ha encomendado la prestación del servicio postal universal, de acuerdo con lo dispuesto en la presente ley.»","DA 1.ª Ley 43/2010: «La Sociedad Estatal Correos y Telégrafos, S.A., S.M.E., tiene la condición de operador designado por el Estado para prestar el servicio postal universal»","Art. 20 Ley 43/2010: «prestados en régimen ordinario y permanente en todo el territorio nacional y a precio asequible para todos los usuarios.»","Art. 21.1.a Ley 43/2010: «Cartas y tarjetas postales que contengan comunicaciones escritas en cualquier tipo de soporte de hasta dos kilogramos de peso.»","Art. 21.1.b Ley 43/2010: «Paquetes postales, con o sin valor comercial, de hasta veinte kilogramos de peso.»","Art. 5 Ley 43/2010: «Los operadores postales deberán realizar la prestación de los servicios con plena garantía del secreto de las comunicaciones postales»","Art. 8 Ley 43/2010: «Los usuarios tendrán derecho a la prestación de un servicio postal universal de calidad prestado de forma permanente, en todo el territorio nacional y a precios asequibles.»","Art. 3.16 Ley 43/2010: ««Autoridad Nacional de Reglamentación»: el Gobierno, los órganos superiores y directivos del Ministerio de Fomento y la Comisión Nacional del Sector Postal»","Art. 4 Ley 43/2010: «Quedan excluidos del ámbito de aplicación de esta ley los servicios realizados en régimen de autoprestación, así como los servicios relativos a los envíos sin dirección postal del destinatario.»","Art. 22.1 Ley 43/2010: «se regirán por los principios de equidad, no discriminación, continuidad, buena fe, y adaptación a las necesidades de los usuarios.»","Art. 3.13 Ley 43/2010: «tales como los centros de admisión masiva, las oficinas, estafetas y buzones a disposición del público.»","Anexo III, tema 1: «TEMA 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios.»","Publicación de la convocatoria: «será expuesta en la página web de Correos, www.correos.com, en el punto de acceso general www.administracion.gob.es»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 1. Correos: marco normativo postal y naturaleza jurídica. Organismos reguladores nacionales e internacionales. Organizaciones postales internacionales en las que participa o tienen vinculación con Correos. Organización del Grupo Correos. Correos y su adaptación a los cambios","blocks":[{"text":"El art. 1.1 fija tres fines: servicio postal universal, comunicación postal y libre competencia.","refs":[{"ref":"Art. 1.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"El objeto de la presente ley es la regulación de los servicios postales con el fin de garantizar la prestación del servicio postal universal, de satisfacer las necesidades de comunicación postal dentro de España y de España con el extranjero, y de asegurar la libre competencia en el sector"}]},{"text":"El art. 2 declara el interés económico general y la libre competencia.","refs":[{"ref":"Art. 2 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Los servicios postales son servicios de interés económico general que se prestan en régimen de libre competencia."}]},{"text":"La definición legal enumera las seis fases del proceso postal.","refs":[{"ref":"Art. 3.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"«Servicios postales»: cualesquiera servicios consistentes en la recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales."}]},{"text":"El operador designado tiene encomendado el servicio postal universal.","refs":[{"ref":"Art. 3.9 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"«Operador designado»: el operador al que el Estado ha encomendado la prestación del servicio postal universal, de acuerdo con lo dispuesto en la presente ley."}]},{"text":"La DA 1.ª designa a Correos como operador del servicio postal universal.","refs":[{"ref":"DA 1.ª Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"La Sociedad Estatal Correos y Telégrafos, S.A., S.M.E., tiene la condición de operador designado por el Estado para prestar el servicio postal universal"}]},{"text":"El art. 20 exige permanencia, todo el territorio y precio asequible.","refs":[{"ref":"Art. 20 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"prestados en régimen ordinario y permanente en todo el territorio nacional y a precio asequible para todos los usuarios."}]},{"text":"El art. 21.1.a fija dos kilogramos para cartas y tarjetas.","refs":[{"ref":"Art. 21.1.a Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Cartas y tarjetas postales que contengan comunicaciones escritas en cualquier tipo de soporte de hasta dos kilogramos de peso."}]},{"text":"El art. 21.1.b incluye paquetes de hasta veinte kilogramos.","refs":[{"ref":"Art. 21.1.b Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Paquetes postales, con o sin valor comercial, de hasta veinte kilogramos de peso."}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-01-marco-normativo'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 31/1995, de Prevención de Riesgos Laborales (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-02-personas-igualdad-prl', 'Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-02-personas-igualdad-prl' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 14.1 Ley 31/1995"},{"n":"2","title":"Art. 14.2 Ley 31/1995"},{"n":"3","title":"Art. 14.5 Ley 31/1995"},{"n":"4","title":"Art. 15.1.a Ley 31/1995"},{"n":"5","title":"Art. 15.1.b Ley 31/1995"},{"n":"6","title":"Art. 29.1 Ley 31/1995"},{"n":"7","title":"Art. 29.2.2.º Ley 31/1995"},{"n":"8","title":"Art. 29.2.4.º Ley 31/1995"},{"n":"9","title":"Art. 1.1 LO 3/2007"},{"n":"10","title":"Art. 3 LO 3/2007"},{"n":"11","title":"Art. 45.2 LO 3/2007"},{"n":"12","title":"Art. 46.1 LO 3/2007"}]'::jsonb, '["Art. 14.1 Ley 31/1995: «Los trabajadores tienen derecho a una protección eficaz en materia de seguridad y salud en el trabajo.»","Art. 14.2 Ley 31/1995: «el empresario deberá garantizar la seguridad y la salud de los trabajadores a su servicio en todos los aspectos relacionados con el trabajo.»","Art. 14.5 Ley 31/1995: «El coste de las medidas relativas a la seguridad y la salud en el trabajo no deberá recaer en modo alguno sobre los trabajadores.»","Art. 15.1.a Ley 31/1995: «a) Evitar los riesgos.»","Art. 15.1.b Ley 31/1995: «b) Evaluar los riesgos que no se puedan evitar.»","Art. 29.1 Ley 31/1995: «Corresponde a cada trabajador velar, según sus posibilidades y mediante el cumplimiento de las medidas de prevención que en cada caso sean adoptadas, por su propia seguridad y salud en el trabajo y por la de aquellas otras personas a las que pueda afectar su actividad profesional»","Art. 29.2.2.º Ley 31/1995: «Utilizar correctamente los medios y equipos de protección facilitados por el empresario, de acuerdo con las instrucciones recibidas de éste.»","Art. 29.2.4.º Ley 31/1995: «Informar de inmediato a su superior jerárquico directo, y a los trabajadores designados para realizar actividades de protección y de prevención o, en su caso, al servicio de prevención, acerca de cualquier situación que, a su juicio, entrañe, por motivos razonables, un riesgo para la seguridad y la salud de los trabajadores.»","Art. 1.1 LO 3/2007: «Esta Ley tiene por objeto hacer efectivo el derecho de igualdad de trato y de oportunidades entre mujeres y hombres, en particular mediante la eliminación de la discriminación de la mujer»","Art. 3 LO 3/2007: «El principio de igualdad de trato entre mujeres y hombres supone la ausencia de toda discriminación, directa o indirecta, por razón de sexo, y, especialmente, las derivadas de la maternidad, la asunción de obligaciones familiares y el estado civil.»","Art. 45.2 LO 3/2007: «En el caso de las empresas de cincuenta o más trabajadores, las medidas de igualdad a que se refiere el apartado anterior deberán dirigirse a la elaboración y aplicación de un plan de igualdad»","Art. 46.1 LO 3/2007: «Los planes de igualdad de las empresas son un conjunto ordenado de medidas, adoptadas después de realizar un diagnóstico de situación, tendentes a alcanzar en la empresa la igualdad de trato y de oportunidades entre mujeres y hombres y a eliminar la discriminación por razón de sexo.»","Anexo III, tema 2: «TEMA 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación»","Art. 15.1.c Ley 31/1995: «c) Combatir los riesgos en su origen.»","Art. 15.1.f Ley 31/1995: «f) Sustituir lo peligroso por lo que entrañe poco o ningún peligro.»","Art. 29.2.1.º Ley 31/1995: «Usar adecuadamente, de acuerdo con su naturaleza y los riesgos previsibles, las máquinas, aparatos, herramientas, sustancias peligrosas, equipos de transporte y, en general, cualesquiera otros medios con los que desarrollen su actividad.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 2. Experiencia de personas en Correos. Diversidad, Inclusión e Igualdad. Prevención de riesgos y bienestar. Responsabilidad Social Corporativa (RSC). Objetivos de Desarrollo Sostenible (ODS). Ejes de la sostenibilidad en Correos. Emprendimiento e Innovación","blocks":[{"text":"El derecho a protección eficaz implica el deber correlativo del empresario.","refs":[{"ref":"Art. 14.1 Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"Los trabajadores tienen derecho a una protección eficaz en materia de seguridad y salud en el trabajo."}]},{"text":"El art. 14.2 exige integrar la prevención y adoptar las medidas necesarias.","refs":[{"ref":"Art. 14.2 Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"el empresario deberá garantizar la seguridad y la salud de los trabajadores a su servicio en todos los aspectos relacionados con el trabajo."}]},{"text":"El art. 14.5 prohíbe repercutir ese coste a los trabajadores.","refs":[{"ref":"Art. 14.5 Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"El coste de las medidas relativas a la seguridad y la salud en el trabajo no deberá recaer en modo alguno sobre los trabajadores."}]},{"text":"El art. 15.1.a sitúa en primer lugar evitar los riesgos.","refs":[{"ref":"Art. 15.1.a Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"a) Evitar los riesgos."}]},{"text":"El segundo principio es evaluar los riesgos inevitables.","refs":[{"ref":"Art. 15.1.b Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"b) Evaluar los riesgos que no se puedan evitar."}]},{"text":"El art. 29.1 impone al trabajador un deber de cuidado propio y ajeno.","refs":[{"ref":"Art. 29.1 Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"Corresponde a cada trabajador velar, según sus posibilidades y mediante el cumplimiento de las medidas de prevención que en cada caso sean adoptadas, por su propia seguridad y salud en el trabajo y por la de aquellas otras personas a las que pueda afectar su actividad profesional"}]},{"text":"El art. 29.2.2.º exige usar correctamente los EPI facilitados.","refs":[{"ref":"Art. 29.2.2.º Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"Utilizar correctamente los medios y equipos de protección facilitados por el empresario, de acuerdo con las instrucciones recibidas de éste."}]},{"text":"El art. 29.2.4.º exige información inmediata.","refs":[{"ref":"Art. 29.2.4.º Ley 31/1995","law":"lprl","url":"https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292","quote":"Informar de inmediato a su superior jerárquico directo, y a los trabajadores designados para realizar actividades de protección y de prevención o, en su caso, al servicio de prevención, acerca de cualquier situación que, a su juicio, entrañe, por motivos razonables, un riesgo para la seguridad y la salud de los trabajadores."}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292'), 'https://www.boe.es/buscar/act.php?id=BOE-A-1995-24292', null, null, null, null
  from public.topics t where t.slug = 'correos-02-personas-igualdad-prl'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Envíos nacionales (particulares)', 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-03-comunicacion-paqueteria', 'Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-03-comunicacion-paqueteria' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Paq Estándar"},{"n":"2","title":"Paq Estándar, plazo"},{"n":"3","title":"Paq Premium, plazo"},{"n":"4","title":"Paq Premium, destinos"},{"n":"5","title":"Paq Premium, peso"},{"n":"6","title":"Citypaq, definición"},{"n":"7","title":"Citypaq, envío"},{"n":"8","title":"Citypaq, destinos excluidos"},{"n":"9","title":"Paquete Azul"},{"n":"10","title":"Art. 3.3 Ley 43/2010"},{"n":"11","title":"Art. 3.4 Ley 43/2010"},{"n":"12","title":"Art. 3.2 Ley 43/2010"}]'::jsonb, '["Paq Estándar: «Para aquellos envíos que no son urgentes.»","Paq Estándar, plazo: «Flexible: envíos de hasta 30 kg con entrega entre 48 y 72 horas, dependiendo del origen y el destino.»","Paq Premium, plazo: «Flexible: envíos de hasta 30 kg con entrega entre 24 y 48 horas, dependiendo del origen y destino.»","Paq Premium, destinos: «Cerca de ti: para envíos nacionales, Andorra y Portugal peninsular.»","Paq Premium, peso: «¡Y que no supere los 30 kg de peso real!»","Citypaq, definición: «Citypaq es la solución rápida y sencilla de Correos para recoger, enviar o devolver tus paquetes a través de nuestras taquillas inteligentes.»","Citypaq, envío: «Por último, realizas el pago, y se te proporciona un código de Citypaq que estará activo durante 24h.»","Citypaq, destinos excluidos: «Ceuta y Melilla quedan excluidas por la existencia de trámites aduaneros»","Paquete Azul: «Garantía: la entrega solo se realiza con prueba de entrega.»","Art. 3.3 Ley 43/2010: «La publicidad directa, los libros, catálogos, diarios y publicaciones periódicas no tendrán la consideración de envíos de correspondencia.»","Art. 3.4 Ley 43/2010: ««Servicio de envío certificado»: aquel que, previo pago de una cantidad predeterminada a tanto alzado, comporta una garantía fija contra los riesgos de pérdida, robo o deterioro, y que facilita al remitente, en su caso y a petición de éste, una prueba de depósito del envío postal o de su entrega al destinatario.»","Art. 3.2 Ley 43/2010: «No se considerarán envío postal ni se podrán admitir como tales los envíos que contengan objetos cuyo tráfico o circulación esté prohibido o sea delito»","Anexo III, tema 3: «TEMA 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq.»","Burofax Premium: «Seguridad: entrega bajo firma con validez legal frente a terceros.»","Paq Premium, intentos: «Con garantías: dos intentos de entrega en domicilio con prueba de entrega y en plazo garantizado.»","Paq Premium, oficina: «Si no puede realizarse, dejaremos un aviso en el buzón con la oficina indicada para recogerlo durante 15 días.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 3. Productos y servicios: Comunicación. Paquetería de Correos y de Correos Express. Servicios e-commerce y Citypaq","blocks":[{"text":"La ficha oficial lo describe como envío no urgente, hasta 30 kg, en 48-72 horas según origen y destino.","refs":[{"ref":"Paq Estándar","law":"paq","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales","quote":"Para aquellos envíos que no son urgentes."}]},{"text":"El plazo publicado es 48-72 horas según origen y destino.","refs":[{"ref":"Paq Estándar, plazo","law":"paq","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales","quote":"Flexible: envíos de hasta 30 kg con entrega entre 48 y 72 horas, dependiendo del origen y el destino."}]},{"text":"La ficha oficial indica 24-48 horas según origen y destino.","refs":[{"ref":"Paq Premium, plazo","law":"premium","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium","quote":"Flexible: envíos de hasta 30 kg con entrega entre 24 y 48 horas, dependiendo del origen y destino."}]},{"text":"La ficha oficial limita el producto a esos destinos.","refs":[{"ref":"Paq Premium, destinos","law":"premium","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium","quote":"Cerca de ti: para envíos nacionales, Andorra y Portugal peninsular."}]},{"text":"La ficha oficial indica que no supere los 30 kg de peso real.","refs":[{"ref":"Paq Premium, peso","law":"premium","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium","quote":"¡Y que no supere los 30 kg de peso real!"}]},{"text":"La página oficial describe las taquillas inteligentes Citypaq.","refs":[{"ref":"Citypaq, definición","law":"citypaq","url":"https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq","quote":"Citypaq es la solución rápida y sencilla de Correos para recoger, enviar o devolver tus paquetes a través de nuestras taquillas inteligentes."}]},{"text":"La página oficial indica que el código estará activo durante 24 h.","refs":[{"ref":"Citypaq, envío","law":"citypaq","url":"https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq","quote":"Por último, realizas el pago, y se te proporciona un código de Citypaq que estará activo durante 24h."}]},{"text":"La página oficial excluye Ceuta y Melilla por trámites aduaneros.","refs":[{"ref":"Citypaq, destinos excluidos","law":"citypaq","url":"https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq","quote":"Ceuta y Melilla quedan excluidas por la existencia de trámites aduaneros"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales'), 'https://www.correos.es/es/es/particulares/enviar/envios-nacionales', null, null, null, null
  from public.topics t where t.slug = 'correos-03-comunicacion-paqueteria'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-04-oficinas-financieros', 'Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-04-oficinas-financieros' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 14 Ley 43/2010"},{"n":"2","title":"Art. 2.1.j Ley 10/2010"},{"n":"3","title":"Art. 3.7 Ley 43/2010"},{"n":"4","title":"Anexo III, tema 4"},{"n":"5","title":"Art. 1.3.b Ley 43/2010"},{"n":"6","title":"Art. 36 Ley 43/2010"},{"n":"7","title":"Art. 34.3.a Ley 43/2010"},{"n":"8","title":"Apartado postal"},{"n":"9","title":"Apartado postal, titulares"},{"n":"10","title":"Apartado postal, secreto"},{"n":"11","title":"Art. 9.1 Ley 43/2010"},{"n":"12","title":"Art. 15 Ley 43/2010"}]'::jsonb, '["Art. 14 Ley 43/2010: «únicamente a través de las oficinas del operador designado para la prestación del servicio postal universal»","Art. 2.1.j Ley 10/2010: «j) Los servicios postales respecto de las actividades de giro o transferencia.»","Art. 3.7 Ley 43/2010: «los sellos de correos, que solo puede utilizar el operador designado con efecto liberatorio»","Anexo III, tema 4: «TEMA 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia»","Art. 1.3.b Ley 43/2010: «Los servicios de giro mediante los cuales se ordenan pagos a personas físicas o jurídicas por cuenta y encargo de otras, a través de la red postal pública»","Art. 36 Ley 43/2010: «El operador designado deberá admitir todos los envíos si se presentan con los medios de franqueo descritos en la presente Ley.»","Art. 34.3.a Ley 43/2010: «Los envíos de cecogramas.»","Apartado postal: «Práctico: recibe tu correspondencia en cualquier parte del país, sin necesidad de tener domicilio o empadronamiento allí.»","Apartado postal, titulares: «Flexible: hasta un máximo de 5 titulares por Apartado, tanto personas físicas como jurídicas.»","Apartado postal, secreto: «Confidencial: Correos garantiza el secreto de la titularidad del Apartado.»","Art. 9.1 Ley 43/2010: «deberán informar a los usuarios, de manera completa, veraz y puntual, de los servicios postales que presten»","Art. 15 Ley 43/2010: «Los usuarios tendrán derecho a que, en la cubierta del envío, se identifique el operador postal que se hace cargo del mismo, así como la fecha en que se produce.»","Sellos y embalajes: «Sobres, sellos y embalajes»","Art. 34.1 Ley 43/2010: «deberán ser asequibles, transparentes y no discriminatorios»","Art. 10.2 Ley 43/2010: «las reclamaciones deberán ser resueltas conforme a derecho y notificadas a los interesados en el plazo máximo de un mes desde la fecha de su presentación»","Requisito de titulación: «Estar en posesión del título de Enseñanza Secundaria Obligatoria, Graduado Escolar, titulación oficial que lo sustituya, o conocimiento, experiencia y aptitudes, adquiridos en el desempeño de su profesión, equivalentes a esta titulación»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia","blocks":[{"text":"El art. 14 regula la presentación en oficinas del operador designado.","refs":[{"ref":"Art. 14 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"únicamente a través de las oficinas del operador designado para la prestación del servicio postal universal"}]},{"text":"El art. 2.1.j incluye los servicios postales en giro o transferencia.","refs":[{"ref":"Art. 2.1.j Ley 10/2010","law":"lbc","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737","quote":"j) Los servicios postales respecto de las actividades de giro o transferencia."}]},{"text":"El art. 3.7 reserva ese efecto liberatorio al operador designado.","refs":[{"ref":"Art. 3.7 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"los sellos de correos, que solo puede utilizar el operador designado con efecto liberatorio"}]},{"text":"Así figura en el Anexo III.","refs":[{"ref":"Anexo III, tema 4","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"TEMA 4. Productos y servicios: En Oficinas. Servicios Financieros. Soluciones Digitales. Filatelia"}]},{"text":"El art. 1.3.b incluye los giros postales.","refs":[{"ref":"Art. 1.3.b Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Los servicios de giro mediante los cuales se ordenan pagos a personas físicas o jurídicas por cuenta y encargo de otras, a través de la red postal pública"}]},{"text":"El art. 36 obliga a admitir envíos con los medios de franqueo legales.","refs":[{"ref":"Art. 36 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"El operador designado deberá admitir todos los envíos si se presentan con los medios de franqueo descritos en la presente Ley."}]},{"text":"El art. 34.3.a exonera los cecogramas.","refs":[{"ref":"Art. 34.3.a Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Los envíos de cecogramas."}]},{"text":"La web oficial destaca que no hace falta domicilio ni empadronamiento en ese lugar.","refs":[{"ref":"Apartado postal","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"Práctico: recibe tu correspondencia en cualquier parte del país, sin necesidad de tener domicilio o empadronamiento allí."}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-04-oficinas-financieros'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Correos · Enviar', 'https://www.correos.es/es/es/particulares/enviar', 'web_oficial'::public.source_kind, 'Sociedad Estatal Correos y Telégrafos, S.A., S.M.E.', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-05-nuevos-negocios', 'Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-05-nuevos-negocios' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Anexo III, tema 5"},{"n":"2","title":"Envío en frío"},{"n":"3","title":"Envío en frío, ficha"},{"n":"4","title":"Paq Maleta"},{"n":"5","title":"Paq Maleta, plazo"},{"n":"6","title":"Paq Bicicleta"},{"n":"7","title":"Art. 21.2 Ley 43/2010"},{"n":"8","title":"Art. 3.2 Ley 43/2010"},{"n":"9","title":"Devoluciones"},{"n":"10","title":"Tarifa Plana"},{"n":"11","title":"Art. 37.2.a Ley 43/2010"},{"n":"12","title":"Paq Bicicleta, destinos"}]'::jsonb, '["Anexo III, tema 5: «TEMA 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios.»","Envío en frío: «Nuestro nuevo servicio de transporte en el que controlamos a tiempo real la cadena de frío.»","Envío en frío, ficha: «nos aseguramos de que el contenido llegue en perfecto estado.»","Paq Maleta: «Flexible: envía hasta cinco bultos entre más de 230 destinos nacionales, tanto equipaje convencional como especial.»","Paq Maleta, plazo: «Rápido: te hacemos entrega de tu equipaje entre las 24 - 48 horas siguientes a su admisión.»","Paq Bicicleta: «Cómodo: olvídate de cargar con tu bicicleta, desde Correos la recogemos y entregamos en cualquiera de nuestras oficinas.»","Art. 21.2 Ley 43/2010: «serán admitidos para su remisión en régimen de servicio postal universal, siempre que éste se lleve a cabo con arreglo a alguna de las modalidades previstas en el apartado anterior.»","Art. 3.2 Ley 43/2010: «Además de los envíos de correspondencia incluirá la publicidad directa, los libros, catálogos, diarios, publicaciones periódicas y los paquetes postales que contengan mercancías con o sin valor comercial, cualquiera que sea su peso.»","Devoluciones: «Espera a recibir la confirmación de devolución y después accede a nuestro portal de devoluciones para iniciar el proceso.»","Tarifa Plana: «Sin sorpresas: precio sujeto al embalaje que elijas sin importar el peso del envío.»","Art. 37.2.a Ley 43/2010: «Servicios incluidos en el ámbito del servicio postal universal, de conformidad con lo establecido en el artículo 21 de la presente ley.»","Paq Bicicleta, destinos: «Flexible: puedes enviarla a todos los destinos nacionales con total garantía con nuestros embalajes especializados»","Puestos de la convocatoria: «Prueba conjunta para los puestos de trabajo de Reparto 1 (motorizado), Reparto 2 (a pie) y Agente de Clasificación.»","Art. 2 párrafo 2 Ley 43/2010: «Están sometidos a obligaciones de servicio público los servicios incluidos en el servicio postal universal encomendados al operador designado»","Envíos internacionales: «Las zonas internacionales agrupan por sectores los diferentes países a los que puedes realizar envíos con Correos.»","Envío ligero internacional: «Hasta 2 kg al mejor precio a cualquier lugar del mundo»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios","blocks":[{"text":"Así figura en el Anexo III.","refs":[{"ref":"Anexo III, tema 5","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"TEMA 5. Nuevas líneas de negocio: Correos Logística. Correos Frío. Otros negocios."}]},{"text":"La web oficial describe el control en tiempo real de la cadena de frío.","refs":[{"ref":"Envío en frío","law":"enviar","url":"https://www.correos.es/es/es/particulares/enviar","quote":"Nuestro nuevo servicio de transporte en el que controlamos a tiempo real la cadena de frío."}]},{"text":"La ficha de envíos nacionales lo vincula al estado del contenido.","refs":[{"ref":"Envío en frío, ficha","law":"paq","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales","quote":"nos aseguramos de que el contenido llegue en perfecto estado."}]},{"text":"La web oficial indica recogida flexible y hasta cinco bultos.","refs":[{"ref":"Paq Maleta","law":"enviar","url":"https://www.correos.es/es/es/particulares/enviar","quote":"Flexible: envía hasta cinco bultos entre más de 230 destinos nacionales, tanto equipaje convencional como especial."}]},{"text":"La web oficial indica 24-48 horas desde la admisión.","refs":[{"ref":"Paq Maleta, plazo","law":"enviar","url":"https://www.correos.es/es/es/particulares/enviar","quote":"Rápido: te hacemos entrega de tu equipaje entre las 24 - 48 horas siguientes a su admisión."}]},{"text":"La web oficial describe recogida y entrega en oficinas.","refs":[{"ref":"Paq Bicicleta","law":"enviar","url":"https://www.correos.es/es/es/particulares/enviar","quote":"Cómodo: olvídate de cargar con tu bicicleta, desde Correos la recogemos y entregamos en cualquiera de nuestras oficinas."}]},{"text":"El art. 21.2 los admite en las modalidades del apartado 1.","refs":[{"ref":"Art. 21.2 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"serán admitidos para su remisión en régimen de servicio postal universal, siempre que éste se lleve a cabo con arreglo a alguna de las modalidades previstas en el apartado anterior."}]},{"text":"El art. 3.2 amplía el concepto de envío postal.","refs":[{"ref":"Art. 3.2 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Además de los envíos de correspondencia incluirá la publicidad directa, los libros, catálogos, diarios, publicaciones periódicas y los paquetes postales que contengan mercancías con o sin valor comercial, cualquiera que sea su peso."}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.correos.es/es/es/particulares/enviar'), 'https://www.correos.es/es/es/particulares/enviar', null, null, null, null
  from public.topics t where t.slug = 'correos-05-nuevos-negocios'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-06-herramientas', 'Tema 6. Herramientas. Funciones y utilidad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-06-herramientas' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Anexo III, tema 6"},{"n":"2","title":"Art. 3.7 Ley 43/2010"},{"n":"3","title":"Art. 36 Ley 43/2010"},{"n":"4","title":"Citypaq, código"},{"n":"5","title":"Seguimiento"},{"n":"6","title":"Modify"},{"n":"7","title":"Aviso de llegada digital"},{"n":"8","title":"Art. 16 Ley 43/2010"},{"n":"9","title":"Citypaq, medidas"},{"n":"10","title":"Art. 3.12 Ley 43/2010"},{"n":"11","title":"Etiqueta y pago"},{"n":"12","title":"Aviso de llegada"}]'::jsonb, '["Anexo III, tema 6: «TEMA 6. Herramientas. Funciones y utilidad.»","Art. 3.7 Ley 43/2010: ««Medios de franqueo»: aquellos efectos o signos que acreditan el pago de los servicios postales a los operadores postales que presten servicios incluidos en el servicio postal universal.»","Art. 36 Ley 43/2010: «podrá acordar con sus clientes cualesquiera otros sistemas de pago, tales como el pago diferido, el franqueo en destino y el prepago, así como cualquier otro medio admitido en derecho.»","Citypaq, código: «Pasa el código de tu móvil por el lector de la taquilla o introdúcelo de forma manual.»","Seguimiento: «Consulta su estado y mantente informado en cada momento de dónde se encuentra.»","Modify: «Si estás esperando un paquete y no vas a estar en la dirección indicada, ahora puedes gestionar la entrega de tu envío.»","Aviso de llegada digital: «incluye aviso de llegada vía APP de Correos, email y/o SMS a los destinatarios.»","Art. 16 Ley 43/2010: «resguardo acreditativo de su admisión, donde conste la fecha y hora de su presentación»","Citypaq, medidas: «En primer lugar, debes establecer las medidas y peso de tu envío.»","Art. 3.12 Ley 43/2010: «La recogida de los envíos postales en los puntos de acceso de todo el territorio nacional.»","Etiqueta y pago: «Y recuerda que puedes generar la etiqueta y pagar el envío para agilizar el trámite.»","Aviso de llegada: «El Aviso de Llegada es un documento informativo para el destinatario de un envío.»","Aviso, disponibilidad: «El envío estará disponible en la oficina a partir del siguiente día laborable.»","Art. 3.15 Ley 43/2010: «así como las señas de un domicilio, que contendrá el nombre de la vía y el número de la finca»","Peso volumétrico: «El peso volumétrico ya lo calculamos nosotros.»","Citypaq, etiquetado: «Recuerda que no es necesario que escribas la dirección del destinatario en tu paquete, ya lo has hecho en la web.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 6. Herramientas. Funciones y utilidad","blocks":[{"text":"Así figura en el Anexo III.","refs":[{"ref":"Anexo III, tema 6","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"TEMA 6. Herramientas. Funciones y utilidad."}]},{"text":"Así los define el art. 3.7.","refs":[{"ref":"Art. 3.7 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"«Medios de franqueo»: aquellos efectos o signos que acreditan el pago de los servicios postales a los operadores postales que presten servicios incluidos en el servicio postal universal."}]},{"text":"El art. 36 permite otros sistemas de pago.","refs":[{"ref":"Art. 36 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"podrá acordar con sus clientes cualesquiera otros sistemas de pago, tales como el pago diferido, el franqueo en destino y el prepago, así como cualquier otro medio admitido en derecho."}]},{"text":"La página oficial describe esas dos formas.","refs":[{"ref":"Citypaq, código","law":"citypaq","url":"https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq","quote":"Pasa el código de tu móvil por el lector de la taquilla o introdúcelo de forma manual."}]},{"text":"La página oficial de recibir destaca el seguimiento.","refs":[{"ref":"Seguimiento","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"Consulta su estado y mantente informado en cada momento de dónde se encuentra."}]},{"text":"La página de recibir presenta Modify para gestionar la entrega.","refs":[{"ref":"Modify","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"Si estás esperando un paquete y no vas a estar en la dirección indicada, ahora puedes gestionar la entrega de tu envío."}]},{"text":"La ficha oficial enumera esos canales.","refs":[{"ref":"Aviso de llegada digital","law":"premium","url":"https://www.correos.es/es/es/particulares/enviar/envios-nacionales/envio-rapido/paq-premium","quote":"incluye aviso de llegada vía APP de Correos, email y/o SMS a los destinatarios."}]},{"text":"El art. 16 exige fecha y hora en el resguardo.","refs":[{"ref":"Art. 16 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"resguardo acreditativo de su admisión, donde conste la fecha y hora de su presentación"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-06-herramientas'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-07-admision', 'Tema 7. Procesos operativos I: Admisión') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-07-admision' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 23.c Ley 43/2010"},{"n":"2","title":"Art. 23.a Ley 43/2010"},{"n":"3","title":"Art. 3.12.b Ley 43/2010"},{"n":"4","title":"Art. 16 Ley 43/2010"},{"n":"5","title":"Art. 23 último párrafo"},{"n":"6","title":"Art. 3.2 Ley 43/2010"},{"n":"7","title":"Prueba, errores"},{"n":"8","title":"Art. 13 Ley 43/2010"},{"n":"9","title":"Anexo III, tema 7"},{"n":"10","title":"Art. 36 Ley 43/2010"},{"n":"11","title":"Art. 3.18 Ley 43/2010"},{"n":"12","title":"Art. 23.b Ley 43/2010"}]'::jsonb, '["Art. 23.c Ley 43/2010: «No denegar la admisión de los envíos cuando estos reúnan los requisitos reglamentarios y se satisfaga el precio correspondiente.»","Art. 23.a Ley 43/2010: «Realizar, al menos, una recogida en los puntos de acceso a la red postal todos los días laborables, de lunes a viernes, con independencia de la densidad de población e incluso en zonas rurales.»","Art. 3.12.b Ley 43/2010: «La admisión por el operador postal de los envíos postales que le son confiados por el remitente para la realización del proceso postal integral y del que se hace responsable.»","Art. 16 Ley 43/2010: «donde conste la fecha y hora de su presentación»","Art. 23 último párrafo: «Las dimensiones máximas y mínimas de los envíos postales admisibles en la red postal serán las establecidas en las normas que incorporen al Derecho español las aprobadas por la Unión Postal Universal.»","Art. 3.2 Ley 43/2010: «No se considerarán envío postal ni se podrán admitir como tales los envíos que contengan objetos cuyo tráfico o circulación esté prohibido o sea delito»","Prueba, errores: «Los errores no puntuarán negativamente.»","Art. 13 Ley 43/2010: «Los envíos postales serán de titularidad del remitente a efectos postales en tanto no lleguen a poder del destinatario»","Anexo III, tema 7: «TEMA 7. Procesos operativos I: Admisión»","Art. 36 Ley 43/2010: «El operador designado deberá admitir todos los envíos si se presentan con los medios de franqueo descritos en la presente Ley.»","Art. 3.18 Ley 43/2010: ««Remitente»: la persona física, jurídica o entidad sin personalidad de quien proceden los envíos postales.»","Art. 23.b Ley 43/2010: «la accesibilidad a los citados puntos de las personas con discapacidad de cualquier tipo, así como de las personas con movilidad reducida»","Artículos prohibidos: «Consulta aquí los artículos que no puedes enviar.»","Art. 14 Ley 43/2010: «acreditar, a solicitud del interesado, tanto su presentación en las citadas oficinas como su entrega en destino, con expresa mención de la fecha y hora»","Admisión posterior: «Una vez lo recoja el cartero, nosotros te avisaremos.»","Art. 3.2 dimensiones: «Las dimensiones mínimas y máximas de los envíos postales considerados serán las establecidas en las disposiciones pertinentes adoptadas por la Unión Postal Universal.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 7. Procesos operativos I: Admisión","blocks":[{"text":"El art. 23.c prohíbe denegar en ese caso.","refs":[{"ref":"Art. 23.c Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"No denegar la admisión de los envíos cuando estos reúnan los requisitos reglamentarios y se satisfaga el precio correspondiente."}]},{"text":"El art. 23.a incluye zonas rurales.","refs":[{"ref":"Art. 23.a Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Realizar, al menos, una recogida en los puntos de acceso a la red postal todos los días laborables, de lunes a viernes, con independencia de la densidad de población e incluso en zonas rurales."}]},{"text":"Así lo describe el art. 3.12.b.","refs":[{"ref":"Art. 3.12.b Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"La admisión por el operador postal de los envíos postales que le son confiados por el remitente para la realización del proceso postal integral y del que se hace responsable."}]},{"text":"El art. 16 exige fecha y hora de presentación.","refs":[{"ref":"Art. 16 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"donde conste la fecha y hora de su presentación"}]},{"text":"El art. 23 remite a las normas UPU incorporadas.","refs":[{"ref":"Art. 23 último párrafo","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Las dimensiones máximas y mínimas de los envíos postales admisibles en la red postal serán las establecidas en las normas que incorporen al Derecho español las aprobadas por la Unión Postal Universal."}]},{"text":"El art. 3.2 lo excluye.","refs":[{"ref":"Art. 3.2 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"No se considerarán envío postal ni se podrán admitir como tales los envíos que contengan objetos cuyo tráfico o circulación esté prohibido o sea delito"}]},{"text":"Los anexos I.1 y I.2 dicen que los errores no puntúan negativamente.","refs":[{"ref":"Prueba, errores","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"Los errores no puntuarán negativamente."}]},{"text":"El art. 13 fija esa titularidad temporal.","refs":[{"ref":"Art. 13 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Los envíos postales serán de titularidad del remitente a efectos postales en tanto no lleguen a poder del destinatario"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-07-admision'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-08-tratamiento-transporte', 'Tema 8. Procesos operativos II: Tratamiento y Transporte') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-08-tratamiento-transporte' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 3.12.c Ley 43/2010"},{"n":"2","title":"Art. 3.12.d Ley 43/2010"},{"n":"3","title":"Art. 6.1 Ley 43/2010"},{"n":"4","title":"Art. 6.1 incumplimientos"},{"n":"5","title":"Art. 6.2 Ley 43/2010"},{"n":"6","title":"Art. 6.4 Ley 43/2010"},{"n":"7","title":"Anexo III, tema 8"},{"n":"8","title":"Art. 5 párrafo 2"},{"n":"9","title":"Art. 3.1 Ley 43/2010"},{"n":"10","title":"Art. 12.1 Ley 43/2010"},{"n":"11","title":"Art. 7.2 Ley 43/2010"},{"n":"12","title":"Art. 22.1.c Ley 43/2010"}]'::jsonb, '["Art. 3.12.c Ley 43/2010: «La clasificación de estos envíos desde el punto de acceso a la red postal hasta el centro de distribución.»","Art. 3.12.d Ley 43/2010: «El transporte de los envíos postales efectuado por cualquier tipo de medios hasta su distribución final.»","Art. 6.1 Ley 43/2010: «Los operadores postales deberán cumplir con el deber de fidelidad en la custodia y gestión de los envíos postales.»","Art. 6.1 incumplimientos: «la apertura ilegal, la sustracción, la destrucción, la retención indebida y la ocultación de los citados envíos postales.»","Art. 6.2 Ley 43/2010: «los envíos postales sólo podrán ser detenidos o interceptados y, en su caso, abiertos por resolución motivada de la autoridad judicial conforme a la ley.»","Art. 6.4 Ley 43/2010: «como las sanitarias, aduaneras, de prevención de blanqueo de dinero o de seguridad»","Anexo III, tema 8: «TEMA 8. Procesos operativos II: Tratamiento y Transporte»","Art. 5 párrafo 2: «no facilitarán ningún dato relativo a la existencia del envío postal, a su clase, a sus circunstancias exteriores, a la identidad del remitente y del destinatario ni a sus direcciones»","Art. 3.1 Ley 43/2010: «la recogida, la admisión, la clasificación, el transporte, la distribución y la entrega de envíos postales.»","Art. 12.1 Ley 43/2010: «en caso de pérdida, robo, destrucción o deterioro de los envíos postales certificados o con valor declarado»","Art. 7.2 Ley 43/2010: «el deber de secreto de los de carácter personal, la confidencialidad de la información transmitida o almacenada y la protección de la intimidad.»","Art. 22.1.c Ley 43/2010: «Continuidad: no interrumpir ni suspender el servicio, salvo en casos de fuerza mayor y previa comunicación a la Comisión Nacional del Sector Postal, que podrá denegarla.»","Agente de clasificación: «Prueba conjunta para los puestos de trabajo de Reparto 1 (motorizado), Reparto 2 (a pie) y Agente de Clasificación.»","Art. 3.12.e Ley 43/2010: «La distribución realizada en los locales de destino del operador postal correspondiente a donde ha sido transportado el envío postal de forma inmediatamente previa a su entrega final al destinatario»","Art. 18 Ley 43/2010: «Reglamentariamente se establecerán las reglas a seguir para los casos en que los envíos, por cualquier causa, no puedan, ser entregados al destinatario o devueltos al remitente.»","Art. 6.3 Ley 43/2010: «cuando existan sospechas fundadas de que contienen un objeto prohibido o que no se ajusten al contenido declarado»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 8. Procesos operativos II: Tratamiento y Transporte","blocks":[{"text":"El art. 3.12.c define esa fase.","refs":[{"ref":"Art. 3.12.c Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"La clasificación de estos envíos desde el punto de acceso a la red postal hasta el centro de distribución."}]},{"text":"El art. 3.12.d no limita el medio.","refs":[{"ref":"Art. 3.12.d Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"El transporte de los envíos postales efectuado por cualquier tipo de medios hasta su distribución final."}]},{"text":"El art. 6.1 impone ese deber.","refs":[{"ref":"Art. 6.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Los operadores postales deberán cumplir con el deber de fidelidad en la custodia y gestión de los envíos postales."}]},{"text":"El art. 6.1 enumera esas conductas.","refs":[{"ref":"Art. 6.1 incumplimientos","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"la apertura ilegal, la sustracción, la destrucción, la retención indebida y la ocultación de los citados envíos postales."}]},{"text":"El art. 6.2 exige resolución judicial motivada, sin perjuicio de inspecciones legales.","refs":[{"ref":"Art. 6.2 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"los envíos postales sólo podrán ser detenidos o interceptados y, en su caso, abiertos por resolución motivada de la autoridad judicial conforme a la ley."}]},{"text":"El art. 6.4 salva esas inspecciones legales.","refs":[{"ref":"Art. 6.4 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"como las sanitarias, aduaneras, de prevención de blanqueo de dinero o de seguridad"}]},{"text":"Así figura en el Anexo III.","refs":[{"ref":"Anexo III, tema 8","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"TEMA 8. Procesos operativos II: Tratamiento y Transporte"}]},{"text":"El art. 5 protege esos datos, sin perjuicio del art. 6.","refs":[{"ref":"Art. 5 párrafo 2","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"no facilitarán ningún dato relativo a la existencia del envío postal, a su clase, a sus circunstancias exteriores, a la identidad del remitente y del destinatario ni a sus direcciones"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-08-tratamiento-transporte'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-09-distribucion-entrega', 'Tema 9. Procesos operativos III: Distribución y Entrega') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-09-distribucion-entrega' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 24 párrafo 1"},{"n":"2","title":"Art. 24 párrafo 2"},{"n":"3","title":"Art. 24 casilleros"},{"n":"4","title":"Art. 24 autorización"},{"n":"5","title":"Art. 17 Ley 43/2010"},{"n":"6","title":"Art. 17 reexpedición"},{"n":"7","title":"Reenvío postal, plazo"},{"n":"8","title":"Reenvío, notificaciones"},{"n":"9","title":"Anexo III, tema 9"},{"n":"10","title":"Art. 25 Ley 43/2010"},{"n":"11","title":"Recogida en oficina"},{"n":"12","title":"Plazo en oficina, 15 días"}]'::jsonb, '["Art. 24 párrafo 1: «deberá realizar la entrega de los envíos en la dirección postal que figure en su cubierta.»","Art. 24 párrafo 2: «Las entregas se practicarán, al menos, todos los días laborables, de lunes a viernes, salvo en el caso de concurrir circunstancias o condiciones geográficas especiales»","Art. 24 casilleros: «serán depositados en los casilleros instalados al efecto, que deberán reunir las condiciones previstas reglamentariamente.»","Art. 24 autorización: «cualquier persona que se encuentre en el mismo, haga constar su identidad y se haga cargo de ellos, excepto que haya oposición expresa del destinatario por escrito»","Art. 17 Ley 43/2010: «podrá rehusarlos antes de abrirlos, de lo que el operador dejará constancia por escrito e informará al remitente»","Art. 17 reexpedición: «El destinatario podrá solicitar la reexpedición de sus envíos postales mediante el pago de la contraprestación económica que corresponda»","Reenvío postal, plazo: «puedes contratar este servicio durante 1, 2 ó 6 meses»","Reenvío, notificaciones: «incluye el reenvío de notificaciones, siempre y cuando el remitente no haya acordado lo contrario con Correos.»","Anexo III, tema 9: «TEMA 9. Procesos operativos III: Distribución y Entrega»","Art. 25 Ley 43/2010: «El Plan de Prestación al que se refiere el artículo 22.3 fijará al operador u operadores designados para prestar el servicio postal universal los objetivos de plazos de entrega»","Recogida en oficina: «Solo tendrás que acercarte con tu DNI a la oficina de Correos que te indiquemos y te entregaremos tu envío.»","Plazo en oficina, 15 días: «dispondrás de un plazo de 15 días»","Art. 16 entrega: «y asimismo de su recepción por el destinatario de su envío.»","Citypaq, recogida: «Recógelos cuándo tú puedas: tus paquetes te esperarán hasta que puedas ir a recogerlos.»","Art. 24 dirección incompleta: «procurará la entrega de aquellos envíos postales cuya dirección aun siendo incompleta permita la identificación del destinatario.»","Buzón de vacaciones, inicio: «solo necesitamos que sea 72 horas después de la contratación.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 9. Procesos operativos III: Distribución y Entrega","blocks":[{"text":"El art. 24 exige la dirección de la cubierta y procurar entregar si la dirección incompleta permite identificar al destinatario.","refs":[{"ref":"Art. 24 párrafo 1","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"deberá realizar la entrega de los envíos en la dirección postal que figure en su cubierta."}]},{"text":"El art. 24 fija esa frecuencia mínima.","refs":[{"ref":"Art. 24 párrafo 2","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"Las entregas se practicarán, al menos, todos los días laborables, de lunes a viernes, salvo en el caso de concurrir circunstancias o condiciones geográficas especiales"}]},{"text":"El art. 24 remite al reglamento sobre casilleros.","refs":[{"ref":"Art. 24 casilleros","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"serán depositados en los casilleros instalados al efecto, que deberán reunir las condiciones previstas reglamentariamente."}]},{"text":"El art. 24 regula esa autorización presunta.","refs":[{"ref":"Art. 24 autorización","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"cualquier persona que se encuentre en el mismo, haga constar su identidad y se haga cargo de ellos, excepto que haya oposición expresa del destinatario por escrito"}]},{"text":"El art. 17 exige el rehúse antes de abrir.","refs":[{"ref":"Art. 17 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"podrá rehusarlos antes de abrirlos, de lo que el operador dejará constancia por escrito e informará al remitente"}]},{"text":"El art. 17 exige el pago correspondiente.","refs":[{"ref":"Art. 17 reexpedición","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"El destinatario podrá solicitar la reexpedición de sus envíos postales mediante el pago de la contraprestación económica que corresponda"}]},{"text":"La web oficial indica 1, 2 o 6 meses.","refs":[{"ref":"Reenvío postal, plazo","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"puedes contratar este servicio durante 1, 2 ó 6 meses"}]},{"text":"La web oficial pone esa salvedad.","refs":[{"ref":"Reenvío, notificaciones","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"incluye el reenvío de notificaciones, siempre y cuando el remitente no haya acordado lo contrario con Correos."}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-09-distribucion-entrega'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-10-cliente-calidad', 'Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-10-cliente-calidad' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Anexo III, tema 10"},{"n":"2","title":"Art. 9.1 Ley 43/2010"},{"n":"3","title":"Art. 10.1 Ley 43/2010"},{"n":"4","title":"Art. 10.2 Ley 43/2010"},{"n":"5","title":"Art. 10.3 Ley 43/2010"},{"n":"6","title":"Art. 10.4 Ley 43/2010"},{"n":"7","title":"Art. 11 Ley 43/2010"},{"n":"8","title":"Art. 12.1 Ley 43/2010"},{"n":"9","title":"Atención al cliente, mínimo"},{"n":"10","title":"Reparto, mínimo"},{"n":"11","title":"Art. 22.1.a Ley 43/2010"},{"n":"12","title":"Art. 22.1.b Ley 43/2010"}]'::jsonb, '["Anexo III, tema 10: «TEMA 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas»","Art. 9.1 Ley 43/2010: «de manera completa, veraz y puntual»","Art. 10.1 Ley 43/2010: «en los casos de pérdida, robo, destrucción, deterioro o incumplimiento de las normas de calidad del servicio»","Art. 10.2 Ley 43/2010: «procedimientos sencillos, gratuitos y no discriminatorios, basados en los principios de proporcionalidad y celeridad.»","Art. 10.3 Ley 43/2010: «al conocimiento de las Juntas Arbitrales de Consumo»","Art. 10.4 Ley 43/2010: «La Comisión Nacional del Sector Postal conocerá de las controversias entre los usuarios y los operadores de los servicios postales en el ámbito del servicio postal universal»","Art. 11 Ley 43/2010: «podrá ser denunciado por los usuarios interesados ante la Comisión Nacional del Sector Postal»","Art. 12.1 Ley 43/2010: «mediante el pago de una cantidad predeterminada por el operador postal, en el primer caso»","Atención al cliente, mínimo: «Para superar la prueba de Atención al Cliente/a será necesario haber contestado correctamente 60 o más preguntas»","Reparto, mínimo: «Para superar la prueba de Reparto/Agente de Clasificación será necesario haber contestado correctamente 55 o más preguntas»","Art. 22.1.a Ley 43/2010: «Equidad: ofrecer a los usuarios que estén en condiciones similares el mismo tratamiento y prestaciones idénticas.»","Art. 22.1.b Ley 43/2010: «prestar el servicio sin diferenciación de ningún tipo entre los usuarios que se encuentren en condiciones análogas»","Atención al cliente, incidencias: «¿Necesitas ponerte en contacto con el servicio de Atención al Cliente? Te ayudamos a resolver las incidencias con tu envío.»","Art. 10.2 exhibición: «serán exhibidas, de forma visible y detallada, las informaciones que permitan conocer los trámites a seguir para ejercer el derecho a reclamar»","Puntuación por acierto: «Cada pregunta acertada se valorará con 0,60 puntos»","Fase de prueba, máximo: «un máximo de 60 puntos para la fase de prueba y un máximo de 40 puntos para la fase de méritos.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas","blocks":[{"text":"Así figura en el Anexo III.","refs":[{"ref":"Anexo III, tema 10","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"TEMA 10. El cliente: Atención al cliente y calidad. Protocolos de Ventas"}]},{"text":"El art. 9.1 exige esas tres notas.","refs":[{"ref":"Art. 9.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"de manera completa, veraz y puntual"}]},{"text":"El art. 10.1 enumera esos supuestos.","refs":[{"ref":"Art. 10.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"en los casos de pérdida, robo, destrucción, deterioro o incumplimiento de las normas de calidad del servicio"}]},{"text":"El art. 10.2 fija esos rasgos.","refs":[{"ref":"Art. 10.2 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"procedimientos sencillos, gratuitos y no discriminatorios, basados en los principios de proporcionalidad y celeridad."}]},{"text":"El art. 10.3 remite a las Juntas Arbitrales de Consumo.","refs":[{"ref":"Art. 10.3 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"al conocimiento de las Juntas Arbitrales de Consumo"}]},{"text":"El art. 10.4 atribuye esa competencia.","refs":[{"ref":"Art. 10.4 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"La Comisión Nacional del Sector Postal conocerá de las controversias entre los usuarios y los operadores de los servicios postales en el ámbito del servicio postal universal"}]},{"text":"El art. 11 prevé esa denuncia.","refs":[{"ref":"Art. 11 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"podrá ser denunciado por los usuarios interesados ante la Comisión Nacional del Sector Postal"}]},{"text":"El art. 12.1 distingue certificado y valor declarado.","refs":[{"ref":"Art. 12.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"mediante el pago de una cantidad predeterminada por el operador postal, en el primer caso"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-10-cliente-calidad'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley 43/2010, del servicio postal universal (texto consolidado, BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-11-internacional-aduanas', 'Tema 11. Internacionalización y Aduanas') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-11-internacional-aduanas' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Anexo III, tema 11"},{"n":"2","title":"Art. 3.6 Ley 43/2010"},{"n":"3","title":"Art. 21.1 Ley 43/2010"},{"n":"4","title":"IVA comercio electrónico"},{"n":"5","title":"Tramitación aduanera"},{"n":"6","title":"Art. 6.4 Ley 43/2010"},{"n":"7","title":"Zonas internacionales"},{"n":"8","title":"Canarias y aduana"},{"n":"9","title":"Paq Premium, destinos extra"},{"n":"10","title":"Art. 25 párrafo 3"},{"n":"11","title":"Art. 1.1 Ley 43/2010"},{"n":"12","title":"Cartas internacionales"}]'::jsonb, '["Anexo III, tema 11: «TEMA 11. Internacionalización y Aduanas.»","Art. 3.6 Ley 43/2010: «correo con origen o destino en otro Estado miembro de la Unión Europea o un país tercero.»","Art. 21.1 Ley 43/2010: «envíos postales nacionales y transfronterizos en régimen ordinario»","IVA comercio electrónico: «tus compras fuera de la Unión Europea estarán sujetas al pago del IVA de importación»","Tramitación aduanera: «todas las mercancías, incluso las compradas por internet, pueden estar sujetas a restricciones y al pago de importes aduaneros y de gestión»","Art. 6.4 Ley 43/2010: «de control reconocidas legalmente a determinados funcionarios en el marco del ejercicio de sus funciones de inspección, como las sanitarias, aduaneras»","Zonas internacionales: «Las zonas internacionales agrupan por sectores los diferentes países a los que puedes realizar envíos con Correos.»","Canarias y aduana: «las taquillas de Citypaq de Canarias no admiten envíos cuyo contenido de mercancías esté sujeta a tratamientos o pago de importes aduaneros»","Paq Premium, destinos extra: «para envíos nacionales, Andorra y Portugal peninsular.»","Art. 25 párrafo 3: «aquellos que figuren en las normas aprobadas en el ámbito de la Unión Europea para los servicios transfronterizos intracomunitarios.»","Art. 1.1 Ley 43/2010: «de satisfacer las necesidades de comunicación postal dentro de España y de España con el extranjero»","Cartas internacionales: «Tus documentos llegarán donde nos digas. Envía cualquier tipo de documento o sobre.»","Art. 34.3.b Ley 43/2010: «Los envíos a los que la Unión Postal Universal confiera tal derecho, con el alcance establecido en los instrumentos internacionales que hayan sido ratificados por España.»","Art. 3.2 UPU: «las disposiciones pertinentes adoptadas por la Unión Postal Universal.»","Mérito, gestión aduanera: «Gestión aduanera para personal operativo 2022: 0,75 puntos»","Reenvío internacional: «Flexible: la nueva dirección puede ser nacional e internacional.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 11. Internacionalización y Aduanas","blocks":[{"text":"Así figura en el Anexo III.","refs":[{"ref":"Anexo III, tema 11","law":"bases","url":"https://www.correos.com/wp-content/uploads/2022/10/PRIMER-DESARROLLO_14102022.pdf","quote":"TEMA 11. Internacionalización y Aduanas."}]},{"text":"Así lo define el art. 3.6.","refs":[{"ref":"Art. 3.6 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"correo con origen o destino en otro Estado miembro de la Unión Europea o un país tercero."}]},{"text":"El art. 21.1 menciona nacionales y transfronterizos.","refs":[{"ref":"Art. 21.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"envíos postales nacionales y transfronterizos en régimen ordinario"}]},{"text":"La página de recibir lo advierte.","refs":[{"ref":"IVA comercio electrónico","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"tus compras fuera de la Unión Europea estarán sujetas al pago del IVA de importación"}]},{"text":"La página oficial de recibir lo explica.","refs":[{"ref":"Tramitación aduanera","law":"recibir","url":"https://www.correos.es/es/es/particulares/recibir","quote":"todas las mercancías, incluso las compradas por internet, pueden estar sujetas a restricciones y al pago de importes aduaneros y de gestión"}]},{"text":"El art. 6.4 salva la inspección aduanera.","refs":[{"ref":"Art. 6.4 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"de control reconocidas legalmente a determinados funcionarios en el marco del ejercicio de sus funciones de inspección, como las sanitarias, aduaneras"}]},{"text":"La web oficial lo explica.","refs":[{"ref":"Zonas internacionales","law":"enviar","url":"https://www.correos.es/es/es/particulares/enviar","quote":"Las zonas internacionales agrupan por sectores los diferentes países a los que puedes realizar envíos con Correos."}]},{"text":"La página de Citypaq pone esa limitación.","refs":[{"ref":"Canarias y aduana","law":"citypaq","url":"https://www.correos.es/es/es/particulares/recibir/nuestros-puntos-de-entrega-y-recogida/citypaq","quote":"las taquillas de Citypaq de Canarias no admiten envíos cuyo contenido de mercancías esté sujeta a tratamientos o pago de importes aduaneros"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139', null, null, null, null
  from public.topics t where t.slug = 'correos-11-internacional-aduanas'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);
insert into public.sources (title, url, kind, publisher, published_on) values ('Ley Orgánica 3/2018, de Protección de Datos Personales y garantía de los derechos digitales (BOE)', 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673', 'boe'::public.source_kind, 'Agencia Estatal Boletín Oficial del Estado', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('correos-12-cumplimiento', 'Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('correos-personal-laboral') and t.slug = 'correos-12-cumplimiento' on conflict do nothing;
insert into public.topic_notes as n (topic_id, locale, outline, key_ideas, glossary, amendments, lessons, source_id, source_url, page_from, page_to, key_ideas_page, review_note)
select t.id, 'es', '[{"n":"1","title":"Art. 5.1 LOPDGDD"},{"n":"2","title":"Art. 5.3 LOPDGDD"},{"n":"3","title":"Art. 6.1 LOPDGDD"},{"n":"4","title":"Art. 7.1 LOPDGDD"},{"n":"5","title":"Art. 7.1 Ley 43/2010"},{"n":"6","title":"Art. 1.1 Ley 10/2010"},{"n":"7","title":"Art. 2.1.j Ley 10/2010"},{"n":"8","title":"Art. 1.2.a Ley 10/2010"},{"n":"9","title":"Art. 1 Ley 19/2013"},{"n":"10","title":"Anexo III, tema 12"},{"n":"11","title":"Art. 5 Ley 43/2010"},{"n":"12","title":"Art. 6.3 LOPDGDD"}]'::jsonb, '["Art. 5.1 LOPDGDD: «Los responsables y encargados del tratamiento de datos así como todas las personas que intervengan en cualquier fase de este estarán sujetas al deber de confidencialidad»","Art. 5.3 LOPDGDD: «Las obligaciones establecidas en los apartados anteriores se mantendrán aun cuando hubiese finalizado la relación del obligado con el responsable o encargado del tratamiento.»","Art. 6.1 LOPDGDD: «toda manifestación de voluntad libre, específica, informada e inequívoca por la que este acepta, ya sea mediante una declaración o una clara acción afirmativa, el tratamiento de datos personales que le conciernen.»","Art. 7.1 LOPDGDD: «únicamente podrá fundarse en su consentimiento cuando sea mayor de catorce años.»","Art. 7.1 Ley 43/2010: «los operadores que presten servicios postales no podrían facilitar ningún dato relativo a la existencia del envío postal»","Art. 1.1 Ley 10/2010: «la protección de la integridad del sistema financiero y de otros sectores de actividad económica mediante el establecimiento de obligaciones de prevención del blanqueo de capitales y de la financiación del terrorismo.»","Art. 2.1.j Ley 10/2010: «Los servicios postales respecto de las actividades de giro o transferencia.»","Art. 1.2.a Ley 10/2010: «La conversión o la transferencia de bienes, a sabiendas de que dichos bienes proceden de una actividad delictiva»","Art. 1 Ley 19/2013: «ampliar y reforzar la transparencia de la actividad pública, regular y garantizar el derecho de acceso a la información relativa a aquella actividad y establecer las obligaciones de buen gobierno»","Anexo III, tema 12: «TEMA 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad.»","Art. 5 Ley 43/2010: «de conformidad con lo dispuesto en los artículos 18.3 y 55.2 de la Constitución Española»","Art. 6.3 LOPDGDD: «No podrá supeditarse la ejecución del contrato a que el afectado consienta el tratamiento de los datos personales para finalidades que no guarden relación con el mantenimiento, desarrollo o control de la relación contractual.»","Art. 7.2 Ley 43/2010: «el deber de secreto de los de carácter personal, la confidencialidad de la información transmitida o almacenada y la protección de la intimidad.»","Art. 1.2 párrafo final: «Se considerará que hay blanqueo de capitales aun cuando las actividades que hayan generado los bienes se hubieran desarrollado en el territorio de otro Estado.»","Art. 5.2 LOPDGDD: «será complementaria de los deberes de secreto profesional de conformidad con su normativa aplicable.»","Art. 6.2 Ley 43/2010: «abiertos por resolución motivada de la autoridad judicial conforme a la ley.»"]'::jsonb, '[]'::jsonb, '[]'::jsonb, '[{"n":"1","title":"Tema 12. Normas de cumplimiento: Protección de datos. Prevención de Blanqueo de Capitales. Compromiso ético y transparencia. Seguridad de la Información y Ciberseguridad","blocks":[{"text":"El art. 5.1 remite al art. 5.1.f RGPD.","refs":[{"ref":"Art. 5.1 LOPDGDD","law":"lopdgdd","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673","quote":"Los responsables y encargados del tratamiento de datos así como todas las personas que intervengan en cualquier fase de este estarán sujetas al deber de confidencialidad"}]},{"text":"El art. 5.3 prolonga el deber.","refs":[{"ref":"Art. 5.3 LOPDGDD","law":"lopdgdd","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673","quote":"Las obligaciones establecidas en los apartados anteriores se mantendrán aun cuando hubiese finalizado la relación del obligado con el responsable o encargado del tratamiento."}]},{"text":"El art. 6.1 reproduce la definición del RGPD.","refs":[{"ref":"Art. 6.1 LOPDGDD","law":"lopdgdd","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673","quote":"toda manifestación de voluntad libre, específica, informada e inequívoca por la que este acepta, ya sea mediante una declaración o una clara acción afirmativa, el tratamiento de datos personales que le conciernen."}]},{"text":"El art. 7.1 fija 14 años, con excepciones legales.","refs":[{"ref":"Art. 7.1 LOPDGDD","law":"lopdgdd","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673","quote":"únicamente podrá fundarse en su consentimiento cuando sea mayor de catorce años."}]},{"text":"El art. 7.1 protege esos datos del envío.","refs":[{"ref":"Art. 7.1 Ley 43/2010","law":"l43","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-20139","quote":"los operadores que presten servicios postales no podrían facilitar ningún dato relativo a la existencia del envío postal"}]},{"text":"El art. 1.1 fija ese objeto.","refs":[{"ref":"Art. 1.1 Ley 10/2010","law":"lbc","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737","quote":"la protección de la integridad del sistema financiero y de otros sectores de actividad económica mediante el establecimiento de obligaciones de prevención del blanqueo de capitales y de la financiación del terrorismo."}]},{"text":"El art. 2.1.j limita esa sujeción al giro o transferencia.","refs":[{"ref":"Art. 2.1.j Ley 10/2010","law":"lbc","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737","quote":"Los servicios postales respecto de las actividades de giro o transferencia."}]},{"text":"El art. 1.2.a describe esa conducta.","refs":[{"ref":"Art. 1.2.a Ley 10/2010","law":"lbc","url":"https://www.boe.es/buscar/act.php?id=BOE-A-2010-6737","quote":"La conversión o la transferencia de bienes, a sabiendas de que dichos bienes proceden de una actividad delictiva"}]}]}]'::jsonb, (select id from public.sources where url = 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673'), 'https://www.boe.es/buscar/act.php?id=BOE-A-2018-16673', null, null, null, null
  from public.topics t where t.slug = 'correos-12-cumplimiento'
on conflict (topic_id, locale) do update
   set outline = excluded.outline, key_ideas = excluded.key_ideas, glossary = excluded.glossary,
       amendments = excluded.amendments, lessons = excluded.lessons, source_id = excluded.source_id, source_url = excluded.source_url,
       page_from = excluded.page_from, page_to = excluded.page_to, key_ideas_page = excluded.key_ideas_page
 where (n.outline, n.key_ideas, n.glossary, n.amendments, n.lessons)
       is distinct from (excluded.outline, excluded.key_ideas, excluded.glossary, excluded.amendments, excluded.lessons);

-- Orden del temario según el Anexo III
update public.exam_body_topics e
   set order_index = v.ord
  from public.exam_bodies b, public.topics t,
       (values
         ('correos-01-marco-normativo', 1),
         ('correos-02-personas-igualdad-prl', 2),
         ('correos-03-comunicacion-paqueteria', 3),
         ('correos-04-oficinas-financieros', 4),
         ('correos-05-nuevos-negocios', 5),
         ('correos-06-herramientas', 6),
         ('correos-07-admision', 7),
         ('correos-08-tratamiento-transporte', 8),
         ('correos-09-distribucion-entrega', 9),
         ('correos-10-cliente-calidad', 10),
         ('correos-11-internacional-aduanas', 11),
         ('correos-12-cumplimiento', 12)
       ) as v(slug, ord)
 where e.exam_body_id = b.id and e.topic_id = t.id
   and b.slug = 'correos-personal-laboral' and t.slug = v.slug;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select v.slug, v.type::public.product_type, 'draft', v.title, v.title_ca, v.descr, v.descr_ca,
       b.id, v.free, true, v.config::jsonb
  from (values
    ('correos-temario-test-2022', 'question_pack', false,
     'Correos · Temario de 12 temas (test)',
     'Correus · Temari de 12 temes (test)',
     'Preguntas tipo test de los 12 temas del Anexo III de la última convocatoria de personal laboral fijo, con la cita de la fuente oficial en cada corrección.',
     'Preguntes tipus test dels 12 temes de l''annex III, amb la cita de la font oficial a cada correcció.',
     '{"topic_prefix":"correos-","locale":"es"}'),
    ('correos-simulacro-2022', 'mock_exam', false,
     'Correos · Simulacro del test (formato de la última convocatoria)',
     'Correus · Simulacre del test (format de l''última convocatòria)',
     '100 preguntas de temario en 110 minutos, sin penalización por error, como la prueba de la convocatoria de 2022. El mínimo de aquella convocatoria fue 55 aciertos en Reparto/Agente y 60 en Atención al Cliente. Formato de referencia: la siguiente convocatoria aún no tiene bases a 28/12/2026.',
     '100 preguntes de temari en 110 minuts, sense penalització, com la prova de la convocatòria de 2022. Format de referència: la convocatòria següent encara no té bases a 28/12/2026.',
     '{"questions":100,"minutes":110,"penalty":0,"pass_mark":5.5,"max_mark":10,"topic_prefix":"correos-","locale":"es"}'),
    ('correos-simulacro-psicotecnicos-2022', 'mock_exam', false,
     'Correos · Simulacro de psicotécnicos (orientativo)',
     'Correus · Simulacre de psicotècnics (orientatiu)',
     '10 preguntas psicotécnicas, como las 10 que incluía el test de la última convocatoria. Las bases no detallan tipos ni un tiempo propio: este formato es orientativo y no resta por error.',
     '10 preguntes psicotècniques, com les 10 de l''última convocatòria. Format orientatiu, sense penalització.',
     '{"questions":10,"minutes":15,"penalty":0,"pass_mark":0,"max_mark":10,"item_types":{"series":3,"numeric":3,"analogies":2,"attention":2},"locale":"es"}')
  ) as v(slug, type, free, title, title_ca, descr, descr_ca, config)
  cross join public.exam_bodies b
 where b.slug = 'correos-personal-laboral'
on conflict (slug) do update set config = excluded.config, description = excluded.description,
                                 description_ca = excluded.description_ca;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'correos-temas-gratis', 'question_pack', 'published',
       'Correos · Personal laboral · 3 temas gratis',
       'Correus · Personal laboral · 3 temes gratis',
       'Preguntas tipo test de los 3 primeros temas, con explicación y fuente, para empezar a practicar gratis.',
       'Preguntes tipus test dels 3 primers temes, amb explicació i font, per començar a practicar gratis.',
       b.id, true, true,
       '{"topic_slugs":["correos-01-marco-normativo","correos-02-personas-igualdad-prl","correos-03-comunicacion-paqueteria"],"locale":"es"}'::jsonb,
       now()
  from public.exam_bodies b where b.slug = 'correos-personal-laboral'
on conflict (slug) do update set config = excluded.config, is_free = true, status = 'published';

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'correos-premium', 'subscription', 'published',
       'Premium · Correos · Personal laboral', 'Premium · Correus · Personal laboral',
       'Todo lo de Correos: temario de 12 temas, test, psicotécnicos, simulacros, repaso de errores y plan semanal. Cancela cuando quieras.',
       'Tot el de Correus: temari de 12 temes, test, psicotècnics, simulacres, repàs d''errors i pla setmanal. Cancel·la quan vulguis.',
       b.id, false, false, '{}'::jsonb, now()
  from public.exam_bodies b where b.slug = 'correos-personal-laboral'
on conflict (slug) do nothing;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config)
select v.slug, 'bundle', 'draft', v.title, v.title_ca, v.descr, v.descr_ca, b.id, false, false, '{"attempts":10}'::jsonb
  from (values
    ('correos-10-simulacros', 'Correos · 10 simulacros', 'Correus · 10 simulacres',
     '10 intentos de simulacro del test, a tu ritmo y sin suscripción.',
     '10 intents de simulacre del test, al teu ritme i sense subscripció.'),
    ('correos-10-psicotecnicos', 'Correos · 10 simulacros de psicotécnicos', 'Correus · 10 simulacres de psicotècnics',
     '10 intentos del simulacro de psicotécnicos, sin suscripción.',
     '10 intents del simulacre de psicotècnics, sense subscripció.')
  ) as v(slug, title, title_ca, descr, descr_ca)
  cross join public.exam_bodies b
 where b.slug = 'correos-personal-laboral'
on conflict (slug) do nothing;

insert into public.product_items (product_id, position, child_product_id)
select p.id, 1, c.id
  from public.products p, public.products c
 where (p.slug = 'correos-10-simulacros' and c.slug = 'correos-simulacro-2022')
    or (p.slug = 'correos-10-psicotecnicos' and c.slug = 'correos-simulacro-psicotecnicos-2022')
on conflict do nothing;

-- Precios ya publicados para el resto de oposiciones (DEC-007): no se cambian tarifas.
insert into public.product_prices (product_id, amount_cents, billing_interval)
select p.id, v.cents, v.intv
  from (values ('correos-premium', 1299, 'month'), ('correos-premium', 7999, 'year'),
               ('correos-10-simulacros', 999, null), ('correos-10-psicotecnicos', 699, null)) v(slug, cents, intv)
  join public.products p on p.slug = v.slug
 where not exists (select 1 from public.product_prices x
                    where x.product_id = p.id and x.active
                      and x.billing_interval is not distinct from v.intv);

-- Publica preguntas y fichas si hay titular (mismo patrón que el resto de oposiciones).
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
    raise notice 'No hay persona titular: las preguntas y fichas quedan en borrador.';
    return;
  end if;
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_owner, 'role', 'authenticated')::text, true);
  perform set_config('app.review_comment', 'Lote: Correos personal laboral (28/12/2026)', true);
  for v_slug in select slug from public.topics where slug like 'correos-%' order by slug loop
    perform public.review_topic_batch(v_slug, 'approved', true);
    v_q := v_q + public.review_topic_batch(v_slug, 'published', true);
    perform public.review_topic_notes(v_slug, 'approved');
    v_n := v_n + public.review_topic_notes(v_slug, 'published');
  end loop;
  perform public.log_admin_action('content.publish_exam', 'exam_bodies', 'correos-personal-laboral',
    jsonb_build_object('questions', v_q, 'notes', v_n,
                       'motivo', 'Lanzamiento de la oposición a disponible (28/12/2026)'));
  perform set_config('app.review_comment', '', true);
  perform set_config('request.jwt.claims', '', true);
  raise notice 'Correos: % preguntas y % fichas publicadas', v_q, v_n;
end $$;

update public.products
   set status = 'published', published_at = coalesce(published_at, now())
 where slug in ('correos-temario-test-2022', 'correos-simulacro-2022',
                'correos-simulacro-psicotecnicos-2022', 'correos-10-simulacros',
                'correos-10-psicotecnicos')
   and status <> 'published'
   and exists (select 1 from public.questions q
                 join public.topics t on t.id = q.topic_id
                where t.slug like 'correos-%' and q.status = 'published');

commit;
