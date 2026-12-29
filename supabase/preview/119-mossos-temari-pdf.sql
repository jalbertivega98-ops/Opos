-- 119 · Temario completo de Mossos en PDF (28/12/2026, ADR-133; misma SQL que la migración 20261228000400): producto aparte del Premium, 24,99 € pago único.
-- El PDF no se guarda en ningún sitio: /api/descargas/<slug> lo genera al descargar con el contenido
-- PUBLICADO de los temas de config.pdf_topics (apuntes, idees força, glosario, esmenes y test con soluciones)
-- y los simulacros de config.pdf_mocks, solo si my_product_access dice que el alumno lo tiene.
-- * included_in_premium = false: el Premium no lo incluye (se vende aparte).
-- * config.pdf_topics y no topic_slugs: comprar el PDF NO abre los test de la web.
-- Si la oposición no existe (BD local sin catálogo), no crea nada. Idempotente.
begin;

insert into public.products (slug, type, status, title, title_ca, description, description_ca,
                             exam_body_id, is_free, included_in_premium, config, published_at)
select 'mossos-temari-complet-pdf', 'pdf', 'published',
       'Mossos d''Esquadra · Temario completo en PDF',
       'Mossos d''Esquadra · Temari complet en PDF',
       'Los 21 temas de la Guia d''estudi (àmbits A, B, C y D) en un PDF para imprimir, en catalán como el examen: apuntes con la página de la guía de cada idea, «Idees força» y glosario literales, esmenes oficiales, test de cada tema con soluciones explicadas, los 2 simulacros de examen con solucionario y una hoja de respuestas. Pago único, sin suscripción; lo descargas cuando quieras desde tu perfil, siempre con lo último revisado.',
       'Els 21 temes de la Guia d''estudi (àmbits A, B, C i D) en un PDF per imprimir, en català com l''examen: apunts amb la pàgina de la guia de cada idea, «Idees força» i glossari literals, esmenes oficials, test de cada tema amb solucions explicades, els 2 simulacres d''examen amb solucionari i un full de respostes. Pagament únic, sense subscripció; el descarregues quan vulguis des del teu perfil, sempre amb l''últim revisat.',
       b.id, false, false,
       jsonb_build_object(
         'kind', 'study_pdf',
         'exam_slug', 'mossos-esquadra',
         'locale', 'ca',
         'title', 'Mossos d''Esquadra',
         'source_title', 'Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26)',
         'source_url', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf',
         'penalty', 0.25,
         'pdf_topics', jsonb_build_array(
           'mossos-a1-historia-1', 'mossos-a2-historia-2', 'mossos-a3-historia-policia',
           'mossos-a4-sociolinguistic', 'mossos-a5-marc-geografic', 'mossos-a6-entorn-social', 'mossos-a7-tic',
           'mossos-b1-estatut', 'mossos-b2-institucions-catalunya', 'mossos-b3-ordenament-juridic',
           'mossos-b4-drets', 'mossos-b5-institucions-estat', 'mossos-b6-organs-jurisdiccionals',
           'mossos-b7-organitzacio-territorial', 'mossos-b8-unio-europea',
           'mossos-c1-competencies-seguretat', 'mossos-c2-departament-interior', 'mossos-c3-coordinacio-policial',
           'mossos-c4-marc-legal-seguretat', 'mossos-c5-codi-deontologic', 'mossos-d-actualitat'),
         'pdf_mocks', jsonb_build_array('mossos-examen-46-25', 'mossos-examen-46-26')),
       now()
  from public.exam_bodies b
 where b.slug = 'mossos-esquadra'
on conflict (slug) do update
   set title = excluded.title, title_ca = excluded.title_ca,
       description = excluded.description, description_ca = excluded.description_ca,
       included_in_premium = false, config = excluded.config;

-- Precio: 24,99 € pago único (decidido por joel el 28/12/2026)
insert into public.product_prices (product_id, currency, amount_cents, billing_interval, active)
select p.id, 'EUR', 2499, null, true
  from public.products p
 where p.slug = 'mossos-temari-complet-pdf'
   and not exists (select 1 from public.product_prices pr
                    where pr.product_id = p.id and pr.active and pr.billing_interval is null);

commit;
