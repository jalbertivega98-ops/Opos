-- Auxiliar del Estado · bases de la oferta de 2026 (BOE-A-2026-24839, 26/11/2026, anexo I):
-- el ejercicio único pasa de 90 a 110 minutos. Formato igual: parte 1 (30 Bloque I + 30
-- psicotécnicas), parte 2 (50 Bloque II), error −1/3, cada parte 0-50 con mínimo 25.
-- Solo cambia el simulacro completo; las réplicas de 2024 y 2026 siguen con 90 minutos
-- porque repiten exámenes que duraron 90. Idempotente.

update public.products
   set config = jsonb_set(config, '{minutes}', '110'::jsonb),
       title = 'Auxiliar del Estado · Simulacro completo del ejercicio único (110 min)',
       title_ca = 'Auxiliar de l''Estat · Simulacre complet de l''exercici únic (110 min)',
       description = 'Como el examen de la oferta de 2026 (BOE-A-2026-24839): parte 1 con 30 preguntas del Bloque I (repartidas por tema como en 2022-2026) y 30 psicotécnicos (8 verbales y 22 numéricos y de tablas), parte 2 con 50 del Bloque II, todo en 110 minutos. Cada error resta 1/3. Nota por partes con los cortes de la convocatoria anterior (29 y 21,33); el corte cambia cada año con las plazas.',
       description_ca = 'Com l''examen de l''oferta del 2026 (BOE-A-2026-24839): part 1 amb 30 preguntes del Bloc I i 30 psicotècnics, part 2 amb 50 del Bloc II, tot en 110 minuts. Cada error resta 1/3. Nota per parts amb els talls de la convocatòria anterior (29 i 21,33).'
 where slug = 'age-aux-simulacro-completo-2026'
   and (config->>'minutes')::int is distinct from 110;

