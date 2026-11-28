-- M9: privacy center. Export, per-source deletion and account deletion all work from one list of the
-- tables that hold a person's data, read from the catalog instead of written by hand, so a table added in a
-- later milestone cannot be forgotten by the export or survive a deletion.

-- Every public table that holds a person's rows: those with a `user_id` column, plus `profiles` (keyed by id).
create function public.user_data_tables() returns table (table_name text, key_column text)
language sql stable security definer set search_path = public as $$
  select c.table_name::text, c.column_name::text
    from information_schema.columns c
    join information_schema.tables t on t.table_schema = c.table_schema and t.table_name = c.table_name and t.table_type = 'BASE TABLE'
   where c.table_schema = 'public' and c.column_name = 'user_id'
  union all
  select 'profiles', 'id'
  order by 1;
$$;
revoke all on function public.user_data_tables() from public, anon, authenticated;
grant execute on function public.user_data_tables() to service_role;

-- Secrets in the Vault that belong to a person's sources (OAuth tokens) are not covered by the cascade.
create function public.delete_user_secrets(p_user uuid) returns integer
language plpgsql security definer set search_path = public as $$
declare n integer := 0;
begin
  if to_regclass('vault.secrets') is not null then
    execute 'delete from vault.secrets where id in (select token_ref from public.sources where user_id = $1 and token_ref is not null)' using p_user;
    get diagnostics n = row_count;
  end if;
  return n;
end $$;
revoke all on function public.delete_user_secrets(uuid) from public, anon, authenticated;
grant execute on function public.delete_user_secrets(uuid) to service_role;

-- Deletes one source and everything that came only from it. Events cascade from the source; the rows that
-- keep a loose reference to them (a Trial's signal, results and focus sessions of the `app` source) are removed too.
create function public.delete_source_data(p_user uuid, p_kind text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  sid uuid;
  events_n integer;
  extra integer := 0;
  n integer;
begin
  select id into sid from public.sources where user_id = p_user and kind = p_kind;
  if sid is null then return jsonb_build_object('deleted', false); end if;
  select count(*) into events_n from public.events where source_id = sid;
  if p_kind = 'app' then
    delete from public.capability_signals where user_id = p_user and source_event_id in (select id from public.events where source_id = sid);
    get diagnostics n = row_count; extra := extra + n;
    delete from public.trial_results where user_id = p_user;
    get diagnostics n = row_count; extra := extra + n;
    delete from public.focus_sessions where user_id = p_user;
    get diagnostics n = row_count; extra := extra + n;
  end if;
  if to_regclass('vault.secrets') is not null then
    execute 'delete from vault.secrets where id in (select token_ref from public.sources where id = $1 and token_ref is not null)' using sid;
  end if;
  delete from public.sources where id = sid; -- events and event links cascade
  return jsonb_build_object('deleted', true, 'events', events_n, 'related', extra);
end $$;
revoke all on function public.delete_source_data(uuid, text) from public, anon, authenticated;
grant execute on function public.delete_source_data(uuid, text) to service_role;

-- ---- Inn: a person may end a stay early (shorten it). It cannot be stretched past the rules' limits. ------------
create policy "own inn: update" on public.inn_stays for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create or replace function public.check_inn_stay() returns trigger language plpgsql as $$
declare
  cfg jsonb;
  min_stay int;
  per_year int;
  used int;
begin
  -- Ending a stay early only makes it shorter: it can never break a limit, and the minimum length is
  -- about starting one, not about leaving.
  if tg_op = 'UPDATE' and new.start_date >= old.start_date and new.end_date <= old.end_date then
    return new;
  end if;
  select json -> 'inn' into cfg from public.rules where active_from <= now() order by version desc limit 1;
  if cfg is null then raise exception 'no active rules' using errcode = '55000'; end if;
  min_stay := (cfg ->> 'min_stay_days')::int;
  per_year := (cfg ->> 'days_per_rolling_year')::int;

  if new.end_date - new.start_date + 1 < min_stay then
    raise exception 'inn_min_stay: a stay must last at least % days', min_stay using errcode = '23514';
  end if;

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
