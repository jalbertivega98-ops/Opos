-- Ampliación de Mossos (29/12/2026, encargo de joel «metele mas preguntas» para el temario en PDF): 246 preguntas
-- nuevas de los temas A.1 a C.5 en BORRADOR, con cita literal de la Guia d'estudi 46/26. joel las aprueba en /admin/revision.
-- Generado con scripts/content/to-sql.mjs content/mossos/*-lot4.json. Idempotente.
begin;
-- Lote mossos-a1-historia-1-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.1, pp. 11-19', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a1-historia-1', 'A.1 Història de Catalunya (part I)') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a1-historia-1' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quins productes mediterranis es basava l’economia agrària de la civilització romana a Catalunya?', 'La romanització va portar una economia agrària de productes mediterranis: el blat, la vinya i l’olivera.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 12, §2', 'Una civilització basada en una economia agrària de productes mediterranis (blat, vinya i olivera)', null, 'e4c677bb2a7c2daf7237c70ed5a73f05dcc9f8ca5d01bca944a1ce2153722cb5', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e4c677bb2a7c2daf7237c70ed5a73f05dcc9f8ca5d01bca944a1ce2153722cb5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Blat, vinya i olivera.', true), ('B', 'Cotó, llana i vinya.', false), ('C', 'Arròs, blat i ordi.', false), ('D', 'Olivera, lli i cotó.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, al voltant de quin any ja s’havia produït l’ocupació sarraïna dels territoris catalans?', 'Les bandes armades del nord d’Àfrica van entrar a la Península el 711 i cap al 720 ja havien ocupat els territoris catalans.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 13, §2', 'Al voltant del 720 ja s’havia produït l’ocupació sarraïna dels territoris catalans.', null, 'a203fb8370f89ca9d9d3161b919f6f99110e941bf6c17db38dbef7816c15e452', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a203fb8370f89ca9d9d3161b919f6f99110e941bf6c17db38dbef7816c15e452')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al voltant del 711.', false), ('B', 'Al voltant del 732.', false), ('C', 'Al voltant del 720.', true), ('D', 'Al voltant del 785.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin fet va impedir que Carlemany estengués la Marca Hispànica fins a la frontera natural de l’Ebre?', 'Carlemany volia arribar fins a l’Ebre, però el fracàs davant Saragossa el 778 ho va impedir.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 13, §3', 'El fracàs de la conquesta de Saragossa (778) va fer que no pogués estendre la Marca fins a la frontera natural de l’Ebre tal com desitjava.', null, '45ef296e220d5dcef6de1c739f7d4e647a56fda21aa32d2709d85f30f2bb8d30', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '45ef296e220d5dcef6de1c739f7d4e647a56fda21aa32d2709d85f30f2bb8d30')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La derrota de Poitiers (732).', false), ('B', 'El lliurament de Girona (785).', false), ('C', 'La conquesta de Barcelona (801).', false), ('D', 'El fracàs de la conquesta de Saragossa (778).', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com eren designats els comtes que governaven els comtats de la Marca Hispànica en un primer moment?', 'Al principi els comtes depenien del rei franc, que els nomenava; el caràcter hereditari del poder comtal va arribar més tard.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 13, §3', 'Eren nomenats pel rei franc, no tenien caràcter hereditari i exercien la sobirania (administració política, econòmica i judicial) en nom del rei.', null, '48b48768440350e96f0a9d902c0a09258bf28b931e0ec362ac9f54392dfa908d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '48b48768440350e96f0a9d902c0a09258bf28b931e0ec362ac9f54392dfa908d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Eren elegits per les Corts Catalanes i tenien caràcter vitalici.', false), ('B', 'Eren nomenats pel rei franc i no tenien caràcter hereditari.', true), ('C', 'Heretaven el càrrec de pares a fills des de la creació de la Marca.', false), ('D', 'Eren nomenats pel papa i governaven en nom de l’Església.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de qui era filla Peronella d’Aragó, amb qui es va casar Ramon Berenguer IV el 1137?', 'La guia presenta Peronella d’Aragó com a filla de Ramir el Monjo.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 14, §4', 'El 1137, Ramon Berenguer IV es casa amb Peronella d’Aragó, filla de Ramir el Monjo', null, '96f26cf266ed7516f0f2b3433181aa4ada88eccc034bab18cb896d5145b7cafd', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '96f26cf266ed7516f0f2b3433181aa4ada88eccc034bab18cb896d5145b7cafd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De Pere el Catòlic.', false), ('B', 'De Ramir el Monjo.', true), ('C', 'De Martí l’Humà.', false), ('D', 'De Ferran d’Antequera.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, l’expansió de quina heretgia a Occitània va desencadenar el conflicte bèl·lic del papa Inocenci III i el rei de França contra els catalans?', 'L’heretgia càtara o albigesa a Occitània va provocar la guerra que acabaria amb la batalla de Muret.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 14, §4', 'l’expansió de l’heretgia dels càtars o albigesos en aquella regió va desencadenar un procés bèl·lic entre el papa Inocenci III i el rei de França contra els catalans', null, 'ed40aced06f27c3aa812688f76d6fc7714fe04803a911fbd719aad1b99354efa', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ed40aced06f27c3aa812688f76d6fc7714fe04803a911fbd719aad1b99354efa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La dels càtars o albigesos.', true), ('B', 'La dels arrians.', false), ('C', 'La dels luterans.', false), ('D', 'La dels valdesos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, entre quins anys es va dur a terme la conquesta de Mallorca, Menorca i Eivissa?', 'La conquesta de les Illes es va fer entre 1229 i 1235; la de València, entre 1232 i 1244.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 14, §5', 'La conquesta de Mallorca, Menorca i Eivissa fou duta a terme entre 1229 i 1235', null, 'b5efb08f0cbdde069743c1b57387a4c96c14ebb3be5e7744cb93a2085c976455', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b5efb08f0cbdde069743c1b57387a4c96c14ebb3be5e7744cb93a2085c976455')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Entre 1232 i 1244.', false), ('B', 'Entre 1148 i 1149.', false), ('C', 'Entre 1229 i 1235.', true), ('D', 'Entre 1208 i 1276.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, sobre quants consellers que governaven Barcelona exercien la missió consultiva i de control els representants del Consell de Cent?', 'Els cent prohoms del Consell de Cent aconsellaven i controlaven els cinc consellers que governaven la ciutat.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 15, §5', 'Aquests representants tenien la missió consultiva i de control sobre els cinc consellers que governaven la ciutat.', null, '1f5d2a12f031a6d7fb1dfb5da7a6a877f95c771f0ac7da7d72d314da09245e59', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '1f5d2a12f031a6d7fb1dfb5da7a6a877f95c771f0ac7da7d72d314da09245e59')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sobre tres consellers.', false), ('B', 'Sobre dos consellers.', false), ('C', 'Sobre cent consellers.', false), ('D', 'Sobre cinc consellers.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina era la raó del rebuig internacional a l’arribada de Felip V al tron de la monarquia hispànica?', 'La Gran Aliança de la Haia temia la unió de França i la monarquia hispànica sota els Borbó, i Anglaterra en rebutjava la idea.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 17, §8', 'La raó d’aquest rebuig internacional era que Anglaterra no veia amb bons ulls que una mateixa família regnés a França i als territoris de la monarquia hispànica.', null, '99ec30fba6dfc8d89d67110c09f373bd3d6783048808d76b2a1e42bdb0681c95', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '99ec30fba6dfc8d89d67110c09f373bd3d6783048808d76b2a1e42bdb0681c95')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que Felip V no havia jurat les constitucions catalanes.', false), ('B', 'Que Anglaterra no veia amb bons ulls que una mateixa família regnés a França i a la monarquia hispànica.', true), ('C', 'Que Carles II havia nomenat successor l’arxiduc Carles.', false), ('D', 'Que Portugal reclamava la corona hispànica per a la seva dinastia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què va comportar, entre altres coses, la repressió de Felip V després de 1714?', 'A més d’abolir les institucions, la repressió va portar el cadastre, la Ciutadella i l’empresonament i la mort de molts austriacistes.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 17, §8', 'Una repressió que comportà la imposició del cadastre, la construcció de la Ciutadella i l’empresonament i la mort de molts austriacistes.', null, '20046bf263581096fcc72a16c93ca1900d14b0b487d686ca33e3bb7ec568fa2a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '20046bf263581096fcc72a16c93ca1900d14b0b487d686ca33e3bb7ec568fa2a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Unió d’Armes i l’allotjament de tropes franceses.', false), ('B', 'La Sentència de Guadalupe i la fi dels remences.', false), ('C', 'La imposició del cadastre i la construcció de la Ciutadella.', true), ('D', 'La cessió del Rosselló i la Cerdanya a França.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, cap a quants habitants arribaria Barcelona a finals del segle XVIII?', 'El creixement de les ciutats va fer que Barcelona s’acostés als 100.000 habitants; 470.000 i 900.000 són les xifres de tot Catalunya.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 17, §9', 'les ciutats, de les quals Barcelona arribaria al final de segle cap als 100.000 habitants', null, '29b32ffc9901d2e8161ae588d7f040f1bb9c2ed16218441b69b5d36268b024a4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '29b32ffc9901d2e8161ae588d7f040f1bb9c2ed16218441b69b5d36268b024a4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cap als 470.000 habitants.', false), ('B', 'Cap als 900.000 habitants.', false), ('C', 'Cap als 450.000 habitants.', false), ('D', 'Cap als 100.000 habitants.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins productes propis exportava Catalunya en el comerç colonial del segle XVIII?', 'Catalunya exportava vi, aiguardent i teixits estampats i importava productes colonials.', 'mossos_a1_historia_1', (select id from public.topics where slug = 'mossos-a1-historia-1'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=11'), 'Guia p. 18, §9', 'S’exportaven productes propis com el vi, l’aiguardent o els teixits estampats, mentre que s’importaven productes colonials.', null, 'd84b5fcb0e85fc8f31fd1eee142e2ebca345fe4bc22979018f61c951d154cb67', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd84b5fcb0e85fc8f31fd1eee142e2ebca345fe4bc22979018f61c951d154cb67')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El vi, l’aiguardent o els teixits estampats.', true), ('B', 'El blat, l’oli i la llana crua.', false), ('C', 'El cotó, el sucre i el cacau.', false), ('D', 'La seda, el ferro i el carbó.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-a2-historia-2-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.2, pp. 20-31', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a2-historia-2', 'A.2 Història de Catalunya (part II)') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a2-historia-2' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina ciutat catalana va patir un setge remarcable durant la Guerra del Francès (1808-1814)?', 'La guia destaca l’actuació de les partides guerrilleres i setges com el que va patir Girona.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 21, §1', 'La Guerra del Francès va durar del 1808 al 1814 i es va caracteritzar per l’actuació de partides guerrilleres i per setges remarcables, com el que patí la ciutat de Girona.', null, '01cb1f913e935bc4a77f74c441ef2ba8f6568e79666393adf521e7996dd33a9f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '01cb1f913e935bc4a77f74c441ef2ba8f6568e79666393adf521e7996dd33a9f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Tarragona.', false), ('B', 'Lleida.', false), ('C', 'Girona.', true), ('D', 'Tortosa.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com es coneixen els exèrcits de la Santa Aliança que van ajudar a enderrocar el govern del Trienni Liberal?', 'L’aixecament reialista, amb l’ajut dels Cent Mil Fills de Sant Lluís, va enderrocar el govern liberal i va tornar a abolir la Constitució.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 21, §1', 'amb l’ajut dels exèrcits de la Santa Aliança –els Cent Mil Fills de Sant Lluís– van enderrocar el govern i van abolir una altra vegada la Constitució.', null, '6eff1efacceeb1a607b7a63f0892454f18290f63d2760b6d62ba3a1f766a38a2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6eff1efacceeb1a607b7a63f0892454f18290f63d2760b6d62ba3a1f766a38a2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Els Cent Mil Fills de Sant Lluís.', true), ('B', 'Els Cent Mil Fills de Sant Jordi.', false), ('C', 'La Gran Aliança de la Haia.', false), ('D', 'Les partides reialistes de Cadis.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin nom rep el període 1823-1833, que va tirar enrere les mesures del Trienni Liberal?', 'Després del Trienni Liberal (1820-1823) va venir la dècada ominosa, que va anul·lar les mesures liberals.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 21, §1', 'Entraríem posteriorment a la dècada ominosa 1823-1833, que va tirar enrere totes les mesures decretades durant el Trienni Liberal.', null, 'eb32890c4c1d8696135cd251ba627a2b00bcfebbea098d765dcfcdabd1e66e8d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'eb32890c4c1d8696135cd251ba627a2b00bcfebbea098d765dcfcdabd1e66e8d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Sexenni revolucionari.', false), ('B', 'La Restauració.', false), ('C', 'El Bienni progressista.', false), ('D', 'La dècada ominosa.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, fins a quin any va durar a Catalunya la Primera Guerra Carlina?', 'La formació de l’estat liberal va estar envoltada per la Primera Guerra Carlina, que a Catalunya va durar fins al 1840.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 21, §1', 'La formació de l’estat liberal espanyol es va veure envoltada del fet bèl·lic de la Primera Guerra Carlina, que durà a Catalunya fins al 1840.', null, '634ccab6e435100a9862baaeabf6c3c5be0dcaed75ff2097c130cf68e82c21bf', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '634ccab6e435100a9862baaeabf6c3c5be0dcaed75ff2097c130cf68e82c21bf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Fins al 1833.', false), ('B', 'Fins al 1840.', true), ('C', 'Fins al 1837.', false), ('D', 'Fins al 1868.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, al llarg de quins rius es van instal·lar colònies industrials al segle XIX?', 'Per raons energètiques, les indústries es van situar al litoral i al llarg del Ter i el Llobregat, on es van fer colònies industrials.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 22, §2', 'Per raons energètiques, les indústries se situaren al litoral, on podia arribar el carbó, i al llarg dels cursos dels rius Ter i Llobregat, on s’instal·laren colònies industrials.', null, 'b798e809810d247a32bb4cdfe7a6cee01ba411f93ea4ccbcbc5afda267aa9ce6', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b798e809810d247a32bb4cdfe7a6cee01ba411f93ea4ccbcbc5afda267aa9ce6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’Ebre i el Segre.', false), ('B', 'El Besòs i la Tordera.', false), ('C', 'El Ter i el Llobregat.', true), ('D', 'El Fluvià i la Muga.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin destacat anarquista va fundar a Barcelona un nucli de la I Internacional durant el Sexenni revolucionari?', 'La I Internacional es va implantar a Espanya durant el Sexenni i Fanelli en va fundar un nucli a Barcelona.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 23, §2', 'Fanelli, destacat anarquista, va fundar a Barcelona un nucli de la Internacional.', null, '394c49188df124dd47fe811e63c7ce40b3811da9770684f2a86536d7807b5d66', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '394c49188df124dd47fe811e63c7ce40b3811da9770684f2a86536d7807b5d66')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pablo Iglesias.', false), ('B', 'Fanelli.', true), ('C', 'Alejandro Lerroux.', false), ('D', 'Ferrer i Guàrdia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins territoris es van perdre amb la desfeta colonial de 1898?', 'La pèrdua de Cuba, Puerto Rico i les Filipines va afectar interessos catalans i va mostrar la poca sintonia entre l’Estat i la burgesia catalana.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 24, §3', 'La desfeta colonial de 1898, amb la pèrdua de Cuba, Puerto Rico i les Filipines, que va afectar interessos catalans', null, '587a0dbd1aa8cb58de71b619cc1536a013d9bf923b1ea4d2bbb6846c57dfb4f9', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '587a0dbd1aa8cb58de71b619cc1536a013d9bf923b1ea4d2bbb6846c57dfb4f9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cuba, Puerto Rico i les Filipines.', true), ('B', 'Cuba, Mèxic i les Filipines.', false), ('C', 'Puerto Rico, el Marroc i Guinea.', false), ('D', 'Les Filipines, Sardenya i Cuba.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui va dirigir la Mancomunitat de Catalunya del 1917 al 1923?', 'Prat de la Riba la va presidir fins a la seva mort el 1917 i després la va dirigir Puig i Cadafalch fins al 1923.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 25, §4', 'fou dirigida per Enric Prat de la Riba, fins a la seva mort el 1917, i per Puig i Cadafalch, del 1917 al 1923.', null, '3d2a70688578031354e621fcf1098f19a846ae9ec4552108dc4c89704f804483', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3d2a70688578031354e621fcf1098f19a846ae9ec4552108dc4c89704f804483')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Enric Prat de la Riba.', false), ('B', 'Francesc Cambó.', false), ('C', 'Francesc Macià.', false), ('D', 'Puig i Cadafalch.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin fet va decidir els parlamentaris de les Corts Espanyoles a aprovar l’Estatut de Catalunya el setembre de 1932?', 'Després d’una llarga discussió, el cop frustrat de Sanjurjo de l’estiu de 1932 va accelerar l’aprovació de l’Estatut.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 25, §5', 'només el cop d’estat frustrat del general Sanjurjo, l’estiu de 1932, va fer que els parlamentaris es decidissin a aprovar-lo pel setembre.', null, '5633e9d85985e64d1a1f1e3b715563a243ef60c707a29c4dd10f5811ebf98920', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5633e9d85985e64d1a1f1e3b715563a243ef60c707a29c4dd10f5811ebf98920')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La proclamació de l’Estat Català per Lluís Companys.', false), ('B', 'La victòria del Front d’Esquerres.', false), ('C', 'El cop d’estat frustrat del general Sanjurjo.', true), ('D', 'El complot de Garraf contra Alfons XIII.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins fets de 1960 van suposar l’empresonament de Jordi Pujol?', 'Dins el desvetllament dels grups catalanistes, la guia cita els fets del Palau de 1960 i l’empresonament de Jordi Pujol.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 27, §6', 'fets del Palau el 1960, que suposaren l’empresonament de Jordi Pujol', null, 'edd057f9375e93c6307e436395ff9f76ed1d5c3ea13ffa83ecac0378dacf13d2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'edd057f9375e93c6307e436395ff9f76ed1d5c3ea13ffa83ecac0378dacf13d2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Els fets del Palau.', true), ('B', 'La vaga dels tramvies.', false), ('C', 'El consell de guerra de Burgos.', false), ('D', 'La Caputxinada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quina data va tornar el president Tarradellas per presidir una Generalitat provisional?', 'Tarradellas va tornar el 23 d’octubre de 1977; les altres dates són les primeres eleccions, el referèndum de l’Estatut i l’elecció de Pujol.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 28, §7', 'El 23 d’octubre de 1977 el president Tarradellas tornà per presidir una Generalitat provisional.', null, '689061a36624b2995c14e561a1bcb7d43d55dd21165ee24e9ec19479361bc27a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '689061a36624b2995c14e561a1bcb7d43d55dd21165ee24e9ec19479361bc27a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El 15 de juny de 1977.', false), ('B', 'El 23 d’octubre de 1977.', true), ('C', 'El 25 d’octubre de 1979.', false), ('D', 'El 20 de març de 1980.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin element va fer possible, durant els governs de Jordi Pujol, la formació d’un «espai policial» propi?', 'La guia cita la Corporació Catalana de Mitjans de Comunicació per a l’espai comunicacional i el desplegament dels Mossos d’Esquadra per a l’espai policial.', 'mossos_a2_historia_2', (select id from public.topics where slug = 'mossos-a2-historia-2'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=20'), 'Guia p. 28, §7', 'd’un “espai policial” propi –com fou el desplegament dels Mossos d’Esquadra.', null, 'b8f9adb9f55180e4da915c5cadb802d77a816bf133ac5fd3ea02da14dd5c1456', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b8f9adb9f55180e4da915c5cadb802d77a816bf133ac5fd3ea02da14dd5c1456')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La creació de la Corporació Catalana de Mitjans de Comunicació.', false), ('B', 'La recuperació de les Esquadres de la Guerra Civil.', false), ('C', 'L’entrada d’Espanya a l’OTAN.', false), ('D', 'El desplegament dels Mossos d’Esquadra.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-a3-historia-policia-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.3, pp. 32-38', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a3-historia-policia', 'A.3 Història de la policia a Catalunya') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a3-historia-policia' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui va organitzar el 1719 les esquadres de paisans distribuïdes pels corregiments?', 'Amb l’exèrcit a la frontera per les tensions amb França, el capità general i la Reial Audiència van crear aquestes esquadres per controlar l’interior.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 33, §2', 'el capità general i la Reial Audiència van organitzar unes esquadres de paisans, distribuïdes pels corregiments.', null, '75a3d67baa79985b61bd2b32dc03f12364d55bcb22376236ad518288059d6be2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '75a3d67baa79985b61bd2b32dc03f12364d55bcb22376236ad518288059d6be2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El capità general i la Reial Audiència.', true), ('B', 'La Diputació Provincial de Barcelona.', false), ('C', 'Pere Anton Veciana pel seu compte.', false), ('D', 'Els ajuntaments amb el sometent.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, on tenia destacaments l’esquadra de Valls que es va mantenir el 1721 sota la comandància de Pere Anton Veciana?', 'La major part de les esquadres es van desarmar, però la de Valls, amb destacaments a Riudoms i Rodonyà, es va mantenir.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 34, §2', 'la de Valls, amb destacaments a Riudoms i Rodonyà, es va mantenir sota la comandància única de Pere Anton Veciana.', null, '81e1f977ef6c3ceda0895a6a0a34b685eb83e1f82d74e8d23e555d8f6e7235ee', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '81e1f977ef6c3ceda0895a6a0a34b685eb83e1f82d74e8d23e555d8f6e7235ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A Reus i Tarragona.', false), ('B', 'A Riudoms i Rodonyà.', true), ('C', 'A Montblanc i Cambrils.', false), ('D', 'A Rodonyà i la Garriga.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a partir de quan els Mossos d’Esquadra es van convertir en tota una innovació policial pel que fa a l’exercici de les seves funcions?', 'El cos es va anar fent preparat i efectiu i, des dels anys quaranta del segle XVIII, va ser un precedent de les policies modernes.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 34, §2', 'tota una innovació policial pel que fa a l’exercici de les seves funcions, a partir dels anys quaranta del segle xviii, i transformant-se en un precedent de les policies modernes.', null, '8ec18779121bf3cc3c3a323970a31b1b267bea29f7f0a3fcb3b94ec316f3d059', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8ec18779121bf3cc3c3a323970a31b1b267bea29f7f0a3fcb3b94ec316f3d059')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A partir de la seva fundació, el 1690.', false), ('B', 'A partir de 1835-1837.', false), ('C', 'A partir dels anys quaranta del segle XVIII.', true), ('D', 'A partir del Reglament de 1880.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, gràcies a què els Mossos d’Esquadra van ser reconeguts com a forces auxiliars pel nou ordre i el nou sistema policial del segle XIX?', 'Els Mossos van perviure gairebé tot el segle XIX com a forces auxiliars, reconegudes perquè participaven del fur militar.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 34, §3', 'es van convertir en unes forces auxiliars, reconegudes pel nou ordre i pel nou sistema policial gràcies al fet que participaven del fur militar.', null, '2e641594268344a99a3cb63ccfbbd454cccad0da31f3b1edd8b899a6104c66d6', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2e641594268344a99a3cb63ccfbbd454cccad0da31f3b1edd8b899a6104c66d6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al fet que depenien de la Milícia Nacional.', false), ('B', 'Al fet que els comandava la família Veciana.', false), ('C', 'Al fet que tenien competències a tot l’Estat.', false), ('D', 'Al fet que participaven del fur militar.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines formes de la tradició antiga d’autodefensa de les comunitats urbanes, amb els ciutadans fent guàrdies, esmenta la guia?', 'La tradició antiga era l’autodefensa de les comunitats urbanes, amb guàrdies dels ciutadans com el sometent, la partida o la ronda.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 34, §3', 'els quals garantien una mínima pau pública segons les necessitats i les formes que els costums i la zona geogràfica marcaven: el sometent, la partida o la ronda.', null, '5eb9bf7a5ea49e0076a41de47b2f0d0b2d8d944bd30f99b611cc57ef79ff6c26', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5eb9bf7a5ea49e0076a41de47b2f0d0b2d8d944bd30f99b611cc57ef79ff6c26')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El sometent, la partida o la ronda.', true), ('B', 'Els serenos, els alcaldes de barri i la Milícia Nacional.', false), ('C', 'La Pau i Treva i el sagramental.', false), ('D', 'Les esquadres de paisans dels corregiments.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per quina opció de seguretat es van decantar la resta de diputacions provincials catalanes quan la de Barcelona va restituir els Mossos?', 'Les altres diputacions, menys poblades i amb menys conflictivitat, van mantenir només la Guàrdia Civil.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 35, §3', 'La resta de diputacions provincials, menys poblades i amb una seguretat pública menys conflictiva, van optar per continuar només amb la Guàrdia Civil.', null, '5ce3464f1a7ef2e5cdb2124ca508bd3d0cecc724549172a3af7a86e8bcbbeb25', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5ce3464f1a7ef2e5cdb2124ca508bd3d0cecc724549172a3af7a86e8bcbbeb25')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Per crear les seves pròpies esquadres.', false), ('B', 'Per continuar només amb la Guàrdia Civil.', true), ('C', 'Per confiar la seguretat al sometent.', false), ('D', 'Per demanar mossos a la Diputació de Barcelona.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin sistema de seguretat desitjaven en un principi els regionalistes de la Lliga, tal com es va veure a les Bases de Manresa de 1892?', 'La Lliga volia el sometent i una força policial permanent que depengués del poder regional.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 35, §4', 'els regionalistes de la Lliga desitjaven –com s’havia posat de manifest en les Bases de Manresa de 1892– un sistema de seguretat basat en el sometent i amb una força policial permanent sota les ordres del poder regional.', null, 'ca64796a5e9e8771a1ab8d3c6108efb53a822e57c8eb81c5e3a6d4c18269d407', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ca64796a5e9e8771a1ab8d3c6108efb53a822e57c8eb81c5e3a6d4c18269d407')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un sistema basat només en la Guàrdia Civil i les policies municipals.', false), ('B', 'Un sistema basat en la Milícia Nacional i els serenos.', false), ('C', 'Un sistema basat en el sometent i amb una força policial permanent sota les ordres del poder regional.', true), ('D', 'Un sistema basat en els Mossos d’Esquadra sota el control de Capitania.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a més dels cossos de Vigilancia i Seguridad, quin altre aspecte va incloure la gran reforma policial de 1905-1908?', 'La reforma també va crear definitivament la Dirección General de Seguridad, va fer entrar als cossos per concurs oposició i va crear escoles de formació.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 35, §4', 'Altres aspectes d’aquesta reforma serien la creació definitiva de la Dirección General de Seguridad, l’ingrés en els cossos policials mitjançant concursos oposició o la creació d’escoles de formació.', null, 'ffa96911723736e9d2df7d8beb94c266c31ed6d8f1af736ac9892c9649614857', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ffa96911723736e9d2df7d8beb94c266c31ed6d8f1af736ac9892c9649614857')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La creació de la Guàrdia Civil.', false), ('B', 'La dissolució dels Mossos d’Esquadra.', false), ('C', 'La creació del Comissariat d’Ordre Públic.', false), ('D', 'La creació definitiva de la Dirección General de Seguridad.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin comandant va ser el cap dels Mossos d’Esquadra durant la dictadura de Primo de Rivera?', 'Amb el comandant Oller al capdavant, els Mossos van ser utilitzats en la tasca repressiva de la dictadura i de Martínez Anido.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 36, §4', 'Els Mossos, amb el comandant Oller com a cap, foren utilitzats per a la tasca policial repressiva de la dictadura i de Martínez Anido', null, 'b4d34bba157bdd978a48b58a593e2a3ee94bef505ce21057768b14cdda8069c1', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b4d34bba157bdd978a48b58a593e2a3ee94bef505ce21057768b14cdda8069c1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El comandant Oller.', true), ('B', 'El comandant Pérez Farràs.', false), ('C', 'El capità Frederic Escofet.', false), ('D', 'El comandant Veciana.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui va ser nomenat comandant dels Mossos d’Esquadra en arribar la República, el 1931?', 'Es van destituir els comandaments anteriors i Pérez Farràs, comandant d’artilleria, en va passar a ser el comandant.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 36, §4', 'Es van destituir els anteriors comandaments i Pérez Farràs, comandant d’artilleria, va ser nomenat comandant dels Mossos.', null, '990a1497c9265d9c53c22e7d9df6b85c0edab93c093bacb768fe18d32d9bd9d7', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '990a1497c9265d9c53c22e7d9df6b85c0edab93c093bacb768fe18d32d9bd9d7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El comandant Oller.', false), ('B', 'Pérez Farràs, comandant d’artilleria.', true), ('C', 'Frederic Escofet, caporal de la Garriga.', false), ('D', 'Martínez Anido.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què va passar amb les Esquadres en un primer moment després dels fets d’Octubre de 1934?', 'Primer van ser desarmades per haver atacat l’exèrcit i, amb un nou comandant, van tornar a ser operatives.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 36, §4', 'Després dels fets d’Octubre, les Esquadres, en un primer moment, van ser desarmades pel fet d’haver atacat l’exèrcit', null, 'a6de9ae51687f7ebe947f1aeb6f1161885ebba314cd8e16bd453d5e2775814a7', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a6de9ae51687f7ebe947f1aeb6f1161885ebba314cd8e16bd453d5e2775814a7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es van estendre a tot Catalunya.', false), ('B', 'Es van integrar a la Guàrdia Civil.', false), ('C', 'Van ser desarmades pel fet d’haver atacat l’exèrcit.', true), ('D', 'Van ser dissoltes definitivament.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a partir de quin any es formarien també els membres de les policies locals a l’Escola de Policia de Catalunya?', 'Des de 1991 l’escola també va formar les policies locals i es va consolidar un centre únic, avui l’Institut de Seguretat Pública de Catalunya.', 'mossos_a3_historia_policia', (select id from public.topics where slug = 'mossos-a3-historia-policia'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=32'), 'Guia p. 37, §5', 'A partir de 1991 també s’hi formarien els membres de les policies locals', null, '48b83d065701d24e371ef5efe40be93a1603218dcff970bf56166fed04001f13', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '48b83d065701d24e371ef5efe40be93a1603218dcff970bf56166fed04001f13')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A partir de 1983.', false), ('B', 'A partir de 1985.', false), ('C', 'A partir de 1979.', false), ('D', 'A partir de 1991.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-a4-sociolinguistic-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.4, pp. 39-56', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a4-sociolinguistic', 'A.4 Àmbit sociolingüístic') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a4-sociolinguistic' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines seccions d’estudi va tenir el Primer Congrés Internacional de la Llengua Catalana de 1906?', 'El congrés de 1906, impulsat per Mossèn Alcover, es va organitzar en tres seccions: filologicohistòrica, literària i sociojurídica.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 46, §1.5', 'Hi va haver tres seccions d’estudi: la filologicohistòrica, la literària i la sociojurídica.', null, '7be79a4b44c2e4a75a4ea7783b668d17536aa317a0ef5266758b9f0649d5a8df', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '7be79a4b44c2e4a75a4ea7783b668d17536aa317a0ef5266758b9f0649d5a8df')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La filologicohistòrica, la literària i la sociojurídica.', true), ('B', 'La filològica, la històrica i la científica.', false), ('C', 'La gramatical, l’ortogràfica i la lexicogràfica.', false), ('D', 'La literària, la pedagògica i la jurídica.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina obra va publicar Pompeu Fabra el 1917?', 'La cronologia de la guia és: Normes ortogràfiques (1913), Diccionari Ortogràfic (1917), Gramàtica Catalana (1918) i Diccionari General (1932).', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 46, §1.5', '1917. Pompeu Fabra publica el Diccionari Ortogràfic.', null, '5306c7ff203cc4545b5a466a396b6c95d09e9e04575b123601dc4f3f22921ac5', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5306c7ff203cc4545b5a466a396b6c95d09e9e04575b123601dc4f3f22921ac5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Les Normes ortogràfiques.', false), ('B', 'El Diccionari General de la Llengua Catalana.', false), ('C', 'La Gramàtica Catalana.', false), ('D', 'El Diccionari Ortogràfic.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui són els autors del Diccionari Català-Valencià-Balear (DCVB), que es va començar a publicar el 1926?', 'El DCVB és obra de Mossèn Antoni M. Alcover i Francesc de Borja Moll.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 46, §1.5', '1926. Inici de la publicació del Diccionari Català-Valencià-Balear (DCVB), de Mossèn Antoni M. Alcover i Francesc de Borja Moll.', null, 'ada31a2ae183d285b1d2405761a4141e3831b80193af05474e095d373789df87', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ada31a2ae183d285b1d2405761a4141e3831b80193af05474e095d373789df87')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pompeu Fabra i Enric Prat de la Riba.', false), ('B', 'Mossèn Antoni M. Alcover i Francesc de Borja Moll.', true), ('C', 'Joan Coromines i Joan Veny.', false), ('D', 'Manuel Sanchis i Guarner i Enric Valor.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin d’aquests criteris va seguir Pompeu Fabra en la Gramàtica Catalana de 1918?', 'Entre els cinc criteris de Fabra hi ha que la llengua fos supradialectal i harmònica amb les altres llengües romàniques d’Europa.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 46, §1.5', 'd) Havia de ser supradialectal, que pogués ser reconeguda des de cada variant geogràfica.', null, '8593ecd8cee1a98ad99ee68ceedba445c4f95829e033ec538590353c6f7490bc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8593ecd8cee1a98ad99ee68ceedba445c4f95829e033ec538590353c6f7490bc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Havia de basar-se exclusivament en el català central.', false), ('B', 'Havia de recuperar la llengua dels clàssics medievals sense canvis.', false), ('C', 'Havia de ser supradialectal, que pogués ser reconeguda des de cada variant geogràfica.', true), ('D', 'Havia de diferenciar-se tant com fos possible de les altres llengües romàniques.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins parlars formen el gran dialecte del català occidental?', 'El català occidental agrupa el nord-occidental o lleidatà i el valencià; la resta són parlars orientals.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 47, §2.1.1', 'b) català occidental: nord-occidental o lleidatà i valencià.', null, '60dd2922c8f38bd2fedae3e5a326e04c594ebc612c3f949a002059da82bce2dc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '60dd2922c8f38bd2fedae3e5a326e04c594ebc612c3f949a002059da82bce2dc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El nord-occidental o lleidatà i el valencià.', true), ('B', 'El central i el balear.', false), ('C', 'El rossellonès i l’alguerès.', false), ('D', 'El valencià i el balear.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a quina varietat geogràfica atribueix mots com «bajoca», «mançana» o «panís»?', 'A la taula de diferències lèxiques, «bajoca», «mançana», «panís» i «padrí/ina» apareixen com a exemples del lleidatà.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 47, §2.1.1', 'Lleidatà: bajoca, mançana, panís, padrí/ina', null, 'd5c2c729507cc55f32f3b35c6bc72d87223cea5e11dbf6d9f6a42ec905f88bfa', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd5c2c729507cc55f32f3b35c6bc72d87223cea5e11dbf6d9f6a42ec905f88bfa')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al balear.', false), ('B', 'Al rossellonès.', false), ('C', 'Al valencià.', false), ('D', 'Al lleidatà.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin dels quatre factors per triar un registre és el principal dels llenguatges d’especialitat, com el jurídic o el policial?', 'El camp semàntic o tema és el factor principal dels llenguatges d’especialitat, que tenen un lèxic específic i precís.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 48, §2.2', 'El camp semàntic o tema, és a dir, la matèria de la qual es vol parlar o escriure, que pot ser més general o específic. Aquest és el factor principal dels llenguatges d’especialitat', null, '8273acb099ac5a6fcd14ffccad28f292dcb7de0de6bf4bb3f8c29f7c5ba8b6c0', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8273acb099ac5a6fcd14ffccad28f292dcb7de0de6bf4bb3f8c29f7c5ba8b6c0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El canal.', false), ('B', 'El camp semàntic o tema.', true), ('C', 'El grau de formalitat.', false), ('D', 'La intencionalitat del parlant.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants terçons hi ha hagut a la Vall d’Aran a partir del segle XVI?', 'Fins al segle XVI hi va haver tres terçons i des d’aleshores n’hi ha sis: Pujòlo, Arties e Garòs, Castièro, Marcatosa, Lairissa i Quate Lòcs.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 50, §3.1', 'Almenys des del segle xiii i fins al segle xvi hi hagué tres terçons a la vall, i d’aleshores ençà sis', null, '604ad828c6d0bac0134aa150a41cf30532b56fe3720eb31ae78a5fc9558d3621', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '604ad828c6d0bac0134aa150a41cf30532b56fe3720eb31ae78a5fc9558d3621')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Tres.', false), ('B', 'Tretze.', false), ('C', 'Sis.', true), ('D', 'Cinc.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a quina província va quedar definitivament incorporat el territori aranès l’any 1834?', 'El 1834 Aran es va incorporar a la província de Lleida, creada un any abans, i va passar a ser un partit judicial més.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 50, §3.1', 'Aran va mantenir el seu sistema administratiu tradicional fins almenys l’any 1834, en què el territori va quedar definitivament incorporat a la nova província de Lleida', null, '3566fca30e12182156d7ca1868991e562fd1384a3643a706cd13154487faeec7', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3566fca30e12182156d7ca1868991e562fd1384a3643a706cd13154487faeec7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A la província de Girona.', false), ('B', 'A la província de Barcelona.', false), ('C', 'A la província d’Osca.', false), ('D', 'A la província de Lleida.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina associació de veïns es va constituir el 1978 per reivindicar els drets històrics d’Aran i la protecció i oficialització de la seva llengua?', 'Les reivindicacions araneses van cristal·litzar el 1978 amb l’associació de veïns Es Terçons.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 50, §3.1.1', 'van cristal·litzar l’any 1978 amb la constitució de l’associació de veïns Es Terçons, que en va fer les seves dues principals reivindicacions.', null, '31163a1a888b298705aa8c02bbff3cacd80e500b3fc18029528d1b05c6e9075d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '31163a1a888b298705aa8c02bbff3cacd80e500b3fc18029528d1b05c6e9075d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Es Terçons.', true), ('B', 'Era Querimònia.', false), ('C', 'Conselh Generau d’Aran.', false), ('D', 'Institut d’Estudis Aranesos.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per quin tractat i en quin any es va produir la unió voluntària de l’Aran a la corona catalanoaragonesa?', 'El preàmbul de la Llei 35/2010 situa la unió voluntària de l’Aran a la corona catalanoaragonesa en el Tractat d’emparança del 1175.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 52, §3.2', 'Històricament, des de la unió voluntària de l’Aran a la corona catalanoaragonesa pel Tractat d’emparança del 1175', null, '5be58392ae7481e1eb951c00243d6ac5ded75d7e5822aa3571b028a3536b6c93', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5be58392ae7481e1eb951c00243d6ac5ded75d7e5822aa3571b028a3536b6c93')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pel Tractat dels Pirineus, el 1659.', false), ('B', 'Pel Tractat d’emparança, el 1175.', true), ('C', 'Per la Querimònia, el 1313.', false), ('D', 'Per les Ordinaciones, el 1618.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en què es diferencia la Gramàtica de la llengua catalana de l’IEC presentada el 2016 de la de Pompeu Fabra?', 'La nova gramàtica és col·lectiva i consensuada, i dona continuïtat a la de Fabra sense canvis substancials.', 'mossos_a4_sociolinguistic', (select id from public.topics where slug = 'mossos-a4-sociolinguistic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=39'), 'Guia p. 52, §4', 'A diferència de la de Pompeu Fabra, que era una gramàtica d’autor, la de l’IEC és una obra col·lectiva', null, '3e860a6266e2398859e5edcfbdb33e2743b8b32af2fa87984d88951852fa6beb', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3e860a6266e2398859e5edcfbdb33e2743b8b32af2fa87984d88951852fa6beb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En què introdueix canvis substancials respecte a la normativa de 1918.', false), ('B', 'En què només descriu el català central.', false), ('C', 'En què és una obra col·lectiva, mentre que la de Fabra era una gramàtica d’autor.', true), ('D', 'En què no ha estat ratificada pel Ple de l’IEC.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-a5-marc-geografic-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.5, pp. 57-66', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a5-marc-geografic', 'A.5 Marc geogràfic de Catalunya') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a5-marc-geografic' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a través de què ha estat possible la comunicació entre les valls del Pirineu?', 'Les valls pirinenques s’orienten de nord a sud i la comunicació entre elles només ha estat possible per ports i collades elevats.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 59, §2.1', 'La comunicació entre valls només ha estat possible a través d’elevats ports de muntanya i collades (port de la Bonaigua, port del Cantó, collada de Toses, etc.).', null, 'f8c9576ac83ebd4c22834eb5459da0650a755f33690d249b36141a2867a2ed71', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'f8c9576ac83ebd4c22834eb5459da0650a755f33690d249b36141a2867a2ed71')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A través d’elevats ports de muntanya i collades, com el port de la Bonaigua o la collada de Toses.', true), ('B', 'A través de la plana de la Cerdanya exclusivament.', false), ('C', 'A través dels altiplans del Lluçanès i del Moianès.', false), ('D', 'A través de les conques d’erosió del Ter i del Llobregat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin massís forma part de la serra del Cadí, al Prepirineu entre el Segre i el Llobregat?', 'La serra del Cadí (2.648 m) inclou el massís del Pedraforca (2.497 m).', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 59, §2.1', 'la serra del Cadí (2.648 m), amb el massís del Pedraforca (2.497 m), i la serra del Moixeró (2.276 m)', null, 'a7e81a9c910bba1cfc9bb6ff772a7fe85baa4a7fc9d2d35b99b4914aba782fdf', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a7e81a9c910bba1cfc9bb6ff772a7fe85baa4a7fc9d2d35b99b4914aba782fdf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Montseny.', false), ('B', 'El Pedraforca.', true), ('C', 'El Montsec d’Ares.', false), ('D', 'El Puigmal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, on es troben les altituds més importants de la Depressió Central, al voltant dels 1.000 m?', 'La Depressió Central s’inclina cap a ponent i té les cotes més altes, uns 1.000 m, al nord-est, tocant a la Serralada Transversal.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 59, §2.2', 'les seves altituds més importants, al voltant dels 1.000 m, es troben en el sector nord-est, en contacte amb la Serralada Transversal.', null, '6f0001cf66c51e1398b8c322efa2001bc64ff521b20ee4f89f7e81c60748dd10', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6f0001cf66c51e1398b8c322efa2001bc64ff521b20ee4f89f7e81c60748dd10')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al sector occidental, a les planes d’Urgell i de Lleida.', false), ('B', 'Al sector sud, en contacte amb el delta de l’Ebre.', false), ('C', 'Al sector nord-est, en contacte amb la Serralada Transversal.', true), ('D', 'Al sector central, a la conca d’Òdena.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina d’aquestes serres forma part de la Serralada Litoral?', 'La Serralada Litoral, de l’Empordà al Garraf, inclou les Gavarres, el Montnegre, el Corredor, Collserola i el Garraf; Montserrat, Prades i el Montsant són de la Prelitoral.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 60, §2.3', 'Les principals serres i massissos són les Gavarres (535 m), el Montnegre (773 m), el Corredor (657 m), la serra de Collserola (512 m) i el massís del Garraf (658 m).', null, 'd6c3dcf87d54043e2192908e0b80a494db55cead35302b19487fd05354b12c85', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd6c3dcf87d54043e2192908e0b80a494db55cead35302b19487fd05354b12c85')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Montserrat.', false), ('B', 'Les muntanyes de Prades.', false), ('C', 'La serra del Montsant.', false), ('D', 'La serra de Collserola.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, entre quins punts s’estén el litoral català?', 'Els uns 515 km de costa van de Portbou al riu de la Sénia, límit amb el País Valencià.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 60, §2.5', 'El litoral català (uns 515 km de costa) s’estén des de Portbou fins al riu de la Sénia (límit amb el País Valencià).', null, '2bc568ca4f6620ab30dfd6a717d00845671a937a39edae49489343c72e2c6a17', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2bc568ca4f6620ab30dfd6a717d00845671a937a39edae49489343c72e2c6a17')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Des de Portbou fins al riu de la Sénia.', true), ('B', 'Des del cap de Creus fins al delta de l’Ebre.', false), ('C', 'Des de l’Empordà fins al Garraf.', false), ('D', 'Des de Portbou fins a la desembocadura del Francolí.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants anys de registres tèrmics diaris calen, com a mínim, per obtenir una mitjana anual de temperatura representativa?', 'Per a la temperatura calen com a mínim 10 anys de registres diaris; per a la precipitació, 30.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 61, §3.1', 'fan falta un mínim de 10 anys de registres tèrmics diaris per tal de poder obtenir una mitjana anual representativa', null, '2639d093cb3256750dee9bf49625c6031e36fdc56677c84c76fdf1bb9faf2d3c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2639d093cb3256750dee9bf49625c6031e36fdc56677c84c76fdf1bb9faf2d3c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '5 anys.', false), ('B', '10 anys.', true), ('C', '30 anys.', false), ('D', '50 anys.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina és la relació mitjana del gradient tèrmic?', 'El gradient tèrmic indica que com més altitud menys temperatura, uns 0,6 graus per cada 100 metres; la inversió tèrmica n’és l’incompliment.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 61, §3.1', 'com més altitud menys temperatura, en una relació mitjana de 0,6 graus per cada 100 metres d’ascens vertical', null, '444c4fabf4e9a2b11ab507c3ac84c7a4e83fd78958e0beae9062e24ec8db221d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '444c4fabf4e9a2b11ab507c3ac84c7a4e83fd78958e0beae9062e24ec8db221d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '1 grau menys per cada 100 metres d’ascens.', false), ('B', '0,6 graus menys per cada 1.000 metres d’ascens.', false), ('C', '0,6 graus menys per cada 100 metres d’ascens.', true), ('D', '6 graus menys per cada 100 metres d’ascens.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina és la precipitació mitjana del mes d’agost a la Molina?', 'A l’estiu plou molt al Pirineu: la Molina recull 123 mm a l’agost, mentre que Lleida en recull 24.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 62, §3.2', 'La precipitació mitjana mensual del mes d’agost a la Molina és de 123 mm (1.267 mm anuals), mentre que a Lleida és de 24 mm (326 mm anuals).', null, 'd1b2f0e4f1d3b5d73e9a58655d8a07e4dceb88f526e094a913ae8257e587e101', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd1b2f0e4f1d3b5d73e9a58655d8a07e4dceb88f526e094a913ae8257e587e101')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '24 mm.', false), ('B', '326 mm.', false), ('C', '1.267 mm.', false), ('D', '123 mm.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin d’aquests rius neix al Sistema Mediterrani?', 'La Tordera, el Besòs, el Foix, el Gaià, el Francolí i la Sénia neixen al Sistema Mediterrani; la Muga, el Fluvià i el Ter tenen la capçalera al Pirineu.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 62, §4', 'els rius que neixen al Sistema Mediterrani (la Tordera, el Besòs, el Foix, el Gaià, el Francolí i la Sénia)', null, '5964deb842b2fd6ce0ce28b9711b5fe1cb67f260adbb576df431e58de67a3224', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5964deb842b2fd6ce0ce28b9711b5fe1cb67f260adbb576df431e58de67a3224')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Foix.', true), ('B', 'La Muga.', false), ('C', 'El Fluvià.', false), ('D', 'El Ter.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines són les comunitats vegetals pròpies de la regió mediterrània?', 'Els alzinars i les màquies són mediterranis; les rouredes i fagedes, eurosiberianes, i el pi negre i les avetoses, boreoalpins.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 63, §5', 'Les comunitats vegetals pròpies de la regió mediterrània són els alzinars i les màquies.', null, '631199ce599c3b97ebba71e45a6803db766a713e8ddefae8d852aa7edb22f2c8', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '631199ce599c3b97ebba71e45a6803db766a713e8ddefae8d852aa7edb22f2c8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Les rouredes i les fagedes.', false), ('B', 'Els alzinars i les màquies.', true), ('C', 'Els boscos de pi negre i les avetoses.', false), ('D', 'Els prats alpins.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines àrees van absorbir la major part de la població immigrada durant la postguerra?', 'La intensa immigració de la postguerra es va concentrar sobretot al Barcelonès, el Baix Llobregat, el Vallès Occidental i el Tarragonès.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 63, §6.1', 'Les àrees que van absorbir la major part de població immigrada van ser principalment el Barcelonès, el Baix Llobregat, el Vallès Occidental i el Tarragonès.', null, '6d6694ad56f307888781aee95866eb3ff6ce9d21a162a4a37903d80f86f0e731', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6d6694ad56f307888781aee95866eb3ff6ce9d21a162a4a37903d80f86f0e731')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Gironès, la Selva, l’Alt Empordà i el Maresme.', false), ('B', 'Osona, el Bages, el Segrià i l’Urgell.', false), ('C', 'El Barcelonès, el Baix Llobregat, el Vallès Occidental i el Tarragonès.', true), ('D', 'El Baix Ebre, el Montsià, el Penedès i el Garraf.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi (dades d’IDESCAT 2020), quina és l’esperança de vida en néixer a Catalunya?', 'L’esperança de vida en néixer és de 82,4 anys: 79,7 els homes i 85,0 les dones.', 'mossos_a5_marc_geografic', (select id from public.topics where slug = 'mossos-a5-marc-geografic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=57'), 'Guia p. 64, §6.1', 'L’esperança de vida continua sent de les més altes del món amb 82,4 anys en néixer (79,7 els homes i 85,0 les dones. IDESCAT, 2020).', null, '7f69c27ffbf229f182d51e3bd989b52e616c44b3595d7b6d7dfc980aedb9b8b7', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '7f69c27ffbf229f182d51e3bd989b52e616c44b3595d7b6d7dfc980aedb9b8b7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '79,7 anys.', false), ('B', '85,0 anys.', false), ('C', '76,4 anys.', false), ('D', '82,4 anys.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-a6-entorn-social-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.6, pp. 67-82', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a6-entorn-social', 'A.6 Entorn social a Catalunya') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a6-entorn-social' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quantes persones desplaçades forçosament hi havia al món a finals de 2024, segons l’ACNUR?', 'La guia distingeix els 304 milions de persones que viuen fora del seu territori d’origen (Nacions Unides) dels 123,2 milions de desplaçats forçosos que compta l’ACNUR.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 68, §1.1', 'Segons l’ACNUR, a finals de 2024 hi havia 123,2 milions de persones desplaçades forçosament al món', null, 'db9e6876741e47d5e0e23f51cd8fa0e896cc121705d601e1a6735342860703ca', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'db9e6876741e47d5e0e23f51cd8fa0e896cc121705d601e1a6735342860703ca')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '304 milions.', false), ('B', '123,2 milions.', true), ('C', '6,9 milions.', false), ('D', '3,7 milions.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina proporció aproximada dels estrangers residents a Espanya disposa de residència de llarga durada o permanent (dades del 2025)?', 'Segons les dades que cita la guia, uns vuit de cada deu estrangers tenen residència de llarga durada o permanent, cosa que indica una població cada cop més estabilitzada.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 69, §1.2', 'aproximadament vuit de cada deu estrangers disposen de residència de llarga durada o permanent', null, 'fdd3f057e20a4f9331f0cd029953eec81e32d0a1514759bb9407ed4cdffbd5be', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'fdd3f057e20a4f9331f0cd029953eec81e32d0a1514759bb9407ed4cdffbd5be')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dos de cada deu.', false), ('B', 'Cinc de cada deu.', false), ('C', 'Vuit de cada deu.', true), ('D', 'Nou de cada deu.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin percentatge aproximat dels estrangers residents a Espanya són ciutadans de la Unió Europea, d’acord amb el padró continu de l’INE (2024)?', 'Prop d’un 35% són ciutadans de la UE i prop d’un 65% procedeixen de països extracomunitaris, que han guanyat pes.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 70, §1.2', 'aproximadament un 35% dels estrangers residents a Espanya són ciutadans de la Unió Europea, mentre que prop d’un 65% procedeixen de països extracomunitaris', null, '3c4378d073c17007b9b3b0c6ba41bac0751c07d7cd303bbd3a6a2dd505adc55c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3c4378d073c17007b9b3b0c6ba41bac0751c07d7cd303bbd3a6a2dd505adc55c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un 65%.', false), ('B', 'Un 24,3%.', false), ('C', 'Un 14%.', false), ('D', 'Un 35%.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines són les nacionalitats estrangeres més nombroses a Espanya segons el padró continu de l’INE (2024)?', 'En el conjunt d’Espanya destaquen Romania, el Marroc i Colòmbia; l’ordre marroquí, romanès, italià i xinès correspon a Catalunya.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 70, §1.2', 'Pel que fa a les nacionalitats més nombroses, destaquen Romania, el Marroc i Colòmbia.', null, '8cb924a02a19d9889de9e1ba6dd9a16ab4369fcd794ab764c9c3fe37d8f00c31', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8cb924a02a19d9889de9e1ba6dd9a16ab4369fcd794ab764c9c3fe37d8f00c31')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Romania, el Marroc i Colòmbia.', true), ('B', 'El Marroc, Romania i Itàlia.', false), ('C', 'Colòmbia, la Xina i el Pakistan.', false), ('D', 'El Marroc, Bolívia i Hondures.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin saldo migratori presenta Catalunya en el període més recent (2024-2025)?', 'La guia situa Catalunya entre les regions amb saldo més negatiu, amb un resultat lleugerament negatiu d’unes 1.500 persones.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 71, §1.2', 'Catalunya presenta un saldo migratori lleugerament negatiu, d’unes 1.500 persones en el període més recent', null, 'e8faf0428717a98c25df33375a43ce032af46f1784a8a76566f340ea201dbf1f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e8faf0428717a98c25df33375a43ce032af46f1784a8a76566f340ea201dbf1f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un saldo positiu d’unes 1.500 persones.', false), ('B', 'Un saldo lleugerament negatiu d’unes 1.500 persones.', true), ('C', 'Un saldo negatiu d’unes 15.000 persones.', false), ('D', 'Un saldo positiu, com el de Madrid i les Balears.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin percentatge aproximat dels habitants de Catalunya són avui persones nascudes en altres regions o comunitats espanyoles?', 'Avui prop d’un 18% dels habitants de Catalunya han nascut en altres comunitats espanyoles; el terç fa referència al conjunt de catalans nascuts fora de Catalunya després de cada onada.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 71, §1.3', 'Avui, aproximadament un 18% del total d’habitants de Catalunya són persones nascudes en altres regions o comunitats espanyoles.', null, 'b303054ee968d34bca1cf71f2ec1c64069997ba5e65ffe0704746fcfe55e9da0', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b303054ee968d34bca1cf71f2ec1c64069997ba5e65ffe0704746fcfe55e9da0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Aproximadament un terç.', false), ('B', 'Aproximadament un 24,3%.', false), ('C', 'Aproximadament un 18%.', true), ('D', 'Aproximadament un 30%.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin municipi català destaca per tenir percentatges de població nascuda a l’estranger que superen el 50%?', 'Guissona supera el 50% de població estrangera; Castelló d’Empúries en té prop del 45%.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 74, §1.3', 'Guissona, que es manté com un dels casos més destacats, amb percentatges que superen el 50%', null, 'e16ee3f5bd70507d44613a11227c40af8488665d81b0be8bacb95e7ce3ce7890', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e16ee3f5bd70507d44613a11227c40af8488665d81b0be8bacb95e7ce3ce7890')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Guissona.', true), ('B', 'Castelló d’Empúries.', false), ('C', 'Barcelona.', false), ('D', 'Lleida.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, al voltant de quin valor se situa actualment la taxa d’atur de la població estrangera a Catalunya?', 'L’atur dels estrangers és d’un 14,1%, més del doble que el de la població espanyola (6,5%); la taxa global a Catalunya és del 8,2%.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 74, §1.3', 'Actualment, la taxa d’atur de la població estrangera se situa al voltant del 14,1%, més del doble que la de la població espanyola (6,5%), mentre que la taxa d’atur global a Catalunya és del 8,2%.', null, '6affa66a9b26c00e5d4f583a593e406dd19b855cbfe22925452e8dde5886e1c2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6affa66a9b26c00e5d4f583a593e406dd19b855cbfe22925452e8dde5886e1c2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al voltant del 6,5%.', false), ('B', 'Al voltant del 8,2%.', false), ('C', 'Més del 40%.', false), ('D', 'Al voltant del 14,1%.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina norma estableix el marc reglamentari vigent de la Llei d’estrangeria, en vigor des de l’any 2025?', 'El reglament inicial del 2011 (RD 557/2011) ha estat substituït pel Reial decret 1155/2024, que regula entrada, residència, treball i reagrupació familiar.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 76, §2.2', 'El marc reglamentari vigent queda actualment establert amb l’aprovació del Reial decret 1155/2024, de 19 de novembre, pel qual s’aprova el Reglament de la Llei orgànica 4/2000, en vigor des de l’any 2025.', null, '6ddccec8100bb759f6ceb84a2f53c1a96f54a7ace2c1524854c61e3ef350373c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6ddccec8100bb759f6ceb84a2f53c1a96f54a7ace2c1524854c61e3ef350373c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Reial decret 557/2011.', false), ('B', 'El Decret 150/2014, de 18 de novembre.', false), ('C', 'El Reial decret 1155/2024, de 19 de novembre.', true), ('D', 'La Llei 12/2009, de 30 d’octubre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina norma catalana aprovada el 2014 regula els serveis d’acollida?', 'Després de la Llei 10/2010 d’acollida, el 2014 es va aprovar el Decret 150/2014, dels serveis d’acollida.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 76, §2.2', 'El 2010 s’aprova la Llei 10/2010, de 7 de maig, d’acollida de les persones immigrades i de les retornades a Catalunya, i el 2014 el Decret 150/2014, de 18 de novembre, dels serveis d’acollida.', null, 'd3a8b95430fd13f20518bc95c9651dd241ee6b8b171f38563196d1284aaa2444', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd3a8b95430fd13f20518bc95c9651dd241ee6b8b171f38563196d1284aaa2444')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei 10/2010, de 7 de maig.', false), ('B', 'El Decret 249/2021, de 22 de juny.', false), ('C', 'La Llei 12/2007, de serveis socials.', false), ('D', 'El Decret 150/2014, de 18 de novembre.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina llei estatal es va aprovar per promoure la conciliació de la vida familiar i laboral de les persones treballadores?', 'La guia situa la Llei 39/1999 com el primer gran impuls legislatiu estatal de la conciliació; la Llei 8/2006 és catalana i s’adreça al personal de les administracions públiques.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 78, §4', 'especialment en la Llei 39/1999, de 5 de novembre, per promoure la conciliació de la vida familiar i laboral de les persones treballadores', null, 'e7e0618dc3066132dd9e523d0b56f4c9d3a1e75ef3b0c0d58b7d6986f06a6160', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e7e0618dc3066132dd9e523d0b56f4c9d3a1e75ef3b0c0d58b7d6986f06a6160')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei 39/1999, de 5 de novembre.', true), ('B', 'La Llei 3/2007, de 22 de març.', false), ('C', 'La Llei 8/2006, de 5 de juliol.', false), ('D', 'La Llei 17/2015, de 21 de juliol.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin pla aprovat pel Govern el 2023 incorpora agents d’igualtat i mesures contra la bretxa salarial, el sostre de vidre i la violència sexual en l’àmbit laboral?', 'El pla aprovat el 2023 és el Pla d’igualtat de gènere de l’Administració de la Generalitat 2023-2027, centrat en l’àmbit laboral de l’Administració.', 'mossos_a6_entorn_social', (select id from public.topics where slug = 'mossos-a6-entorn-social'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=67'), 'Guia p. 79, §4', 'L’any 2023, el Govern aprova el Pla d’igualtat de gènere de l’Administració de la Generalitat de Catalunya 2023-2027 que incorpora agents d’igualtat i mesures contra la bretxa salarial, el sostre de vidre i la violència sexual en l’àmbit laboral.', null, 'c7d00f476c54d488c8eb1928ac3c27cb22cea170108c78029cd43ee6626b31f4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c7d00f476c54d488c8eb1928ac3c27cb22cea170108c78029cd43ee6626b31f4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Pla estratègic de polítiques de dones 2012-2015.', false), ('B', 'El Pla d’igualtat de gènere de l’Administració de la Generalitat de Catalunya 2023-2027.', true), ('C', 'El Pla estratègic de polítiques d’igualtat de gènere 2019-2022.', false), ('D', 'El I Pla d’actuació per a la igualtat d’oportunitats per a les dones 1989-1992.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-a7-tic-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema A.7, pp. 83-93', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-a7-tic', 'A.7 Les tecnologies de la informació en el segle XXI') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-a7-tic' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina empresa va presentar el 1981 el primer ordinador personal, el PC?', 'El 1981 Microsoft va desenvolupar el sistema operatiu MS-DOS i IBM va presentar el primer PC; Apple va presentar el Macintosh el 1984.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 84, §1', 'Aquest any Microsoft desenvolupa el sistema operatiu MS-DOS i IBM presenta el primer ordinador personal, el PC (personal computer).', null, '02497ae737bb24ab41f43433dd3853f0306ebfa1ab69779bdbcde97a61f7fbce', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '02497ae737bb24ab41f43433dd3853f0306ebfa1ab69779bdbcde97a61f7fbce')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Apple.', false), ('B', 'Microsoft.', false), ('C', 'IBM.', true), ('D', 'Intel.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin dels conceptes fonamentals de la cibersocietat permet traslladar les persones a una realitat diferent de la que coneixem?', 'La guia defineix la realitat virtual com la possibilitat que les TIC ens traslladin a una realitat diferent de la coneguda.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 85, §1', 'Realitat virtual: les TIC permeten traslladar les persones a una realitat diferent de la que coneixem.', null, '8fa9d2b73125ef899b4587e791a04d9d02409e11fdcdfab0f6f3350402c773dd', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8fa9d2b73125ef899b4587e791a04d9d02409e11fdcdfab0f6f3350402c773dd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La hipermèdia.', false), ('B', 'La realitat virtual.', true), ('C', 'La multimèdia.', false), ('D', 'Les grans xarxes d’ordinadors.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què creen les grans xarxes d’ordinadors, un dels sis conceptes fonamentals de la cibersocietat?', 'Les grans xarxes d’ordinadors reprodueixen els sistemes de comunicació entre grups de persones; la integració de so, imatge i text és la multimèdia.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 85, §1', 'Grans xarxes d’ordinadors: creen una rèplica dels sistemes de comunicació entre grups de persones.', null, 'b17eab2ae4c4ba1b6450120eac6a63cd32fbd98167c3211fd7326db8644df39c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b17eab2ae4c4ba1b6450120eac6a63cd32fbd98167c3211fd7326db8644df39c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una integració de so, imatge i text.', false), ('B', 'Un text organitzat de forma no seqüencial.', false), ('C', 'Una única xarxa mundial de telefonia.', false), ('D', 'Una rèplica dels sistemes de comunicació entre grups de persones.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per a quins assumptes pot estar subjecte un mateix edifici o local comercial a controls de la policia administrativa?', 'Els aparells elevadors i les instal·lacions elèctriques els inspeccionen les ECA (safety); la policia administrativa controla videovigilància, accessos i personal de seguretat.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 86, §1', 'aquest mateix emplaçament pot estar subjecte a controls de la policia administrativa per a assumptes relatius a videovigilància, controls d’accessos, personal de seguretat, etc.', null, 'e7dcf470e0a7b79b46b767c76f53a4d2b3d3ef24bba8269d5f3e26cad79fb220', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e7dcf470e0a7b79b46b767c76f53a4d2b3d3ef24bba8269d5f3e26cad79fb220')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Videovigilància, controls d’accessos i personal de seguretat.', true), ('B', 'Aparells elevadors i instal·lacions elèctriques.', false), ('C', 'Prevenció de riscos laborals i seguretat ambiental.', false), ('D', 'Detecció de fum i prevenció d’incendis.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de què fa ús un sensor de detecció de fum per donar l’avís a un panell de control central?', 'El sensor envia l’avís per una interfície de xarxa, i per això cal garantir que aquesta interfície de comunicacions sigui segura.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 86, §1', 'per emetre aquest senyal el sensor fa ús d’una interfície de xarxa per donar l’avís a un panell de control central. Per tant, cal garantir que aquesta interfície de comunicacions és segura', null, '9832c0e4be434e4c23f49cc520019a0b02758d6f01adc0ff20f8ba06f54fa909', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '9832c0e4be434e4c23f49cc520019a0b02758d6f01adc0ff20f8ba06f54fa909')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'D’un senyal acústic que ha de sentir el personal de seguretat.', false), ('B', 'D’una interfície de xarxa.', true), ('C', 'D’una connexió amb una entitat col·laboradora de l’Administració.', false), ('D', 'D’un sistema de signatura electrònica.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a partir de quins recursos està relacionada ara gran part de l’activitat econòmica?', 'Històricament el treball transformava recursos de la natura; ara gran part de l’activitat econòmica parteix de recursos creats per l’home.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 86, §2', 'Ara, en canvi, gran part de l’activitat econòmica està relacionada amb la producció de béns a partir de recursos creats per l’home, com el coneixement, la cultura, l’oci i la interacció entre persones.', null, '5c2f50a0b8f216fdda55b023ef8c3fb02517bb5d71dc0aa78675bb6ea3ffe678', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5c2f50a0b8f216fdda55b023ef8c3fb02517bb5d71dc0aa78675bb6ea3ffe678')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A partir de la transformació de recursos de la natura.', false), ('B', 'A partir de la producció d’aliments.', false), ('C', 'A partir de recursos creats per l’home, com el coneixement, la cultura, l’oci i la interacció entre persones.', true), ('D', 'A partir de la mecanització quasi artesanal dels processos productius.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què té cada vegada més rellevància en l’àmbit de la formació?', 'Les TIC han impulsat la formació a distància (e-learning) i la idea d’universitat oberta.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 87, §2', 'En l’àmbit de la formació, cada vegada té més rellevància la formació a distància, l’e-learning, i el concepte d’universitat oberta.', null, '82561bc7f17ee4f546223710de01ce34fe29602cefaf18793fa47b3f9c1bec1b', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '82561bc7f17ee4f546223710de01ce34fe29602cefaf18793fa47b3f9c1bec1b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La formació presencial obligatòria.', false), ('B', 'Els exàmens en paper.', false), ('C', 'Els manuals impresos.', false), ('D', 'La formació a distància, l’e-learning, i el concepte d’universitat oberta.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com s’ha de considerar el marc legal en les estratègies de protecció de la informació?', 'Un dels principis de les estratègies de seguretat és integrar el marc legal des del començament del disseny de les polítiques.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 88, §3', 'El marc legal s’ha de considerar, des de l’inici, com una part més del disseny de les polítiques de seguretat.', null, '37748852decbf2f592bb406a534ea560bae1daacc8652f3e2ce6df713745daf2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '37748852decbf2f592bb406a534ea560bae1daacc8652f3e2ce6df713745daf2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Des de l’inici, com una part més del disseny de les polítiques de seguretat.', true), ('B', 'Només un cop s’hagin instal·lat els tallafocs i els antivirus.', false), ('C', 'Com una qüestió aliena a l’organització.', false), ('D', 'Només quan es produeixi un incident de seguretat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per què els infractors de la pirateria de productes culturals, d’oci i de programari sovint no tenen la percepció de provocar un perjudici?', 'La guia explica que l’anonimat afavoreix que els infractors no percebin el perjudici, cosa que dificulta legislar i fer complir les normes.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 90, §5', 'La pirateria de productes culturals, d’oci i de programari ha assolit proporcions monumentals, ja que els mateixos infractors, emparats per l’anonimat, sovint no tenen la percepció de provocar un perjudici', null, '44a9fe5d1c913fc0c738789b87e1d5644d232651da08c6ef43d9877d2c6e6296', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '44a9fe5d1c913fc0c738789b87e1d5644d232651da08c6ef43d9877d2c6e6296')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Perquè la pirateria està permesa per la LORTAD.', false), ('B', 'Perquè estan emparats per l’anonimat.', true), ('C', 'Perquè utilitzen el protocol SSL.', false), ('D', 'Perquè la propietat intel·lectual ja no està protegida.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quins termes està derogada la Llei orgànica 15/1999, de protecció de dades de caràcter personal?', 'La LO 15/1999 va quedar derogada per la LO 3/2018, amb l’excepció del que disposen la seva disposició addicional 14a i la transitòria 4a.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 90, §5', 'La Llei orgànica 15/1999, de 13 de desembre, de protecció de dades de caràcter personal (derogada sens perjudici del que preveuen la disposició addicional 14a i la disposició transitòria 4a de la Llei orgànica 3/2018, de 5 de desembre, de protecció de dades personals i garantia dels drets digitals)', null, '55a60aef432914ae040492185e85b77e830942713a19f2fef4c993f0c4d9bb8e', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '55a60aef432914ae040492185e85b77e830942713a19f2fef4c993f0c4d9bb8e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Està derogada totalment pel Reial decret 1720/2007.', false), ('B', 'No està derogada i continua plenament vigent.', false), ('C', 'Està derogada sens perjudici del que preveuen la disposició addicional 14a i la disposició transitòria 4a de la Llei orgànica 3/2018.', true), ('D', 'Està derogada per la Llei orgànica 5/1992 (LORTAD).', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, amb quins mitjans s’ha produït la invasió real de les tecnologies de la informació en l’esfera privada?', 'La guia assenyala el mòbil, el correu electrònic i les xarxes socials com a vies de la confusió entre el que és públic i el que és privat.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 90, §5', 'amb una invasió real de les tecnologies de la informació en l’esfera privada, amb el telèfon mòbil, el correu electrònic i les xarxes socials', null, '64dfaf9adc37c8aaf70135a894752973a7b16a2a77916b757655322179b11fba', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '64dfaf9adc37c8aaf70135a894752973a7b16a2a77916b757655322179b11fba')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Amb el televisor, la ràdio i la premsa escrita.', false), ('B', 'Amb els tallafocs, els antivirus i el protocol SSL.', false), ('C', 'Amb els aparells elevadors i les instal·lacions elèctriques.', false), ('D', 'Amb el telèfon mòbil, el correu electrònic i les xarxes socials.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què fa possible que els sistemes d’intel·ligència artificial operin de manera cada vegada més autònoma i eficient?', 'La IA aprofita les dades dels dispositius connectats i l’augment de la capacitat de càlcul i emmagatzematge per funcionar amb més autonomia.', 'mossos_a7_tic', (select id from public.topics where slug = 'mossos-a7-tic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=83'), 'Guia p. 91, §6.1', 'El gran volum de dades generades pels dispositius connectats, juntament amb l’augment de la capacitat de càlcul i d’emmagatzematge, fa possible que aquests sistemes operin de manera cada vegada més autònoma i eficient.', null, 'b456fc1a548124416306ce6b17c5bcb5b9cb61f4a5a3509f7f77aabda7b52ffc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b456fc1a548124416306ce6b17c5bcb5b9cb61f4a5a3509f7f77aabda7b52ffc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El gran volum de dades generades pels dispositius connectats, juntament amb l’augment de la capacitat de càlcul i d’emmagatzematge.', true), ('B', 'La desconnexió d’internet i de la internet de les coses.', false), ('C', 'La supervisió humana de cada decisió adoptada.', false), ('D', 'La reducció del volum de dades disponibles.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b1-estatut-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.1, pp. 94-106', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b1-estatut', 'B.1 L''Estatut d''autonomia de Catalunya') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b1-estatut' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quina data es va iniciar el procés de reforma de l’Estatut, després de les eleccions autonòmiques del novembre de 2003?', 'El procés de reforma va començar el 9 de febrer de 2004; el Ple del Parlament va aprovar la proposta el 30 de setembre de 2005.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 97, §1.1', 'el 9 de febrer de 2004 s’iniciava el procés de reforma de l’Estatut', null, 'b8aabcbed6e16c548d7dc14651075155d3f29260291a78405eea684d602573d3', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'b8aabcbed6e16c548d7dc14651075155d3f29260291a78405eea684d602573d3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El 30 de setembre de 2005.', false), ('B', 'El 9 de febrer de 2004.', true), ('C', 'El 18 de juny de 2006.', false), ('D', 'El 10 de maig de 2006.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, amb quin resultat de votació va aprovar el Ple del Parlament el text de la proposta de reforma de l’Estatut?', 'La proposta es va aprovar el 30 de setembre de 2005 amb 120 vots a favor i 15 en contra.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 97, §1.1', 'el text de la proposta fou aprovat pel Ple del Parlament el 30 de setembre de 2005 (amb 120 vots a favor i 15 en contra)', null, 'c1afb7a02422281d7e90889e1f7856dda0dbb9054e9d9f49592143df02545fc1', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c1afb7a02422281d7e90889e1f7856dda0dbb9054e9d9f49592143df02545fc1')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Amb 135 vots a favor i cap en contra.', false), ('B', 'Amb 120 vots a favor i 15 en contra.', true), ('C', 'Amb 89 vots a favor i 46 en contra.', false), ('D', 'Amb 105 vots a favor i 30 en contra.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui integrava la Comissió Conjunta Paritària en què es va formalitzar l’acord sobre el text de la reforma de l’Estatut?', 'La Comissió Conjunta Paritària la formaven la Comissió Constitucional del Congrés i una delegació del Parlament, i va emetre el Dictamen de 21 de març de 2006.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 97, §1.1', 'discussió dins la Comissió Conjunta Paritària, integrada per la Comissió Constitucional del Congrés i una delegació del Parlament de Catalunya, en què es va formalitzar l’acord sobre el text (Dictamen de 21 de març de 2006)', null, '934c844a5c215a1bc7edcf66b6a5aa2fc668f15ad7a7717ff8f7f19cb131701a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '934c844a5c215a1bc7edcf66b6a5aa2fc668f15ad7a7717ff8f7f19cb131701a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Comissió Constitucional del Senat i el Govern de la Generalitat.', false), ('B', 'La Comissió d’Organització i Administració de la Generalitat i el Consell Consultiu.', false), ('C', 'La Comissió Constitucional del Congrés i una delegació del Parlament de Catalunya.', true), ('D', 'Els líders polítics catalans reunits a Miravet.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quina data es va celebrar el referèndum que va posar fi al procés de reforma de l’Estatut?', 'El referèndum, amb resultat positiu, es va fer el 18 de juny de 2006; la reforma va entrar en vigor el 9 d’agost de 2006.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 97, §1.1', 'El procés va finalitzar amb el referèndum del dia 18 de juny de 2006, en què s’obtingué un resultat positiu.', null, '276febd46b04e79a5576b0c41ddb3a332109b74a585f852c06bd0b3fb984dbde', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '276febd46b04e79a5576b0c41ddb3a332109b74a585f852c06bd0b3fb984dbde')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El 18 de juny de 2006.', true), ('B', 'El 9 d’agost de 2006.', false), ('C', 'El 30 de març de 2006.', false), ('D', 'El 19 de juliol de 2006.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin procediment de la Constitució va seguir l’elaboració de l’EAC de 1979 com a estatut pactat?', 'L’article 152.1 CE reforça el caràcter bilateral exigint una negociació entre les Corts Generals i els representants de l’assemblea proponent.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 98, §1.2', 'Com a estatut pactat, l’elaboració de l’EAC de 1979 va seguir el procediment de l’article 152.1 CE, que reforça el caràcter bilateral mitjançant l’exigència d’una negociació entre les Corts Generals i els representants de l’assemblea proponent', null, '168a25352ea917f07c247e29248fe02e3b15c0ea7d56e27a522be171406f1288', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '168a25352ea917f07c247e29248fe02e3b15c0ea7d56e27a522be171406f1288')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El de l’article 147.2 CE.', false), ('B', 'El de l’article 150 CE.', false), ('C', 'El de l’article 149.1 CE.', false), ('D', 'El de l’article 152.1 CE.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines disposicions conté l’EAC de 2006?', 'La guia detalla quinze addicionals, dues transitòries, una derogatòria i quatre finals.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 101, §2.2', '3. Disposicions: quinze disposicions addicionals, dues disposicions transitòries, una disposició derogatòria i quatre disposicions finals.', null, '0def9c09dedb317c31931724fdf9b6786fef4b3033500faa14177a8ddae7c3eb', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0def9c09dedb317c31931724fdf9b6786fef4b3033500faa14177a8ddae7c3eb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Quinze disposicions addicionals, dues disposicions transitòries, una disposició derogatòria i quatre disposicions finals.', true), ('B', 'Quatre disposicions addicionals, quinze disposicions transitòries, dues disposicions derogatòries i una disposició final.', false), ('C', 'Dues disposicions addicionals, quatre disposicions transitòries, una disposició derogatòria i quinze disposicions finals.', false), ('D', 'Set disposicions addicionals, dues disposicions transitòries i cap disposició derogatòria.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin títol de l’EAC regula la reforma de l’Estatut i quins articles comprèn?', 'La reforma de l’Estatut és al títol setè (articles 222 i 223); el sisè tracta del finançament.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 101, §2.2', 'Títol setè: “De la reforma de l’Estatut” (articles 222 i 223)', null, 'cc34fa2111c865fb36fe2794a84ac84f9e864d0cd119bd964c5cc42e08db9503', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'cc34fa2111c865fb36fe2794a84ac84f9e864d0cd119bd964c5cc42e08db9503')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El títol sisè, articles del 201 al 221.', false), ('B', 'El títol cinquè, articles del 174 al 200.', false), ('C', 'El títol setè, articles 222 i 223.', true), ('D', 'El títol tercer, articles del 95 al 109.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin efecte té el reconeixement estatutari de drets i deures sobre les competències de la Generalitat?', 'La guia precisa que el catàleg de drets no altera el repartiment competencial entre la Generalitat i l’Estat.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 102, §3', 'El reconeixement estatutari de drets i deures no atribueix directament competències a la Generalitat, ni implica cap modificació del sistema de distribució de competències amb l’Estat.', null, '586ee8dbba5cd387ef005cac3fa714b125684c5b90bf00998b8488044d9ab1da', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '586ee8dbba5cd387ef005cac3fa714b125684c5b90bf00998b8488044d9ab1da')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Atribueix directament noves competències a la Generalitat.', false), ('B', 'Modifica el sistema de distribució de competències amb l’Estat.', false), ('C', 'Converteix totes les competències compartides en exclusives.', false), ('D', 'No atribueix directament competències a la Generalitat ni implica cap modificació del sistema de distribució de competències amb l’Estat.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quines condicions són exigibles davant la jurisdicció els principis rectors del capítol V del títol primer de l’EAC?', 'Les garanties dels principis rectors són més reduïdes: informen la legislació i l’actuació pública i són exigibles d’acord amb les normes que els despleguen.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 102, §3', 's’estableix que són exigibles davant la jurisdicció d’acord amb les normes que els despleguen', null, 'd12b745257204cc03bb7ccb2da319d0489a5eed2d9075dc591069bc6125a07c2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd12b745257204cc03bb7ccb2da319d0489a5eed2d9075dc591069bc6125a07c2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'D’acord amb les normes que els despleguen.', true), ('B', 'Directament, com a drets subjectius.', false), ('C', 'Només mitjançant recurs d’empara davant el Tribunal Constitucional.', false), ('D', 'En cap cas, perquè no tenen cap garantia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina és la principal novetat pel que fa a les potestats normatives en les competències executives de la Generalitat?', 'Abans la Generalitat només podia dictar reglaments organitzatius (ad intra); ara també pot dictar reglaments executius de caràcter material (ad extra).', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 103, §4.1', 'la principal novetat és el reconeixement a la Generalitat de la potestat de dictar reglaments executius de caràcter material (ad extra), mentre que abans es limitava als reglaments organitzatius (ad intra)', null, '02c703960eb58dcd9a65dbbdce08838acf6d4a2adabf95dfc6c6a72947614456', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '02c703960eb58dcd9a65dbbdce08838acf6d4a2adabf95dfc6c6a72947614456')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La potestat de dictar lleis de bases.', false), ('B', 'La potestat de fixar les bases de les competències compartides.', false), ('C', 'El reconeixement de la potestat de dictar reglaments executius de caràcter material (ad extra).', true), ('D', 'La limitació als reglaments organitzatius (ad intra).', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què indica la clàusula «en tot cas» que precedeix la llista de submatèries de cada article de competències?', 'La clàusula «en tot cas» permet afegir per via interpretativa altres subsectors connectats amb la matèria principal.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 104, §4.3', 'la llista de submatèries és precedida de la clàusula “en tot cas”, indicativa que l’enumeració no és tancada o exhaustiva', null, '9336d90ae5e9fc99db3acfc550623167eddefbfc84621859abe875dbc517e35f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '9336d90ae5e9fc99db3acfc550623167eddefbfc84621859abe875dbc517e35f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que la competència és sempre exclusiva.', false), ('B', 'Que l’enumeració no és tancada o exhaustiva.', true), ('C', 'Que la matèria correspon en tot cas a l’Estat.', false), ('D', 'Que la llista només es pot ampliar per reforma de l’Estatut.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quin d’aquests àmbits participa la Generalitat a través de la Junta de Seguretat?', 'A través de la Junta de Seguretat la Generalitat participa en la coordinació de polítiques i cossos policials i en el bescanvi d’informació internacional; les altres opcions són funcions pròpies de l’article 164.', 'mossos_b1_estatut', (select id from public.topics where slug = 'mossos-b1-estatut'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf'), 'Guia p. 105, §5', 'A través de la Junta, la Generalitat participa en: – La coordinació de les polítiques de seguretat i de l’activitat dels cossos policials de l’Estat i de Catalunya. – El bescanvi d’informació en l’àmbit internacional i en les relacions de col·laboració i auxili amb les autoritats policíaques d’altres països.', null, '8b62a9a4dc0f79b34a3b62fc958799b197af4ed27dcbf6b2fd2deb67f01144d7', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8b62a9a4dc0f79b34a3b62fc958799b197af4ed27dcbf6b2fd2deb67f01144d7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En la creació i l’organització de la Policia de la Generalitat - Mossos d’Esquadra.', false), ('B', 'En el control i la vigilància del trànsit.', false), ('C', 'En les funcions governatives sobre l’exercici dels drets de reunió i manifestació.', false), ('D', 'En el bescanvi d’informació en l’àmbit internacional i en les relacions de col·laboració i auxili amb les autoritats policíaques d’altres països.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b2-institucions-catalunya-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.2, pp. 107-117', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b2-institucions-catalunya', 'B.2 Les institucions polítiques de Catalunya') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b2-institucions-catalunya' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a partir de quines normes es regulen les relacions entre el Parlament i el Govern de la Generalitat?', 'Les relacions Parlament-Govern es regulen al capítol IV del títol II de l’EAC i a la Llei 13/2008, de la presidència de la Generalitat i del Govern.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 108, §1', 'Les relacions entre el Parlament i el Govern es regulen a partir del que estableixen el capítol IV del títol II de l’EAC i la Llei 13/2008, del 5 de novembre, de la presidència de la Generalitat i del Govern.', null, '214fb0e69d565542f1686e85e0582513960631b6da07419fd857db3a470976b6', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '214fb0e69d565542f1686e85e0582513960631b6da07419fd857db3a470976b6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El títol I de la Constitució i la Llei 3/1982.', false), ('B', 'El capítol IV del títol II de l’EAC i la Llei 13/2008, del 5 de novembre, de la presidència de la Generalitat i del Govern.', true), ('C', 'El Reglament del Parlament de 22 de desembre de 2005 i el Decret 421/2006.', false), ('D', 'L’article 164 de l’EAC i la Llei electoral de Catalunya.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què ha d’establir la llei electoral de Catalunya per a l’elaboració de les llistes electorals, segons diu expressament l’EAC?', 'L’EAC obliga la llei electoral a incorporar criteris de paritat entre homes i dones en les llistes electorals.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 109, §2', 'L’EAC diu expressament que la llei electoral de Catalunya ha d’establir criteris de paritat entre homes i dones per a l’elaboració de les llistes electorals.', null, '72bcc660e100a623a7d45d5959c475f59a7a66a916329cd46612206d38963967', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '72bcc660e100a623a7d45d5959c475f59a7a66a916329cd46612206d38963967')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un mínim de cinc candidats per circumscripció.', false), ('B', 'Criteris de residència a la circumscripció.', false), ('C', 'Criteris de paritat entre homes i dones.', true), ('D', 'Una limitació de mandats per als candidats.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com són les lleis del Parlament de Catalunya, des del punt de vista jeràrquic, respecte de les de les Corts Generals?', 'Jeràrquicament són iguals a les lleis de les Corts Generals, tot i que tenen limitades les matèries sobre les quals poden actuar.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 111, §2', 'Les lleis del Parlament, des del punt de vista jeràrquic, són iguals a les de les Corts Generals de l’Estat i, de la mateixa manera que aquestes, des del punt de vista de la competència, tenen limitades les matèries sobre les quals poden actuar.', null, 'c1ddee1a4ba3612f36351b30d1c2ca4820ae2ddee46fa5513151a7414b75caf3', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c1ddee1a4ba3612f36351b30d1c2ca4820ae2ddee46fa5513151a7414b75caf3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Són iguals.', true), ('B', 'Són inferiors.', false), ('C', 'Són superiors dins de Catalunya.', false), ('D', 'Tenen rang reglamentari.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina peculiaritat té la llei de pressupostos de la Generalitat respecte de les altres lleis?', 'La llei de pressupostos és una llei com les altres però amb iniciativa reservada al Govern i preferència de tramitació.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 111, §2', 'l’aprovació dels pressupostos de la Generalitat, que no deixa de ser una llei com les altres, però amb algunes peculiaritats importants (la iniciativa es reserva al Govern i té preferència en la tramitació, entre altres especificitats procedimentals)', null, '9e84cb5c22b69a396d1b0da2618a8a9b1aeac58763a99ac359cd5c284a3bad3a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '9e84cb5c22b69a396d1b0da2618a8a9b1aeac58763a99ac359cd5c284a3bad3a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Requereix sempre la majoria de tres cinquenes parts.', false), ('B', 'La iniciativa es reserva al Govern i té preferència en la tramitació.', true), ('C', 'La pot proposar qualsevol grup parlamentari.', false), ('D', 'No es publica en el Diari Oficial de la Generalitat de Catalunya.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants diputats, com a màxim, pot nomenar el Parlament en la comissió que defensa una proposició de llei tramesa a la mesa del Congrés?', 'El Parlament pot trametre una proposició de llei al Congrés i nomenar una comissió d’un màxim de tres diputats per defensar-la.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 111, §2', 'trametre a la mesa del Congrés una proposició de llei, nomenant una comissió de màxim tres diputats per defensar aquesta iniciativa legislativa', null, '0f1d038de336c92538b77fe63abe2e829c12f641280b3e94b8ef172cd3ed1b28', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0f1d038de336c92538b77fe63abe2e829c12f641280b3e94b8ef172cd3ed1b28')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Cinc.', false), ('B', 'Set.', false), ('C', 'Vuit.', false), ('D', 'Tres.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina d’aquestes atribucions correspon al president o presidenta com a representant suprem de la Generalitat?', 'Convocar eleccions és una atribució com a representant suprem de la Generalitat; promulgar lleis i demanar la col·laboració de l’Estat corresponen al representant ordinari de l’Estat, i presidir el Govern, al cap del Govern.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 112, §3', 'Com a representant suprem de la Generalitat, correspon al president o presidenta: a) mantenir les relacions amb les altres institucions de l’Estat i les seves administracions públiques; b) signar els convenis i els acords de cooperació amb les comunitats autònomes; c) convocar eleccions al Parlament de Catalunya, i d) nomenar els alts càrrecs de la Generalitat que les lleis determinen.', null, '59842a36c9b64c49ad1540b807955582d60adfdebabf728eff205f7aae1d2742', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '59842a36c9b64c49ad1540b807955582d60adfdebabf728eff205f7aae1d2742')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Promulgar, en nom del rei, les lleis de Catalunya.', false), ('B', 'Convocar eleccions al Parlament de Catalunya.', true), ('C', 'Convocar i presidir les reunions del Govern.', false), ('D', 'Demanar la col·laboració de les autoritats de l’Estat a Catalunya.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de quina manera pot el president o presidenta de la Generalitat nomenar i separar un conseller primer o consellera primera, d’acord amb l’article 69 de l’EAC?', 'L’article 69 de l’EAC permet al president nomenar i separar per decret un conseller primer, amb l’obligació de donar-ne compte al Parlament.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 113, §4', 'L’article 69 disposa que el president o presidenta de la Generalitat per decret pot nomenar i separar un conseller primer o consellera primera, i donar compte al Parlament en cas de realitzar aquesta gestió.', null, 'bc205445c90b8e88968fa331baadf9c439a73e3bc2f883b0cc15875614cfcedc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'bc205445c90b8e88968fa331baadf9c439a73e3bc2f883b0cc15875614cfcedc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Per decret, donant compte al Parlament.', true), ('B', 'Amb l’autorització prèvia del Parlament per majoria absoluta.', false), ('C', 'A proposta del Govern i amb nomenament del rei.', false), ('D', 'Per acord de la Mesa del Parlament.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin tipus de responsabilitat davant el Parlament recull l’article 74 de l’EAC per al president o presidenta de la Generalitat i els consellers?', 'L’article 74 de l’EAC estableix la responsabilitat solidària del Govern davant el Parlament, compatible amb la directa de cada membre.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 113, §4', 'L’article 74 recull la responsabilitat solidària del president o presidenta de la Generalitat i els consellers davant el Parlament, sens perjudici de la responsabilitat directa de cadascun.', null, '1182e46b14e423631284635a9abaa535af82f82673b0eda0c4352be8a088c352', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '1182e46b14e423631284635a9abaa535af82f82673b0eda0c4352be8a088c352')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una responsabilitat exclusivament penal.', false), ('B', 'Una responsabilitat només individual de cada conseller.', false), ('C', 'Una responsabilitat davant el Tribunal Superior de Justícia.', false), ('D', 'Una responsabilitat solidària, sens perjudici de la responsabilitat directa de cadascun.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què necessita el Govern per poder dictar decrets legislatius, d’acord amb l’article 63 de l’EAC?', 'Els decrets legislatius requereixen delegació prèvia del Parlament; la necessitat extraordinària i urgent és el pressupòsit dels decrets llei (article 64).', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 113, §4', 'el Govern pot dictar normes amb rang de llei (decrets legislatius), facultat reconeguda a l’article 63 de l’EAC i que necessita la delegació prèvia atorgada pel Parlament', null, 'bb575491187436a6620452e8ee91ffd2c2cae3d9943b5e8378082b6faf1e07a0', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'bb575491187436a6620452e8ee91ffd2c2cae3d9943b5e8378082b6faf1e07a0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una situació de necessitat extraordinària i urgent.', false), ('B', 'Un dictamen previ de la Comissió Jurídica Assessora.', false), ('C', 'La delegació prèvia atorgada pel Parlament.', true), ('D', 'L’autorització de les Corts Generals.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de quin tipus d’autonomia gaudeix el Consell de Garanties Estatutàries?', 'La guia atribueix al Consell de Garanties Estatutàries autonomia orgànica, funcional i pressupostària.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 114, §5.1', 'El Consell de Garanties Estatutàries té autonomia orgànica, funcional i pressupostària.', null, 'f6487c7cfd058ee8d7f41561aaea12260b288305783075dbc3f5147c5391e776', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'f6487c7cfd058ee8d7f41561aaea12260b288305783075dbc3f5147c5391e776')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només d’autonomia funcional.', false), ('B', 'D’autonomia legislativa i reglamentària.', false), ('C', 'D’autonomia orgànica, funcional i pressupostària.', true), ('D', 'No té autonomia, perquè depèn orgànicament del Govern.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què pot fer el Síndic de Greuges respecte de les autoritats i el personal al servei de l’Administració?', 'El Síndic de Greuges no té facultats per modificar ni anul·lar actes; només pot formular recomanacions, suggeriments i recordatoris.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 115, §5.2', 'El Síndic pot formular a les autoritats i al personal al servei de l’Administració recomanacions, suggeriments i recordatoris relatius a llurs deures legals, però en cap cas no pot modificar o anul·lar actes o resolucions administratives.', null, 'c7765342fecce24e31e2680b24ba4023a5c654cda65da6c97221999189e0c925', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c7765342fecce24e31e2680b24ba4023a5c654cda65da6c97221999189e0c925')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Formular recomanacions, suggeriments i recordatoris relatius a llurs deures legals, però en cap cas no pot modificar o anul·lar actes o resolucions administratives.', true), ('B', 'Anul·lar els actes administratius contraris als drets fonamentals.', false), ('C', 'Imposar sancions disciplinàries al personal de l’Administració.', false), ('D', 'Investigar les queixes pendents de resolució judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de qui depèn orgànicament la Sindicatura de Comptes?', 'La Sindicatura depèn orgànicament del Parlament, però actua amb total independència respecte dels ens que fiscalitza.', 'mossos_b2_institucions_catalunya', (select id from public.topics where slug = 'mossos-b2-institucions-catalunya'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=107'), 'Guia p. 115, §5.3', 'La Sindicatura de Comptes depèn orgànicament del Parlament de Catalunya, però, en l’exercici de les seves funcions, ha d’actuar amb submissió a l’ordenament jurídic i amb total independència', null, '378247b1ccedeab1a4674ce65822bdd856256677dc8f5bb56926cbe7ed2ffc40', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '378247b1ccedeab1a4674ce65822bdd856256677dc8f5bb56926cbe7ed2ffc40')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Del Govern de la Generalitat.', false), ('B', 'Del Tribunal de Comptes de l’Estat.', false), ('C', 'Del Departament d’Economia.', false), ('D', 'Del Parlament de Catalunya.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b3-ordenament-juridic-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.3, pp. 118-128', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b3-ordenament-juridic', 'B.3 L''ordenament jurídic de l''Estat') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b3-ordenament-juridic' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina característica de l’ordenament jurídic espanyol fa referència al fet que les expressions normatives són el reflex de diversos centres de producció jurídica?', 'La pluralitat reflecteix els diversos centres de producció jurídica, tenint en compte l’Estat de les autonomies i la presència a la Unió Europea.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 119, §1.1', 'Pluralitat: les expressions normatives són el reflex d’una pluralitat de centres de producció jurídica, que han de tenir en compte l’Estat de les autonomies com a organització territorial de l’Estat espanyol i la seva presència a la Unió Europea.', null, 'cd61372d0e9e354534a3b53f103cdc3da35bff3e3bf6a53b8ba2ff0696f7c0fb', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'cd61372d0e9e354534a3b53f103cdc3da35bff3e3bf6a53b8ba2ff0696f7c0fb')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La unitat.', false), ('B', 'La coherència.', false), ('C', 'La pluralitat.', true), ('D', 'La plenitud.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, d’acord amb el principi de competència, què cal perquè una norma sigui vàlida dins l’ordenament jurídic?', 'El principi de competència exigeix l’òrgan competent i el procediment previst en una norma superior; les altres opcions descriuen la temporalitat i l’especialitat.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 120, §1.2', 'Principi de competència: perquè una norma sigui vàlida dins l’ordenament jurídic ha d’haver estat aprovada per l’òrgan competent i d’acord amb el procediment establert en una norma de rang superior.', null, '76601dc774a0c8e8f2508d6d0d61d488c9e5a29be85d7eaa93f3c00a2830f00e', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '76601dc774a0c8e8f2508d6d0d61d488c9e5a29be85d7eaa93f3c00a2830f00e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que sigui posterior en el temps a la norma que regula la mateixa matèria.', false), ('B', 'Que sigui més especial i concreta que la norma general.', false), ('C', 'Que hagi estat publicada al Butlletí Oficial de l’Estat.', false), ('D', 'Que hagi estat aprovada per l’òrgan competent i d’acord amb el procediment establert en una norma de rang superior.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina norma s’esmenta com a base per dividir les fonts del dret administratiu en directes i indirectes?', 'La guia remet al Codi civil per classificar les fonts del dret administratiu en directes (primàries i subsidiàries) i indirectes.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 120, §1.3', 'Per això s’esmenta el Codi civil, segons el qual les fonts del dret administratiu es divideixen en:', null, '3b16014aa70c36db9bcc1620ea6f11916c506ab0dac0e93ba524cd64a9c7016d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3b16014aa70c36db9bcc1620ea6f11916c506ab0dac0e93ba524cd64a9c7016d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei 50/1997, del Govern.', false), ('B', 'El Codi civil.', true), ('C', 'La Llei orgànica del poder judicial.', false), ('D', 'L’Estatut d’autonomia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per què gaudeix la Constitució de legalitat formal suprema?', 'La legalitat formal suprema deriva del procediment especial de reforma; la material, del fet que determina les fonts del dret i que totes les normes l’han de respectar.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 121, §2.1', 'la CE gaudeix de legalitat formal suprema, perquè és immune davant les altres normes, en tant que té un procediment especial de reforma, diferent del de les altres normes', null, 'dba602b42e364f05b3a0484d2f6a30cf9589d560da0971d55e8d53cf648f1c7a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'dba602b42e364f05b3a0484d2f6a30cf9589d560da0971d55e8d53cf648f1c7a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Perquè és immune davant les altres normes, en tant que té un procediment especial de reforma, diferent del de les altres normes.', true), ('B', 'Perquè va ser aprovada per majoria simple de les Corts Generals.', false), ('C', 'Perquè no pot ser interpretada pels tribunals.', false), ('D', 'Perquè ha estat reformada en dues ocasions.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina part de la Constitució fa referència als principis constitucionals relatius a la forma d’Estat, les llengües oficials, la bandera, els partits polítics, els sindicats i les Forces Armades?', 'Aquests principis són al títol preliminar; el títol I tracta dels drets fonamentals i el II, de la Corona.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 122, §2.2', 'El títol preliminar fa referència als principis constitucionals relatius a la forma d’Estat, la forma de govern, la sobirania, l’organització territorial de l’Estat, les llengües oficials, la bandera, els partits polítics, els sindicats i les Forces Armades.', null, '8e8e0ae1bc5cc6f4044804fb2b6a644655fab7a9cf6671c4f197e40baec042dc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8e8e0ae1bc5cc6f4044804fb2b6a644655fab7a9cf6671c4f197e40baec042dc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El títol I.', false), ('B', 'El preàmbul.', false), ('C', 'El títol II.', false), ('D', 'El títol preliminar.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina possibilitat té el Senat en la fase d’elaboració o tramitació d’una llei ordinària?', 'La tramitació s’inicia al Congrés i després passa al Senat, que pot vetar o esmenar el text; l’aprovació final és del Congrés.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 123, §3.2', 'S’inicia al Congrés i posteriorment es tramet al Senat, que té la possibilitat de vetar o esmenar el text.', null, 'a32f8207294dac8833c18a1ea829d4ff1e9154b6a4e07e8562682d1131478190', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a32f8207294dac8833c18a1ea829d4ff1e9154b6a4e07e8562682d1131478190')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Aprovar definitivament la llei per majoria simple.', false), ('B', 'Vetar o esmenar el text.', true), ('C', 'Iniciar sempre la tramitació abans que el Congrés.', false), ('D', 'Sancionar i promulgar la llei.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, un cop aprovada una llei ordinària, a qui es remet perquè l’enviï al rei per a la seva sanció i promulgació?', 'La llei aprovada es remet al president del Congrés, que l’envia al rei per sancionar-la, promulgar-la i ordenar-ne la publicació al BOE.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 123, §3.2', 'Un cop aprovada la llei, es remet al president del Congrés perquè l’enviï al rei per a la seva sanció i promulgació i perquè n’ordeni la publicació al Butlletí Oficial de l’Estat (BOE).', null, '5a63098a0fd1f1dce9273e90de4500bf64d9f1e65f2cafa85f99d1f29e5dddac', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5a63098a0fd1f1dce9273e90de4500bf64d9f1e65f2cafa85f99d1f29e5dddac')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al president del Govern.', false), ('B', 'Al president del Senat.', false), ('C', 'Al president del Congrés.', true), ('D', 'Al ministre de Justícia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com pot el Congrés modificar el contingut d’un decret llei després de convalidar-lo?', 'Si el Congrés vol modificar-ne el contingut, pot tramitar el decret llei com a projecte de llei pel procediment d’urgència.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 124, §4.1', 'Posteriorment, si el Congrés vol modificar-ne el contingut, els pot tramitar com a projectes de llei, seguint el procediment d’urgència.', null, '0f5ec422a23f28ae0dd7d8aea15a43781a185077de2a4887f05d8563fbc4b2af', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0f5ec422a23f28ae0dd7d8aea15a43781a185077de2a4887f05d8563fbc4b2af')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Tramitant-lo com a projecte de llei, seguint el procediment d’urgència.', true), ('B', 'Aprovant un decret legislatiu.', false), ('C', 'Mitjançant una ordre ministerial.', false), ('D', 'No el pot modificar en cap cas.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, mitjançant quina norma s’ha de fer la delegació legislativa quan el Parlament encarrega al Govern l’elaboració d’un text refós?', 'El text refós, que unifica i harmonitza disposicions vigents, es delega per llei ordinària; el text articulat, per llei de bases.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 124, §4.2', 'Si el Parlament encarrega al Govern l’elaboració d’un text refós, que unifiqui i harmonitzi diferents disposicions normatives vigents, la delegació s’ha de fer mitjançant l’aprovació d’una llei ordinària.', null, '9b153177be4204df054ee14a1543cf16313f74b828a7d380ff64340d598660e4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '9b153177be4204df054ee14a1543cf16313f74b828a7d380ff64340d598660e4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Mitjançant una llei de bases.', false), ('B', 'Mitjançant una llei orgànica.', false), ('C', 'Mitjançant un decret llei.', false), ('D', 'Mitjançant l’aprovació d’una llei ordinària.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin article de la Constitució atribueix en exclusiva al Govern la potestat reglamentària?', 'L’article 97 CE atribueix la potestat reglamentària al Govern; el 86.1 tracta del decret llei, el 82 de la delegació legislativa i el 106.1 del control dels tribunals.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 124, §5.1', 'L’article 97 de la CE atribueix en exclusiva al Govern la potestat reglamentària, d’acord amb la CE i les lleis.', null, '8ac7e15863ea9a80f860d2811cd82df99d9eeedcc140da7afcb6afdf7bf2a8cd', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8ac7e15863ea9a80f860d2811cd82df99d9eeedcc140da7afcb6afdf7bf2a8cd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’article 97.', true), ('B', 'L’article 86.1.', false), ('C', 'L’article 106.1.', false), ('D', 'L’article 82.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com s’anomenen, pel seu contingut material, els reglaments que estableixen una regulació que afecta els drets i els interessos dels ciutadans?', 'Els reglaments jurídics afecten drets i interessos dels ciutadans; els organitzatius estableixen normes internes de l’Administració.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 125, §5.2', 'a) jurídics, si estableixen una regulació que afecta els drets i els interessos dels ciutadans i, per tant, tenen efectes fora de l’àmbit estricte de l’Administració', null, 'cad7c206a0ae6ea527bd59463e10b1bcd010309cc13e223f5635a20f55cffe0f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'cad7c206a0ae6ea527bd59463e10b1bcd010309cc13e223f5635a20f55cffe0f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Organitzatius.', false), ('B', 'Jurídics.', true), ('C', 'Independents.', false), ('D', 'Executius.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com es fa l’adopció i autenticació del text d’un tractat internacional?', 'L’adopció i autenticació es fa amb la signatura del representant de l’Estat, autoritzada pel Consell de Ministres; la ratificació correspon a la fase de manifestació del consentiment.', 'mossos_b3_ordenament_juridic', (select id from public.topics where slug = 'mossos-b3-ordenament-juridic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=118'), 'Guia p. 126, §6.2', 'b) L’adopció i autenticació del text del tractat, mitjançant la signatura del representant de l’Estat, prèvia autorització del Consell de Ministres.', null, 'a73307da7485b99eace02568afb1a8a79365315d1a2050f15ffe424467dd9737', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a73307da7485b99eace02568afb1a8a79365315d1a2050f15ffe424467dd9737')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Mitjançant la ratificació del cap de l’Estat.', false), ('B', 'Mitjançant una llei orgànica de les Corts Generals.', false), ('C', 'Mitjançant la signatura del representant de l’Estat, prèvia autorització del Consell de Ministres.', true), ('D', 'Mitjançant la publicació al Butlletí Oficial de l’Estat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b4-drets-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.4, pp. 129-141', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b4-drets', 'B.4 Els drets humans i els drets constitucionals') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b4-drets' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per a què necessiten una llei els drets personals o de llibertat?', 'La guia indica que aquests drets no necessiten una llei per regular-ne l’exercici, sinó per protegir-los, i que vinculen directament les administracions.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 131, §2.1', 'Aquests drets no necessiten una llei per regular l’exercici del dret, sinó per protegir-los. En tot cas, vinculen directament les administracions públiques que els han de respectar.', null, 'c5f316e02f2f1d90b8e8f34eeff8c264898db09d0ec1aad9900e8815e1c84892', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c5f316e02f2f1d90b8e8f34eeff8c264898db09d0ec1aad9900e8815e1c84892')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Per regular-ne l’exercici.', false), ('B', 'Per reconèixer-ne la titularitat als estrangers.', false), ('C', 'Per protegir-los.', true), ('D', 'Per poder vincular les administracions públiques.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, amb quin model d’Estat es relaciona el reconeixement dels drets econòmics i socials?', 'Els drets econòmics i socials es vinculen a l’Estat social, que ha d’intervenir en l’economia i garantir un mínim de prestacions.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 131-132, §2.3', 'El reconeixement d’aquests drets es relaciona amb l’Estat social, que es caracteritza, entre altres qüestions, pel fet que l’Estat ha d’intervenir en el sistema econòmic i en les relacions laborals i', null, '6549c73af114bd3d305e77ef1dbf1168d61a556b7b0a2d975190ad6d43095251', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6549c73af114bd3d305e77ef1dbf1168d61a556b7b0a2d975190ad6d43095251')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Amb l’Estat de dret.', false), ('B', 'Amb l’Estat democràtic.', false), ('C', 'Amb l’Estat liberal.', false), ('D', 'Amb l’Estat social.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quin termini s’ha de comunicar al jutge la detenció practicada durant l’estat d’excepció?', 'En l’estat d’excepció la detenció pot durar fins a 10 dies, però s’ha de comunicar al jutge en 24 hores.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 139, §8.1', 'S’ha de comunicar la detenció al jutge en el termini de 24 hores.', null, 'f96cb6935968783b283f15f3499dc53ae61be410502db1481bffcad784ddab13', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'f96cb6935968783b283f15f3499dc53ae61be410502db1481bffcad784ddab13')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el termini de 24 hores.', true), ('B', 'En el termini de 72 hores.', false), ('C', 'En el termini de 10 dies.', false), ('D', 'De forma immediata, sense termini concret.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui declara l’estat d’excepció?', 'L’estat d’excepció el declara el Govern per decret del Consell de Ministres amb l’autorització prèvia del Congrés; el de setge, en canvi, el declara el Congrés per majoria absoluta.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 139, §8.1', 'Aquest estat el declara el Govern, mitjançant decret acordat en Consell de Ministres, prèvia autorització del Congrés dels Diputats', null, '5db3ada5c1ba1d5a0552ed604c5bb8ced4eb00d876b51943c70b3ed287464616', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5db3ada5c1ba1d5a0552ed604c5bb8ced4eb00d876b51943c70b3ed287464616')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La majoria absoluta del Congrés dels Diputats, a proposició del Govern.', false), ('B', 'El Govern, per decret acordat en Consell de Ministres, prèvia autorització del Congrés dels Diputats.', true), ('C', 'Les Corts Generals, per majoria de tres cinquenes parts de cada cambra.', false), ('D', 'El Govern, per decret, donant compte al Congrés dels Diputats en 15 dies.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina llei regula el procediment per declarar els estats d’alarma, excepció i setge i els seus efectes?', 'La guia remet a la Llei orgànica 4/1981, d’1 de juny, per al procediment i els efectes d’aquests estats.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 139, §8.1', 'S’ha regulat per llei el procediment per declarar aquests estats i els seus efectes (Llei orgànica 4/1981, d’1 de juny).', null, '979760d0d5b9f98a305e6b9095ecf13587f54647c9cce27c464aff8c18ca6070', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '979760d0d5b9f98a305e6b9095ecf13587f54647c9cce27c464aff8c18ca6070')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei orgànica 3/1981, de 6 d’abril.', false), ('B', 'La Llei orgànica 10/2022, de 6 de setembre.', false), ('C', 'La Llei orgànica 4/1981, d’1 de juny.', true), ('D', 'La Llei 62/1978, de 26 de desembre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, davant de quin òrgan i en quin termini es pot recórrer, en supòsits excepcionals, la sentència d’una sala del Tribunal Europeu de Drets Humans?', 'La sentència de la sala només es pot recórrer excepcionalment davant la gran sala, en tres mesos.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 139, §7.3', 'La sentència de la sala es pot recórrer en supòsits excepcionals davant la gran sala en el termini de tres mesos.', null, 'd3e775415602f190890a424112b24cf9fe2ac89c0879136bf2662dc8088b90ee', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd3e775415602f190890a424112b24cf9fe2ac89c0879136bf2662dc8088b90ee')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Davant el Tribunal Constitucional, en trenta dies.', false), ('B', 'Davant el Comitè de Ministres, en sis mesos.', false), ('C', 'Davant el Tribunal de Justícia de la Unió Europea, en dos mesos.', false), ('D', 'Davant la gran sala, en el termini de tres mesos.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què s’intenta fer quan el Tribunal Europeu de Drets Humans admet a tràmit una demanda?', 'Admesa la demanda, primer es busca un acord amistós confidencial; si s’hi arriba, s’arxiva el cas.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 139, §7.3', 'Si la demanda s’admet a tràmit, s’intenta arribar a un acord amistós mitjançant un procediment confidencial.', null, 'c56855c2891fab993de7c6767740a26675d36cc4c042928410c7a9eb95d296be', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c56855c2891fab993de7c6767740a26675d36cc4c042928410c7a9eb95d296be')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Arribar a un acord amistós mitjançant un procediment confidencial.', true), ('B', 'Suspendre la resolució judicial interna impugnada.', false), ('C', 'Remetre el cas al Tribunal Constitucional de l’Estat.', false), ('D', 'Dictar sentència directament per la gran sala.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui està legitimat per interposar el recurs d’empara constitucional?', 'La guia enumera com a legitimats les persones naturals o jurídiques amb interès legítim, el Defensor del Poble i el Ministeri Fiscal.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 138, §7.2', 'Legitimats per interposar el recurs d’empara constitucional són les persones naturals o jurídiques que invoquin un interès legítim, el Defensor del Poble i el Ministeri Fiscal.', null, '0883aa99e580b8b597dce53de2a1dbbf55220969627eeb7331f8a63c335f8c0e', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0883aa99e580b8b597dce53de2a1dbbf55220969627eeb7331f8a63c335f8c0e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només les persones físiques directament afectades.', false), ('B', 'Les persones naturals o jurídiques que invoquin un interès legítim, el Defensor del Poble i el Ministeri Fiscal.', true), ('C', 'El president del Govern, cinquanta diputats i cinquanta senadors.', false), ('D', 'Només el Defensor del Poble i el Ministeri Fiscal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quin termini s’ha d’interposar el recurs d’empara contra violacions originades per òrgans executius?', 'Contra òrgans executius cal exhaurir la via judicial prèvia i interposar l’empara en vint dies des de la notificació de la resolució.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 138, §7.2', 'L’empara s’ha d’interposar en el termini dels vint dies següents a la notificació de la resolució dictada en el procés judicial previ.', null, '8dbcddb4f6c024d9c17dd3db0893a5c3ff84ab9e7c699cd82f23771517146bbe', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8dbcddb4f6c024d9c17dd3db0893a5c3ff84ab9e7c699cd82f23771517146bbe')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Tres mesos des que la decisió és ferma.', false), ('B', 'Trenta dies següents a la notificació de la resolució.', false), ('C', 'Vint dies següents a la notificació de la resolució dictada en el procés judicial previ.', true), ('D', 'Sis mesos des de la decisió judicial interna ferma.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a qui correspon conèixer del recurs d’empara un cop admès?', 'Admès el recurs, la competència correspon a les sales del Tribunal Constitucional.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 138, §7.2', 'Si s’admet el recurs, la competència per conèixer-lo correspon a les sales del Tribunal Constitucional.', null, '0baf9907407ff2d82f53eb64f154dc6610ddb9fcb2f79f64af7e11c05ac67258', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0baf9907407ff2d82f53eb64f154dc6610ddb9fcb2f79f64af7e11c05ac67258')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Al Ple del Tribunal Constitucional.', false), ('B', 'Al Tribunal Suprem.', false), ('C', 'Al Defensor del Poble.', false), ('D', 'A les sales del Tribunal Constitucional.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin dret, a més dels que poden ser objecte d’empara ordinària, protegeix el recurs d’empara constitucional?', 'L’empara constitucional cobreix els drets protegits per l’empara ordinària i, a més, l’objecció de consciència de l’article 30.2.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 137, §7.2', 'L’article 53.2 de la CE preveu un recurs d’empara davant el Tribunal Constitucional per a la protecció dels drets constitucionals que poden ser objecte de recurs d’empara ordinari, més l’objecció de consciència, prevista a l’article 30.2.', null, '656b22a12293473750a9fb936068cdc96915025201e8a86d1def1223070636b0', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '656b22a12293473750a9fb936068cdc96915025201e8a86d1def1223070636b0')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’objecció de consciència, prevista a l’article 30.2.', true), ('B', 'El dret a la propietat, previst a l’article 33.', false), ('C', 'El dret al treball, previst a l’article 35.', false), ('D', 'El dret a la negociació col·lectiva, previst a l’article 37.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per a quin termini pot acordar el jutge l’observació postal, telegràfica o telefònica en la suspensió individual de drets?', 'En la suspensió individual de l’article 18.3, el jutge pot acordar l’observació per tres mesos prorrogables per tres més.', 'mossos_b4_drets', (select id from public.topics where slug = 'mossos-b4-drets'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=129'), 'Guia p. 140, §8.2', 'el jutge pot acordar, per un termini de tres mesos, prorrogable per tres més, l’observació postal, telegràfica o telefònica de les persones sospitoses de pertànyer o estar relacionades amb grups armats.', null, '577739b0ac4123a0029149d0f5030f42724d83d19a8b646db1ecbf2a573c29ab', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '577739b0ac4123a0029149d0f5030f42724d83d19a8b646db1ecbf2a573c29ab')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un mes, prorrogable per un altre.', false), ('B', 'Tres mesos, prorrogable per tres més.', true), ('C', 'Sis mesos, sense pròrroga.', false), ('D', '30 dies, prorrogables per un termini igual.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b5-institucions-estat-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.5, pp. 142-149', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b5-institucions-estat', 'B.5 Les institucions polítiques de l''Estat') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b5-institucions-estat' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com és la composició numèrica del Senat?', 'La guia remarca que el Senat no té un nombre fix de membres perquè varia segons la població.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 144, §1.3', 'El Senat és la cambra de representació territorial. La CE estableix dos mecanismes per a l’elecció dels senadors, però la seva composició no té un nombre fix, sinó que varia en funció de la població.', null, 'bb9546543853e1793451b264b3cc38555f278933a52df90a1ae7931ae035928d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'bb9546543853e1793451b264b3cc38555f278933a52df90a1ae7931ae035928d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'És fixa: 208 senadors.', false), ('B', 'No té un nombre fix, sinó que varia en funció de la població.', true), ('C', 'És fixa: 350 senadors.', false), ('D', 'Depèn del nombre de comunitats autònomes, amb quatre senadors per comunitat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants senadors s’elegeixen a la circumscripció insular de Menorca?', 'Gran Canària, Mallorca i Tenerife elegeixen tres senadors; Eivissa-Formentera, Menorca i la resta d’illes, un.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 144, §1.3', 'tres a Gran Canària, Mallorca i Tenerife, un a Eivissa-Formentera, Menorca, Fuerteventura, Gomera, Hierro, Lanzarote i La Palma.', null, '225625e12866d43fedb3ac4400310dc11f3149f8223cc8d728126249e5948b67', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '225625e12866d43fedb3ac4400310dc11f3149f8223cc8d728126249e5948b67')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Quatre.', false), ('B', 'Tres.', false), ('C', 'Dos.', false), ('D', 'Un.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a quants candidats poden donar com a màxim el vot els electors de Ceuta i Melilla en l’elecció directa de senadors?', 'El màxim és de tres candidats a les províncies, dos a Gran Canària, Mallorca, Tenerife, Ceuta i Melilla, i un a la resta d’illes.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 145, §1.3', 'Els electors poden donar el seu vot a un màxim de tres candidats en les circumscripcions provincials, dos a Gran Canària, Mallorca, Tenerife, Ceuta i Melilla, i un a la resta de circumscripcions insulars.', null, '15a46db3a4c298d72b7286a66d59cd6d8657ad4212f4d1fe816f4e47fa0bceaf', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '15a46db3a4c298d72b7286a66d59cd6d8657ad4212f4d1fe816f4e47fa0bceaf')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A dos.', true), ('B', 'A un.', false), ('C', 'A tres.', false), ('D', 'A quatre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quin cas poden ser detinguts els diputats i senadors?', 'La immunitat fa que els parlamentaris només puguin ser detinguts en cas de delicte flagrant.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 145, §1.3', 'la immunitat (els diputats i senadors només poden ser detinguts en cas de delicte flagrant', null, '29dbf1539692cf59caacee2e6025327c6e0a05ea9043eb5b94edd32482c44376', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '29dbf1539692cf59caacee2e6025327c6e0a05ea9043eb5b94edd32482c44376')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només amb l’autorització prèvia del Tribunal Suprem.', false), ('B', 'En qualsevol cas, si ho ordena un jutge.', false), ('C', 'Només en cas de delicte flagrant.', true), ('D', 'Només després de la dissolució de la cambra.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en què consisteix l’autonomia pressupostària de les cambres?', 'Les cambres aproven el seu propi pressupost, integrat en els generals de l’Estat, i decideixen sobre la seva despesa.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 144, §1.2', 'Autonomia pressupostària: les cambres aproven autònomament el seu pressupost respectiu (que s’ha d’integrar en els pressupostos generals de l’Estat) i gaudeixen d’autonomia en la despesa.', null, 'ac025f177d6cb0502c7462d347027c9af514ccf88c1f8a153a93a501946022c6', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ac025f177d6cb0502c7462d347027c9af514ccf88c1f8a153a93a501946022c6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el fet que aproven autònomament el seu pressupost, que s’ha d’integrar en els pressupostos generals de l’Estat, i gaudeixen d’autonomia en la despesa.', true), ('B', 'En el fet que el Govern aprova el seu pressupost sense que el puguin modificar.', false), ('C', 'En el fet que el seu pressupost no forma part dels pressupostos generals de l’Estat.', false), ('D', 'En el fet que el Tribunal de Comptes en fixa el pressupost anual.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina norma fixa en 350 el nombre de diputats del Congrés?', 'La guia cita l’article 172 de la Llei orgànica 5/1985, del règim electoral general.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 144, §1.3', 'està format per tres-cents cinquanta diputats, tal com s’estableix a l’article 172 de la Llei orgànica 5/1985, de 19 de juny, del règim electoral general.', null, 'df906bbf3122567e673ec6e50556982cc50702d969de55da1a0446a8250acebc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'df906bbf3122567e673ec6e50556982cc50702d969de55da1a0446a8250acebc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei 50/1997, del Govern.', false), ('B', 'La Llei orgànica 3/1980, de 22 d’abril.', false), ('C', 'La Llei orgànica 4/1981, d’1 de juny.', false), ('D', 'L’article 172 de la Llei orgànica 5/1985, de 19 de juny, del règim electoral general.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, davant de qui respon cada membre del Govern, de forma individual, per la seva gestió política?', 'Tots responen col·lectivament davant el Congrés; individualment responen de la gestió política davant el president i de la responsabilitat criminal davant els tribunals.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 145, §2.2', 'cadascun respon de forma individual per la seva gestió política, davant el president o presidenta del Govern, i de la seva responsabilitat criminal, davant els tribunals de justícia.', null, 'ec3fcf45880456e1cfc0a2092ccd65571c2dcc9532535881965e7be3357e9de2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ec3fcf45880456e1cfc0a2092ccd65571c2dcc9532535881965e7be3357e9de2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Davant el Senat.', false), ('B', 'Davant el president o presidenta del Govern.', true), ('C', 'Davant el rei.', false), ('D', 'Davant el Tribunal Suprem.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quin principi es basa l’organització del Govern, atès que el càrrec dels ministres depèn de la decisió del president?', 'Com que l’exercici del càrrec depèn del president i de la seva confiança, la guia parla d’una organització basada en el principi de jerarquia.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 146, §2.3', 'el Govern adopta una organització basada en el principi de jerarquia, ja que l’exercici del seu càrrec depèn directament de la decisió del seu president i de la relació de confiança que hi hagi entre ells.', null, '2f22b6c3bb84992a868d68caf2da77a9089cdb4742c14b007b2d9cc571d7abf6', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2f22b6c3bb84992a868d68caf2da77a9089cdb4742c14b007b2d9cc571d7abf6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En el principi de jerarquia.', true), ('B', 'En el principi de col·legialitat.', false), ('C', 'En el principi de responsabilitat solidària.', false), ('D', 'En el principi de separació de poders.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què significa la irresponsabilitat del rei?', 'La irresponsabilitat vol dir que el rei no respon dels seus actes, que no estan subjectes a control; no exclou la responsabilitat patrimonial en dret privat.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 147, §3.2', 'La irresponsabilitat significa que el rei no respon pels actes que fa, ja siguin polítics o exclusivament personals. Els seus actes no estan subjectes a control constitucional ni jurisdiccional.', null, '8af80530d8190240c4c46e1ed26d250bca9a8132146a7339506ae14dd8224984', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8af80530d8190240c4c46e1ed26d250bca9a8132146a7339506ae14dd8224984')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que no pot ser jutjat d’acord amb les lleis penals.', false), ('B', 'Que no pot negar-se a fer els actes que li atribueix la CE.', false), ('C', 'Que no respon pels actes que fa, ja siguin polítics o exclusivament personals.', true), ('D', 'Que no pot ser objecte de cap responsabilitat patrimonial en dret privat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina llei regula el Consell d’Estat?', 'La guia esmenta la Llei orgànica 3/1980, de 22 d’abril, del Consell d’Estat, i l’article 107 de la CE.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 147, §4.2', '(Llei orgànica 3/1980, de 22 d’abril, del Consell d’Estat)', null, 'd88cf99224dd625acfcfe526466bb6d8be6781b6c3cf6caf7f6c4959b9715a79', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'd88cf99224dd625acfcfe526466bb6d8be6781b6c3cf6caf7f6c4959b9715a79')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei orgànica 5/1985, de 19 de juny.', false), ('B', 'La Llei orgànica 3/1981, de 6 d’abril.', false), ('C', 'La Llei 50/1997, del Govern.', false), ('D', 'La Llei orgànica 3/1980, de 22 d’abril.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com s’aprova el pressupost de l’Estat?', 'El Govern té la iniciativa, però l’aprovació es fa per una llei singular i anual de les Corts.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 143, §1.1', 'la seva aprovació s’ha de fer mitjançant una llei singular i de caràcter anual de les Corts Generals.', null, 'ba482276607b1a18982bff46f6526fc83778232f2c5d9c9a6c37d353647fa6dc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ba482276607b1a18982bff46f6526fc83778232f2c5d9c9a6c37d353647fa6dc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Mitjançant un decret acordat en Consell de Ministres.', false), ('B', 'Mitjançant una llei singular i de caràcter anual de les Corts Generals.', true), ('C', 'Mitjançant una llei orgànica plurianual.', false), ('D', 'Mitjançant una resolució del Congrés dels Diputats.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin és l’únic límit de les Corts Generals en l’exercici de la potestat legislativa?', 'Les lleis de les Corts obliguen tothom, i l’únic límit que tenen és la supremacia de la Constitució.', 'mossos_b5_institucions_estat', (select id from public.topics where slug = 'mossos-b5-institucions-estat'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=142'), 'Guia p. 143, §1.1', 'L’únic límit a la seva actuació el tenen en la supremacia de la CE.', null, 'ed085dd8feace19519042fd85714d5f90daa2b52302f69b5a1fb45035f696a23', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ed085dd8feace19519042fd85714d5f90daa2b52302f69b5a1fb45035f696a23')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El control del Tribunal de Comptes.', false), ('B', 'La sanció del rei.', false), ('C', 'La supremacia de la CE.', true), ('D', 'El dictamen del Consell d’Estat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b6-organs-jurisdiccionals-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.6, pp. 150-157', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b6-organs-jurisdiccionals', 'B.6 Els òrgans jurisdiccionals') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b6-organs-jurisdiccionals' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com només poden ser revisades les decisions dels jutges i magistrats, d’acord amb la independència interna?', 'La independència interna impedeix que els jutges rebin ordres o suggeriments; les seves decisions només es revisen per la via dels recursos legals.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 152, §1.2.1', 'els jutges i magistrats adopten les seves decisions d’acord amb el dret, sense que puguin rebre cap ordre, instrucció o suggeriment relatiu als fets sotmesos al seu judici. Les seves decisions només poden ser revisades mitjançant els recursos previstos legalment.', null, '3ed370fa8e4adad83c1d25df14b6f8872d908166f9d75f5171ab6fc093d34cec', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3ed370fa8e4adad83c1d25df14b6f8872d908166f9d75f5171ab6fc093d34cec')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Mitjançant les instruccions del Consell General del Poder Judicial.', false), ('B', 'Mitjançant els recursos previstos legalment.', true), ('C', 'Mitjançant la inspecció del Ministeri Fiscal.', false), ('D', 'Mitjançant una resolució del Ministeri de Justícia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en què consisteix l’abstenció com a mecanisme de garantia de la imparcialitat?', 'L’abstenció la fa el mateix òrgan judicial; la recusació, en canvi, la demanen les parts.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 152, §1.2.3', 'l’abstenció (els òrgans judicials s’han d’abstenir de conèixer dels assumptes quan incorrin en una de les causes previstes a la llei que podrien posar en perill la seva imparcialitat)', null, 'cdf784e63cc4517201e057129c5e02d93f330d26ffca495828254f4bb8e9da2c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'cdf784e63cc4517201e057129c5e02d93f330d26ffca495828254f4bb8e9da2c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Que les parts demanen que el jutge no conegui del cas.', false), ('B', 'Que el CGPJ aparta el jutge de l’assumpte com a sanció disciplinària.', false), ('C', 'Que els òrgans judicials s’han d’abstenir de conèixer dels assumptes quan incorrin en una de les causes legals que podrien posar en perill la seva imparcialitat.', true), ('D', 'Que el jutge no pot pertànyer a partits polítics ni sindicats.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en què consisteix la responsabilitat disciplinària dels jutges i magistrats?', 'La guia distingeix responsabilitat penal (p. ex. prevaricació), civil (dany doloso o culpós) i disciplinària (sancions del CGPJ).', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 152, §1.2.5', 'disciplinària (imposició de sancions pel Consell General del Poder Judicial)', null, '90588196f61c6ac9690b164b28c7fa8602380797a60194ee440663910a1e6302', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '90588196f61c6ac9690b164b28c7fa8602380797a60194ee440663910a1e6302')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En la imposició de sancions pel Consell General del Poder Judicial.', true), ('B', 'En la condemna per delicte de prevaricació.', false), ('C', 'En la reparació del dany causat per actuació dolosa o culposa.', false), ('D', 'En la imposició de sancions pel Ministeri de Justícia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per quins dos criteris es determina bàsicament l’estructura del poder judicial?', 'L’estructura judicial s’organitza per matèries (civil, penal, contenciós administratiu i social) i pel territori.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 153, §1.3', 'L’estructura del poder judicial es determina bàsicament per dos criteris: un criteri material i un criteri territorial.', null, '410c946128a114a5a7281dd2e16f03be7164f542c2580b70cad3a31981f40136', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '410c946128a114a5a7281dd2e16f03be7164f542c2580b70cad3a31981f40136')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un criteri jeràrquic i un criteri funcional.', false), ('B', 'Un criteri personal i un criteri temporal.', false), ('C', 'Un criteri estatal i un criteri autonòmic.', false), ('D', 'Un criteri material i un criteri territorial.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina és la demarcació dels jutjats de vigilància penitenciària i de menors?', 'Els jutjats penals, socials, contenciosos, de vigilància penitenciària i de menors són provincials (un o més per província).', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 153, §1.3.2', 'Jutjats penals, socials, contenciosos administratius, de vigilància penitenciària i de menors (un o més a cada província).', null, 'a58b4b81a9d7242d5aadf8323c3aaa6abbd91abd9734da6c65075a50f2a3ec35', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a58b4b81a9d7242d5aadf8323c3aaa6abbd91abd9734da6c65075a50f2a3ec35')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un o més a cada partit judicial.', false), ('B', 'Un o més a cada província.', true), ('C', 'Un a cada comunitat autònoma.', false), ('D', 'Un per a tot l’Estat, amb seu a Madrid.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin article de l’Estatut d’autonomia de Catalunya reprodueix la previsió de l’article 152 de la CE sobre el tribunal superior de justícia?', 'La guia indica que la previsió de l’article 152 CE es reprodueix a l’article 95 de l’Estatut d’autonomia.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 153, §1.4', 'Aquesta previsió ha estat reproduïda a l’article 95 de l’Estatut d’autonomia de Catalunya.', null, '806bf246a2aeb41d77c2691ec26727d750a5c67270496b0dca247917736b8287', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '806bf246a2aeb41d77c2691ec26727d750a5c67270496b0dca247917736b8287')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’article 95.', true), ('B', 'L’article 123.', false), ('C', 'L’article 117.', false), ('D', 'L’article 59.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per què el CGPJ no és un òrgan d’autogovern, segons la Guia?', 'La guia afirma que el CGPJ no és ni òrgan jurisdiccional ni d’autogovern perquè no està integrat en el poder judicial.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 154, §2', 'el CGPJ no és un òrgan jurisdiccional, ni és un òrgan d’autogovern, perquè no es troba integrat dins el poder judicial.', null, '00060dbdd512a3e852a1d46f711fa76424574807904e8a6547f9371274b4dc46', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '00060dbdd512a3e852a1d46f711fa76424574807904e8a6547f9371274b4dc46')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Perquè depèn del Ministeri de Justícia.', false), ('B', 'Perquè només exerceix competències en l’àmbit autonòmic.', false), ('C', 'Perquè els seus membres són elegits pel Govern.', false), ('D', 'Perquè no es troba integrat dins el poder judicial.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com s’elegeixen els dotze vocals del CGPJ que han de ser jutges i magistrats?', 'Dels dotze vocals judicials, sis els proposa el Congrés i sis el Senat, sempre per 3/5.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 154, §2.1', 'Dotze vocals han de ser jutges i magistrats de qualsevol de les categories judicials. D’entre aquests, sis vocals són elegits a proposta de 3/5 del Congrés, i els altres sis a proposta de 3/5 del Senat.', null, 'e300df9bcec6c16d8cc5e5efa02cc6044510a5f997a0789557262a5a80bb7734', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e300df9bcec6c16d8cc5e5efa02cc6044510a5f997a0789557262a5a80bb7734')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Sis a proposta de 3/5 del Congrés i sis a proposta de 3/5 del Senat.', true), ('B', 'Vuit a proposta del Congrés i quatre a proposta del Senat.', false), ('C', 'Tots dotze a proposta de 3/5 del Congrés.', false), ('D', 'Quatre a proposta del Congrés, quatre del Senat i quatre del Govern.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina llei va aprovar l’Estatut orgànic del Ministeri Fiscal?', 'La durada de quatre anys del mandat del fiscal general la fixa l’article 31 de l’Estatut orgànic del Ministeri Fiscal, aprovat per la Llei 50/1981.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 155, §3', 'd’acord amb l’article 31 de l’Estatut orgànic del Ministeri Fiscal aprovat per la Llei 50/1981, de 30 de desembre (modificada per la Llei 24/2007, de 9 d’octubre)', null, 'c62a4e33c9781b8c0086061cbe3ada83af4cdc5650651a85d56c6529e2ed0858', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c62a4e33c9781b8c0086061cbe3ada83af4cdc5650651a85d56c6529e2ed0858')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei orgànica 6/1985, d’1 de juliol.', false), ('B', 'La Llei orgànica 4/2013, de 28 de juny.', false), ('C', 'La Llei 50/1981, de 30 de desembre.', true), ('D', 'La Llei 50/1997, del Govern.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants magistrats del Tribunal Constitucional són nomenats a proposta del Congrés dels Diputats i amb quina majoria?', 'Congrés i Senat proposen quatre magistrats cadascun per 3/5; el Govern i el CGPJ, dos cadascun.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 156, §4.1', 'Quatre magistrats són nomenats a proposta del Congrés dels Diputats per majoria de 3/5.', null, '0e60721d4abcf639c710f3a0def983256a311a08bb2ff0a23093786467b4ae18', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0e60721d4abcf639c710f3a0def983256a311a08bb2ff0a23093786467b4ae18')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Dos, per majoria absoluta.', false), ('B', 'Sis, per majoria de 3/5.', false), ('C', 'Quatre, per majoria absoluta.', false), ('D', 'Quatre, per majoria de 3/5.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin és l’objecte dels conflictes de competència entre l’Estat i les comunitats autònomes davant el Tribunal Constitucional?', 'Els conflictes de competència garanteixen la distribució territorial del poder; els d’atribucions, la divisió de poders.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 156, §4.2', 'l’objecte d’aquest procediment és garantir la distribució territorial del poder. El TC determina qui és el titular de la competència que ha motivat el conflicte.', null, '894b6202fb830f4c694baaac2780006e82b389376e331be681b37f72d9970dc4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '894b6202fb830f4c694baaac2780006e82b389376e331be681b37f72d9970dc4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Garantir la supremacia de la CE en l’organització de la divisió de poders.', false), ('B', 'Garantir la distribució territorial del poder.', true), ('C', 'Defensar els drets fonamentals dels articles 14 a 29.', false), ('D', 'Defensar l’autonomia local davant lleis estatals o autonòmiques.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin altre càrrec ocupa alhora el president o presidenta del CGPJ?', 'El president del CGPJ, elegit per 3/5 dels vocals, és també president del Tribunal Suprem.', 'mossos_b6_organs_jurisdiccionals', (select id from public.topics where slug = 'mossos-b6-organs-jurisdiccionals'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=150'), 'Guia p. 154, §2.1', 'Aquest membre del CGPJ és elegit per majoria de 3/5 dels vint vocals del Consell, i és alhora el president o presidenta del Tribunal Suprem.', null, '6b5ce7e4b3726d70ac6a74e6a25fb274130f4fca31d091bdb5032b8e5fdfe00e', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6b5ce7e4b3726d70ac6a74e6a25fb274130f4fca31d091bdb5032b8e5fdfe00e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El de president o presidenta del Tribunal Constitucional.', false), ('B', 'El de Fiscal General de l’Estat.', false), ('C', 'El de president o presidenta del Tribunal Suprem.', true), ('D', 'El de ministre o ministra de Justícia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b7-organitzacio-territorial-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.7, pp. 158-166', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b7-organitzacio-territorial', 'B.7 L''organització territorial de l''Estat') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b7-organitzacio-territorial' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins estats històricament vinculats a la Gran Bretanya van adoptar el model federal nascut als Estats Units?', 'La guia cita Alemanya i Suïssa a Europa, Mèxic, el Brasil i l’Argentina a Iberoamèrica, i el Canadà i Austràlia com a estats vinculats a la Gran Bretanya.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 160, §1.1', 'per alguns estats històricament vinculats a la Gran Bretanya (el Canadà i Austràlia).', null, '64f190d1430dc08b147c9fee23815f26d88ffe2c9b60d9254e3385e4cd133137', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '64f190d1430dc08b147c9fee23815f26d88ffe2c9b60d9254e3385e4cd133137')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Mèxic i l’Argentina.', false), ('B', 'Alemanya i Suïssa.', false), ('C', 'El Canadà i Austràlia.', true), ('D', 'El Brasil i França.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin model d’Estat va entrar més en crisi durant el segle XX i ha sofert més formes de descentralització?', 'Segons la guia, l’Estat unitari centralitzat és el que més va entrar en crisi i més s’ha descentralitzat.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 160, §1.2', 'L’Estat unitari centralitzat és el que va entrar més en crisi, especialment durant el segle xx i, per tant, és el que ha sofert més formes de descentralització política i administrativa', null, '1b46b90100485ab3e99ca94ac028d355cdce99c0d5eff20b831f33d37469da6f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '1b46b90100485ab3e99ca94ac028d355cdce99c0d5eff20b831f33d37469da6f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’Estat unitari centralitzat.', true), ('B', 'L’Estat federal.', false), ('C', 'L’Estat regional.', false), ('D', 'L’Estat autonòmic.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com qualifica la Guia el model d’organització territorial que estableix la CE?', 'La CE no fixa un model tancat: estableix principis i procediments que, si s’activen, permeten descentralitzar l’Estat.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 160, §2', 'D’acord amb la CE, el model d’organització territorial de l’Estat és només potencial i pot adoptar diverses variants.', null, 'c21f2ae723942df51bb725cc16dd9aa3db87850ecd5fc0f112e6a7e5a4e03a98', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c21f2ae723942df51bb725cc16dd9aa3db87850ecd5fc0f112e6a7e5a4e03a98')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Com a definitiu i tancat.', false), ('B', 'Com a federal des de l’origen.', false), ('C', 'Com a unitari i centralista.', false), ('D', 'Com a només potencial, que pot adoptar diverses variants.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins instruments polítics de participació en les instàncies centrals de l’Estat es reconeixen a les comunitats autònomes?', 'Les comunitats autònomes poden presentar iniciatives legislatives i els seus parlaments designen senadors directament.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 161, §3', 'A més, se’ls reconeixen instruments polítics de participació en les instàncies centrals de l’Estat (presentació d’iniciatives legislatives i designació directa de senadors per part dels parlaments de les comunitats autònomes).', null, '9948cecce577edffc19cbda212ba4ff667d5c62fc67dfb0c78a79f8baedb9f37', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '9948cecce577edffc19cbda212ba4ff667d5c62fc67dfb0c78a79f8baedb9f37')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La presentació d’iniciatives legislatives i la designació directa de senadors pels seus parlaments.', true), ('B', 'La designació de magistrats del Tribunal Constitucional i del Tribunal Suprem.', false), ('C', 'El vot en el Consell de Ministres i la designació de diputats.', false), ('D', 'La interposició de qüestions d’inconstitucionalitat i el nomenament de fiscals.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin article de la CE preveu el procediment especial que permet a determinades comunitats autònomes assolir el mateix nivell d’autonomia que les de tractament diferenciat?', 'El segon grup de comunitats pot arribar al nivell màxim per la via especial de l’article 151.1, que exigeix una voluntat d’autogovern molt més àmplia.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 162, §3', 'si bé per assolir-lo han d’utilitzar un procediment especial on s’exigeix una manifestació de la voluntat d’autogovern molt més àmplia (article 151.1).', null, '390b2d4c04c22a012d4ef1c06bb7f2f1742a328e7d8ffefe07e79b608b04556d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '390b2d4c04c22a012d4ef1c06bb7f2f1742a328e7d8ffefe07e79b608b04556d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’article 143.', false), ('B', 'L’article 151.1.', true), ('C', 'L’article 148.2.', false), ('D', 'L’article 149.3.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin resultat descriu la Guia de l’evolució del model autonòmic fins a l’actualitat?', 'Tot i partir de situacions diferents, la guia conclou que s’ha produït un anivellament competencial, amb un alt grau d’uniformisme.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 162, §3', 'En definitiva, tot i partir de situacions diferents, s’ha produït un anivellament competencial entre totes les comunitats autònomes.', null, '7fffbd4d974f205e8e984964b29dc0cb147845897c069d9a70a21bd328ca2980', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '7fffbd4d974f205e8e984964b29dc0cb147845897c069d9a70a21bd328ca2980')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Una diferenciació creixent entre comunitats de via ràpida i de via lenta.', false), ('B', 'La desaparició de les comunitats autònomes de tractament diferenciat.', false), ('C', 'Un anivellament competencial entre totes les comunitats autònomes.', true), ('D', 'La transformació de l’Estat en un Estat federal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quins articles de la CE es preveuen els municipis?', 'Per la seva llarga tradició, la previsió constitucional de les institucions locals és senzilla i es concentra als articles 140 a 142.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 162, §4', 'Per això, la seva previsió constitucional és molt més senzilla (articles 140 a 142).', null, '322cfc1cf84e287762a99a58c89b3c0a319099b0174064c334bba41017e077ed', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '322cfc1cf84e287762a99a58c89b3c0a319099b0174064c334bba41017e077ed')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Articles 140 a 142.', true), ('B', 'Articles 143 a 148.', false), ('C', 'Articles 151 a 152.', false), ('D', 'Articles 122 a 127.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins òrgans ha de tenir com a mínim tot municipi, malgrat la seva potestat d’autoorganització?', 'Tots els municipis han de comptar amb aquests òrgans mínims; la comissió de govern només és obligatòria als de més de cinc mil habitants.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 162-163, §4', 'Els municipis tenen potestat d’autoorganització, tot i que com a mínim han de comptar amb un alcalde, regidors, tinents d’alcalde, el ple i la comissió especial de comptes.', null, 'a607125ccd665604587f408760f8c03d7619b7b0bc73463164b06e70a14e766f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a607125ccd665604587f408760f8c03d7619b7b0bc73463164b06e70a14e766f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Alcalde, regidors, tinents d’alcalde, el ple i la comissió de govern.', false), ('B', 'Alcalde, regidors i el consell comarcal.', false), ('C', 'Alcalde, ple i comissió de govern.', false), ('D', 'Alcalde, regidors, tinents d’alcalde, el ple i la comissió especial de comptes.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com es financen els municipis?', 'La guia els atribueix capacitat de finançament amb tributs propis i participació en els ingressos de l’Estat i de la comunitat autònoma.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 163, §4', 'Tenen atribuïda també la capacitat de finançament a través de la creació de tributs propis i de la participació en els ingressos de l’Estat i de la comunitat autònoma de la qual formen part.', null, '1261d71790d6773fb55d0512a2b6b26afb6579125275fce9bb43858c7ad19ce4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '1261d71790d6773fb55d0512a2b6b26afb6579125275fce9bb43858c7ad19ce4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Exclusivament amb les transferències de la diputació.', false), ('B', 'Amb la creació de tributs propis i la participació en els ingressos de l’Estat i de la comunitat autònoma.', true), ('C', 'Només amb la participació en els ingressos de l’Estat.', false), ('D', 'Amb els pressupostos del consell comarcal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de quina procedència són les competències de les comarques?', 'Les comarques exerceixen competències que provenen dels municipis o que els atribueix la Generalitat.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 163, §6', 'Les competències de les comarques són de procedència municipal o de la Generalitat.', null, '53cc7c5f4145fe92b3a25e70a54441eb068c3a9d71026a34c8a14b39ec0ec42d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '53cc7c5f4145fe92b3a25e70a54441eb068c3a9d71026a34c8a14b39ec0ec42d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Exclusivament estatal.', false), ('B', 'Municipal o de la Generalitat.', true), ('C', 'Provincial o estatal.', false), ('D', 'Exclusivament de la diputació.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui escull la persona que presideix la vegueria, segons l’article 91 de l’Estatut?', 'El Consell de Vegueria el formen el president i els consellers, i són aquests qui escullen el president entre ells.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 164, §7', 'La persona que presideixi la vegueria serà escollida pels consellers de vegueria entre els seus membres.', null, '2310ae1cf8f4322ab8b4809f029a8bb19c5b1a2804148649b674cf160586c849', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2310ae1cf8f4322ab8b4809f029a8bb19c5b1a2804148649b674cf160586c849')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Govern de la Generalitat.', false), ('B', 'Els ciutadans per sufragi directe.', false), ('C', 'Els consellers de vegueria, entre els seus membres.', true), ('D', 'Els presidents dels consells comarcals.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com es regulen la creació, la modificació i la supressió de les vegueries?', 'La guia indica que la creació, modificació, supressió i el règim jurídic de les vegueries es regulen per llei del Parlament.', 'mossos_b7_organitzacio_territorial', (select id from public.topics where slug = 'mossos-b7-organitzacio-territorial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=158'), 'Guia p. 164, §7', 'La creació, la modificació i la supressió, com també el desplegament del règim jurídic de les vegueries, són regulats per llei del Parlament.', null, '329bb532129faf7d59422d81b4d6facaa0891080cf66249fda7a40438a037d91', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '329bb532129faf7d59422d81b4d6facaa0891080cf66249fda7a40438a037d91')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Per decret del Govern de la Generalitat.', false), ('B', 'Per acord dels consells comarcals.', false), ('C', 'Per llei orgànica de les Corts Generals.', false), ('D', 'Per llei del Parlament.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-b8-unio-europea-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema B.8, pp. 167-176', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-b8-unio-europea', 'B.8 La Unió Europea') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-b8-unio-europea' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, d’acord amb quin article de l’Estatut d’autonomia de Catalunya el Govern de la Generalitat va adoptar, el 24 de juliol de 2007, les seves observacions sobre la revisió dels tractats de la UE?', 'La guia vincula aquestes observacions del Govern català a l’article 185 de l’Estatut d’autonomia.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 168, introducció', 'D’acord amb l’article 185 de l’Estatut d’autonomia de Catalunya, el 24 de juliol de 2007 el Govern de la Generalitat de Catalunya va adoptar les seves observacions sobre la revisió dels tractats de la Unió Europea i de la Comunitat Europea.', null, '164dd774af61f0a27da72f43b537be7f6dc7417bd6a7901cfd08610ca696a3f4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '164dd774af61f0a27da72f43b537be7f6dc7417bd6a7901cfd08610ca696a3f4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’article 90.', false), ('B', 'L’article 152.', false), ('C', 'L’article 95.', false), ('D', 'L’article 185.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quines qüestions no va ser capaç de resoldre el Tractat d’Amsterdam de 1997 de cara a la futura ampliació de la Unió?', 'Amsterdam va reformar sobretot l’àmbit institucional, però va deixar pendents la composició de la Comissió i la ponderació del vot al Consell.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 169, §1', 'no va ser capaç de resoldre les qüestions més problemàtiques que comporta la futura ampliació de la Unió Europea, com ara la composició de la Comissió o la ponderació del vot entre els estats en el Consell.', null, '02bd5d19674568291143fa36febc5e982e4d667ced4366a9a804e3651864fc33', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '02bd5d19674568291143fa36febc5e982e4d667ced4366a9a804e3651864fc33')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La composició de la Comissió o la ponderació del vot entre els estats en el Consell.', true), ('B', 'La creació de la moneda comuna i del Banc Central Europeu.', false), ('C', 'La supressió dels drets de duanes entre els estats membres.', false), ('D', 'L’elecció per sufragi universal directe del Parlament Europeu.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, on i quan es va signar el Tractat constitutiu de la CECA, segons la llista de tractats del dret originari?', 'El tractat de la CECA es va signar a París el 1951; els de la CEE i l’EURATOM, a Roma el 1957.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 172, §2.1', 'El Tractat constitutiu de la Comunitat Econòmica del Carbó i l’Acer (CECA), signat a París el 18 d’abril de 1951.', null, 'ad5520de633d9488fc4dd5ddc5fe80183f8d83acf9c02f23c6d56b7fe604597f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ad5520de633d9488fc4dd5ddc5fe80183f8d83acf9c02f23c6d56b7fe604597f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A Roma, el 25 de març de 1957.', false), ('B', 'A París, el 18 d’abril de 1951.', true), ('C', 'A Brussel·les, el 8 d’abril de 1965.', false), ('D', 'A Luxemburg, el 17 de febrer de 1986.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants membres té actualment el Parlament Europeu i quants escons corresponen a l’Estat espanyol?', 'Abans del Brexit eren 751 eurodiputats i 54 d’espanyols; després de la redistribució, 705 i 59 per a Espanya.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 174, §3.3', 'El Parlament es compon de 705 membres (eurodiputats) en representació de tots els països de la Unió Europea. […] Actualment, a l’Estat espanyol li corresponen 59 escons', null, '188c76b995d7bb9660853403212a81c2ec21bc1c2205d4f06f9f994d413f119f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '188c76b995d7bb9660853403212a81c2ec21bc1c2205d4f06f9f994d413f119f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '751 membres, dels quals 54 corresponen a Espanya.', false), ('B', '751 membres, dels quals 59 corresponen a Espanya.', false), ('C', '705 membres, dels quals 59 corresponen a Espanya.', true), ('D', '705 membres, dels quals 54 corresponen a Espanya.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a quins estats, segons la Guia, no serà aplicable la Carta dels drets fonamentals de la Unió Europea?', 'El Tractat de Lisboa reconeix el valor vinculant de la Carta, però la guia indica que no s’aplica al Regne Unit ni a Polònia.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 170, §1', 'Es reconeix el valor jurídic vinculant de la Carta dels drets fonamentals de la Unió Europea, tot i que no s’integrarà al Tractat i no serà aplicable al Regne Unit ni a Polònia.', null, '1951d29cf09d838f35f60e1ee82b9a58c268b9260a68b4e54616221f6d138c9d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '1951d29cf09d838f35f60e1ee82b9a58c268b9260a68b4e54616221f6d138c9d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A França i Holanda.', false), ('B', 'Al Regne Unit i Polònia.', true), ('C', 'A Dinamarca i Irlanda.', false), ('D', 'A Hongria i Polònia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què són els dictàmens en el dret comunitari derivat?', 'Els dictàmens, com les recomanacions, són actes no obligatoris; expressen un judici o valoració.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 173, §2.2.2', 'Dictàmens: expressen un judici o valoració respecte a una determinada actuació d’un o més estats membres. No tenen efectes vinculants.', null, '19204dd9618555229a1e84ce89822ea4784d6effede634048743f530b4ef403b', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '19204dd9618555229a1e84ce89822ea4784d6effede634048743f530b4ef403b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Actes obligatoris que imposen una obligació de resultat.', false), ('B', 'Actes particulars obligatoris per als seus destinataris.', false), ('C', 'Actes que expressen un judici o valoració sobre l’actuació d’un o més estats membres, sense efectes vinculants.', true), ('D', 'Actes d’abast general directament aplicables.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a l’ordenament espanyol, què ha de respectar l’execució del dret comunitari segons el principi d’autonomia institucional?', 'L’execució del dret comunitari correspon a l’òrgan competent per matèria segons el repartiment entre Estat i comunitats autònomes.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 173, §2.3.1', 'a l’ordenament espanyol, l’execució del dret comunitari ha de respectar els criteris de repartiment competencial entre l’Estat i les comunitats autònomes, i l’execució correspon a l’òrgan que té la competència sobre la matèria a executar.', null, 'bac8fd746acd1fab431de265d2edb0107b222da3a5399b8750a4a0b73ac4f3c4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'bac8fd746acd1fab431de265d2edb0107b222da3a5399b8750a4a0b73ac4f3c4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Els criteris de repartiment competencial entre l’Estat i les comunitats autònomes.', true), ('B', 'Les instruccions de la Comissió Europea sobre l’òrgan executor.', false), ('C', 'L’aprovació prèvia de les Corts Generals en tots els casos.', false), ('D', 'La competència exclusiva de l’Administració General de l’Estat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, qui intervé en el Consell de la Unió Europea quan es tracten matèries generals o relatives als pilars governamentals?', 'El Consell és únic però amb diferents composicions: per a matèries generals hi van els ministres d’Afers Exteriors, i per a matèries específiques, els ministres del ram.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 173, §3.1', 'quan es tracten matèries generals o relatives als pilars governamentals, hi intervenen els ministres d’Afers Exteriors dels estats.', null, '372bde0be19c7121d42d3753cac83ee89993a70f20051582dba145c36d25cb75', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '372bde0be19c7121d42d3753cac83ee89993a70f20051582dba145c36d25cb75')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Els caps d’Estat i de govern.', false), ('B', 'Els responsables ministerials de cada matèria específica.', false), ('C', 'Els comissaris europeus.', false), ('D', 'Els ministres d’Afers Exteriors dels estats.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com són nomenats els membres de la Comissió Europea?', 'Els governs nomenen de comú acord els comissaris, un cop el Parlament n’ha aprovat la composició.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 174, §3.2', 'Els governs dels estats membres, de comú acord, nomenen els membres de la Comissió prèvia aprovació de la composició pel Parlament de la Unió.', null, 'f0870bca13e71c81c0901e37bbc91d53906a4412063eac5da10e8bcec997f967', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'f0870bca13e71c81c0901e37bbc91d53906a4412063eac5da10e8bcec997f967')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Pel Parlament Europeu, per majoria absoluta dels vots emesos.', false), ('B', 'Pels governs dels estats membres, de comú acord, prèvia aprovació de la composició pel Parlament.', true), ('C', 'Pel Consell Europeu, a proposta del Tribunal de Justícia.', false), ('D', 'Per sufragi universal directe en cada Estat membre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, de quins membres es compon el Tribunal de Justícia pròpiament dit?', 'El Tribunal de Justícia té un jutge per país i onze advocats generals; el Tribunal General, dos jutges per Estat.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 175, §3.4', 'El Tribunal de Justícia es compon de vint-i-set jutges (un per cada país) i onze advocats generals', null, '6cb095b6740c2cefc832d7c034facc492f7fd1d72ebb7fb29bd798b9ce0840a6', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '6cb095b6740c2cefc832d7c034facc492f7fd1d72ebb7fb29bd798b9ce0840a6')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De vint-i-set jutges (un per cada país) i onze advocats generals.', true), ('B', 'De dos jutges per cada Estat membre.', false), ('C', 'De quinze jutges i vuit advocats generals.', false), ('D', 'De vint-i-set jutges, sense advocats generals.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants jutges per Estat membre componen el Tribunal General?', 'El Tribunal General es compon de dos jutges per cada Estat membre, nomenats pels governs després de consultar un comitè.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 175, §3.4', 'El Tribunal General es compon de dos jutges per cada Estat membre.', null, 'c46258cb4b281b041ef44f7c190d15b36f7b9c4f54bf4fd846b2f122d644cc78', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c46258cb4b281b041ef44f7c190d15b36f7b9c4f54bf4fd846b2f122d644cc78')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un.', false), ('B', 'Tres.', false), ('C', 'Dos.', true), ('D', 'Onze en total, sense distribució per estats.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina és la regla general per a l’adopció de decisions al Parlament Europeu?', 'La guia indica que, com a regla general, el Parlament decideix per majoria absoluta dels vots emesos.', 'mossos_b8_unio_europea', (select id from public.topics where slug = 'mossos-b8-unio-europea'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=167'), 'Guia p. 174, §3.3', 'La regla general per a l’adopció de decisions és la majoria absoluta del nombre de vots emesos.', null, '0472334f53c757d6e05dcaec9b9bdd7e1a6acdcd7e5e0727f5999c15e3ec6ea3', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0472334f53c757d6e05dcaec9b9bdd7e1a6acdcd7e5e0727f5999c15e3ec6ea3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La majoria qualificada amb vot ponderat.', false), ('B', 'La unanimitat.', false), ('C', 'La majoria de tres cinquenes parts.', false), ('D', 'La majoria absoluta del nombre de vots emesos.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-c1-competencies-seguretat-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema C.1, pp. 177-182', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-c1-competencies-seguretat', 'C.1 Competències de la Generalitat en seguretat') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-c1-competencies-seguretat' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a què fa referència el títol VIII de la Constitució espanyola?', 'La guia explica que el títol VIII de la CE tracta l’organització territorial de l’Estat, i el seu capítol III delimita les competències.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 179, §1', 'El títol VIII de la Constitució espanyola fa referència a l’organització territorial de l’Estat', null, '28dc923bcd116cdccdd853cbca0c13364a50b7f102bda8a65a893cefe32c909a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '28dc923bcd116cdccdd853cbca0c13364a50b7f102bda8a65a893cefe32c909a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Als drets i deures fonamentals.', false), ('B', 'A la Corona.', false), ('C', 'A l’organització territorial de l’Estat.', true), ('D', 'Al poder judicial.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en qui atorga o delega la disposició final segona de la Llei orgànica 2/1986 la capacitat per regular l’àmbit de la seguretat pública?', 'La disposició final segona de la LO 2/1986 atorga o delega aquesta capacitat reguladora en l’estatut i en les normes que el despleguin.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 179, §2', 'En matèria de seguretat pública, la disposició final segona de la Llei orgànica 2/1986 atorga o delega en l’estatut i les normes que el despleguin la capacitat per regular l’àmbit.', null, '3a5e43bb5fdcee60145f2bb65ee7fce41820d007c92d342ef9ec3b68152a3898', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '3a5e43bb5fdcee60145f2bb65ee7fce41820d007c92d342ef9ec3b68152a3898')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En l’estatut i les normes que el despleguin.', true), ('B', 'En la Junta de Seguretat de Catalunya.', false), ('C', 'En els reglaments dels ajuntaments.', false), ('D', 'En el Ministeri de l’Interior.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què inclou en tot cas la competència exclusiva de la Generalitat en matèria de protecció civil?', 'La competència exclusiva en protecció civil inclou, en tot cas, regular, planificar i executar les mesures sobre emergències i seguretat civil.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 179, §2.1', 'Correspon a la Generalitat la competència exclusiva en matèria de protecció civil, que inclou, en tot cas, la regulació, la planificació i l’execució de mesures relatives a les emergències i la seguretat civil', null, '2895892332ac85c28e5120b78ddfd9de789ac495693beead34fd76887d59ce13', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2895892332ac85c28e5120b78ddfd9de789ac495693beead34fd76887d59ce13')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només l’execució de les mesures que determini la legislació de l’Estat.', false), ('B', 'La participació en l’execució en els termes acordats en convenis.', false), ('C', 'Únicament l’autorització dels plans d’emergència municipals.', false), ('D', 'La regulació, la planificació i l’execució de mesures relatives a les emergències i la seguretat civil.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, sens perjudici de les facultats de quins òrgans exerceix la Generalitat la seva competència en matèria de protecció civil?', 'La competència de la Generalitat en protecció civil s’exerceix sens perjudici de les facultats dels governs locals i respectant les competències estatals en seguretat pública.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 179, §2.1', 'sens perjudici de les facultats dels governs locals en aquesta matèria, respectant el que estableixi l’Estat en exercici de les seves competències en matèria de seguretat pública.', null, '545114d7b15b7e64d60803f278da05f3763f033707bc92fecb8c50009f74a76c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '545114d7b15b7e64d60803f278da05f3763f033707bc92fecb8c50009f74a76c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Del Consell de Seguretat de Catalunya.', false), ('B', 'Dels governs locals.', true), ('C', 'Dels delegats territorials del Govern.', false), ('D', 'De la Comissió Bilateral Generalitat-Estat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin d’aquests aspectes inclou la competència exclusiva de la Generalitat en matèria de joc, apostes i casinos?', 'Entre el que inclou la competència en joc hi ha la regulació i el control dels locals, instal·lacions i equipaments; les modalitats estatals requereixen deliberar a la Comissió Bilateral.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 180, §2.2', 'b) La regulació i el control dels locals, les instal·lacions i els equipaments utilitzats per acomplir aquestes activitats.', null, '7e01da9c9505d51ff7bbd54a041d7a24e8cbc910b12b57e4778200d32fa85421', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '7e01da9c9505d51ff7bbd54a041d7a24e8cbc910b12b57e4778200d32fa85421')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’autorització de noves modalitats de joc d’àmbit estatal sense cap intervenció de l’Estat.', false), ('B', 'La regulació del joc encara que l’activitat s’acompleixi fora de Catalunya.', false), ('C', 'La regulació i el control dels locals, les instal·lacions i els equipaments utilitzats per acomplir aquestes activitats.', true), ('D', 'L’expedició de llicències de joc vàlides a tot l’Estat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina funció correspon a la Generalitat, en execució de la legislació de l’Estat, respecte a les activitats de seguretat privada que s’acompleixen a Catalunya?', 'En seguretat privada la Generalitat executa la legislació estatal, i això inclou inspeccionar i sancionar les activitats que es fan a Catalunya.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 180, §2.3', 'b) La inspecció i la sanció de les activitats de seguretat privada que s’acompleixen a Catalunya.', null, 'a9d6dc9a1db51f92245057dd76904265b6f0f85522c9ad5fe881ef232b82aa28', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a9d6dc9a1db51f92245057dd76904265b6f0f85522c9ad5fe881ef232b82aa28')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La inspecció i la sanció d’aquestes activitats.', true), ('B', 'La regulació legislativa exclusiva del sector.', false), ('C', 'L’expedició de les habilitacions del personal de seguretat per a tot l’Estat.', false), ('D', 'Únicament la recepció de les comunicacions de les empreses.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a més de la planificació i la regulació del sistema de seguretat pública de Catalunya i l’ordenació de les policies locals, quines altres atribucions assigna a la Generalitat l’article 164 de l’Estatut?', 'L’article 164 EAC atribueix a la Generalitat, a més de la planificació del sistema, la creació i organització de la PG-ME i el control i la vigilància del trànsit.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 180, §2.4', 'b) La creació i l’organització de la Policia de la Generalitat - Mossos d’Esquadra. c) El control i la vigilància del trànsit.', null, '84d666c5ebb7af58734106a2344f39a5dae3e6f114710ff81f0fe915460be06d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '84d666c5ebb7af58734106a2344f39a5dae3e6f114710ff81f0fe915460be06d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’expedició del permís de conduir i la matriculació de vehicles.', false), ('B', 'El control de les fronteres exteriors i dels ports i aeroports.', false), ('C', 'La regulació del règim d’armes i explosius.', false), ('D', 'La creació i l’organització de la Policia de la Generalitat - Mossos d’Esquadra i el control i la vigilància del trànsit.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a més de les funcions governatives sobre l’exercici dels drets de reunió i manifestació, quina altra facultat executiva correspon en tot cas a la Generalitat en el marc de la legislació estatal sobre seguretat?', 'Les facultats executives que la guia esmenta en tot cas són dues: les governatives sobre reunió i manifestació i el compliment de les disposicions de conservació de la natura, el medi ambient i els recursos hidrològics.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 181, §2.4', 'les facultats executives que li atribueixi l’Estat i, en tot cas: […] b) El compliment de les disposicions per a la conservació de la natura, del medi ambient i dels recursos hidrològics.', null, 'a7d2e4a0bf3dd429bd5ff45cef801a886b642f962de410e946378b7c8f436535', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a7d2e4a0bf3dd429bd5ff45cef801a886b642f962de410e946378b7c8f436535')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’expedició de passaports i documents d’identitat.', false), ('B', 'El compliment de les disposicions per a la conservació de la natura, del medi ambient i dels recursos hidrològics.', true), ('C', 'La matriculació de vehicles de motor.', false), ('D', 'L’autorització de les empreses de seguretat privada d’àmbit estatal.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a més de la coordinació de les polítiques de seguretat i de l’activitat dels cossos policíacs, en què participa la Generalitat per mitjà de la junta de seguretat?', 'Per mitjà de la junta de seguretat, la Generalitat també participa en l’intercanvi d’informació internacional i en la col·laboració i l’auxili amb policies d’altres països.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 181, §2.4', 'i també en el bescanvi d’informació en l’àmbit internacional i en les relacions de col·laboració i auxili amb les autoritats policíaques d’altres països.', null, '5d14a47c5b9b076db1e4d4c1ae817fdd9b1f672b7bd4e81703b763d9112ba666', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5d14a47c5b9b076db1e4d4c1ae817fdd9b1f672b7bd4e81703b763d9112ba666')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En l’expedició de permisos de residència als estrangers.', false), ('B', 'En la selecció dels membres de les forces i cossos de seguretat de l’Estat.', false), ('C', 'En el bescanvi d’informació en l’àmbit internacional i en les relacions de col·laboració i auxili amb les autoritats policíaques d’altres països.', true), ('D', 'En l’aprovació dels plans locals de seguretat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin és l’àmbit d’actuació de la Policia de la Generalitat - Mossos d’Esquadra?', 'La PG-ME actua a tot Catalunya i hi exerceix totes les funcions pròpies d’un cos de policia.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 181, §2.4', 'La Policia de la Generalitat - Mossos d’Esquadra té com a àmbit d’actuació el conjunt del territori de Catalunya', null, '4a08ac19dc28187c9d4f5169f316e3839f5c36b92787aaadf9cf98101353cf55', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '4a08ac19dc28187c9d4f5169f316e3839f5c36b92787aaadf9cf98101353cf55')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El conjunt del territori de Catalunya.', true), ('B', 'Només els municipis que no disposen de policia local.', false), ('C', 'Les vies interurbanes i els edificis de la Generalitat.', false), ('D', 'Les comarques on s’ha completat el desplegament de substitució.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què inclou l’àmbit de la policia judicial i la investigació criminal en què actua la Policia de la Generalitat - Mossos d’Esquadra?', 'L’àmbit de policia judicial i investigació criminal de la PG-ME inclou expressament el crim organitzat i el terrorisme.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 181, §2.4', 'c) La policia judicial i la investigació criminal, que inclou la investigació de les diverses formes de crim organitzat i terrorisme.', null, '79dd252b018c11fba4361cf772b8e02fa573c75f07bc2929dbacd9b52ad8396d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '79dd252b018c11fba4361cf772b8e02fa573c75f07bc2929dbacd9b52ad8396d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només la investigació dels delictes comesos en dependències de la Generalitat.', false), ('B', 'Exclusivament els delictes contra la seguretat viària.', false), ('C', 'Únicament l’execució de les ordres dels jutges de pau.', false), ('D', 'La investigació de les diverses formes de crim organitzat i terrorisme.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons les idees força de la Guia d’estudi, quin caràcter té la responsabilitat de la Generalitat en l’àmbit de la seguretat?', 'La guia defineix la responsabilitat de la Generalitat en seguretat com a territorial, estesa a tot Catalunya, on s’apliquen les seves potestats i normes.', 'mossos_c1_competencies_seguretat', (select id from public.topics where slug = 'mossos-c1-competencies-seguretat'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=177'), 'Guia p. 182, Idees força 3', 'La responsabilitat de la Generalitat en aquest àmbit és territorial, és a dir, s’estén a tot el territori de Catalunya', null, 'ab694825c3d836742a749554ab163a239e8989614fc37bcda814c89cff02f4a4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ab694825c3d836742a749554ab163a239e8989614fc37bcda814c89cff02f4a4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Subsidiària de la responsabilitat de l’Estat.', false), ('B', 'Territorial: s’estén a tot el territori de Catalunya.', true), ('C', 'Municipal: es limita als municipis sense policia local.', false), ('D', 'Sectorial: es limita a les matèries delegades per l’Estat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-c2-departament-interior-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema C.2, pp. 183-204', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-c2-departament-interior', 'C.2 Departament d''Interior i Seguretat Pública') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-c2-departament-interior' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin d’aquests és un dels objectius del Pla Mossos 2030?', 'Entre els sis objectius del Pla Mossos 2030 hi ha potenciar la diversitat social i feminitzar la plantilla perquè el cos sigui un reflex de la societat.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 193, §4.1.5', 'Els objectius del Pla Mossos 2030 són: […] c) Potenciar la diversitat social i feminitzar la plantilla', null, '85883e0e19c2b02824ebc2790d446c7fe0fe0864660d60cd75af10bd4d5e5445', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '85883e0e19c2b02824ebc2790d446c7fe0fe0864660d60cd75af10bd4d5e5445')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Potenciar la diversitat social i feminitzar la plantilla.', true), ('B', 'Reduir el nombre d’àrees bàsiques policials.', false), ('C', 'Tornar a un model de policia funcional.', false), ('D', 'Concentrar tots els serveis territorials al Complex Central.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quina data la Policia de la Generalitat - Mossos d’Esquadra va fer el canvi de la uniformitat de treball operatiu?', 'La guia presenta el canvi d’uniformitat operativa del 3 de febrer de 2023 com un fet històric que visualitza la transformació del cos.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 193, §4.1.5', 'el 3 de febrer de 2023, a les 14:00 hores, la Policia de la Generalitat – Mossos d’Esquadra va realitzar el canvi de la uniformitat de treball operatiu.', null, '0ee26b540fb4be2d77736c7594f9e567aa1be74aa9630a4880e567057007ef79', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0ee26b540fb4be2d77736c7594f9e567aa1be74aa9630a4880e567057007ef79')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El 21 de març de 2023.', false), ('B', 'El 3 de febrer de 2023.', true), ('C', 'El 5 de novembre de 2021.', false), ('D', 'El 22 d’abril de 2005.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin decret va crear la Prefectura de la Policia, a la qual correspon la direcció estratègica i el comandament operatiu de la PG-ME?', 'El Decret 415/2011 va redefinir l’estructura del cos i va crear la Prefectura de la Policia; el Decret 19/2002 havia creat la Sub-direcció General de la Policia.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 192, §4.1.4', 'Aquesta estructura pren forma i dimensió amb el Decret 415/2011, de 13 de desembre, d’estructura de la funció policial de la Direcció General de la Policia, que redefineix, de forma significativa, l’organització i l’estructura del cos. Es crea la Prefectura de la Policia, a qui correspon la direcció estratègica i el comandament operatiu de la Policia de la Generalitat - Mossos d’Esquadra.', null, '2f31111ef07d8dff6bddb212365e93abfa2e8edf3c8ec1e57f8463430dcead58', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '2f31111ef07d8dff6bddb212365e93abfa2e8edf3c8ec1e57f8463430dcead58')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Decret 19/2002, de 22 de gener.', false), ('B', 'El Decret 57/2023, de 21 de març.', false), ('C', 'El Decret 415/2011, de 13 de desembre.', true), ('D', 'El Decret 64/2005, de 19 d’abril.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin d’aquests és un dels quatre punts principals en què es descriu el model de seguretat de Catalunya?', 'El model té quatre punts: visió integral, preocupació per la seguretat objectiva i per la percebuda, preparació per prevenir, reaccionar i investigar, i corresponsabilització social.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 191, §4.1.4', 'El model de seguretat de Catalunya es descriu en quatre punts principals: […] b) La preocupació tant per la seguretat objectiva com per la percepció de la seguretat.', null, '7aa4ca469c914e00d8ec23ddc7518645c057bcae05dd524106e48c042fb852a7', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '7aa4ca469c914e00d8ec23ddc7518645c057bcae05dd524106e48c042fb852a7')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La reserva de la seguretat interior a l’exèrcit.', false), ('B', 'La centralització de tota la gestió policial a la Prefectura.', false), ('C', 'La limitació del cos a la protecció d’edificis i personalitats.', false), ('D', 'La preocupació tant per la seguretat objectiva com per la percepció de la seguretat.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com es concreta el valor de la integritat de la Policia de la Generalitat - Mossos d’Esquadra?', 'Cada valor té la seva concreció: la integritat és no treure profit de ser policia; les altres opcions corresponen al compromís, l’eficàcia i la proximitat.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 194, §4.2', 'Integritat: no treure profit de la condició de policia. Actuacions adaptades als preceptes deontològics.', null, '4888c89ebc141398bccf7401659fd13dc2063e1011bfaa081171f423c64bb062', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '4888c89ebc141398bccf7401659fd13dc2063e1011bfaa081171f423c64bb062')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'No treure profit de la condició de policia i adaptar les actuacions als preceptes deontològics.', true), ('B', 'Esforçar-se per complir les obligacions pròpies del lloc que s’ocupa.', false), ('C', 'Aconseguir els objectius fixats i ser resolutiu en el lloc de treball propi.', false), ('D', 'Conèixer la realitat social des de l’arrelament al territori.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina és la visió de la Policia de la Generalitat - Mossos d’Esquadra?', 'La visió expressa el que el cos vol ser: una policia de referència; fer de Catalunya un país segur forma part de la missió.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 194, §4.2', 'Té com a visió ser una policia de referència en matèria de seguretat i garantir la protecció i el servei de les persones a Catalunya, des de la proximitat i la professionalitat, oferint un servei de qualitat.', null, 'ce1da1ea7991533433d9d086d3310a4e42099a8a2c71e127fa6e2c717891ff69', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ce1da1ea7991533433d9d086d3310a4e42099a8a2c71e127fa6e2c717891ff69')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Fer de Catalunya un país segur i protegir el lliure exercici dels drets i les llibertats.', false), ('B', 'Ser una policia de referència en matèria de seguretat i garantir la protecció i el servei de les persones a Catalunya, des de la proximitat i la professionalitat.', true), ('C', 'Substituir progressivament les forces i cossos de seguretat de l’Estat a Catalunya.', false), ('D', 'Coordinar l’actuació de totes les policies locals de Catalunya.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què recull el Pla general de seguretat de Catalunya, segons el qual actua el Departament d’Interior i Seguretat Pública?', 'El Pla general de seguretat recull les actuacions del Govern per a la seguretat de persones, béns i medi ambient; els compromisos de qualitat són a la Carta de Serveis.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 195, §4.3.1', 'El Departament d’Interior i Seguretat Pública, a través del Pla general de seguretat de Catalunya, recull les actuacions que portarà a terme el Govern per garantir la seguretat de les persones, els béns i el medi ambient.', null, '52e613b1e4c89fa1399e5226d58a0cbb0e3c3f70c23696a055e6c4bf39864cfd', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '52e613b1e4c89fa1399e5226d58a0cbb0e3c3f70c23696a055e6c4bf39864cfd')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Les línies d’actuació per reduir la sinistralitat a la xarxa viària.', false), ('B', 'Els compromisos de qualitat del servei davant de la ciutadania.', false), ('C', 'Les actuacions que portarà a terme el Govern per garantir la seguretat de les persones, els béns i el medi ambient.', true), ('D', 'La relació de llocs de treball de la Policia de la Generalitat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quins dos processos ha incorporat la PG-ME al Sistema de gestió de la qualitat de la Direcció General de la Policia?', 'S’han triat la detenció i l’atenció a víctimes vulnerables per la vulnerabilitat de les persones amb qui interactuen els agents.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 196, §4.3.3', 'ha incorporat dos processos, que són: el procés de la detenció i el procés d’atenció a les víctimes de violència masclista, domèstica i altres víctimes vulnerables.', null, 'a05162e075a0d343dda3aa7aaaa38a8599ad599e3c884d6cdfb365dec07d1339', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a05162e075a0d343dda3aa7aaaa38a8599ad599e3c884d6cdfb365dec07d1339')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El procés de recepció de denúncies per Internet i el d’atenció en llengües estrangeres.', false), ('B', 'El procés de trasllat de presos i el de tractament policial dels menors.', false), ('C', 'El procés de selecció i el de formació bàsica dels agents.', false), ('D', 'El procés de la detenció i el procés d’atenció a les víctimes de violència masclista, domèstica i altres víctimes vulnerables.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina aplicació informàtica dona suport al seguiment del procés integral de la detenció?', 'Cada procés té la seva aplicació: el SISD per a la detenció i el SIAV per a l’atenció a les víctimes.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 196, §4.3.3.1', 'Com a element de suport per al seguiment d’aquest procés integral de la detenció es disposa de l’aplicació informàtica Sistema d’Imputació i Seguiment de Detencions (SISD).', null, '1e0bc46f97760bb7cbae307fb4b036a037a79df85adf35ab1a943214e6a0ee35', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '1e0bc46f97760bb7cbae307fb4b036a037a79df85adf35ab1a943214e6a0ee35')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Sistema d’Imputació i Seguiment de Detencions (SISD).', true), ('B', 'El Sistema Integral d’Atenció a les Víctimes (SIAV).', false), ('C', 'La Base de dades d’assenyalaments nacionals (BDSN).', false), ('D', 'El sistema d’informació Schengen (SIS).', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina reducció de víctimes mortals és un dels objectius primordials del Pla de seguretat viària 2021-2023?', 'El PSV 2021-2023 fixa reduir un 15% les víctimes mortals el 2023 respecte al 2021, amb l’horitzó de zero víctimes mortals el 2050.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 199, §6', 'Els objectius primordials del PSV són la reducció del 15% de les víctimes mortals l’any 2023 respecte al 2021, amb l’horitzó de zero víctimes mortals el 2050', null, '0d72a8305e771dd4144aeff81dda02a514f7294604d6e09a674cf1db01c9209d', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0d72a8305e771dd4144aeff81dda02a514f7294604d6e09a674cf1db01c9209d')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Un 50% l’any 2030 respecte al 2021.', false), ('B', 'Un 15% l’any 2023 respecte al 2021.', true), ('C', 'Un 15% l’any 2050 respecte al 2023.', false), ('D', 'Un 30% l’any 2023 respecte al 2021.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina norma va determinar l’obligació d’introduir el número telefònic 112 a les xarxes telefòniques dels estats membres?', 'El 112 neix de la Decisió 91/396/CEE, de 29 de juliol, per tenir un número d’urgència únic a Europa; a Catalunya el regula la Llei 9/2007.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 201, §7', 'el Consell de les Comunitats Europees –en la seva Decisió 91/396/CEE, de 29 de juliol, relativa a la creació d’un número de trucada d’urgència únic europeu– va determinar l’obligació d’introduir el número telefònic 112', null, '21c2cb13a723162e1b226aeaa2b04fc7addc4906a4635dc9f354449267eae8da', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '21c2cb13a723162e1b226aeaa2b04fc7addc4906a4635dc9f354449267eae8da')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Recomanació REC(2001)10 del Comitè de Ministres del Consell d’Europa.', false), ('B', 'El Conveni d’aplicació de l’Acord de Schengen.', false), ('C', 'La Decisió 91/396/CEE del Consell de les Comunitats Europees.', true), ('D', 'La Llei 4/2003, de 7 d’abril.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per què el Centre d’Atenció i Gestió de Trucades d’Urgència 112 Catalunya té dos centres separats territorialment?', 'Tenir centres a Reus i Barcelona permet mantenir el servei, que és permanent, encara que un dels dos falli.', 'mossos_c2_departament_interior', (select id from public.topics where slug = 'mossos-c2-departament-interior'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=183'), 'Guia p. 201, §7', 'L’existència de dos centres separats territorialment permet assegurar la continuïtat del servei davant de qualsevol contingència.', null, '60a5d971f80d472a9ae5409ddbe44ca79762cbd4d5e0b91d5b717ff8f9df994f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '60a5d971f80d472a9ae5409ddbe44ca79762cbd4d5e0b91d5b717ff8f9df994f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Per atendre per separat les trucades de telèfons fixos i de mòbils.', false), ('B', 'Per separar les urgències sanitàries de les policials.', false), ('C', 'Perquè cada centre depèn d’un departament diferent.', false), ('D', 'Per assegurar la continuïtat del servei davant de qualsevol contingència.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-c3-coordinacio-policial-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema C.3, pp. 205-222', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-c3-coordinacio-policial', 'C.3 La coordinació policial') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-c3-coordinacio-policial' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, on es van reunir l’any 1914 els juristes i policies de 14 països que se situen en l’origen de la Interpol?', 'Els orígens de la Interpol són la reunió de 1914 a Mònaco; el 1923 el Segon Congrés Internacional de Policia Judicial es va fer a Viena.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 214, §4.1', 'Els orígens de la Interpol cal situar-los l’any 1914, quan juristes i policies de 14 països es van reunir a Mònaco', null, '96eabf0e19f6fb1eb81c8957c7d9f95ce9bbacf5fecc254f548244007b1a41b3', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '96eabf0e19f6fb1eb81c8957c7d9f95ce9bbacf5fecc254f548244007b1a41b3')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A Viena.', false), ('B', 'A Mònaco.', true), ('C', 'A la Haia.', false), ('D', 'A Estrasburg.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quants països formen part actualment de la Interpol?', 'La guia indica que la Interpol té 195 països membres i l’estatut d’observador a l’ONU.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 214, §4.1', 'Actualment formen part de la Interpol 195 països, i ha adquirit l’estatut d’observador a l’Organització de les Nacions Unides (ONU).', null, '65909aa64f2379151187b2eee44c75b46c3dd216aec45f675f615d0612519278', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '65909aa64f2379151187b2eee44c75b46c3dd216aec45f675f615d0612519278')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '29.', false), ('B', '14.', false), ('C', '195.', true), ('D', '13.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com s’aproven les decisions de l’Assemblea General de la Interpol?', 'L’Assemblea General, òrgan superior de la Interpol, decideix per majoria simple amb un vot per Estat; és la Junta de Seguretat de Catalunya la que pren els acords per unanimitat.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 214, §4.1.2', 'Les decisions de l’Assemblea s’aproven per majoria simple i cada Estat membre té un vot.', null, 'db8f59d2948e2c43d86a76851d4aca166df8f1f32b068594b4dbad8c86e74952', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'db8f59d2948e2c43d86a76851d4aca166df8f1f32b068594b4dbad8c86e74952')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Per majoria simple, i cada Estat membre té un vot.', true), ('B', 'Per unanimitat.', false), ('C', 'Per majoria de dos terços, amb vot ponderat segons la població.', false), ('D', 'Les adopta el Comitè Executiu per delegació de l’Assemblea.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin tractat, signat el 7 de febrer de 1992, va dur a considerar necessari crear una oficina europea de policia?', 'Amb el Tractat de Maastricht es va veure necessari crear l’Europol per superar les dificultats de la cooperació policial europea.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 215, §4.2', 'El 7 de febrer de l’any 1992 es va signar el Tractat de Maastricht sobre la Unió Europea, i es va considerar necessari crear una oficina europea de policia per superar aquestes dificultats.', null, 'e43897da7781240348708b07e0137b9ca22c89cc578ae86eaa3b6edabf6e2586', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e43897da7781240348708b07e0137b9ca22c89cc578ae86eaa3b6edabf6e2586')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Tractat de Schengen.', false), ('B', 'El Conveni de l’Europol.', false), ('C', 'El Conveni d’aplicació de l’Acord de Schengen.', false), ('D', 'El Tractat de Maastricht sobre la Unió Europea.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quina data va iniciar les seves activitats l’Europol com a organització policial, que va absorbir la Unitat de Drogues (EDU)?', 'La guia distingeix la signatura del Conveni de l’Europol (1 d’octubre de 1998) de l’inici real d’activitats (1 de juliol de 1999).', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 215, §4.2', 'L’1 d’octubre de 1998 es va signar el Conveni de l’Europol, però no va ser fins a l’1 de juliol de 1999 que l’organització policial va iniciar les seves activitats (l’EDU és absorbida per l’Europol).', null, '178aff3750105d36e1dec1027d43ff780dece3d45547c2c43f0d4227b95bac7c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '178aff3750105d36e1dec1027d43ff780dece3d45547c2c43f0d4227b95bac7c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El 3 de gener de 1994.', false), ('B', 'L’1 d’octubre de 1998.', false), ('C', 'L’1 de juliol de 1999.', true), ('D', 'El 7 de febrer de 1992.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a què correspon la sigla SIRENE?', 'SIRENE és l’autoritat que tramet informació complementària sobre les descripcions del SIS, i d’aquí ve el seu nom; CSIS i NSIS són els sistemes central i estatals.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 219, §5.5', 'D’aquí el seu nom, SIRENE (Supplementary Information Request at the National Entry).', null, 'cbfd3613f85ea9c95cc59b765a5c481b688e3a5b0b3b4e4c3ace1240327c988f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'cbfd3613f85ea9c95cc59b765a5c481b688e3a5b0b3b4e4c3ace1240327c988f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Schengen Information Retrieval for European National Enforcement.', false), ('B', 'Supplementary Information Request at the National Entry.', true), ('C', 'Central Schengen Information System.', false), ('D', 'National Schengen Information System.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina forma de cooperació policial regula l’article 73 del Conveni d’aplicació de l’Acord de Schengen?', 'L’article 73 del CAAS regula el lliurament vigilat d’estupefaents; la vigilància transfronterera és l’article 40, els funcionaris d’enllaç el 47 i la informació incondicionada el 46.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 217, §5', 'Lliurament vigilat de substàncies estupefaents (article 73)', null, '45d21e1be1defe0749e65c486d0b32d638d7072f71a7af9c742ae9fd29e9517b', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '45d21e1be1defe0749e65c486d0b32d638d7072f71a7af9c742ae9fd29e9517b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El lliurament vigilat de substàncies estupefaents.', true), ('B', 'La vigilància transfronterera.', false), ('C', 'Els funcionaris d’enllaç.', false), ('D', 'La informació incondicionada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, amb quina finalitat permet l’article 47 del CAAS que determinats funcionaris siguin adscrits als serveis de policia d’altres estats Schengen?', 'Els funcionaris d’enllaç (article 47) s’adscriuen a policies d’altres estats Schengen per afavorir i agilitar la cooperació policial.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 217, §5', 'Funcionaris d’enllaç (article 47): possibilitat que determinats funcionaris siguin adscrits als serveis de policia d’altres estats Schengen amb la finalitat de promoure i agilitar la cooperació policial.', null, '8d47578c2eb9db5c563aafd6fdb9c6d47b403e7921448138c68fed4afe78f9e2', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '8d47578c2eb9db5c563aafd6fdb9c6d47b403e7921448138c68fed4afe78f9e2')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Perseguir delinqüents en flagrant delicte més enllà de la frontera.', false), ('B', 'Introduir directament dades al SIS de l’altre Estat.', false), ('C', 'Dirigir les investigacions judicials de l’altre Estat.', false), ('D', 'Promoure i agilitar la cooperació policial.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin òrgan ha desenvolupat la Base de dades d’assenyalaments nacionals (BDSN)?', 'La BDSN, de la Secretaria d’Estat de Seguretat, guarda els assenyalaments sense transcendència europea que comparteixen PN, GC, Ertzaintza i Mossos.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 217, §5.2', 'la Secretaria d’Estat de Seguretat del Ministeri de l’Interior ha desenvolupat la Base de dades d’assenyalaments nacionals (BDSN).', null, '359ac42f2e33848610bd606d54867563890e01d9c8a2435e5b0a3abef8ec6286', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '359ac42f2e33848610bd606d54867563890e01d9c8a2435e5b0a3abef8ec6286')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’oficina SIRENE.', false), ('B', 'La Junta de Seguretat de Catalunya.', false), ('C', 'La Secretaria d’Estat de Seguretat del Ministeri de l’Interior.', true), ('D', 'La Secretaria General de la Interpol.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a partir de quina cilindrada s’inclouen els vehicles de motor en el sistema informàtic integrat del SIS relacionat amb objectes?', 'El SIS registra, entre els objectes, els vehicles de motor de més de 50 cc, a més de remolcs, caravanes, armes, documents i bitllets.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 218, §5.3', 'El sistema informàtic integrat relacionat amb objectes: vehicles de motor amb una cilindrada superior a 50 cc', null, '374a9bf762ebefb3812095bd8a5a27e979227c65a3e279313c009dee4a3590b9', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '374a9bf762ebefb3812095bd8a5a27e979227c65a3e279313c009dee4a3590b9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Superior a 125 cc.', false), ('B', 'Superior a 50 cc.', true), ('C', 'Superior a 250 cc.', false), ('D', 'De qualsevol cilindrada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin òrgan va acordar crear la Sala Interpolicial de Catalunya?', 'La Sala Interpolicial, eina de coordinació operativa per intercanviar informació entre cossos, la va crear per acord la Junta de Seguretat de Catalunya.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 208, §2.1.2', 'La Junta de Seguretat de Catalunya va acordar crear la Sala Interpolicial de Catalunya, com a instrument d’intercanvi d’informació', null, '33de9cf1760ed8a0100fb36921cd8f7e967802a7c1265a8ae2436e374d3afc1c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '33de9cf1760ed8a0100fb36921cd8f7e967802a7c1265a8ae2436e374d3afc1c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Junta de Seguretat de Catalunya.', true), ('B', 'La Comissió de Policia de Catalunya.', false), ('C', 'El Consell de Seguretat de Catalunya.', false), ('D', 'La Comissió del Govern per a la Seguretat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina proporció global de policies per cada 1.000 habitants hi ha a Catalunya?', 'Sumant policies locals, Mossos i cossos estatals, la guia dona una proporció global de 4,5 policies per cada 1.000 habitants.', 'mossos_c3_coordinacio_policial', (select id from public.topics where slug = 'mossos-c3-coordinacio-policial'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=205'), 'Guia p. 209, §2.2', 'En xifres globals, a Catalunya hi ha una proporció de 4,5 policies per cada 1.000 habitants.', null, '0fdd7c8426c122bbef1c0a71d3b4f7754d442c89f0fa18c6f33d758083a4e62f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '0fdd7c8426c122bbef1c0a71d3b4f7754d442c89f0fa18c6f33d758083a4e62f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', '2,3.', false), ('B', '3,1.', false), ('C', '6,0.', false), ('D', '4,5.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-c4-marc-legal-seguretat-guia-v4 (12 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema C.4, pp. 223-237', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-c4-marc-legal-seguretat', 'C.4 El marc legal de la seguretat') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-c4-marc-legal-seguretat' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina llei orgànica atribueix a les forces i els cossos de seguretat les funcions de protecció de la seguretat ciutadana que la PG-ME compleix dins les competències de la Generalitat?', 'Entre les funcions de policia de seguretat ciutadana de la PG-ME hi ha complir les que la LO 4/2015, de protecció de la seguretat ciutadana, atribueix a les FCS.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 229, §2.1', 'h) Complir, dins les competències de la Generalitat, les funcions de protecció de la seguretat ciutadana atribuïdes a les forces i els cossos de seguretat per la Llei orgànica 4/2015, de 30 de març, de protecció de la seguretat ciutadana.', null, 'e9f9f9829a6162d113ee2a6382101ec5a1a5ccc0f0982950f1c0bb4fed01dc70', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e9f9f9829a6162d113ee2a6382101ec5a1a5ccc0f0982950f1c0bb4fed01dc70')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La Llei orgànica 4/2015, de 30 de març.', true), ('B', 'La Llei orgànica 6/1997, de 15 de desembre.', false), ('C', 'La Llei 4/2003, de 7 d’abril.', false), ('D', 'La Llei 16/1991, de 10 de juliol.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina categoria comprèn l’escala executiva de la Policia de la Generalitat - Mossos d’Esquadra?', 'L’escala executiva només té la categoria d’inspector; sergent i sotsinspector són de l’escala intermèdia i intendent, comissari i major, de la superior.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 232, §2.3', 'c) Escala executiva, que comprèn la categoria d’inspector.', null, '5e53d1469c5e72f005cc4713803826dee8a6158bd9c766457b7a48b14e24aeff', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5e53d1469c5e72f005cc4713803826dee8a6158bd9c766457b7a48b14e24aeff')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Les de sergent i sotsinspector.', false), ('B', 'La d’inspector.', true), ('C', 'Les d’intendent, comissari i major.', false), ('D', 'Les de facultatiu i tècnic.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què correspon a l’escala de suport de la Policia de la Generalitat - Mossos d’Esquadra?', 'L’escala de suport (facultatiu i tècnic) dona suport a la funció policial amb la seva titulació; els altres enunciats descriuen les escales intermèdia, executiva i superior.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 232, §2.3', 'e) Escala de suport, que comprèn les categories de facultatiu i de tècnic. El suport i la cobertura a la funció policial amb les tasques pròpies de la professió per a l’exercici de la qual habilita la titulació que els hagi estat exigida per ingressar al cos', null, 'a7e7496ecffd1070384c2b78535901fb4e6766fc9d9d22fa700b73447eb4e93b', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a7e7496ecffd1070384c2b78535901fb4e6766fc9d9d22fa700b73447eb4e93b')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El comandament operatiu i la supervisió de les tasques executives de les unitats, els grups i els subgrups.', false), ('B', 'La gestió de les diverses àrees i unitats i, si s’escau, el comandament de l’activitat policial.', false), ('C', 'El suport i la cobertura a la funció policial amb les tasques pròpies de la professió per a la qual habilita la titulació exigida per ingressar al cos.', true), ('D', 'El comandament, la direcció, la coordinació i la inspecció, en el nivell superior, dels serveis policials.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quins articles de la Llei 10/1994 es descriuen de manera genèrica les funcions o responsabilitats del comandament segons la seva categoria i la destinació que ocupa?', 'La guia diferencia l’estructura organitzativa, fixada per decret, de la jeràrquica, descrita als articles 18 i 19 de la Llei 10/1994.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 232, §2.3', 'l’estructura jeràrquica, que determina les funcions o responsabilitats específiques que té el comandament en funció de la seva categoria i de la destinació que ocupa i que estan descrites de manera genèrica a la Llei 10/1994, d’11 de juliol, de la Policia de la Generalitat - Mossos d’Esquadra, als articles 18 i 19.', null, 'f2e733344daf4118775bc04aace5f35ad635315d63698dc2e6e448e98f4e9a2c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'f2e733344daf4118775bc04aace5f35ad635315d63698dc2e6e448e98f4e9a2c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En els articles 5, 6, 7 i 8.', false), ('B', 'En l’article 12.2.', false), ('C', 'En l’article 24.', false), ('D', 'En els articles 18 i 19.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com es defineix la regió policial (RP)?', 'La regió policial agrupa diverses ABP i en fa la coordinació jeràrquica, el suport i la planificació; la seu en una comissaria és pròpia de l’ABP.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 231, §2.2', 'La regió policial (RP) es defineix com l’àmbit territorial format per un conjunt d’ABP, sobre les quals ha d’exercir funcions de coordinació jeràrquica, suport en recursos operatius, logístics i especialitats i planificació d’àmbit superior a l’ABP.', null, '34a7418309f9eeff06219a3248f25c69edbe18ed88dadd167fa9239ec763b814', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '34a7418309f9eeff06219a3248f25c69edbe18ed88dadd167fa9239ec763b814')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Com l’àmbit territorial format per un conjunt d’ABP, sobre les quals exerceix coordinació jeràrquica, suport i planificació d’àmbit superior.', true), ('B', 'Com el territori amb seu en una comissaria des d’on es presten els serveis policials bàsics.', false), ('C', 'Com el conjunt de municipis amb policia local d’una mateixa comarca.', false), ('D', 'Com la unitat operativa amb un model organitzatiu centralitzat.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, amb quins criteris es defineix el territori de l’Àrea Bàsica Policial (ABP)?', 'L’ABP es delimita per criteris operatius policials, entre els quals la guia cita la població, les vies de comunicació, la planta judicial, els delictes i la conflictivitat social.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 231, §2.2', '(ABP) és definit per criteris operatius policials (població, vies de comunicació, planta judicial, índex de delictes, conflictivitat social, etc.)', null, '47af91265849c2685e74e6d719e6a7bcf0ff81b7432e3d7114d5dfd29695a7d4', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '47af91265849c2685e74e6d719e6a7bcf0ff81b7432e3d7114d5dfd29695a7d4')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Exclusivament amb els límits dels partits judicials.', false), ('B', 'Amb criteris operatius policials, com la població, les vies de comunicació, la planta judicial o l’índex de delictes.', true), ('C', 'Amb la divisió provincial.', false), ('D', 'Amb el nombre de policies locals de cada comarca.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en quines matèries atorga als municipis competències pròpies la legislació específica de règim local?', 'La legislació de règim local, estatal i autonòmica, consagra l’autonomia municipal i dona als municipis competències pròpies en seguretat en llocs públics, trànsit i protecció civil.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 233, §3.1', 'consagra el principi d’autonomia municipal i atorga als municipis competències pròpies en matèria de seguretat en llocs públics, ordenació del trànsit i protecció civil.', null, 'df36046bcc0a43cf1ed35620ba21410ff687409cf9d26949eb23f34ad467de18', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'df36046bcc0a43cf1ed35620ba21410ff687409cf9d26949eb23f34ad467de18')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'En policia judicial i investigació criminal.', false), ('B', 'En seguretat privada i joc.', false), ('C', 'En seguretat en llocs públics, ordenació del trànsit i protecció civil.', true), ('D', 'En control de fronteres i estrangeria.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina d’aquestes funcions destaca com a pròpia de les policies locals?', 'Les funcions pròpies destacades són la policia administrativa, la de trànsit en el nucli urbà i la protecció d’autoritats i instal·lacions municipals; les altres opcions s’exerceixen de forma compartida.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 233, §3.1', 'De les funcions que la Llei els encomana, destaquen com a pròpies la de policia administrativa, en l’observació del compliment de les normes municipals; la de policia de trànsit, en el nucli urbà, i la de protecció de les autoritats i instal·lacions municipals. Altres funcions, com ara la vigilància dels espais públics, l’auxili a la ciutadania, la prevenció dels delictes i el manteniment de l’ordre, s’exerceixen de forma compartida', null, '435fcf9bd9667a92a7bf047deaad9df0a08df77d6101fd442d7e232962cfca2f', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '435fcf9bd9667a92a7bf047deaad9df0a08df77d6101fd442d7e232962cfca2f')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La vigilància dels espais públics.', false), ('B', 'La prevenció dels delictes.', false), ('C', 'El manteniment de l’ordre.', false), ('D', 'La policia de trànsit en el nucli urbà.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a qui correspon la custòdia dels detinguts en el servei de dipòsit de persones detingudes a disposició judicial que assumeixen els municipis cap de partit judicial?', 'Quan el municipi cap de partit judicial assumeix el dipòsit de detinguts, la custòdia la fa la policia municipal actuant com a policia judicial.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 234, §3.1', 'La custòdia d’aquests detinguts correspon a la policia municipal en funcions de policia judicial.', null, 'fd53c4089b9bbcce31b0ce695045802453114301173f1bc81448974d01ad51fc', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'fd53c4089b9bbcce31b0ce695045802453114301173f1bc81448974d01ad51fc')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'A la policia municipal en funcions de policia judicial.', true), ('B', 'A la Policia de la Generalitat - Mossos d’Esquadra.', false), ('C', 'Al personal de l’establiment penitenciari més proper.', false), ('D', 'Als guàrdies o vigilants municipals.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin és l’objectiu principal de la Llei orgànica 2/1986, de forces i cossos de seguretat?', 'La LO 2/1986 fixa el marc comú de totes les FCS; la creació de la policia autonòmica és obra de la Llei 19/1983 i l’ordenació del sistema català, de la Llei 4/2003.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 224, §1', 'L’objectiu principal de la Llei orgànica 2/1986 és el disseny de les línies mestres del règim jurídic de les FCS en el seu conjunt, i establir els principis bàsics d’actuació comuns i els seus criteris estatutaris fonamentals.', null, 'c7f592121d7f63a18a5a69c8d88abacadcd4f9f7fb7f03952ecedf6ff413ebce', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'c7f592121d7f63a18a5a69c8d88abacadcd4f9f7fb7f03952ecedf6ff413ebce')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La creació de la Policia Autonòmica de Catalunya.', false), ('B', 'El disseny de les línies mestres del règim jurídic de les FCS en el seu conjunt i l’establiment dels principis bàsics d’actuació comuns.', true), ('C', 'La regulació de les comissions de coordinació de la policia judicial.', false), ('D', 'L’ordenació del sistema de seguretat pública de Catalunya.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, en favor de quin sistema de competències argumenten les sentències del Tribunal Constitucional en matèria de seguretat pública?', 'Segons la guia, la jurisprudència constitucional complementa la lectura de l’article 149.1.29 CE amb un sistema de competències concurrents.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 3, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 224, §1', 'Les sentències del Tribunal Constitucional argumenten l’afirmació en favor d’un sistema de competències concurrents (exercides per totes les administracions públiques d’acord amb els seus estatuts)', null, 'e709efd0e72e320cf7bc7811ba49e3c2a0b5e3fa2a6fa6b06456aab0e130287a', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e709efd0e72e320cf7bc7811ba49e3c2a0b5e3fa2a6fa6b06456aab0e130287a')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'D’un sistema de competència exclusiva i excloent de l’Estat.', false), ('B', 'D’un sistema de competència exclusiva de les comunitats autònomes.', false), ('C', 'D’un sistema de competències concurrents, exercides per totes les administracions públiques d’acord amb els seus estatuts.', true), ('D', 'D’un sistema de competències delegades als ajuntaments.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin requisit general estableix la Llei 10/1994 per a l’accés i la promoció a la Policia de la Generalitat - Mossos d’Esquadra?', 'La Llei 10/1994 exigeix superar els cursos de formació de l’ISPC, que també organitza els de perfeccionament i especialització.', 'mossos_c4_marc_legal_seguretat', (select id from public.topics where slug = 'mossos-c4-marc-legal-seguretat'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=223'), 'Guia p. 229, §2', 'regula les condicions d’accés i promoció i estableix com a requisit general la superació dels cursos de formació corresponents, impartits per l’Institut de Seguretat Pública de Catalunya', null, 'f1ccc510bd61d3b55df4f04b416876370fe51fe38c616dad5dce6cb3be8f7bb9', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'f1ccc510bd61d3b55df4f04b416876370fe51fe38c616dad5dce6cb3be8f7bb9')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Haver estat prèviament membre d’una policia local.', false), ('B', 'La superació d’una entrevista davant del Consell de la Policia.', false), ('C', 'Una antiguitat mínima a l’Administració de la Generalitat.', false), ('D', 'La superació dels cursos de formació corresponents, impartits per l’Institut de Seguretat Pública de Catalunya.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
-- Lote mossos-c5-codi-deontologic-guia-v4 (18 preguntas)
insert into public.sources (title, url, kind, publisher, published_on) values ('Guia d''estudi per accedir a la PG-ME, 1a edició, juny de 2026 (convocatòria 46/26), tema C.5, pp. 238-242', 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238', 'web_oficial'::public.source_kind, 'Generalitat de Catalunya · Mossos d''Esquadra (web oficial de la convocatòria 46/26)', '2026-06-01') on conflict (url) do nothing;
insert into public.topics (slug, title) values ('mossos-c5-codi-deontologic', 'C.5 El Codi deontològic policial') on conflict (slug) do nothing;
insert into public.exam_body_topics (exam_body_id, topic_id) select b.id, t.id from public.exam_bodies b, public.topics t where b.slug in ('mossos-esquadra') and t.slug = 'mossos-c5-codi-deontologic' on conflict do nothing;
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin òrgan del Consell d’Europa va adoptar la Recomanació REC(2001)10, sobre el Codi europeu d’ètica de la policia?', 'La REC(2001)10 és una recomanació del Comitè de Ministres del Consell d’Europa.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §2', 'El Comitè de Ministres del Consell d’Europa, en la Recomanació REC(2001)10, sobre el Codi europeu d’ètica de la policia', null, '746ab0f9d4028bddd42adae928d2289b71249eb30057b45606a518ae7ee442ac', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '746ab0f9d4028bddd42adae928d2289b71249eb30057b45606a518ae7ee442ac')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Comitè de Ministres.', true), ('B', 'L’Assemblea Parlamentària.', false), ('C', 'El Tribunal Europeu de Drets Humans.', false), ('D', 'La Secretaria General.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a qui recomana la REC(2001)10 que basin la seva legislació, les pràctiques internes i els codis de conducta en els principis del Codi europeu d’ètica de la policia?', 'La recomanació s’adreça als governs dels estats membres del Consell d’Europa.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §2', 'recomana que els governs dels estats membres basin la seva legislació, les pràctiques internes i els seus codis de conducta en matèria de policia en els principis recollits en el Codi europeu d’ètica de la policia', null, '051646ce3895577176c2ef97b4587b2eea7d2e7e8e67856536677a7e1185d4c8', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '051646ce3895577176c2ef97b4587b2eea7d2e7e8e67856536677a7e1185d4c8')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Als sindicats policials de cada país.', false), ('B', 'Als governs dels estats membres.', true), ('C', 'Als comitès d’ètica de cada cos de policia.', false), ('D', 'Als parlaments de les regions europees.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què promou el Codi europeu d’ètica de la policia?', 'El Codi europeu fomenta la cooperació internacional en ètica policial i drets humans, perquè l’objectiu de la policia és defensar els drets i les llibertats.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §2', 'Aquest Codi promou la cooperació internacional sobre les qüestions referides a l’ètica policial i els aspectes relacionats amb els drets humans', null, 'e409fd91f4682b17bb05861d369381e0f172948e0c98c006c08b3a63d9e21382', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'e409fd91f4682b17bb05861d369381e0f172948e0c98c006c08b3a63d9e21382')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La unificació dels cossos de policia dels estats membres.', false), ('B', 'La creació d’una policia europea amb competències d’investigació.', false), ('C', 'La cooperació internacional sobre les qüestions d’ètica policial i els aspectes relacionats amb els drets humans.', true), ('D', 'L’intercanvi automàtic de dades entre bases policials estatals.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, juntament amb què té la policia, d’acord amb el Codi europeu d’ètica de la policia, un paper determinant en la protecció de l’Estat de dret?', 'El Codi considera que la policia i el sistema penal tenen un paper determinant en la protecció de l’Estat de dret.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §2', 'la policia, juntament amb el sistema penal, tenen un paper determinant en aquesta protecció.', null, '30bb81fe9ffae912374956af45651959ebeea36ed108785ad8744066d21b4209', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '30bb81fe9ffae912374956af45651959ebeea36ed108785ad8744066d21b4209')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Amb els mitjans de comunicació.', false), ('B', 'Amb l’exèrcit.', false), ('C', 'Amb la seguretat privada.', false), ('D', 'Amb el sistema penal.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, d’acord amb què consideren la deontologia policial els principals organismes internacionals?', 'Els organismes internacionals vinculen la deontologia policial a les declaracions internacionals dels drets humans.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §1', 'Els principals organismes internacionals coincideixen a considerar la deontologia policial d’acord amb les declaracions internacionals dels drets humans', null, 'a284e74a68f66e9b93276c2b49e9b71f94269922e8dbf72e9b22503002c0c493', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'a284e74a68f66e9b93276c2b49e9b71f94269922e8dbf72e9b22503002c0c493')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'D’acord amb les declaracions internacionals dels drets humans.', true), ('B', 'D’acord amb els codis penals de cada Estat.', false), ('C', 'D’acord amb els reglaments interns de cada cos.', false), ('D', 'D’acord amb la jurisprudència del Tribunal Constitucional.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què fa el mateix agent de policia amb les regles que recull el codi de deontologia policial?', 'El codi també és una garantia per a l’agent, que entén i accepta les regles de la seva feina i les fa seves.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §1', 'també per al mateix agent de policia, que entén i accepta les regles amb les quals ha de treballar i les assimila com a pròpies.', null, '670caeef7b2508dbc57c3c82a24776b98c85892fbe12ea786621bdfde1569ee5', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '670caeef7b2508dbc57c3c82a24776b98c85892fbe12ea786621bdfde1569ee5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Les aplica només mentre està de servei.', false), ('B', 'Les entén, les accepta i les assimila com a pròpies.', true), ('C', 'Les pot modificar a través del Consell de la Policia.', false), ('D', 'Les interpreta segons el criteri del seu comandament.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a què han de procurar adequar-se els membres del cos de Mossos d’Esquadra, d’acord amb la Instrucció aprovada per la Resolució INT/1828/2004?', 'La Instrucció busca que els mossos ajustin la seva actuació als principis, bases i criteris del Codi europeu, d’acord amb les seves funcions.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §2', 'per tal que els membres del Cos de Mossos d’Esquadra procurin adequar-se en la seva actuació i en el compliment de les seves funcions als principis, les bases i els criteris establerts en el Codi ètic esmentat', null, '49f3cf4e03c7ca105a77904dae1d358e26daab33b5959720d3a674e5c6c72577', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '49f3cf4e03c7ca105a77904dae1d358e26daab33b5959720d3a674e5c6c72577')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només a les recomanacions sobre l’ús de les armes de foc.', false), ('B', 'A les instruccions que el Comitè de Ministres dicti per a cada intervenció.', false), ('C', 'Als principis, les bases i els criteris establerts en el Codi europeu d’ètica de la policia.', true), ('D', 'Als protocols de cooperació amb l’Europol.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per la promoció de què han de vetllar les institucions catalanes competents en matèria de seguretat pública?', 'Les institucions catalanes han de promoure bones pràctiques policials coherents amb els marcs deontològics internacionals, especialment el Codi europeu.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'Les institucions catalanes competents en matèria de seguretat pública han de vetllar per la promoció de les bones pràctiques en l’àmbit policial, i que aquestes encaixin en els marcs deontològics internacionals, especialment el Codi europeu d’ètica de la policia.', null, '003c1a288f7f3503306669dbc1b5c59b5a06088fa864225275fa45ea5d5f36e5', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '003c1a288f7f3503306669dbc1b5c59b5a06088fa864225275fa45ea5d5f36e5')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De la creació de nous cossos de policia local.', false), ('B', 'De la publicitat de les sancions disciplinàries.', false), ('C', 'De la unificació de tarifes de les empreses de seguretat privada.', false), ('D', 'De les bones pràctiques en l’àmbit policial, de manera que encaixin en els marcs deontològics internacionals.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, per mitjà de quin acord va aprovar el Govern el Codi d’ètica de la Policia de Catalunya?', 'El Codi, proposat pel Comitè d’Ètica, el va aprovar el Govern amb l’Acord GOV/25/2015; la Resolució INT/1828/2004 incorpora el Codi europeu.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'va ser aprovat pel Govern a través de l’Acord GOV/25/2015, de 24 de febrer, pel qual s’aprova el Codi d’ètica de la Policia de Catalunya.', null, 'ae687a2a94a34b68e4c3c91ccad11a5e57ab7d31cbd6cc67a33cb661924dc2ab', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'ae687a2a94a34b68e4c3c91ccad11a5e57ab7d31cbd6cc67a33cb661924dc2ab')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'L’Acord GOV/25/2015, de 24 de febrer.', true), ('B', 'La Resolució INT/1828/2004, de 14 de juny.', false), ('C', 'El Decret 415/2011, de 13 de desembre.', false), ('D', 'La Recomanació REC(2001)10, de 19 de setembre.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quina línia segueix Catalunya amb l’acceptació del Codi d’ètica de la Policia de Catalunya?', 'La guia diu que, amb aquest Codi, Catalunya s’alinea amb la majoria de països de llarga tradició democràtica.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'Amb l’acceptació d’aquest Codi, Catalunya segueix la línia de la majoria de països de llarga tradició democràtica.', null, '375cf3134eedc563dfe55ba2156444d712e201d8ec6edeb85b7381958956daca', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '375cf3134eedc563dfe55ba2156444d712e201d8ec6edeb85b7381958956daca')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La dels països que només apliquen el Codi europeu, sense codi propi.', false), ('B', 'La de la majoria de països de llarga tradició democràtica.', true), ('C', 'La d’un codi únic per a tots els cossos policials de l’Estat.', false), ('D', 'La de les policies locals que ja tenien codi propi el 2007.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a qui va dirigit el Codi d’ètica de la Policia de Catalunya?', 'El Codi s’adreça als cossos de policia de les institucions pròpies de Catalunya (Mossos i policies locals) i, pel preàmbul, serveix de referència per als vigilants municipals.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'és una eina pedagògica i inspiradora dirigida als cossos de policia de les institucions pròpies de Catalunya', null, '57b6970653c8c6c9288a317430dd1e019c998595669697ba674a88da1098f0ca', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '57b6970653c8c6c9288a317430dd1e019c998595669697ba674a88da1098f0ca')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Només a la Policia de la Generalitat - Mossos d’Esquadra.', false), ('B', 'A totes les forces i cossos de seguretat que actuen a Catalunya, incloses les de l’Estat.', false), ('C', 'Als cossos de policia de les institucions pròpies de Catalunya.', true), ('D', 'Exclusivament al personal de seguretat privada.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què identifica el Codi d’ètica de la Policia de Catalunya?', 'El Codi no reglamenta pràctiques concretes, sinó que identifica els mínims ètics comuns i els principis, valors i competències de la funció policial.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'que identifica els seus mínims ètics comuns, el conjunt de principis, valors i competències que inspiren la funció policial.', null, '5b673ede9786935fa2442c7a0c77898a71432b85ac423faab9d412aa00135783', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '5b673ede9786935fa2442c7a0c77898a71432b85ac423faab9d412aa00135783')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Les pràctiques policials concretes per a cada tipus d’intervenció.', false), ('B', 'El règim sancionador aplicable als agents.', false), ('C', 'Els procediments normalitzats de treball de cada unitat.', false), ('D', 'Els mínims ètics comuns dels cossos de policia: el conjunt de principis, valors i competències que inspiren la funció policial.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què no és possible encabir en un text normatiu?', 'Com que les situacions reals són complexes i diverses, el Codi no les pot preveure totes i recorda l’autonomia d’actuació de la policia.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'No és possible encabir en un text normatiu la complexitat i la diversitat de les situacions reals.', null, '265c16ad29e15c5ec538e12d60febe13b5c18afb0644bfa5b370d896730d4e60', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '265c16ad29e15c5ec538e12d60febe13b5c18afb0644bfa5b370d896730d4e60')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La complexitat i la diversitat de les situacions reals.', true), ('B', 'Els principis de la Convenció europea dels drets humans.', false), ('C', 'Els deures dels agents davant de la ciutadania.', false), ('D', 'Els valors de proximitat i servei.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, amb quina voluntat descriu el Codi d’ètica de la Policia de Catalunya allò que és exigible a la policia?', 'El Codi descriu el que és exigible a la policia per fer-la creïble i augmentar la confiança ciutadana.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'El seu contingut presenta un escenari on es descriu allò que és exigible a la policia, amb la voluntat de garantir-ne la credibilitat i fomentar la confiança de la ciutadania vers el cos policial.', null, 'abec0df6ac86a156c187019d0d27216e9584764a5c11ac0afa1f7e3a2317414c', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'abec0df6ac86a156c187019d0d27216e9584764a5c11ac0afa1f7e3a2317414c')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Endurir el règim disciplinari dels agents.', false), ('B', 'Garantir-ne la credibilitat i fomentar la confiança de la ciutadania vers el cos policial.', true), ('C', 'Reduir l’autonomia d’actuació dels agents.', false), ('D', 'Substituir la normativa legal que regula la policia.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, com ha d’actuar la policia, segons el Codi d’ètica de la Policia de Catalunya, en l’exercici competent de les seves funcions en pro del bé comú?', 'El Codi demana un exercici competent de la funció policial en pro del bé comú, sense discriminar i respectant la dignitat i l’autonomia de les persones.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'un exercici competent de les seves funcions en pro del bé comú, actuant de forma no discriminatòria i respectant la dignitat i l’autonomia de les persones.', null, 'bac80fc8db025bc04c8b63e7fca43bd0fa91fd3502416cb0a6eef3006fafa1da', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'bac80fc8db025bc04c8b63e7fca43bd0fa91fd3502416cb0a6eef3006fafa1da')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'Prioritzant l’eficàcia per sobre de la dignitat de les persones.', false), ('B', 'Segons el criteri exclusiu del comandament de cada unitat.', false), ('C', 'De forma no discriminatòria i respectant la dignitat i l’autonomia de les persones.', true), ('D', 'Atenent primer les persones que ho demanin abans.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, a través de què descriu el Codi d’ètica de la Policia de Catalunya la necessitat d’actuació de la policia?', 'Per guanyar credibilitat i confiança, el Codi planteja l’actuació policial a través de bones pràctiques.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §3', 'Per això, descriu la necessitat d’actuació a través de bones pràctiques', null, 'dc1d1d043b0975ba79f259415b1594fea2880003fa7bf6b2312d33a667c99d1e', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'dc1d1d043b0975ba79f259415b1594fea2880003fa7bf6b2312d33a667c99d1e')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'De protocols tancats per a cada situació.', false), ('B', 'D’ordres de servei diàries.', false), ('C', 'De sancions exemplars.', false), ('D', 'De bones pràctiques.', true)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, quin és l’objectiu de la policia, segons el Codi europeu d’ètica de la policia?', 'El Codi europeu parteix que l’objectiu de la policia és defensar els drets i les llibertats fonamentals, tal com recull la Convenció europea dels drets humans.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 1, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 239, §2', 'atès que l’objectiu de la policia és la defensa dels drets i les llibertats fonamentals dels ciutadans, com recull la Convenció europea dels drets humans.', null, '087d058d1b302a374745e8064a7de63a924312c8090603689950bd2d61f69fec', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = '087d058d1b302a374745e8064a7de63a924312c8090603689950bd2d61f69fec')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'La defensa dels drets i les llibertats fonamentals dels ciutadans.', true), ('B', 'La protecció de les institucions de l’Estat per sobre dels ciutadans.', false), ('C', 'La persecució exclusiva del crim organitzat.', false), ('D', 'La defensa del territori davant d’amenaces exteriors.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
with q as (
  insert into public.questions (stem, explanation, category, topic_id, difficulty, locale, ai_generated, source_id, source_ref, source_excerpt, review_note, content_hash, is_test)
  select 'Segons la Guia d’estudi, què es va aprovar mitjançant la Resolució INT/1828/2004, de 14 de juny?', 'La Resolució INT/1828/2004 va aprovar la Instrucció que incorpora el Codi europeu a l’actuació dels mossos; el Codi català es va aprovar el 2015 i el Comitè es va crear el 2007.', 'mossos_c5_codi_deontologic', (select id from public.topics where slug = 'mossos-c5-codi-deontologic'), 2, 'ca', true, (select id from public.sources where url = 'https://mossos.gencat.cat/web/.content/home/01_els_mossos_desquadra/ingres-cos/Escala-bAsica/convocatoria-46-26/Guia_Mossos_Edicio_Juny_2026.pdf#page=238'), 'Guia p. 240, §2', 'Mitjançant la Resolució INT/1828/2004, de 14 de juny, es va aprovar la Instrucció per a la incorporació i l’aplicació del Codi europeu d’ètica de la policia en relació amb l’actuació i la intervenció de la Policia de la Generalitat - Mossos d’Esquadra', null, 'afb69dc7b667a662f487190143fcd0aa95e867d7abb7cb1ff4c2f9d40f1aa652', false
  where not exists (select 1 from public.questions where locale = 'ca' and content_hash = 'afb69dc7b667a662f487190143fcd0aa95e867d7abb7cb1ff4c2f9d40f1aa652')
  returning id
), o as (
  insert into public.question_options (question_id, label, body, is_correct)
  select q.id, v.label, v.body, v.ok from q, (values ('A', 'El Codi d’ètica de la Policia de Catalunya.', false), ('B', 'La Instrucció per a la incorporació i l’aplicació del Codi europeu d’ètica de la policia en l’actuació de la Policia de la Generalitat - Mossos d’Esquadra.', true), ('C', 'La creació del Comitè d’Ètica de la Policia de Catalunya.', false), ('D', 'La Carta de Serveis de la Policia de la Generalitat - Mossos d’Esquadra.', false)) as v(label, body, ok)
)
insert into public.question_exam_bodies (question_id, exam_body_id)
select q.id, b.id from q, public.exam_bodies b where b.slug in ('mossos-esquadra');
commit;
