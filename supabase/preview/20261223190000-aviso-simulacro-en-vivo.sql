-- Copia de supabase/migrations/20261223190000_live_mock_editions_public.sql (ADR-110).
-- Idempotente (grant, drop policy if exists, create or replace).

-- =====================================================================
-- Aviso público de los simulacros en vivo (ADR-110)
--
-- Las fichas públicas avisan de la próxima edición de su oposición, también
-- a visitantes sin cuenta. La edición no lleva preguntas ni soluciones, así
-- que anon puede leer solo las columnas del aviso (sin topic_prefix ni locale).
-- =====================================================================

grant select (id, exam_body_id, slug, title, title_ca, opens_at, closes_at, questions, minutes)
  on public.live_mock_editions to anon;

drop policy if exists "live_mock_editions: aviso público" on public.live_mock_editions;
create policy "live_mock_editions: aviso público" on public.live_mock_editions
  for select to anon using (true);

-- ---------------------------------------------------------------------
-- Top 10 de la última edición cerrada de una oposición, para su ficha
-- pública. Solo alias (los elige el alumno y no puede ser su nombre),
-- nota y puesto. Cierra antes la edición (live_mock_finalize es idempotente).
-- ---------------------------------------------------------------------
create or replace function public.live_mock_public_top(p_exam_slug text)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  d public.live_mock_editions%rowtype;
  v_n int;
  v_cutoff numeric;
  v_rows jsonb;
begin
  select ed.* into d
    from public.live_mock_editions ed
    join public.exam_bodies b on b.id = ed.exam_body_id
   where b.slug = p_exam_slug and ed.closes_at <= now()
   order by ed.closes_at desc
   limit 1;
  if not found then
    return null;
  end if;
  perform public.live_mock_finalize(d.id);

  select count(*)::int,
         public.live_mock_cohort_cutoff(coalesce(array_agg(r.mark), '{}'::numeric[]))
    into v_n, v_cutoff
    from public.live_mock_results r
    join public.live_mock_entries e on e.id = r.entry_id
   where e.edition_id = d.id;

  select coalesce(jsonb_agg(jsonb_build_object('alias', s.alias, 'mark', s.mark, 'place', s.place)
                            order by s.place, s.alias), '[]'::jsonb)
    into v_rows
    from (
      select e.alias, r.mark,
             (1 + (select count(*) from public.live_mock_results r3
                    join public.live_mock_entries e3 on e3.id = r3.entry_id
                   where e3.edition_id = d.id and r3.mark > r.mark))::int as place
        from public.live_mock_entries e
        join public.live_mock_results r on r.entry_id = e.id
       where e.edition_id = d.id
       order by r.mark desc, e.alias
       limit 10
    ) s;

  return jsonb_build_object(
    'title', d.title,
    'title_ca', d.title_ca,
    'closes_at', d.closes_at,
    'participants', v_n,
    'pass_mark', d.pass_mark,
    'max_mark', d.max_mark,
    'cohort_cutoff', v_cutoff,
    'rows', v_rows);
end $$;

revoke all on function public.live_mock_public_top(text) from public;
grant execute on function public.live_mock_public_top(text) to anon, authenticated, service_role;
