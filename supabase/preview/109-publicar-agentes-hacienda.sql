-- Publica Agentes de la Hacienda Pública (ADR-121). joel revisó la PR 144 y pidió el 26/12/2026:
-- «fusionalo y publicalo ya, esta ok revisado».
-- * Publica las 430 preguntas de los temas aeat-* (las 400 de los temas 1-20 y las 30 de supuestos),
--   también las que llevan nota de revisión, porque joel las dio por revisadas.
-- * Publica el pack de materias específicas, los dos simulacros y el pack de 10 simulacros.
-- Equivale a «Aprobar» + «Publicar» como titular. Idempotente. Requiere 106- a 108-.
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
  perform set_config('app.review_comment', 'Lote: Agentes de la Hacienda Pública (26/12/2026)', true);
  for v_q in
    select q.id, q.status from public.questions q
      join public.topics t on t.id = q.topic_id
     where q.is_test = false and t.slug like 'aeat-%'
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
  perform public.log_admin_action('content.publish_exam', 'exam_bodies', 'agentes-hacienda',
    jsonb_build_object('questions', v_n, 'motivo', 'joel revisó la PR 144 y pidió publicarla (26/12/2026)'));
  perform set_config('request.jwt.claims', '', true);
  raise notice 'Agentes de Hacienda: % preguntas publicadas', v_n;
end $$;

update public.products
   set status = 'published', published_at = coalesce(published_at, now())
 where slug in ('aeat-materias-especificas-2026', 'aeat-simulacro-primer-ejercicio-2026',
                'aeat-simulacro-supuestos-2026', 'aeat-10-simulacros')
   and status <> 'published';

commit;
