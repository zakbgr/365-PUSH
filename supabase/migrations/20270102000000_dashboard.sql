-- Read model for the app. Undo: drop function public.get_dashboard();
create function public.get_dashboard() returns json
language sql stable security definer set search_path = '' as $$
  with p as (
    select id, username, (now() at time zone timezone)::date as today,
           (created_at at time zone timezone)::date as joined
    from public.profiles where id = auth.uid())
  select json_build_object(
    'username', p.username,
    'today', p.today - date '2027-01-01' + 1,
    'joined', greatest(p.joined - date '2027-01-01' + 1, 1),
    'done', (select json_agg(coalesce(m.completed_count, 0) order by d)
             from generate_series(0, 364) d
             left join public.daily_missions m
               on m.user_id = p.id and m.challenge_date = date '2027-01-01' + d))
  from p
$$;
revoke execute on function public.get_dashboard from public, anon;
grant execute on function public.get_dashboard to authenticated;