-- Temario nuevo del Bloque II (II.11 Teams y OneDrive; II.12 asistentes de IA): 28 preguntas en BORRADOR con cita literal de la fuente oficial (soporte de Microsoft, INCIBE y Reglamento de IA). Generado con scripts/content/to-sql.mjs.
begin;
-- Lote age-aux-b2-11-outlook-ms_onedrive_compartir-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Microsoft Soporte · Compartir archivos y carpetas en Microsoft OneDrive', 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive', 'web_oficial'::public.source_kind, 'Microsoft (documentación oficial)', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('age-aux-b2-11-outlook', 'II.11 Correo electrónico: Outlook 365') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('auxiliar-administrativo-estado') and t.slug = 'age-aux-b2-11-outlook' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según Microsoft, los archivos que se guardan en OneDrive:', 'Los archivos de OneDrive son privados hasta que se comparten; después se puede agregar personas o enviar un vínculo y elegir qué pueden hacer.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 1, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Compartir en OneDrive · Privacidad por defecto', 'Los archivos de OneDrive son privados hasta que los comparta.', null, '01fa144987fd4450d6adf311df3803e694e388398cef1468e76e9c4aa14c504f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '01fa144987fd4450d6adf311df3803e694e388398cef1468e76e9c4aa14c504f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Son visibles para toda la organización por defecto.', false), ('B', 'Son privados hasta que se comparten.', true), ('C', 'Se comparten automáticamente con los contactos de Outlook.', false), ('D', 'Son públicos si están en la carpeta Documentos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En OneDrive para el trabajo o la escuela, ¿qué permiso permite a los usuarios ver el archivo o la carpeta sin realizar cambios?', '«Puede ver» permite ver sin realizar cambios; «Puede editar» permite ver y cambiar; «Puede revisar» permite sugerir cambios en los tipos de archivo admitidos.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 1, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Compartir en OneDrive · Permiso «Puede ver»', 'Puede ver permite a los usuarios ver el archivo o la carpeta sin realizar cambios.', null, '8bdeef06bd68212dcf4778372616a1bbc6d00e6cfc943566ae28e2ecf856d610', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '8bdeef06bd68212dcf4778372616a1bbc6d00e6cfc943566ae28e2ecf856d610')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede editar.', false), ('B', 'Puede revisar.', false), ('C', 'Propietario.', false), ('D', 'Puede ver.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En OneDrive para el trabajo o la escuela, el permiso «Puede revisar» permite a los usuarios:', '«Puede revisar» permite sugerir cambios en tipos de archivo admitidos, como Word. Ver sin descargar corresponde a «No se puede descargar».', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Compartir en OneDrive · Permiso «Puede revisar»', 'Puede revisar permite a los usuarios sugerir cambios en los tipos de archivo admitidos, como los documentos de Word.', null, '634d920f66e4c68e6f61961e94f80b02f60cc8bb3790a9635ab1a12a72bfa4d5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '634d920f66e4c68e6f61961e94f80b02f60cc8bb3790a9635ab1a12a72bfa4d5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Ver el archivo sin poder descargarlo.', false), ('B', 'Copiar, mover y eliminar elementos de la carpeta.', false), ('C', 'Sugerir cambios en los tipos de archivo admitidos, como los documentos de Word.', true), ('D', 'Cambiar quién tiene acceso al archivo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En una carpeta compartida de OneDrive, quien tiene el permiso «Puede editar» puede además:', '«Puede editar» permite ver y cambiar; en una carpeta compartida también copiar, mover, cambiar el nombre, compartir y eliminar elementos a los que se tiene acceso.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Compartir en OneDrive · Permiso «Puede editar» en carpetas', 'En una carpeta compartida, también pueden copiar, mover, cambiar el nombre, compartir y eliminar elementos a los que tienen acceso.', null, '2b5218a0e32644ab767536468479a82ae2d377e81540d339e9fdd1f3e98007a6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '2b5218a0e32644ab767536468479a82ae2d377e81540d339e9fdd1f3e98007a6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Copiar, mover, cambiar el nombre, compartir y eliminar elementos a los que tiene acceso.', true), ('B', 'Solo ver los archivos, sin cambiarlos.', false), ('C', 'Solo sugerir cambios que el propietario debe aceptar.', false), ('D', 'Ver los archivos, pero no descargarlos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al compartir con «Copiar vínculo» en OneDrive, la opción «Cualquiera» permite que:', '«Cualquiera» permite abrir el elemento sin iniciar sesión a cualquiera que reciba el vínculo, también a personas externas o a quienes se lo reenvíen.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Copiar vínculo · Opción «Cualquiera»', 'Cualquiera permite que cualquier persona que reciba el vínculo abra el elemento sin iniciar sesión.', null, '7aadf9f2bf7575e57605e220edae74903e410bad007be459bb92f7b973044139', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '7aadf9f2bf7575e57605e220edae74903e410bad007be459bb92f7b973044139')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo las personas de la organización abran el elemento.', false), ('B', 'Cualquier persona que reciba el vínculo abra el elemento sin iniciar sesión, aunque sea de fuera de la organización.', true), ('C', 'Solo las personas que ya tenían acceso usen el vínculo.', false), ('D', 'Solo los destinatarios del correo original abran el elemento tras iniciar sesión.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En OneDrive, las fechas de expiración y las contraseñas se pueden aplicar:', 'Las fechas de expiración y las contraseñas se aplican a los vínculos adicionales admitidos, no al vínculo principal.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 3, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Vínculos adicionales · Fecha de expiración y contraseña', 'Las fechas de expiración y las contraseñas se aplican a los vínculos adicionales admitidos, no al vínculo principal.', null, 'fc28fa755a01b4da0a31f5aede8a0a71d0abc899dad83d6595d2f84669319d7a', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'fc28fa755a01b4da0a31f5aede8a0a71d0abc899dad83d6595d2f84669319d7a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo al vínculo principal del archivo.', false), ('B', 'A cualquier vínculo, incluido el principal.', false), ('C', 'Solo a las carpetas, nunca a los archivos.', false), ('D', 'A los vínculos adicionales admitidos, no al vínculo principal.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En OneDrive, si una persona tiene acceso a un archivo por varios orígenes (acceso directo, grupo, vínculo…), ¿qué permiso conserva?', 'Una persona mantiene el permiso máximo que tiene por cualquier origen; por eso cambiar su permiso directo a «Puede ver» no impide que edite si un vínculo le da «Puede editar».', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 3, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/onedrive/share-files-and-folders-in-microsoft-onedrive'), 'Administrar permisos · Permiso máximo', 'Una persona mantiene el permiso máximo que tiene a través de cualquier origen', null, '3aa3d28c4b1fd41f2b2eea6231ac781abf1fbca543cf2ca794449a42608099b1', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '3aa3d28c4b1fd41f2b2eea6231ac781abf1fbca543cf2ca794449a42608099b1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El permiso que se le haya dado de forma directa.', false), ('B', 'El permiso más restrictivo de todos.', false), ('C', 'El último permiso que se le haya concedido.', false), ('D', 'El permiso máximo que tenga a través de cualquier origen.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
-- Lote age-aux-b2-11-outlook-ms_teams_canales-v1 (7 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Microsoft Soporte · Crear un canal estándar, privado o compartido en Microsoft Teams', 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams', 'web_oficial'::public.source_kind, 'Microsoft (documentación oficial)', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('age-aux-b2-11-outlook', 'II.11 Correo electrónico: Outlook 365') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('auxiliar-administrativo-estado') and t.slug = 'age-aux-b2-11-outlook' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Microsoft Teams, ¿qué tipo de canal está abierto a todos los miembros del equipo?', 'Según el soporte de Microsoft, un canal estándar está abierto a todos los miembros y otros usuarios pueden buscar cualquier cosa que se publique. A un canal privado solo acceden sus propietarios o miembros.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 1, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Tipos de canales · Canal estándar', 'Un canal estándar está abierto a todos los miembros y otros usuarios pueden buscar cualquier cosa que se publique.', null, 'a8e3e17e42b6591cf981956cc9aa07ca4d97727c5cf6f8f5247d515d2ff1e051', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a8e3e17e42b6591cf981956cc9aa07ca4d97727c5cf6f8f5247d515d2ff1e051')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El canal privado.', false), ('B', 'El canal estándar.', true), ('C', 'El canal compartido.', false), ('D', 'El canal de anuncios.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Microsoft Teams, ¿quién puede acceder a un canal privado?', 'Solo los propietarios o miembros del canal privado pueden acceder a él. Cada persona que se agregue debe ser primero miembro del equipo.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Tipos de canales · Canal privado', 'Solo los propietarios o miembros del canal privado pueden acceder a él.', null, 'e71248d40e9cf89b353b595a15b5716539b25745bacb35a32ab55e9198f924b6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e71248d40e9cf89b353b595a15b5716539b25745bacb35a32ab55e9198f924b6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Todos los miembros del equipo que lo contiene.', false), ('B', 'Cualquier usuario de la organización que conozca el nombre del canal.', false), ('C', 'Solo el administrador de TI de la organización.', false), ('D', 'Solo los propietarios o miembros del canal privado.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Si en Microsoft Teams necesita trabajar en un canal con personas ajenas a su organización, ¿qué tipo de canal debe usar?', 'Con un canal compartido se puede trabajar con usuarios ajenos al equipo o a la organización, además de con usuarios internos. Las personas de fuera de la organización solo pueden ser miembros de un canal compartido.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Tipos de canales · Canal compartido', 'Con un canal compartido, puede trabajar con usuarios ajenos al equipo o a la organización, así como con usuarios internos.', null, '044699872ebf38d39b48453c2aeb104fd3f3bcaf6596cbb9fa08904ff648d57e', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '044699872ebf38d39b48453c2aeb104fd3f3bcaf6596cbb9fa08904ff648d57e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un canal estándar.', false), ('B', 'Un canal privado.', false), ('C', 'Un canal compartido.', true), ('D', 'Un chat de reunión.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el soporte de Microsoft, ¿quién puede crear canales compartidos en Microsoft Teams?', 'Solo los propietarios del equipo pueden crear canales compartidos; quien lo crea se convierte en propietario del canal.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 3, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Tipos de canales · Quién crea canales compartidos', 'Solo los propietarios del equipo pueden crear canales compartidos.', null, 'd07f82050fc1df44078df50f3069f2aa959b97fe36ab08fe66e867d991f7fefe', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'd07f82050fc1df44078df50f3069f2aa959b97fe36ab08fe66e867d991f7fefe')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los propietarios del equipo.', true), ('B', 'Cualquier miembro del equipo.', false), ('C', 'Cualquier invitado externo del equipo.', false), ('D', 'Solo los miembros de un canal privado.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Microsoft Teams, un canal privado puede tener varios propietarios y hasta:', 'Un canal privado puede tener varios propietarios y hasta 250 miembros. El número 30 es el máximo de canales privados durante la vida de un equipo, y 1000 el de canales en total.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 3, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Canal privado · Número máximo de miembros', 'Su canal privado puede tener varios propietarios y hasta 250 miembros.', null, '9deca3fcd858cea971e129884dea22f90b8dcab2e53641d0bac634a3eec8bf1f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9deca3fcd858cea971e129884dea22f90b8dcab2e53641d0bac634a3eec8bf1f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '30 miembros.', false), ('B', '250 miembros.', true), ('C', '1000 miembros.', false), ('D', '150 miembros.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Microsoft Teams, ¿en qué plazo se puede restaurar un canal eliminado?', 'Los canales se pueden restaurar en un plazo de 30 días, y en ese periodo no se pueden crear canales nuevos con el mismo nombre.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Eliminar un canal · Restauración', 'Los canales se pueden restaurar en un plazo de 30 días', null, 'c70ff5fcb4f121bcbe0e8c8a9d2b4d50c0c1c283e30021bb501e160400b9e93c', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c70ff5fcb4f121bcbe0e8c8a9d2b4d50c0c1c283e30021bb501e160400b9e93c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En un plazo de 7 días.', false), ('B', 'En un plazo de 90 días.', false), ('C', 'No se puede restaurar.', false), ('D', 'En un plazo de 30 días.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al crear un nuevo equipo o un nuevo canal privado en Microsoft Teams, se crea automáticamente:', 'Según Microsoft, al crear un equipo o un canal privado se crea automáticamente un sitio de grupo en SharePoint.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 3, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/teams-channels/create-a-standard-private-or-shared-channel-in-microsoft-teams'), 'Crear un equipo o canal privado · SharePoint', 'Al crear un nuevo equipo o un nuevo canal privado en Microsoft Teams, se crea automáticamente un sitio de grupo en SharePoint.', null, 'e8e68fe44e70353c244e67b7435caf8113bf180e758d000225c169892573ec14', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'e8e68fe44e70353c244e67b7435caf8113bf180e758d000225c169892573ec14')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un buzón compartido en Outlook.', false), ('B', 'Una carpeta personal en OneDrive de cada miembro.', false), ('C', 'Un sitio de grupo en SharePoint.', true), ('D', 'Un bloc de notas de OneNote para cada miembro.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
-- Lote age-aux-b2-11-outlook-ms_teams_chat_reunion-v1 (3 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Microsoft Soporte · Chatear en reuniones de Microsoft Teams', 'https://support.microsoft.com/es-es/teams/meetings/chat-in-microsoft-teams-meetings', 'web_oficial'::public.source_kind, 'Microsoft (documentación oficial)', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('age-aux-b2-11-outlook', 'II.11 Correo electrónico: Outlook 365') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('auxiliar-administrativo-estado') and t.slug = 'age-aux-b2-11-outlook' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En Microsoft Teams, los mensajes enviados en el chat antes de una reunión:', 'El soporte de Microsoft indica que los mensajes enviados en el chat antes de una reunión serán visibles para todos durante y después de la reunión.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/meetings/chat-in-microsoft-teams-meetings'), 'Chat de reunión · Antes de la reunión', 'Los mensajes enviados en el chat antes de una reunión serán visibles para todos durante y después de la reunión.', null, '99c9bcef203e1254a1d456b5aeaad5d9004f832735a19e622ea4a792bcc13101', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '99c9bcef203e1254a1d456b5aeaad5d9004f832735a19e622ea4a792bcc13101')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Serán visibles para todos durante y después de la reunión.', true), ('B', 'Se borran automáticamente al empezar la reunión.', false), ('C', 'Solo los ve el organizador de la reunión.', false), ('D', 'Solo se ven si se guardan como archivo adjunto.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En las reuniones periódicas de Microsoft Teams, el chat de la reunión:', 'Para las reuniones periódicas, el chat continúa de una reunión a la siguiente, y los participantes tienen acceso a los mensajes de reuniones anteriores.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/meetings/chat-in-microsoft-teams-meetings'), 'Chat en reuniones periódicas', 'Para las reuniones periódicas, el chat continúa de una reunión a la siguiente.', null, '892588dc080e5f80eddce696b5487cab6b6f8723855e123a13d8a6f29343b021', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '892588dc080e5f80eddce696b5487cab6b6f8723855e123a13d8a6f29343b021')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Continúa de una reunión a la siguiente.', true), ('B', 'Se crea uno nuevo y vacío en cada reunión.', false), ('C', 'Solo está disponible durante la primera reunión de la serie.', false), ('D', 'Se archiva en OneDrive al terminar cada reunión.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En una reunión de canal de Microsoft Teams, ¿quién puede ver y escribir en el chat de la reunión?', 'En las reuniones de canal, todos los miembros del canal pueden ver y agregar a la conversación del chat, asistan o no; quienes no forman parte del canal no pueden usar el chat.', 'age_aux_b2_11_outlook', (select id from public.topics where slug = 'age-aux-b2-11-outlook'), 3, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/teams/meetings/chat-in-microsoft-teams-meetings'), 'Chat en reuniones de canal', 'En las reuniones de canal, todos los miembros del canal pueden ver y agregar a la conversación del chat, independientemente de si asisten a la reunión o no.', null, '44efe8c99820be8150e183cdb973603507cab788dc9377841c336cd48e4e987f', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '44efe8c99820be8150e183cdb973603507cab788dc9377841c336cd48e4e987f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo quienes se hayan unido a la reunión.', false), ('B', 'Solo el organizador y los moderadores.', false), ('C', 'Todos los miembros del canal, asistan o no a la reunión.', true), ('D', 'Cualquier invitado a la reunión, aunque no pertenezca al canal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
-- Lote age-aux-b2-12-internet-eu_ria-v1 (1 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Reglamento (UE) 2024/1689, de inteligencia artificial (arts. 3 y 50)', 'https://eur-lex.europa.eu/legal-content/ES/TXT/HTML/?uri=CELEX:32024R1689', 'web_oficial'::public.source_kind, 'Unión Europea · EUR-Lex (DO L, 12.7.2024)', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('age-aux-b2-12-internet', 'II.12 La red Internet y los navegadores') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('auxiliar-administrativo-estado') and t.slug = 'age-aux-b2-12-internet' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'El Reglamento (UE) 2024/1689 de inteligencia artificial llama «ultrasuplantación» a:', 'El art. 3.60 del Reglamento de IA define la ultrasuplantación («deepfake») como contenido de imagen, audio o vídeo generado o manipulado por IA que puede inducir a pensar que es auténtico.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 3, 'es', true, (select id from public.sources where url = 'https://eur-lex.europa.eu/legal-content/ES/TXT/HTML/?uri=CELEX:32024R1689'), 'Art. 3.60 RIA · Ultrasuplantación', '«ultrasuplantación»: un contenido de imagen, audio o vídeo generado o manipulado por una IA que se asemeja a personas, objetos, lugares, entidades o sucesos reales y que puede inducir a una persona a pensar erróneamente que son auténticos o verídicos', null, '75f0f6324e92974e433bf4ab8ff527c325a42c24ed1495123d6ba219d9b91da7', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '75f0f6324e92974e433bf4ab8ff527c325a42c24ed1495123d6ba219d9b91da7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un ataque informático que suplanta la identidad de un banco mediante correo electrónico.', false), ('B', 'Un contenido de imagen, audio o vídeo generado o manipulado por una IA que se asemeja a personas, objetos o sucesos reales y puede hacer creer que es auténtico.', true), ('C', 'El uso de la contraseña de otra persona para entrar en su cuenta.', false), ('D', 'La copia no autorizada de un modelo de IA de uso general.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
-- Lote age-aux-b2-12-internet-incibe_ia_privacidad-v1 (6 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('INCIBE · Configuraciones de privacidad y recomendaciones en herramientas de IA (16/09/2026)', 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger', 'web_oficial'::public.source_kind, 'Instituto Nacional de Ciberseguridad (INCIBE)', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('age-aux-b2-12-internet', 'II.12 La red Internet y los navegadores') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('auxiliar-administrativo-estado') and t.slug = 'age-aux-b2-12-internet' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según INCIBE, ¿qué tipo de información se debe evitar introducir en las herramientas de inteligencia artificial?', 'INCIBE recomienda no introducir datos especialmente sensibles (contraseñas, banca, salud, documentación legal) ni datos personales de terceros.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 1, 'es', true, (select id from public.sources where url = 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger'), 'Herramientas de IA · Datos que no se deben introducir', 'es fundamental evitar introducir datos especialmente sensibles como contraseñas, información bancaria, datos de salud o documentación legal. Del mismo modo, tampoco se deben compartir datos personales de terceros.', null, '207dfffb678be0039016be1e52c2ea09dc6e8248c9e290a268d26047c1f3a471', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '207dfffb678be0039016be1e52c2ea09dc6e8248c9e290a268d26047c1f3a471')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo las fotografías, porque los textos no se almacenan.', false), ('B', 'Ninguna, porque son entornos privados equivalentes a un espacio personal.', false), ('C', 'Solo los datos de la propia persona usuaria, nunca los de terceros.', false), ('D', 'Contraseñas, información bancaria, datos de salud o documentación legal, y datos personales de terceros.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según INCIBE, desde el punto de vista de la seguridad, las herramientas de IA deben considerarse:', 'INCIBE señala como error habitual creer que son entornos privados: deben considerarse servicios en la nube con sus propios riesgos.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 2, 'es', true, (select id from public.sources where url = 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger'), 'Herramientas de IA · Servicios en la nube', 'deben considerarse servicios en la nube con características propias y riesgos asociados.', null, 'ce1083bac969002d1745b84eedafa911a31b2c438261afd546b494f0b52610f5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'ce1083bac969002d1745b84eedafa911a31b2c438261afd546b494f0b52610f5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entornos privados equivalentes a un espacio personal.', false), ('B', 'Programas locales que no envían información fuera del equipo.', false), ('C', 'Servicios en la nube con características propias y riesgos asociados.', true), ('D', 'Herramientas sin riesgos si se usan desde el trabajo.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Sustituir nombres o referencias reales por datos ficticios antes de usar una herramienta de IA es una práctica que INCIBE denomina:', 'INCIBE recomienda anonimizar la información sustituyendo nombres o referencias reales por datos ficticios, proceso que denomina seudonimización.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 2, 'es', true, (select id from public.sources where url = 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger'), 'Herramientas de IA · Seudonimización', 'Una práctica recomendable es anonimizar la información, sustituyendo nombres o referencias reales por datos ficticios. Este proceso, conocido como seudonimización', null, '5c1d707b1cd580ac4ab1c114e4a9ea551e015db3ada6a0bc1c852da6dd190432', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5c1d707b1cd580ac4ab1c114e4a9ea551e015db3ada6a0bc1c852da6dd190432')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Seudonimización.', true), ('B', 'Cifrado de extremo a extremo.', false), ('C', 'Autenticación en dos factores.', false), ('D', 'Ultrasuplantación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según INCIBE, borrar el historial de conversaciones de una herramienta de IA:', 'Borrar el historial elimina el acceso visible, pero no garantiza su eliminación inmediata de los sistemas internos; es útil, pero no sustituye a la prevención.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 3, 'es', true, (select id from public.sources where url = 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger'), 'Herramientas de IA · Borrar el historial', 'borrar el historial elimina el acceso visible a esas conversaciones desde la cuenta del usuario, pero no garantiza su eliminación inmediata de todos los sistemas internos del proveedor.', null, 'f6216889fcc215e80ac26e203728a94f73d732f1f8ea0ae462f5bbd12c8c0b71', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f6216889fcc215e80ac26e203728a94f73d732f1f8ea0ae462f5bbd12c8c0b71')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Elimina de forma inmediata y definitiva todos los datos en los sistemas del proveedor.', false), ('B', 'Impide que los datos se hayan usado antes para entrenar el modelo.', false), ('C', 'Solo es posible si se desactiva la autenticación en dos factores.', false), ('D', 'Elimina el acceso visible desde la cuenta, pero no garantiza la eliminación inmediata de todos los sistemas del proveedor.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Al conceder permisos (micrófono, cámara, archivos) a una aplicación de IA, INCIBE recomienda aplicar el principio de:', 'INCIBE recomienda el principio de mínimo privilegio: conceder únicamente los permisos imprescindibles para el funcionamiento de la herramienta.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 2, 'es', true, (select id from public.sources where url = 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger'), 'Herramientas de IA · Mínimo privilegio', 'es recomendable aplicar el principio de mínimo privilegio, es decir, conceder únicamente los permisos imprescindibles para el funcionamiento de la herramienta.', null, 'f4678bbeb1d55bbb418e33c55c6930853ae045fa4df0cce599cf5bc33929b4f3', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'f4678bbeb1d55bbb418e33c55c6930853ae045fa4df0cce599cf5bc33929b4f3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Máxima compatibilidad: todos los permisos para que funcione mejor.', false), ('B', 'Confianza por defecto en el proveedor.', false), ('C', 'Mínimo privilegio: solo los permisos imprescindibles para su funcionamiento.', true), ('D', 'Acceso total durante el periodo de prueba.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según INCIBE, la opción de que una herramienta de IA use la información para entrenar sus modelos:', 'Algunas plataformas permiten desactivar el uso de los datos para entrenamiento, y esa opción puede estar activada por defecto, así que conviene revisarla.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 2, 'es', true, (select id from public.sources where url = 'https://www.incibe.es/ciudadania/blog/configuraciones-de-privacidad-y-recomendaciones-en-herramientas-de-ia-como-proteger'), 'Herramientas de IA · Uso de datos para entrenamiento', 'Además, este tipo de opciones puede estar activado por defecto, por lo que conviene revisarlo de forma proactiva.', null, 'c065f35381131731c685db28ca83439e3cee0a783b50602157b8211803359c89', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'c065f35381131731c685db28ca83439e3cee0a783b50602157b8211803359c89')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Puede estar activada por defecto, por lo que conviene revisarla y desactivarla si se trabaja con información sensible.', true), ('B', 'Nunca está activada salvo que el usuario la active.', false), ('C', 'No se puede desactivar en ninguna herramienta.', false), ('D', 'Solo afecta a las imágenes, no a los textos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
-- Lote age-aux-b2-12-internet-ms_copilot_chat_faq-v1 (5 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Microsoft Soporte · Preguntas frecuentes sobre Microsoft Copilot Chat', 'https://support.microsoft.com/es-es/microsoft-365-copilot/frequently-asked-questions-about-microsoft-365-copilot-chat', 'web_oficial'::public.source_kind, 'Microsoft (documentación oficial)', null) on conflict (url) do nothing;
insert into public.topics (slug, title) values ('age-aux-b2-12-internet', 'II.12 La red Internet y los navegadores') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('auxiliar-administrativo-estado') and t.slug = 'age-aux-b2-12-internet' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según el soporte de Microsoft, Microsoft Copilot es:', 'Microsoft describe Copilot como el asistente de IA para el trabajo, disponible en Microsoft 365, Teams, Outlook y Edge.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 1, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/microsoft-365-copilot/frequently-asked-questions-about-microsoft-365-copilot-chat'), 'Copilot Chat · Qué es', 'Microsoft Copilot es el asistente de inteligencia artificial para el trabajo que puede ayudarle con tareas como lluvia de ideas, escribir, programar y buscar.', null, '05c390b3e186373f00e89249eb6287a34e86aa78b06c87a6db32775f1d915eec', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '05c390b3e186373f00e89249eb6287a34e86aa78b06c87a6db32775f1d915eec')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un antivirus integrado en Windows 11.', false), ('B', 'El asistente de inteligencia artificial para el trabajo que ayuda con tareas como lluvia de ideas, escribir, programar y buscar.', true), ('C', 'El sistema de copias de seguridad de OneDrive.', false), ('D', 'Un complemento de Excel para crear tablas dinámicas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según Microsoft, las respuestas de Copilot:', 'Microsoft advierte que la salida puede ser imprecisa u obsoleta y que Copilot proporciona referencias sobre el origen de la información para ayudar a comprobarla.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 1, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/microsoft-365-copilot/frequently-asked-questions-about-microsoft-365-copilot-chat'), 'Copilot Chat · Precisión de las respuestas', 'Para ayudarle a comprobar la información, Copilot proporciona referencias sobre el origen de la información.', null, '78ac818519e5e18c674df14496ec51d6afb5a7f05ce44e39b6be2403256e52b6', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '78ac818519e5e18c674df14496ec51d6afb5a7f05ce44e39b6be2403256e52b6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Son siempre exactas porque proceden de Microsoft 365.', false), ('B', 'Solo pueden contener errores si se usa en inglés.', false), ('C', 'Tienen validez oficial en la Administración.', false), ('D', 'Pueden ser imprecisas u obsoletas, por lo que conviene comprobarlas con las referencias que ofrece.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select '¿En qué se basa Microsoft Copilot para generar sus respuestas?', 'Copilot usa un modelo de lenguaje de gran tamaño (LLM) que imita el lenguaje natural basado en patrones de grandes cantidades de datos de entrenamiento.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/microsoft-365-copilot/frequently-asked-questions-about-microsoft-365-copilot-chat'), 'Copilot Chat · Modelo de lenguaje', 'Copilot usa un modelo de lenguaje de gran tamaño que imita el lenguaje natural basado en patrones de grandes cantidades de datos de entrenamiento.', null, 'a4dcf2b3a9e367d93f66c731fdcb1be070d3191aa5524e0444918a4ad085c7e5', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = 'a4dcf2b3a9e367d93f66c731fdcb1be070d3191aa5524e0444918a4ad085c7e5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En una base de datos de respuestas redactadas una a una por personas.', false), ('B', 'En las fórmulas de Excel del usuario.', false), ('C', 'En un modelo de lenguaje de gran tamaño que imita el lenguaje natural a partir de patrones de grandes cantidades de datos de entrenamiento.', true), ('D', 'En el historial del navegador del usuario.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'En una organización con Microsoft 365, ¿qué datos puede presentar Microsoft Copilot a cada usuario?', 'Copilot presenta solo los datos a los que cada persona puede acceder, usando los mismos controles de acceso que el resto de servicios de Microsoft 365.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 2, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/microsoft-365-copilot/frequently-asked-questions-about-microsoft-365-copilot-chat'), 'Copilot Chat · Acceso a datos', 'Microsoft Copilot presenta solo los datos a los que cada individuo puede acceder usando los mismos controles subyacentes para el acceso a datos utilizados en otros servicios de Microsoft 365.', null, '9e999a596e0c3803853c924e24c0b20815f9ed0132783eb0157f904fd6207f1d', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '9e999a596e0c3803853c924e24c0b20815f9ed0132783eb0157f904fd6207f1d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Solo los datos a los que ese usuario puede acceder, con los mismos controles de acceso de Microsoft 365.', true), ('B', 'Todos los datos de la organización, sin restricciones.', false), ('C', 'Solo datos públicos de Internet, nunca datos de la organización.', false), ('D', 'Los datos de cualquier usuario que esté conectado a la vez.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Según Microsoft, para obtener mejores resultados de Copilot Chat conviene que la indicación (prompt) sea:', 'Microsoft recomienda usar lenguaje natural y señala que cuanto más específica sea la indicación, mejor será el resultado.', 'age_aux_b2_12_internet', (select id from public.topics where slug = 'age-aux-b2-12-internet'), 1, 'es', true, (select id from public.sources where url = 'https://support.microsoft.com/es-es/microsoft-365-copilot/frequently-asked-questions-about-microsoft-365-copilot-chat'), 'Copilot Chat · Indicaciones', 'Cuanto más específica sea la indicación, mejor será el resultado.', null, '5f8e9e5c3b970124e50f4d293f2a1d8e87025d094b14aa88702188d087bd50ee', false
  where not exists (select 1 from public.questions where locale = 'es' and content_hash = '5f8e9e5c3b970124e50f4d293f2a1d8e87025d094b14aa88702188d087bd50ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Lo más corta posible, de una sola palabra.', false), ('B', 'Lo más específica posible.', true), ('C', 'Escrita siempre en inglés.', false), ('D', 'Escrita con comandos de programación.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('auxiliar-administrativo-estado');
commit;
