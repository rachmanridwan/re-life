-- M9: the privacy tools cover every table, and deleting an account leaves nothing behind.
begin;
select plan(13);

select is(has_function_privilege('authenticated', 'public.user_data_tables()', 'execute'), false, 'signed-in users cannot list the tables themselves');
select is(has_function_privilege('authenticated', 'public.delete_source_data(uuid, text)', 'execute'), false, 'nor delete through the helper (the function checks who is asking)');
select is(has_function_privilege('service_role', 'public.delete_user_secrets(uuid)', 'execute'), true, 'the service role can');

select ok((select count(*) from public.user_data_tables()) >= 20, 'the catalog lists the user tables (events, ledger, habits, trials, classes, patch notes, ...)');
select ok(exists (select 1 from public.user_data_tables() where table_name = 'profiles' and key_column = 'id'), 'profiles is keyed by id');
select ok(exists (select 1 from public.user_data_tables() where table_name = 'trial_results') and exists (select 1 from public.user_data_tables() where table_name = 'patch_notes'), 'tables added in later milestones are included without anyone listing them');

-- every table that holds a person's rows is removed with the account (on delete cascade from auth.users or, for
-- profiles, from its own id)
select is(
  (select count(*)::int from public.user_data_tables() u
    where not exists (
      select 1 from pg_constraint k
       where k.conrelid = ('public.' || quote_ident(u.table_name))::regclass
         and k.contype = 'f' and k.confrelid = 'auth.users'::regclass and k.confdeltype = 'c')),
  0, 'every user table cascades from auth.users, so deleting the account deletes the data');

-- every table is either a person's (and so exported and deleted) or deliberately global
select is(
  (select count(*)::int from information_schema.tables t
    where t.table_schema = 'public' and t.table_type = 'BASE TABLE'
      and t.table_name not in (select table_name from public.user_data_tables())
      and t.table_name not in ('rules', 'catalogs', 'skills', 'account_deletions')),
  0, 'no public table escapes the export: each holds a person''s rows or is on the global list (rules, catalogs, skills, and the deletion receipts)');
select is((select count(*)::int from public.user_data_tables() where pk_columns is null or cardinality(pk_columns) = 0), 0, 'every user table has a primary key, so the export pages in a stable order');
select ok(exists (select 1 from public.user_data_tables() where table_name = 'event_links'), 'event_links, which hangs off events, is in the list');
select is((select pk_columns from public.user_data_tables() where table_name = 'training_progress'), array['user_id', 'chapter']::text[], 'composite keys come back in key order');

select is(has_table_privilege('authenticated', 'public.account_deletions', 'select'), false, 'a signed-in user cannot read the deletion receipts');
select is(has_table_privilege('authenticated', 'public.account_deletions', 'insert'), false, 'nor write one');

select * from finish();
rollback;
