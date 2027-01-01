-- Count at most the daily target. pushup_logs keeps every submitted set.
-- No existing row is rewritten: missions already above target stay as stored
-- and are capped when read.
-- Undo: drop the constraint and re-create both functions from the earlier migrations.

-- NOT VALID: enforced for new writes, old rows are not checked or changed.
alter table public.daily_missions
  add constraint completed_within_target check (completed_count <= target_count) not valid;

create or replace function public.record_pushups(p_count int) returns public.daily_missions
language plpgsql security definer set search_path = '' as $$
declare d date; m public.daily_missions;
begin
  select (now() at time zone timezone)::date into d from public.profiles where id = auth.uid();
  if d is null then raise exception 'no profile'; end if;
  if p_count is null or p_count < 1 or p_count > 1000 then raise exception 'invalid count'; end if;
  insert into public.daily_missions (user_id, challenge_date, target_count)
    values (auth.uid(), d, extract(doy from d))
    on conflict (user_id, challenge_date) do nothing;
  -- One statement: the row lock makes concurrent sets apply one after another.
  update public.daily_missions set
    completed_count = least(completed_count + p_count, target_count),
    status = case when completed_count + p_count >= target_count then 'COMPLETED' else status end,
    completed_at = coalesce(completed_at, case when completed_count + p_count >= target_count then now() end)
    where user_id = auth.uid() and challenge_date = d and completed_count < target_count;
  insert into public.pushup_logs (user_id, pushup_count, challenge_date) values (auth.uid(), p_count, d);
  select * into m from public.daily_missions where user_id = auth.uid() and challenge_date = d;
  return m;
end $$;

create or replace function public.get_dashboard() returns json
language sql stable security definer set search_path = '' as $$
  with p as (
    select id, username, (now() at time zone timezone)::date as today,
           (created_at at time zone timezone)::date as joined
    from public.profiles where id = auth.uid())
  select json_build_object(
    'username', p.username,
    'today', p.today - date '2027-01-01' + 1,
    'joined', greatest(p.joined - date '2027-01-01' + 1, 1),
    'done', (select json_agg(coalesce(least(m.completed_count, m.target_count), 0) order by d)
             from generate_series(0, 364) d
             left join public.daily_missions m
               on m.user_id = p.id and m.challenge_date = date '2027-01-01' + d))
  from p
$$;
