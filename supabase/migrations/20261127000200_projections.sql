-- M2: derived projections (rebuildable from events + rules), capability signals, Inn stays,
-- Rested XP grants and the single atomic write path used by the recompute function.
-- Users can only READ their own derived rows; only the service role (Edge Functions, migrations)
-- writes them, so no client can award itself XP or stats (AGENTS.md rules 1 and 4).

-- ---- per-user engine state (server-owned; the app can read but never write) ----------------------
create table public.projection_state (
  user_id               uuid        primary key references auth.users (id) on delete cascade,
  -- Set when the Prologue is finished (M5); starts the newcomer boost window.
  prologue_completed_at timestamptz,
  -- Local date of the last daily (04:00) recompute; makes the job idempotent and catches up after downtime.
  last_daily_recompute_on date,
  rules_version         integer,
  projected_at          timestamptz
);
alter table public.projection_state enable row level security;
create policy "own projection state: select" on public.projection_state for select to authenticated using (user_id = (select auth.uid()));

-- ---- Rested XP grants (rewards grant only cosmetics and Rested XP: GAME_DESIGN §1) -----------------
create table public.rested_grants (
  id         uuid        primary key default gen_random_uuid(),
  user_id    uuid        not null references auth.users (id) on delete cascade,
  at         timestamptz not null default now(),
  xp         double precision not null check (xp > 0),
  reason     text        not null
);
create index rested_grants_user_idx on public.rested_grants (user_id, at);
alter table public.rested_grants enable row level security;
create policy "own rested grants: select" on public.rested_grants for select to authenticated using (user_id = (select auth.uid()));

-- ---- capability signals (a measured fact: VO2max, push-up Trial, resting HR, ...) ------------------
create table public.capability_signals (
  id              uuid        primary key default gen_random_uuid(),
  user_id         uuid        not null references auth.users (id) on delete cascade,
  attr            text        not null check (attr in ('STR', 'AGI', 'VIT')),
  kind            text        not null,
  value           double precision not null,
  -- 0..100 against age/sex norms, computed by whoever creates the signal (Trials in M6, wearables).
  percentile      double precision not null check (percentile between 0 and 100),
  measured_at     timestamptz not null,
  source_event_id uuid        references public.events (id) on delete set null,
  created_at      timestamptz not null default now()
);
create index capability_signals_user_idx on public.capability_signals (user_id, attr, measured_at);
alter table public.capability_signals enable row level security;
create policy "own signals: select" on public.capability_signals for select to authenticated using (user_id = (select auth.uid()));

-- ---- Inn (rest mode) -------------------------------------------------------------------------------
create table public.inn_stays (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  start_date date not null,
  end_date   date not null check (end_date >= start_date)
);
create index inn_stays_user_idx on public.inn_stays (user_id, start_date);
alter table public.inn_stays enable row level security;
create policy "own inn: select" on public.inn_stays for select to authenticated using (user_id = (select auth.uid()));
create policy "own inn: insert" on public.inn_stays for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own inn: delete" on public.inn_stays for delete to authenticated using (user_id = (select auth.uid()));

-- Limits come from the active rules (inn.min_stay_days, inn.days_per_rolling_year), never constants.
create function public.check_inn_stay() returns trigger language plpgsql as $$
declare
  cfg jsonb;
  min_stay int;
  per_year int;
  used int;
begin
  select json -> 'inn' into cfg from public.rules where active_from <= now() order by version desc limit 1;
  if cfg is null then raise exception 'no active rules' using errcode = '55000'; end if;
  min_stay := (cfg ->> 'min_stay_days')::int;
  per_year := (cfg ->> 'days_per_rolling_year')::int;

  if new.end_date - new.start_date + 1 < min_stay then
    raise exception 'inn_min_stay: a stay must last at least % days', min_stay using errcode = '23514';
  end if;

  -- days of other stays that fall inside the 365 days ending at this stay's end, plus this stay's own days
  select coalesce(sum(greatest(0, least(s.end_date, new.end_date) - greatest(s.start_date, new.end_date - 364) + 1)), 0)
    into used
    from public.inn_stays s
   where s.user_id = new.user_id and s.id is distinct from new.id;
  used := used + (new.end_date - greatest(new.start_date, new.end_date - 364) + 1);
  if used > per_year then
    raise exception 'inn_year_limit: at most % Inn days per rolling year', per_year using errcode = '23514';
  end if;
  return new;
