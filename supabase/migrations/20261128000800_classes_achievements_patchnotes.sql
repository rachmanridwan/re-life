-- M7: classes and ranks, achievements, weekly patch notes. Everything here is derived from verified data
-- by the recompute function (service role); a person can read their own rows, pick a main class and a
-- displayed title, and mark a patch note as opened. Nothing here can change a stat (AGENTS rule 4).

-- ---- classes (replaced on every recompute: the engine replays the whole history) ----------------------
create table public.user_classes (
  user_id       uuid        not null references auth.users (id) on delete cascade,
  class_id      text        not null,
  family        text        not null,
  kind          text        not null check (kind in ('ranked', 'hybrid', 'rare')),
  -- 0 = not earned yet; 1.. = position in rules.classes.ranks (hybrid and rare: 1 once held)
  rank          smallint    not null check (rank >= 0),
  dormant       boolean     not null default false,
  dormant_since date,
  held_since    date,
  rank_since    date,
  history       jsonb       not null default '[]'::jsonb,
  primary key (user_id, class_id)
);
alter table public.user_classes enable row level security;
create policy "own classes: select" on public.user_classes for select to authenticated using (user_id = (select auth.uid()));

-- ---- achievements (insert-only: an unlock is never taken back) ---------------------------------------
create table public.user_achievements (
  user_id        uuid not null references auth.users (id) on delete cascade,
  achievement_id text not null,
  unlocked_on    date not null,
  primary key (user_id, achievement_id)
);
alter table public.user_achievements enable row level security;
create policy "own achievements: select" on public.user_achievements for select to authenticated using (user_id = (select auth.uid()));

-- ---- weekly patch notes (written once per completed week) --------------------------------------------
create table public.patch_notes (
  user_id    uuid        not null references auth.users (id) on delete cascade,
  week_start date        not null,
  json       jsonb       not null,
  created_at timestamptz not null default now(),
  opened_at  timestamptz,
  primary key (user_id, week_start)
);
alter table public.patch_notes enable row level security;
create policy "own patch notes: select" on public.patch_notes for select to authenticated using (user_id = (select auth.uid()));
create policy "own patch notes: open" on public.patch_notes for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- A person may only stamp `opened_at`, once. The note itself is the server's.
create function public.guard_patch_note() returns trigger language plpgsql as $$
begin
  if auth.uid() is null then return new; end if;
  if new.user_id is distinct from old.user_id or new.week_start is distinct from old.week_start
     or new.json is distinct from old.json or new.created_at is distinct from old.created_at then
    raise exception 'patch_note_locked: a patch note cannot be edited' using errcode = '42501';
  end if;
  if old.opened_at is not null then
    new.opened_at := old.opened_at;
  end if;
  return new;
end $$;
create trigger patch_notes_guard before update on public.patch_notes for each row execute function public.guard_patch_note();

-- ---- profile: the displayed title; the main class must be one the person has earned --------------------
alter table public.profiles add column displayed_title text;

create or replace function public.guard_profile() returns trigger language plpgsql as $$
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
  if new.main_class_id is not null and new.main_class_id is distinct from old.main_class_id and not exists (
    select 1 from public.user_classes c where c.user_id = new.id and c.class_id = new.main_class_id and c.rank > 0
  ) then
    raise exception 'profile_main_class: that class has not been earned' using errcode = '23514';
  end if;
  if new.displayed_title is not null and new.displayed_title is distinct from old.displayed_title and not exists (
    select 1 from public.user_cosmetics c where c.user_id = new.id and c.id = new.displayed_title and c.kind = 'title'
  ) then
    raise exception 'profile_title: that title is not unlocked' using errcode = '23514';
  end if;
  return new;
end $$;

-- ---- the recompute writes classes in one step --------------------------------------------------------
create function public.apply_classes(p_user uuid, p_states jsonb) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from public.user_classes where user_id = p_user;
  insert into public.user_classes (user_id, class_id, family, kind, rank, dormant, dormant_since, held_since, rank_since, history)
  select p_user, x.class_id, x.family, x.kind, x.rank, x.dormant, x.dormant_since, x.held_since, x.rank_since, coalesce(x.history, '[]'::jsonb)
    from jsonb_to_recordset(p_states)
         as x(class_id text, family text, kind text, rank smallint, dormant boolean, dormant_since date, held_since date, rank_since date, history jsonb);
  -- a class that is no longer earned cannot stay the main one
  update public.profiles set main_class_id = null
   where id = p_user and main_class_id is not null
     and not exists (select 1 from public.user_classes c where c.user_id = p_user and c.class_id = main_class_id and c.rank > 0);
end $$;
revoke all on function public.apply_classes(uuid, jsonb) from public, anon, authenticated;
grant execute on function public.apply_classes(uuid, jsonb) to service_role;
