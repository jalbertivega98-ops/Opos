-- Copia de supabase/migrations/20261221220400_export_call_alerts_live_mocks.sql (ADR-105).
-- Idempotente: create or replace.

-- Exportación RGPD después de ADR-104 y ADR-105.
--
-- 20261221220200 añade a export_my_data() las alertas de convocatoria y el
-- origen de la fecha del plan. 20261221220300 vuelve a definir la función
-- para los simulacros en vivo y deja fuera esas alertas. Esta migración
-- posterior deja las dos cosas. No cambia las migraciones ya publicadas.

create or replace function public.export_my_data()
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_live jsonb := '[]'::jsonb;
begin
  if v_uid is null then
    raise exception 'Sesión requerida' using errcode = '42501';
  end if;
  if pg_catalog.to_regclass('public.live_mock_entries') is not null then
    v_live := coalesce((
      select jsonb_agg(jsonb_build_object(
               'edition', d.slug,
               'title', d.title,
               'alias', e.alias,
               'started_at', e.started_at,
               'deadline', e.deadline,
               'submitted_at', e.submitted_at,
               'status', e.status,
               'answers', coalesce((
                 select jsonb_agg(jsonb_build_object('position', a.position, 'chosen', a.chosen_index)
                                  order by a.position)
                   from public.live_mock_answers a where a.entry_id = e.id), '[]'::jsonb),
               'mark', case when d.closes_at <= pg_catalog.now() then c.mark end,
               'correct', case when d.closes_at <= pg_catalog.now() then c.correct_count end,
               'wrong', case when d.closes_at <= pg_catalog.now() then c.wrong_count end,
               'blank', case when d.closes_at <= pg_catalog.now() then c.blank_count end)
             order by e.started_at)
        from public.live_mock_entries e
        join public.live_mock_editions d on d.id = e.edition_id
        left join lateral public.live_mock_compute(e.id) c on true
       where e.user_id = v_uid), '[]'::jsonb);
  end if;
  return jsonb_build_object(
    'generated_at', pg_catalog.now(),
    'account', (select jsonb_build_object('id', u.id, 'email', u.email, 'created_at', u.created_at,
                                          'email_confirmed_at', u.email_confirmed_at,
                                          'last_sign_in_at', u.last_sign_in_at)
                from auth.users u where u.id = v_uid),
    'profile', (select to_jsonb(p) - 'id' from public.profiles p where p.id = v_uid),
    'exam_targets', coalesce((select jsonb_agg(jsonb_build_object(
                       'exam', b.slug, 'name', b.name, 'is_primary', t.is_primary,
                       'follow_only', t.follow_only, 'notify_consent', t.notify_consent,
                       'level', t.level, 'weekly_hours', t.weekly_hours, 'goals', t.goals,
                       'target_date', t.target_date, 'target_date_source', t.target_date_source,
                       'created_at', t.created_at))
                     from public.user_exam_targets t join public.exam_bodies b on b.id = t.exam_body_id
                     where t.user_id = v_uid), '[]'::jsonb),
    'call_alerts', coalesce((select jsonb_agg(jsonb_build_object(
                       'exam', b.slug, 'email', s.email, 'locale', s.locale,
                       'consent_at', s.consent_at, 'consent_text', s.consent_text,
                       'unsubscribed_at', s.unsubscribed_at, 'created_at', s.created_at)
                       order by s.created_at)
                     from public.call_alert_subscriptions s
                     join public.exam_bodies b on b.id = s.exam_body_id
                     where s.user_id = v_uid), '[]'::jsonb),
    'activity', coalesce((select jsonb_agg(jsonb_build_object('kind', a.kind, 'metadata', a.metadata,
                                                              'created_at', a.created_at) order by a.created_at)
                          from public.activity_events a where a.user_id = v_uid), '[]'::jsonb),
    'time_in_app', coalesce((select jsonb_agg(jsonb_build_object('day', d.day, 'seconds', d.seconds,
                                                                 'first_seen', d.first_seen,
                                                                 'last_seen', d.last_seen) order by d.day)
                          from public.user_presence_daily d where d.user_id = v_uid), '[]'::jsonb),
    'practice_sessions', coalesce((select jsonb_agg(to_jsonb(s) - 'user_id' order by s.started_at)
                          from public.practice_sessions s where s.user_id = v_uid), '[]'::jsonb),
    'practice_answers', coalesce((select jsonb_agg(to_jsonb(i) - 'user_id' order by i.answered_at)
                          from public.practice_items i where i.user_id = v_uid and i.answered_at is not null),
                          '[]'::jsonb),
    'orders', coalesce((select jsonb_agg(to_jsonb(o) - 'user_id' order by o.created_at)
                          from public.orders o where o.user_id = v_uid), '[]'::jsonb),
    'subscriptions', coalesce((select jsonb_agg(to_jsonb(s) - 'user_id' order by s.created_at)
                          from public.subscriptions s where s.user_id = v_uid), '[]'::jsonb),
    'access_grants', coalesce((select jsonb_agg((to_jsonb(g) - 'user_id' - 'granted_by') order by g.created_at)
                          from public.access_grants g where g.user_id = v_uid), '[]'::jsonb),
    'live_mocks', v_live
  );
end $$;

revoke all on function public.export_my_data() from public, anon, authenticated;
grant execute on function public.export_my_data() to authenticated;
