-- M4: habits, quests and to-dos.
--
-- What a person may write: their habit definitions, manual habit check-offs, and their own to-dos
-- (create, rename, set a due date, tick or untick PLAIN tasks). Everything derived is written only
-- by the recompute function through apply_projection: verified habit checks, quest instances and
-- progress, linked-task closure, Rested XP grants. Triggers enforce the rest, so a forged request
-- cannot backdate a tick, change a task's size after ticking it, or close a linked task by hand.

-- ---- habits ----------------------------------------------------------------------------------------------
create table public.habits (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  name        text not null check (char_length(name) between 1 and 80),
  -- Verified habits check themselves from data and feed WIL; manual habits keep a streak only.
  verified    boolean not null,
  rule        jsonb,
  weekdays    smallint[] not null default '{1,2,3,4,5,6,7}' check (weekdays <@ array[1,2,3,4,5,6,7]::smallint[] and cardinality(weekdays) > 0),
  created_on  date not null default current_date,
  archived_at timestamptz,
  created_at  timestamptz not null default now(),
  check ((verified and rule is not null) or (not verified and rule is null))
);
create index habits_user_idx on public.habits (user_id);
alter table public.habits enable row level security;
create policy "own habits: select" on public.habits for select to authenticated using (user_id = (select auth.uid()));
create policy "own habits: insert" on public.habits for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own habits: update" on public.habits for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own habits: delete" on public.habits for delete to authenticated using (user_id = (select auth.uid()));

create function public.guard_habit() returns trigger language plpgsql as $$
declare
  t text;
  tz text;