end $$;
create trigger inn_stays_limits before insert or update on public.inn_stays
  for each row execute function public.check_inn_stay();

-- ---- projections ---------------------------------------------------------------------------------------
create table public.xp_ledger (
  id            uuid        primary key default gen_random_uuid(),
  user_id       uuid        not null references auth.users (id) on delete cascade,
  event_id      uuid        references public.events (id) on delete cascade,
  task_id       uuid,
  skill_id      text        not null references public.skills (id),
  day           date        not null,
  rules_version integer     not null,
  raw_xp        double precision not null,
  eff_xp        double precision not null,
  awarded_xp    double precision not null,
  ghost_xp      double precision not null,
  tier          text        not null check (tier in ('S', 'A', 'B', 'C')),
  counts_to_attr boolean    not null,
  -- Tier C can never be credited or count toward attributes (AGENTS.md rule 1), enforced in the schema too.
  constraint tier_c_earns_nothing check (tier <> 'C' or (raw_xp = 0 and eff_xp = 0 and awarded_xp = 0 and not counts_to_attr))
);
create index xp_ledger_user_day_idx on public.xp_ledger (user_id, day);
alter table public.xp_ledger enable row level security;
create policy "own ledger: select" on public.xp_ledger for select to authenticated using (user_id = (select auth.uid()));

create table public.user_skills (
  user_id     uuid not null references auth.users (id) on delete cascade,
  skill_id    text not null references public.skills (id),
  total_xp    double precision not null,
  verified_xp double precision not null,
  ghost_xp    double precision not null,
  level       integer not null check (level between 1 and 99),
  -- XP at the start of this level and at the next one (null at the maximum): the app draws bars from
  -- these, so it needs no copy of the curve and a rules change needs no app update.
  level_floor_xp double precision not null,
  next_level_xp  double precision,
  primary key (user_id, skill_id)
);
alter table public.user_skills enable row level security;
create policy "own skills: select" on public.user_skills for select to authenticated using (user_id = (select auth.uid()));

create table public.character (
  user_id       uuid primary key references auth.users (id) on delete cascade,
  total_xp      double precision not null,
  task_xp_today double precision not null,
  level         integer not null check (level between 1 and 99),
  rested_pool   double precision not null,
  level_floor_xp double precision not null,
  next_level_xp  double precision,
  updated_at    timestamptz not null default now()
);
alter table public.character enable row level security;
create policy "own character: select" on public.character for select to authenticated using (user_id = (select auth.uid()));

create table public.attribute_snapshots (
  user_id    uuid not null references auth.users (id) on delete cascade,
  date       date not null,
  attr       text not null check (attr in ('STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL')),
  effort     double precision,
  capability double precision,
  raw        double precision not null,
  shown      double precision not null,
  peak       double precision not null,
  floor      double precision,
  -- Cites event ids and signal ids (never ledger ids: the ledger is regenerated on every recompute).
  reason     jsonb not null,
  primary key (user_id, date, attr)
);
alter table public.attribute_snapshots enable row level security;
create policy "own snapshots: select" on public.attribute_snapshots for select to authenticated using (user_id = (select auth.uid()));

