-- M2: derived data is readable only by its owner and writable by no client.
begin;
select plan(8);

insert into auth.users (id, instance_id, aud, role, email)
values ('aaaaaaaa-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'pa@example.com'),
       ('bbbbbbbb-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'pb@example.com');

select public.apply_projection('aaaaaaaa-0000-0000-0000-00000000000a', jsonb_build_object(
  'rules_version', 1,
  'ledger', jsonb_build_array(jsonb_build_object('skill_id', 'running', 'day', '2026-11-01', 'raw_xp', 10, 'eff_xp', 10, 'awarded_xp', 10, 'ghost_xp', 0, 'tier', 'S', 'counts_to_attr', true)),
  'skills', jsonb_build_array(jsonb_build_object('skill_id', 'running', 'total_xp', 10, 'verified_xp', 10, 'ghost_xp', 0, 'level', 4, 'level_floor_xp', 5, 'next_level_xp', 22)),
  'character', jsonb_build_object('total_xp', 10, 'task_xp_today', 0, 'level', 3, 'rested_pool', 0, 'level_floor_xp', 5, 'next_level_xp', 20),
  'snapshots', jsonb_build_array(jsonb_build_object('date', '2026-11-01', 'attr', 'AGI', 'raw', 5, 'shown', 5, 'peak', 5, 'reason', '{}'::jsonb))));
select public.apply_projection('bbbbbbbb-0000-0000-0000-00000000000b', jsonb_build_object(
  'rules_version', 1, 'ledger', '[]'::jsonb, 'skills', '[]'::jsonb,
  'character', jsonb_build_object('total_xp', 0, 'task_xp_today', 0, 'level', 1, 'rested_pool', 0, 'level_floor_xp', 0, 'next_level_xp', 2), 'snapshots', '[]'::jsonb));

select is((select count(*)::int from public.xp_ledger where user_id = 'aaaaaaaa-0000-0000-0000-00000000000a'), 1, 'apply_projection wrote the ledger');
select is((select rules_version from public.projection_state where user_id = 'aaaaaaaa-0000-0000-0000-00000000000a'), 1, 'and recorded the rules version');

-- replacing is idempotent: the old rows go, the new ones come in
select public.apply_projection('aaaaaaaa-0000-0000-0000-00000000000a', jsonb_build_object(
  'rules_version', 2, 'ledger', '[]'::jsonb, 'skills', '[]'::jsonb,
  'character', jsonb_build_object('total_xp', 0, 'task_xp_today', 0, 'level', 1, 'rested_pool', 0, 'level_floor_xp', 0, 'next_level_xp', 2), 'snapshots', '[]'::jsonb));
select is((select count(*)::int from public.xp_ledger where user_id = 'aaaaaaaa-0000-0000-0000-00000000000a'), 0, 'a recompute replaces the previous ledger');
select is((select rules_version from public.projection_state where user_id = 'aaaaaaaa-0000-0000-0000-00000000000a'), 2, 'rules version moves with it');

select is(has_function_privilege('authenticated', 'public.apply_projection(uuid, jsonb)', 'execute'), false, 'signed-in users cannot execute apply_projection');
select is(has_function_privilege('anon', 'public.apply_projection(uuid, jsonb)', 'execute'), false, 'anonymous users cannot either');
select is(has_function_privilege('service_role', 'public.apply_projection(uuid, jsonb)', 'execute'), true, 'the service role can');

set local role authenticated;
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-0000-0000-00000000000b","role":"authenticated"}';
select is((select count(*)::int from public.character where user_id in ('aaaaaaaa-0000-0000-0000-00000000000a', 'bbbbbbbb-0000-0000-0000-00000000000b')), 1, 'B sees only their own character row');

select * from finish();
rollback;
