-- Runs before the cap migrations: a mission already above its target, as the old function allowed.
insert into auth.users values ('00000000-0000-0000-0000-000000000005');
insert into public.profiles (id, username, timezone) values ('00000000-0000-0000-0000-000000000005', 'legacy', 'UTC');
insert into public.daily_missions (user_id, challenge_date, target_count, completed_count, status, completed_at)
  values ('00000000-0000-0000-0000-000000000005', (now() at time zone 'UTC')::date, 10, 15, 'COMPLETED', '2027-01-01 12:00Z');
