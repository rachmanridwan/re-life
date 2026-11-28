-- M8: Treasury raw data never leaves the device (AGENTS rule 5). No table, view or function on the server
-- may carry it, now or by accident in a later migration.
begin;
select plan(4);

select is(
  (select count(*)::int from information_schema.tables where table_schema = 'public' and (table_name ilike '%treasur%' or table_name ilike '%expense%' or table_name ilike '%budget%')),
  0, 'no Treasury table exists in the public schema');
select is(
  (select count(*)::int from information_schema.columns where table_schema = 'public' and (column_name ilike '%treasur%' or column_name ilike '%expense%' or column_name ilike '%rupiah%')),
  0, 'no column anywhere is shaped like a Treasury field');
select is(
  (select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname ilike '%treasur%'),
  0, 'no function handles Treasury data');
select is(
  (select count(*)::int from public.catalogs where name ilike '%treasur%'),
  0, 'and no catalog');

select * from finish();
rollback;