begin
  if auth.uid() is null then return new; end if; -- service role and migrations
  if tg_op = 'INSERT' then
    if new.verified then
      t := new.rule ->> 'type';
      if t is null or t not in ('sleep_before', 'steps_min', 'workouts_per_week', 'active_minutes', 'mindful_min', 'coding_min') then
        raise exception 'habit_rule: unsupported habit type' using errcode = '23514';
      end if;
      if (t = 'sleep_before' and (new.rule ->> 'time') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$')
         or (t = 'steps_min' and coalesce((new.rule ->> 'steps')::numeric, 0) <= 0)
         or (t = 'workouts_per_week' and coalesce((new.rule ->> 'count')::numeric, 0) <= 0)
         or (t = 'active_minutes' and (coalesce((new.rule ->> 'minutes')::numeric, 0) <= 0 or (new.rule ->> 'skill') is null))
         or (t in ('mindful_min', 'coding_min') and coalesce((new.rule ->> 'minutes')::numeric, 0) <= 0) then
        raise exception 'habit_rule: missing or invalid value' using errcode = '23514';
      end if;
    end if;
    select p.tz into tz from public.profiles p where p.id = auth.uid();
    new.created_on := (now() at time zone coalesce(tz, 'UTC'))::date; -- the habit counts from today, never backdated
    new.archived_at := null;
  else
    if new.user_id <> old.user_id or new.verified <> old.verified or new.rule is distinct from old.rule
       or new.created_on <> old.created_on or new.created_at <> old.created_at then
      raise exception 'habit_locked: only the name, weekdays and archiving can change' using errcode = '23514';
    end if;
  end if;
  return new;
end $$;
create trigger habits_guard before insert or update on public.habits for each row execute function public.guard_habit();

-- ---- habit checks ----------------------------------------------------------------------------------------
create table public.habit_checks (
  habit_id uuid not null references public.habits (id) on delete cascade,
  user_id  uuid not null references auth.users (id) on delete cascade,
  date     date not null,
  passed   boolean not null,
  -- 'auto' rows come from data (service role); 'manual' rows are the person's own check-offs.
  source   text not null default 'manual' check (source in ('auto', 'manual')),
  primary key (habit_id, date)
);
create index habit_checks_user_idx on public.habit_checks (user_id, date);
alter table public.habit_checks enable row level security;
create policy "own checks: select" on public.habit_checks for select to authenticated using (user_id = (select auth.uid()));
create policy "own manual checks: insert" on public.habit_checks for insert to authenticated
  with check (user_id = (select auth.uid()) and source = 'manual'
              and exists (select 1 from public.habits h where h.id = habit_id and h.user_id = (select auth.uid()) and not h.verified));
create policy "own manual checks: update" on public.habit_checks for update to authenticated
  using (user_id = (select auth.uid()) and source = 'manual') with check (user_id = (select auth.uid()) and source = 'manual');
create policy "own manual checks: delete" on public.habit_checks for delete to authenticated
  using (user_id = (select auth.uid()) and source = 'manual');

-- ---- to-dos -----------------------------------------------------------------------------------------------
create table public.todos (
  id                 uuid primary key default gen_random_uuid(),
  user_id            uuid not null references auth.users (id) on delete cascade,
  title              text not null check (char_length(title) between 1 and 120),
  category           text not null,
  size               text not null check (size in ('S', 'M', 'L')),
  kind               text not null check (kind in ('plain', 'proof', 'linked')),
  skill_id           text references public.skills (id),
  link_rule          jsonb,
  proof_ref          text,
  due_on             date,
  done_at            timestamptz,
  closed_by_event_id uuid references public.events (id) on delete set null,
  created_at         timestamptz not null default now()
);
create index todos_user_idx on public.todos (user_id, done_at);
alter table public.todos enable row level security;
create policy "own todos: select" on public.todos for select to authenticated using (user_id = (select auth.uid()));
create policy "own todos: insert" on public.todos for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own todos: update" on public.todos for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own todos: delete" on public.todos for delete to authenticated using (user_id = (select auth.uid()));

create function public.guard_todo() returns trigger language plpgsql as $$
declare
  cfg jsonb;
  pool jsonb;
begin
  if auth.uid() is null then return new; end if; -- service role (the recompute function closes linked tasks)
  select json into cfg from public.rules where active_from <= now() order by version desc limit 1;
  if cfg is null then raise exception 'no active rules' using errcode = '55000'; end if;

  if tg_op = 'INSERT' then
    new.done_at := null;
    new.closed_by_event_id := null;
    new.proof_ref := null;
    new.created_at := now();
    if not (cfg -> 'todo_categories') ? new.category then
      raise exception 'todo_category: unknown category' using errcode = '23514';
    end if;
    pool := cfg -> 'todo_categories' -> new.category;
    if new.kind = 'plain' then
      new.skill_id := null;
      new.link_rule := null;
    elsif new.kind = 'linked' then
      if new.link_rule is null or not (cfg -> 'todo_link_kinds') ? (new.link_rule ->> 'kind') then
        raise exception 'todo_link: unsupported outcome' using errcode = '23514';
      end if;
      if new.skill_id is not null and not pool ? new.skill_id then
        raise exception 'todo_skill: skill does not belong to this category' using errcode = '23514';
      end if;
    else
      raise exception 'todo_kind: proof to-dos are not available yet' using errcode = '23514';
    end if;
  else
    if new.user_id <> old.user_id or new.kind <> old.kind or new.size <> old.size or new.category <> old.category
       or new.skill_id is distinct from old.skill_id or new.link_rule is distinct from old.link_rule
       or new.proof_ref is distinct from old.proof_ref or new.closed_by_event_id is distinct from old.closed_by_event_id
       or new.created_at <> old.created_at then
      raise exception 'todo_locked: only the title, due date and ticking can change' using errcode = '23514';
    end if;
    if new.done_at is distinct from old.done_at then
      if old.kind <> 'plain' then
        raise exception 'todo_locked: linked and proof tasks close themselves' using errcode = '23514';
      end if;
      -- The server decides when a tick happened; a client-supplied time is ignored (no backdating).
      new.done_at := case when new.done_at is null then null else coalesce(old.done_at, now()) end;
    end if;
  end if;
  return new;
end $$;
create trigger todos_guard before insert or update on public.todos for each row execute function public.guard_todo();

-- ---- quests ---------------------------------------------------------------------------------------------------
create table public.quests (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references auth.users (id) on delete cascade,
  scope        text not null check (scope in ('daily', 'weekly')),
  period_start date not null,
  period_end   date not null,
  slot         smallint not null,
  type         text not null,
  title        text not null,
  params       jsonb not null default '{}'::jsonb,
  target       double precision not null,
  progress     double precision not null default 0,
  status       text not null default 'open' check (status in ('open', 'done')),
  completed_on date,
  created_at   timestamptz not null default now(),
  unique (user_id, scope, period_start, slot)
);
create index quests_user_idx on public.quests (user_id, period_start desc);
alter table public.quests enable row level security;
create policy "own quests: select" on public.quests for select to authenticated using (user_id = (select auth.uid()));
-- No client writes: instances are chosen and completed by the recompute function.

-- One Rested XP grant per finished quest, however many times recompute runs.
alter table public.rested_grants add column quest_id uuid unique;

-- ---- apply_projection now also stores the automation results, in the same transaction -----------------------------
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
    -- verified habit checks, re-judged from current data (a manual row is never overwritten)
    insert into public.habit_checks (habit_id, user_id, date, passed, source)
    select x.habit_id, p_user, x.date, x.passed, 'auto'
      from jsonb_to_recordset(a -> 'habit_checks') as x(habit_id uuid, date date, passed boolean)
      join public.habits h on h.id = x.habit_id and h.user_id = p_user and h.verified
    on conflict (habit_id, date) do update set passed = excluded.passed where public.habit_checks.source = 'auto';

    -- quest instances are chosen once; a second pass for the same period changes nothing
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
  end if;
end $$;

revoke all on function public.apply_projection(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.apply_projection(uuid, jsonb) to service_role;
