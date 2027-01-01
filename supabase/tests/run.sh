#!/usr/bin/env bash
# Runs every database test on a throwaway PostgreSQL. Run as a non-root user with psql, initdb and pg_ctl on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'pg_ctl -D "$tmp/db" stop >/dev/null 2>&1 || true; rm -rf "$tmp"' EXIT
initdb -D "$tmp/db" -U postgres >/dev/null 2>&1
pg_ctl -D "$tmp/db" -o "-k $tmp -c listen_addresses=" -l "$tmp/log" start >/dev/null
sql() { psql -h "$tmp" -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 "$@"; }
files=(-f tests/stub.sql)
for f in migrations/*.sql; do
  [[ $f == *_daily_cap.sql ]] && files+=(-f tests/legacy_seed.sql)
  files+=(-f "$f")
done
sql "${files[@]}" -f tests/rules.sql -f tests/cap.sql -f tests/legacy.sql | grep PASSED

# Concurrency: 20 sessions submit 3 reps at once against a target of 10.
u=00000000-0000-0000-0000-000000000004
sql -c "insert into auth.users values ('$u'); insert into public.profiles (id, username, timezone) values ('$u', 'race', 'UTC'); insert into public.daily_missions (user_id, challenge_date, target_count) values ('$u', (now() at time zone 'UTC')::date, 10)"
# The first session holds its row lock while the others arrive.
sql -c "set role authenticated" -c "set test.uid = '$u'" -c "begin; select public.record_pushups(3); select pg_sleep(1); commit" >/dev/null &
pids=($!); sleep 0.3
for i in $(seq 19); do
  sql -c "set role authenticated" -c "set test.uid = '$u'" -c "select public.record_pushups(3)" >/dev/null & pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done
got=$(sql -c "select (select completed_count from public.daily_missions where user_id='$u') || '/' || (select sum(pushup_count) from public.pushup_logs where user_id='$u')")
[ "$got" = "10/60" ] || { echo "CONCURRENCY FAILED: $got"; exit 1; }
echo "CONCURRENCY CHECKS PASSED (counted/logged $got)"

# First sets: no mission row yet. Sessions queue on a lock, then all submit together.
u=00000000-0000-0000-0000-000000000006
sql -c "insert into auth.users values ('$u'); insert into public.profiles (id, username, timezone) values ('$u', 'first', 'UTC')"
sql -c "select pg_advisory_lock(1)" -c "select pg_sleep(3)" >/dev/null & pids=($!); sleep 0.5
for i in $(seq 20); do
  sql -c "set role authenticated" -c "set test.uid = '$u'" -c "select pg_advisory_lock_shared(1)" -c "select public.record_pushups(100)" >/dev/null & pids+=($!)
done
sleep 1
waiting=$(sql -c "select count(*) from pg_locks where locktype = 'advisory' and not granted")
[ "$waiting" = 20 ] || { echo "FIRST-SET SETUP FAILED: $waiting waiting"; exit 1; }
for p in "${pids[@]}"; do wait "$p"; done
got=$(sql -c "select count(*) || ' row, ' || bool_and(completed_count = target_count and target_count = extract(doy from challenge_date) and status = 'COMPLETED') || ', logged ' || (select count(*) || ' sets/' || sum(pushup_count) from public.pushup_logs where user_id='$u') from public.daily_missions where user_id='$u'")
[ "$got" = "1 row, true, logged 20 sets/2000" ] || { echo "FIRST-SET FAILED: $got"; exit 1; }
echo "FIRST-SET CONCURRENCY CHECKS PASSED ($got)"
