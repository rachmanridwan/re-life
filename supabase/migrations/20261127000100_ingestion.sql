-- M1: profiles, consents, sources, events, event links, catalogs (TECH_SPEC §4).
-- Every table has RLS. Users read their own rows; events and links are written only by the
-- `ingest` Edge Function (service role) because the server decides tier and holds.

-- ---- catalogs (global config seeded from config/*.json) -----------------------------------
create table public.catalogs (
  name       text        primary key,
  version    integer     not null check (version > 0),
  json       jsonb       not null,
  created_at timestamptz not null default now()
);
alter table public.catalogs enable row level security;
create policy "catalogs are readable by signed-in users" on public.catalogs
  for select to authenticated using (true);

create table public.skills (
  id           text  primary key,
  name         text  not null,
  family       text  not null check (family in ('body', 'mind', 'craft'))
  -- Skill -> attribute weights are versioned with the rules (rules.json.skill_attribute_weights).
);
alter table public.skills enable row level security;
create policy "skills are readable by signed-in users" on public.skills
  for select to authenticated using (true);

-- ---- profiles ---------------------------------------------------------------------------------
create table public.profiles (
  id             uuid        primary key references auth.users (id) on delete cascade,
  display_name   text,
  avatar         jsonb       not null default '{}'::jsonb,
  -- Age and sex are optional and used only to look up norm tables (GAME_DESIGN §5.1).
  birth_year     integer     check (birth_year between 1900 and 2100),
  sex_for_norms  text        check (sex_for_norms in ('female', 'male')),
  tz             text        not null default 'UTC',
  focus_goals    text[]      not null default '{}' check (cardinality(focus_goals) <= 3),
  main_class_id  text,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
alter table public.profiles enable row level security;
create policy "own profile: select" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "own profile: insert" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
create policy "own profile: update" on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
-- Deleting the account (auth.users) cascades; there is no direct delete policy on purpose.

create function public.touch_updated_at() returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;
create trigger profiles_touch before update on public.profiles
  for each row execute function public.touch_updated_at();

-- ---- consents (terms, privacy, and one per data source: GAME_DESIGN, PRD §6.1) --------------
create table public.consents (
  id         uuid        primary key default gen_random_uuid(),
  user_id    uuid        not null references auth.users (id) on delete cascade,
  kind       text        not null check (kind in ('terms', 'privacy', 'healthkit', 'github', 'wakatime', 'strava')),
  version    text        not null,
  granted_at timestamptz not null default now(),
  revoked_at timestamptz
);
create index consents_user_idx on public.consents (user_id, kind);
alter table public.consents enable row level security;
create policy "own consents: select" on public.consents for select to authenticated using (user_id = (select auth.uid()));
create policy "own consents: insert" on public.consents for insert to authenticated with check (user_id = (select auth.uid()));
-- Consent is history: only revoking is allowed, never rewriting the grant.
create policy "own consents: revoke" on public.consents for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- ---- sources ------------------------------------------------------------------------------------
create table public.sources (
  id           uuid        primary key default gen_random_uuid(),
  user_id      uuid        not null references auth.users (id) on delete cascade,
  kind         text        not null check (kind in ('healthkit', 'github', 'wakatime', 'strava')),
  status       text        not null default 'connected' check (status in ('connected', 'paused', 'error', 'revoked')),
  scopes       text[]      not null default '{}',
  -- Reference to a Supabase Vault secret. The token itself is never stored in this table.
  token_ref    uuid,
  cursor       jsonb       not null default '{}'::jsonb,
  connected_at timestamptz not null default now(),
  last_sync_at timestamptz,
  unique (user_id, kind)
);
alter table public.sources enable row level security;
create policy "own sources: select" on public.sources for select to authenticated using (user_id = (select auth.uid()));
create policy "own sources: insert" on public.sources for insert to authenticated
  with check (user_id = (select auth.uid()) and token_ref is null);
create policy "own sources: update" on public.sources for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()) and token_ref is null);
-- Disconnecting deletes the source and, through the cascade below, its events (PRD §8.6).
create policy "own sources: delete" on public.sources for delete to authenticated using (user_id = (select auth.uid()));

-- ---- events (append-only ledger of what happened) ---------------------------------------------
create table public.events (
  id               uuid        primary key default gen_random_uuid(),
  user_id          uuid        not null references auth.users (id) on delete cascade,
  source_id        uuid        not null references public.sources (id) on delete cascade,
  external_id      text        not null,
  kind             text        not null,
  activity         text        references public.skills (id),
  start_at         timestamptz not null,
  end_at           timestamptz not null check (end_at >= start_at),
  quantity         jsonb       not null default '{}'::jsonb,
  tier             text        not null check (tier in ('S', 'A', 'B', 'C')),
  device           text,
  was_user_entered boolean     not null default false,
  source_bundle    text,
  hold_reason      text,
  created_at       timestamptz not null default now(),
  unique (source_id, external_id),
  -- A user-entered sample can never be tier S or A (GAME_DESIGN §3).
  constraint user_entered_is_never_verified check (not was_user_entered or tier in ('B', 'C'))
);
create index events_user_time_idx on public.events (user_id, start_at desc);
alter table public.events enable row level security;
create policy "own events: select" on public.events for select to authenticated using (user_id = (select auth.uid()));
create policy "own events: delete" on public.events for delete to authenticated using (user_id = (select auth.uid()));
-- No insert/update policy: only the service role (the ingest function) writes events.

create table public.event_links (
  event_id             uuid primary key references public.events (id) on delete cascade,
  merged_into_event_id uuid not null references public.events (id) on delete cascade,
  check (event_id <> merged_into_event_id)
);
alter table public.event_links enable row level security;
create policy "own event links: select" on public.event_links for select to authenticated
  using (exists (select 1 from public.events e where e.id = event_id and e.user_id = (select auth.uid())));
