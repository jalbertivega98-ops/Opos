-- Publica en la PREVIEW las 2 preguntas dudosas de la ampliación de Auxilio Judicial (94-/95-) que quedaron en
-- borrador: art. 143.1 LEC (el texto aún dice «Secretario», hoy Letrado de la Administración de Justicia) y
-- art. 67.3 LRC (certificado médico firmado por dos facultativos). joel lo pidió el 29/11/2026: «Súbelas igual».
-- Se quita la nota de revisión y se publican como titular. Idempotente. Requiere 94-.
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
  perform set_config('app.review_comment', 'Dudosas de la ampliación de Auxilio: joel pidió publicarlas (29/11/2026)', true);
  for v_q in
    select id, status from public.questions
     where is_test = false and status in ('draft', 'needs_review', 'approved')
       and content_hash in ('0d756c41bfa9e3b87a04dd49347fdb6e02fa97a0bcaabf287ff863d37b6e85e6',
                            'd8860031b487ec62b8e4c06f363d8f669735fd204d3cd7974641344b7d24bbbc')
     for update
  loop
    update public.questions set review_note = null where id = v_q.id and review_note is not null;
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
  perform public.log_admin_action('content.publish_exam', 'exam_bodies', 'auxilio-judicial,tramitacion-procesal',
    jsonb_build_object('questions', v_n, 'motivo', 'Dudosas publicadas a petición de joel (29/11/2026: «Súbelas igual»)'));
  perform set_config('request.jwt.claims', '', true);
  raise notice 'Dudosas de Auxilio: % preguntas publicadas', v_n;
end $$;

commit;
