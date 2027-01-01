#!/usr/bin/env bash
# Runs every database test on a throwaway PostgreSQL. Run as a non-root user with psql, initdb and pg_ctl on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'pg_ctl -D "$tmp/db" stop >/dev/null 2>&1 || true; rm -rf "$tmp"' EXIT
initdb -D "$tmp/db" -U postgres >/dev/null 2>&1
pg_ctl -D "$tmp/db" -o "-k $tmp -c listen_addresses=" -l "$tmp/log" start >/dev/null
sql() { psql -h "$tmp" -U postgres -d postgres -qtA -v ON_ERROR_STOP=1 "$@"; }
sql -f tests/stub.sql $(for f in migrations/*.sql; do printf -- '-f %s ' "$f"; done) -f tests/rules.sql -f tests/cap.sql | grep PASSED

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
