create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  username text not null unique check (char_length(username) between 3 and 24),
  avatar_url text,
  timezone text not null,
  created_at timestamptz not null default now()
);
create table public.daily_missions (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles on delete cascade,
  challenge_date date not null check (challenge_date between '2027-01-01' and '2027-12-31'),
  target_count int not null,
  completed_count int not null default 0 check (completed_count >= 0),
  status text not null default 'IN_PROGRESS' check (status in ('IN_PROGRESS','COMPLETED')),
  completed_at timestamptz,
  unique (user_id, challenge_date)
);
create table public.pushup_logs (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles on delete cascade,
  pushup_count int not null check (pushup_count between 1 and 1000),
  recorded_at timestamptz not null default now(),
  challenge_date date not null
);
create index on public.pushup_logs (user_id, challenge_date);

alter table public.profiles enable row level security;
alter table public.daily_missions enable row level security;
alter table public.pushup_logs enable row level security;
create policy own on public.profiles for select using (id = auth.uid());
create policy own on public.daily_missions for select using (user_id = auth.uid());
create policy own on public.pushup_logs for select using (user_id = auth.uid());
revoke all on public.profiles, public.daily_missions, public.pushup_logs from anon, authenticated;
grant select on public.profiles, public.daily_missions, public.pushup_logs to authenticated;

-- The timezone is fixed at signup, so nobody can move it to reopen a day.
create function public.create_profile(p_username text, p_timezone text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from pg_catalog.pg_timezone_names where name = p_timezone) then
    raise exception 'unknown timezone';
  end if;
  insert into public.profiles (id, username, timezone) values (auth.uid(), p_username, p_timezone);
end $$;

-- The only way to write push-ups. The server picks the date and the target.
create function public.record_pushups(p_count int) returns public.daily_missions
language plpgsql security definer set search_path = '' as $$
declare d date; m public.daily_missions;
begin
  select (now() at time zone timezone)::date into d from public.profiles where id = auth.uid();
  if d is null then raise exception 'no profile'; end if;
  if p_count is null or p_count < 1 or p_count > 1000 then raise exception 'invalid count'; end if;
  insert into public.daily_missions as x (user_id, challenge_date, target_count)
    values (auth.uid(), d, extract(doy from d))
    on conflict (user_id, challenge_date) do nothing;
  update public.daily_missions set
    completed_count = completed_count + p_count,
    status = case when completed_count + p_count >= target_count then 'COMPLETED' else status end,
    completed_at = coalesce(completed_at, case when completed_count + p_count >= target_count then now() end)
    where user_id = auth.uid() and challenge_date = d returning * into m;
  insert into public.pushup_logs (user_id, pushup_count, challenge_date) values (auth.uid(), p_count, d);
  return m;
end $$;
revoke execute on function public.create_profile, public.record_pushups from public, anon;
grant execute on function public.create_profile, public.record_pushups to authenticated;
