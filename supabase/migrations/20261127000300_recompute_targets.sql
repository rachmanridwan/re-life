-- Who needs a recompute? Bounded queries so the recompute function can work through any number of
-- users in small, resumable batches (and never silently skips users past the API row cap).
-- Service role only.

-- Users whose projection was built with another rules version (after a rules change: "recompute everyone").
create function public.users_needing_rules(p_version integer, p_exclude uuid[], p_limit integer)
returns table (id uuid, tz text, birth_year integer)
language sql stable security definer set search_path = public as $$
  select p.id, p.tz, p.birth_year
    from public.profiles p
    left join public.projection_state s on s.user_id = p.id
   where s.rules_version is distinct from p_version
     and not (p.id = any (coalesce(p_exclude, '{}')))
   order by p.id
   limit p_limit
$$;

-- Users whose local "daily boundary" (04:00 by default, rules.attributes.recompute_local_time) has passed
-- since their last daily run. Shifting `now` back by the offset gives the date whose run is due.
create function public.users_due_daily(p_offset_minutes integer, p_exclude uuid[], p_limit integer)
returns table (id uuid, tz text, birth_year integer)
language sql stable security definer set search_path = public as $$
  select p.id, p.tz, p.birth_year
    from public.profiles p
    left join public.projection_state s on s.user_id = p.id
   where exists (select 1 from pg_timezone_names z where z.name = p.tz)
     and coalesce(s.last_daily_recompute_on, date '-infinity')
         < ((now() - make_interval(mins => p_offset_minutes)) at time zone p.tz)::date
     and not (p.id = any (coalesce(p_exclude, '{}')))
   order by p.id
   limit p_limit
$$;

revoke all on function public.users_needing_rules(integer, uuid[], integer) from public, anon, authenticated;
revoke all on function public.users_due_daily(integer, uuid[], integer) from public, anon, authenticated;
grant execute on function public.users_needing_rules(integer, uuid[], integer) to service_role;
grant execute on function public.users_due_daily(integer, uuid[], integer) to service_role;
