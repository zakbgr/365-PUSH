# 365 PUSH (in progress)

Done: challenge rules (`src/challenge.blood`), Supabase schema, RLS and recording function.
Not done: screens, authentication, Supabase requests, calendar, statistics, device builds.
`src/main.blood` is still the Blood Native starter screen.

## Run
Needs Node 22.13+, Blood 0.0.23, clang and lld.

    npm install
    blood test src/challenge.blood
    npx expo start

Database tests (plain PostgreSQL with a stand-in for Supabase auth), on an empty database:

    psql -v ON_ERROR_STOP=1 -f supabase/tests/stub.sql -f supabase/migrations/20270101000000_init.sql -f supabase/tests/rules.sql