-- ---- the one write path: replace a user's projection in a single transaction -----------------------------
create function public.apply_projection(p_user uuid, p_payload jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from public.xp_ledger where user_id = p_user;
  delete from public.user_skills where user_id = p_user;
  delete from public.attribute_snapshots where user_id = p_user;

  insert into public.xp_ledger (user_id, event_id, task_id, skill_id, day, rules_version, raw_xp, eff_xp, awarded_xp, ghost_xp, tier, counts_to_attr)
  select p_user, x.event_id, x.task_id, x.skill_id, x.day, (p_payload ->> 'rules_version')::int,
         x.raw_xp, x.eff_xp, x.awarded_xp, x.ghost_xp, x.tier, x.counts_to_attr
    from jsonb_to_recordset(p_payload -> 'ledger')
         as x(event_id uuid, task_id uuid, skill_id text, day date, raw_xp double precision, eff_xp double precision,
              awarded_xp double precision, ghost_xp double precision, tier text, counts_to_attr boolean);

  insert into public.user_skills (user_id, skill_id, total_xp, verified_xp, ghost_xp, level, level_floor_xp, next_level_xp)
  select p_user, x.skill_id, x.total_xp, x.verified_xp, x.ghost_xp, x.level, x.level_floor_xp, x.next_level_xp
    from jsonb_to_recordset(p_payload -> 'skills')
         as x(skill_id text, total_xp double precision, verified_xp double precision, ghost_xp double precision, level int,
              level_floor_xp double precision, next_level_xp double precision);

  insert into public.character (user_id, total_xp, task_xp_today, level, rested_pool, level_floor_xp, next_level_xp, updated_at)
  values (p_user, (p_payload -> 'character' ->> 'total_xp')::double precision, (p_payload -> 'character' ->> 'task_xp_today')::double precision,
          (p_payload -> 'character' ->> 'level')::int, (p_payload -> 'character' ->> 'rested_pool')::double precision,
          (p_payload -> 'character' ->> 'level_floor_xp')::double precision, (p_payload -> 'character' ->> 'next_level_xp')::double precision, now())
  on conflict (user_id) do update
    set total_xp = excluded.total_xp, task_xp_today = excluded.task_xp_today, level = excluded.level,
        rested_pool = excluded.rested_pool, level_floor_xp = excluded.level_floor_xp, next_level_xp = excluded.next_level_xp,
        updated_at = now();

  insert into public.attribute_snapshots (user_id, date, attr, effort, capability, raw, shown, peak, floor, reason)
  select p_user, x.date, x.attr, x.effort, x.capability, x.raw, x.shown, x.peak, x.floor, x.reason
    from jsonb_to_recordset(p_payload -> 'snapshots')
         as x(date date, attr text, effort double precision, capability double precision, raw double precision,
              shown double precision, peak double precision, floor double precision, reason jsonb);

  insert into public.projection_state (user_id, rules_version, projected_at)
  values (p_user, (p_payload ->> 'rules_version')::int, now())
  on conflict (user_id) do update set rules_version = excluded.rules_version, projected_at = now();
end $$;

revoke all on function public.apply_projection(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.apply_projection(uuid, jsonb) to service_role;

-- ---- daily job (04:00 local per user) --------------------------------------------------------------------
-- Runs every 15 minutes (half-hour time zones never hit :00 04:00) and asks the `recompute` function
-- for users whose local 04:00 has passed since their last daily recompute. A no-op until the function
-- URL and service key are stored in Vault:
--   select vault.create_secret('https://<project>.supabase.co/functions/v1', 'relife_functions_url');
--   select vault.create_secret('<service role key>', 'relife_service_key');
-- The key MUST be the project's service-role key: the function compares the caller's key with its own
-- SUPABASE_SERVICE_ROLE_KEY and answers 403 to anything else (the job then fails silently).
create function public.invoke_daily_recompute() returns void language plpgsql security definer set search_path = public as $$
declare
  url text;
  key text;
begin
  select decrypted_secret into url from vault.decrypted_secrets where name = 'relife_functions_url';
  select decrypted_secret into key from vault.decrypted_secrets where name = 'relife_service_key';
  if url is null or key is null then
    raise notice 'daily recompute skipped: relife_functions_url / relife_service_key are not in Vault';
    return;
  end if;
  perform net.http_post(
    url := url || '/recompute',
    headers := jsonb_build_object('content-type', 'application/json', 'authorization', 'Bearer ' || key),
    body := jsonb_build_object('mode', 'daily')
  );
end $$;
revoke all on function public.invoke_daily_recompute() from public, anon, authenticated;

do $$
begin
  create extension if not exists pg_net;
  create extension if not exists pg_cron;
  perform cron.schedule('relife-daily-recompute', '*/15 * * * *', 'select public.invoke_daily_recompute()');
exception when others then
  raise notice 'pg_cron/pg_net not available here (%); schedule public.invoke_daily_recompute() every 15 minutes yourself', sqlerrm;
end $$;
