-- Publica Administrativo de la Seguridad Social (ADR-131). joel revisó la PR 167 y pidió el
-- 28/12/2026: «Súbela».
-- * Publica las 330 preguntas de los temas segsoc-* (G11, G12, S01-S13 y supuestos), también las
--   que llevan nota de revisión, porque joel dio la PR por buena.
-- * Publica el pack de temario específico, los 5 simulacros (solo si sus cupos se llenan) y el pack
--   de 10 simulacros.
-- Equivale a «Aprobar» + «Publicar» como titular. Idempotente. Requiere 114- a 116-.
begin;

do $$
declare
  v_owner uuid;
  v_q record;
  v_n int := 0;
begin
  select id into v_owner from public.profiles
   where role = 'owner' and status = 'active' order by created_at limit 1;
  if v_owner is null then
    raise notice 'No hay persona titular: no se publica nada.';
    return;
  end if;
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_owner, 'role', 'authenticated')::text, true);
  perform set_config('app.review_comment',
    'Lote: Administrativo de la Seguridad Social (28/12/2026)', true);
  for v_q in
    select q.id, q.status from public.questions q
      join public.topics t on t.id = q.topic_id
     where q.is_test = false and t.slug like 'segsoc-%'
       and q.status in ('draft', 'needs_review', 'approved')
     order by q.created_at
     for update of q
  loop
    if v_q.status = 'draft' then
      update public.questions set status = 'needs_review' where id = v_q.id;
    end if;
    if v_q.status in ('draft', 'needs_review') then
      update public.questions set status = 'approved' where id = v_q.id;
    end if;
    update public.questions set status = 'published' where id = v_q.id;
    v_n := v_n + 1;
  end loop;
  perform set_config('app.review_comment', '', true);
  perform public.log_admin_action('content.publish_exam', 'exam_bodies',
    'administrativo-seguridad-social',
    jsonb_build_object('questions', v_n, 'motivo', 'joel pidió «Súbela» (28/12/2026)'));
  perform set_config('request.jwt.claims', '', true);
  raise notice 'Administrativo de la Seguridad Social: % preguntas publicadas', v_n;
end $$;

update public.products
   set status = 'published', published_at = coalesce(published_at, now())
 where slug = 'segsoc-temario-especifico-2026'
   and status <> 'published';

update public.products p
   set status = 'published', published_at = coalesce(p.published_at, now())
 where p.slug in ('segsoc-simulacro-primera-parte-2026', 'segsoc-simulacro-primera-parte-2026-2',
                  'segsoc-simulacro-primera-parte-2026-3', 'segsoc-simulacro-primera-parte-2026-4',
                  'segsoc-simulacro-supuesto-2026')
   and p.status <> 'published'
   and public.mock_quotas_ready(p.id);

update public.products
   set status = 'published', published_at = coalesce(published_at, now())
 where slug = 'segsoc-10-simulacros'
   and status <> 'published';

commit;
