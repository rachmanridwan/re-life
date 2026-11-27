-- M5: Prologue and Training. State lives on the server so it survives a reinstall, and every reward
-- is granted once, ever (unique keys): replaying Training from Settings grants nothing again.

alter table public.projection_state
  add column training_started_at   timestamptz,
  -- Attribute values when Training started: the finale's "before" column, kept for restarts and replays.
  add column training_before       jsonb,
  add column training_finished_at  timestamptz,
  add column training_dismissed_at timestamptz;

create table public.training_progress (
  user_id uuid not null references auth.users (id) on delete cascade,
  chapter smallint not null check (chapter between 1 and 6),
  status  text not null check (status in ('cleared', 'skipped')),
  at      timestamptz not null default now(),
  primary key (user_id, chapter)
);
alter table public.training_progress enable row level security;
create policy "own training: select" on public.training_progress for select to authenticated using (user_id = (select auth.uid()));
-- Written only by the `training` function, which checks each chapter's condition against real rows.

-- Cosmetics: titles, frames, badges. Never stats (AGENTS rule 4). Only the server writes them.
create table public.user_cosmetics (
  user_id     uuid not null references auth.users (id) on delete cascade,
  id          text not null,
  kind        text not null check (kind in ('title', 'frame', 'badge')),
  unlocked_at timestamptz not null default now(),
  primary key (user_id, id)
);
alter table public.user_cosmetics enable row level security;
create policy "own cosmetics: select" on public.user_cosmetics for select to authenticated using (user_id = (select auth.uid()));

alter table public.rested_grants add column grant_key text;
-- A plain unique constraint (nulls count as distinct): the grant functions upsert against it.
alter table public.rested_grants add constraint rested_grants_key_unique unique (user_id, grant_key);

alter table public.quests drop constraint quests_scope_check;
alter table public.quests add constraint quests_scope_check check (scope in ('daily', 'weekly', 'first'));

-- ---- profile: target class and validation ----------------------------------------------------------------
alter table public.profiles add column target_class_id text;
alter table public.profiles add constraint profiles_focus_goals_valid
  check (focus_goals <@ array['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL']::text[]);

create function public.guard_profile() returns trigger language plpgsql as $$
begin
  if auth.uid() is null then return new; end if;
  if new.display_name is not null then
    new.display_name := btrim(new.display_name);
    if char_length(new.display_name) not between 1 and 40 then
      raise exception 'profile_name: a name has 1 to 40 characters' using errcode = '23514';
    end if;
  end if;
  if new.target_class_id is not null and not exists (
    select 1 from public.catalogs c
     where c.name = 'classes'
       and jsonb_path_exists(c.json, '$.families[*].classes[*] ? (@.id == $id)', jsonb_build_object('id', new.target_class_id))
  ) then
    raise exception 'profile_class: unknown class' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger profiles_guard before insert or update on public.profiles for each row execute function public.guard_profile();

-- ---- apply_projection also stores cosmetics earned in this pass -------------------------------------------
create or replace function public.apply_projection(p_user uuid, p_payload jsonb) returns void
language plpgsql security definer set search_path = public as $$
declare
  a jsonb := p_payload -> 'automation';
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

  if a is not null then
    insert into public.habit_checks (habit_id, user_id, date, passed, source)
    select x.habit_id, p_user, x.date, x.passed, 'auto'
      from jsonb_to_recordset(a -> 'habit_checks') as x(habit_id uuid, date date, passed boolean)
      join public.habits h on h.id = x.habit_id and h.user_id = p_user and h.verified
    on conflict (habit_id, date) do update set passed = excluded.passed where public.habit_checks.source = 'auto';

    insert into public.quests (user_id, scope, period_start, period_end, slot, type, title, params, target)
    select p_user, x.scope, x.period_start, x.period_end, x.slot, x.type, x.title, coalesce(x.params, '{}'::jsonb), x.target
      from jsonb_to_recordset(a -> 'new_quests')
           as x(scope text, period_start date, period_end date, slot smallint, type text, title text, params jsonb, target double precision)
    on conflict (user_id, scope, period_start, slot) do nothing;

    update public.quests q
       set progress = u.progress, status = u.status, completed_on = u.completed_on
      from jsonb_to_recordset(a -> 'quest_updates') as u(id uuid, progress double precision, status text, completed_on date)
     where q.id = u.id and q.user_id = p_user;

    update public.todos t
       set done_at = c.done_at, closed_by_event_id = c.closed_by_event_id, skill_id = coalesce(c.skill_id, t.skill_id)
      from jsonb_to_recordset(a -> 'closures') as c(todo_id uuid, done_at timestamptz, closed_by_event_id uuid, skill_id text)
     where t.id = c.todo_id and t.user_id = p_user and t.kind = 'linked' and t.done_at is null;

    insert into public.rested_grants (user_id, at, xp, reason, quest_id)
    select p_user, x.at, x.xp, x.reason, x.quest_id
      from jsonb_to_recordset(a -> 'rested') as x(quest_id uuid, at timestamptz, xp double precision, reason text)
      join public.quests q on q.id = x.quest_id and q.user_id = p_user
    on conflict (quest_id) do nothing;

    insert into public.user_cosmetics (user_id, id, kind)
    select p_user, x.id, x.kind from jsonb_to_recordset(a -> 'cosmetics') as x(id text, kind text)
    on conflict (user_id, id) do nothing;
  end if;
end $$;

revoke all on function public.apply_projection(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.apply_projection(uuid, jsonb) to service_role;
