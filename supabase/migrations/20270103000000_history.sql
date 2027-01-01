-- Sets for one month of 2027, with times in the user's saved timezone.
-- security invoker: the existing RLS policies decide which rows are visible.
-- Undo: drop function public.get_history(int);
create function public.get_history(p_month int) returns json
language sql stable security invoker set search_path = '' as $$
  select coalesce(json_agg(json_build_object(
      'day', l.challenge_date - date '2027-01-01' + 1,
      'reps', l.pushup_count,
      'time', to_char(l.recorded_at at time zone p.timezone, 'HH24:MI'))
    order by l.challenge_date desc, l.recorded_at desc, l.id desc), '[]'::json)
  from public.pushup_logs l
  join public.profiles p on p.id = l.user_id
  where l.user_id = auth.uid()
    and l.challenge_date >= date '2027-01-01' and l.challenge_date < date '2028-01-01'
    and extract(month from l.challenge_date) = p_month
$$;
revoke execute on function public.get_history from public, anon;
grant execute on function public.get_history to authenticated;
