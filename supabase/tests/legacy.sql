reset role;
-- The old row is still updatable (here a no-op write).
update public.daily_missions set status = status where user_id = '00000000-0000-0000-0000-000000000005';
set role authenticated;
set test.uid = '00000000-0000-0000-0000-000000000005';
do $$
declare m public.daily_missions; today int;
begin
  m := public.record_pushups(3);
  assert m.completed_count = 15 and m.target_count = 10 and m.status = 'COMPLETED', 'legacy row changed';
  assert m.completed_at = '2027-01-01 12:00Z', 'legacy completion time changed';
  assert (select array_agg(pushup_count) from public.pushup_logs) = array[3], 'legacy set not logged';
  today := (public.get_dashboard()->>'today')::int;
  assert (public.get_dashboard()->'done'->>(today - 1))::int = 10, 'legacy not capped on read';
end $$;
reset role;
select 'LEGACY CHECKS PASSED';
