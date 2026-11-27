-- RLS baseline (TECH_SPEC §4/§8): every table in public must have row level security
-- enabled. Run with `supabase test db`.
begin;
select plan(3);

select is(
  (select count(*)::int
     from pg_class c
     join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind in ('r', 'p') and not c.relrowsecurity),
  0,
  'every public table has RLS enabled'
);

select results_eq(
  $$ select version from public.rules order by version $$,
  $$ values (1) $$,
  'rules v1 is seeded'
);

select is(
  (select json ->> 'version' from public.rules where version = 1),
  '1',
  'rules v1 json carries its own version'
);

select * from finish();
rollback;
