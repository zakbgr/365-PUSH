# 365 PUSH (in progress)

Done: sign up, log in, saved session (secure-store), dashboard, push-up recording, basic profile, 2027 calendar with day details and yearly statistics, monthly push-up history.
Not done: email and registration date on the profile, progress animation, device testing.

## Setup
1. Create a Supabase project and run the three files in `supabase/migrations/` in order.
2. Copy `.env.example` to `.env` and fill in the project URL and anon key.
3. Start with `npm start` (it writes `src/config.blood` from `.env`).

Blood Native 0.2.2 is tested with Blood 0.0.23 and downloads it when you have another version.

## Run
Needs Node 22.13+, Blood 0.0.23, clang and lld.

    npm install
    blood test src/challenge.blood
    npm start

Database tests (plain PostgreSQL with a stand-in for Supabase auth), on an empty database:

    psql -v ON_ERROR_STOP=1 -f supabase/tests/stub.sql -f supabase/migrations/20270101000000_init.sql -f supabase/migrations/20270102000000_dashboard.sql -f supabase/migrations/20270103000000_history.sql -f supabase/tests/rules.sql
