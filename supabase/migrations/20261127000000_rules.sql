-- M0: versioned game rules (GAME_DESIGN §4-§7, PROGRESSION). The rows are seeded from
-- config/rules/*.json by tool/gen_seed.py; never edit them by hand.
-- Global config, not user data: every signed-in user may read it, nobody but the service
-- role (Edge Functions, migrations) may write it.

create table public.rules (
  version     integer     primary key check (version > 0),
  json        jsonb       not null,
  active_from timestamptz not null default now(),
  created_at  timestamptz not null default now()
);

comment on table public.rules is
  'Versioned rules config seeded from config/rules/*.json. The engine reads the latest version whose active_from <= now().';

alter table public.rules enable row level security;

create policy "rules are readable by signed-in users"
  on public.rules
  for select
  to authenticated
  using (true);
