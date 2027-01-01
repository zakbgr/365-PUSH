-- The NOT VALID constraint still applied to every update of an old over-target
-- mission. The cap stays enforced atomically in record_pushups(), the only write
-- path: authenticated users have no direct insert or update on daily_missions.
alter table public.daily_missions drop constraint if exists completed_within_target;
