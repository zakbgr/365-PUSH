-- Target 10, sets of 5, 4 and 2. The mission row is seeded so the date does not matter.
reset role;
insert into auth.users values ('00000000-0000-0000-0000-000000000003');
insert into public.profiles (id, username, timezone) values ('00000000-0000-0000-0000-000000000003', 'cap', 'Africa/Algiers');
insert into public.daily_missions (user_id, challenge_date, target_count)
  values ('00000000-0000-0000-0000-000000000003', (now() at time zone 'Africa/Algiers')::date, 10);
set role authenticated;
set test.uid = '00000000-0000-0000-0000-000000000003';
do $$
declare m public.daily_missions; t timestamptz;
begin
  m := public.record_pushups(5); assert m.completed_count = 5 and m.status = 'IN_PROGRESS';
  m := public.record_pushups(4); assert m.completed_count = 9, 'accumulate';
  m := public.record_pushups(2); assert m.completed_count = 10 and m.status = 'COMPLETED', 'cap';
  t := m.completed_at;
  m := public.record_pushups(7); assert m.completed_count = 10 and m.completed_at = t, 'after completion';
  assert (select array_agg(pushup_count order by id) from public.pushup_logs) = array[5,4,2,7], 'raw history';
  assert (public.get_dashboard()->'done'->>((public.get_dashboard()->>'today')::int - 1))::int = 10, 'dashboard';
end $$;
reset role;
select 'CAP CHECKS PASSED';
