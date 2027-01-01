insert into auth.users values ('00000000-0000-0000-0000-000000000001'), ('00000000-0000-0000-0000-000000000002');
set role authenticated;
set test.uid = '00000000-0000-0000-0000-000000000001';
select public.create_profile('jak', 'Africa/Algiers');
do $$
declare m public.daily_missions; t timestamptz;
begin
  begin perform public.record_pushups(-1); raise 'negative accepted'; exception when others then assert sqlerrm = 'invalid count', sqlerrm; end;
  m := public.record_pushups(1000); t := m.completed_at;
  assert m.status = 'COMPLETED';
  perform pg_sleep(0.01);
  m := public.record_pushups(1);
  assert m.completed_at = t and m.completed_count = m.target_count, 'completed twice';
  assert (select sum(pushup_count) from public.pushup_logs) = 1001, 'raw sets changed';
  assert (select count(*) from public.daily_missions) = 1;
  begin update public.daily_missions set target_count = 0; raise 'direct write'; exception when insufficient_privilege then null; end;
end $$;
set test.uid = '00000000-0000-0000-0000-000000000002';
do $$ begin assert (select count(*) from public.pushup_logs) = 0, 'RLS leak'; end $$;
select 'ALL DATABASE CHECKS PASSED';
set test.uid = '00000000-0000-0000-0000-000000000001';
do $$ begin assert json_array_length(public.get_dashboard()->'done') = 365, 'dashboard'; end $$;
set test.uid = '00000000-0000-0000-0000-000000000002';
do $$ begin assert public.get_dashboard() is null, 'dashboard leak'; end $$;
select 'DASHBOARD CHECKS PASSED';
set test.uid = '00000000-0000-0000-0000-000000000001';
do $$
declare m int := extract(month from now() at time zone 'Africa/Algiers');
begin
  if extract(year from now() at time zone 'Africa/Algiers') = 2027 then
    assert json_array_length(public.get_history(m)) = 2, 'history sets';
    assert public.get_history(m)->0->>'reps' = '1', 'newest first';
    assert json_array_length(public.get_history(m % 12 + 1)) = 0, 'month filter';
  end if;
end $$;
set test.uid = '00000000-0000-0000-0000-000000000002';
do $$ begin
  for m in 1..12 loop assert json_array_length(public.get_history(m)) = 0, 'history leak'; end loop;
end $$;
select 'HISTORY CHECKS PASSED';
