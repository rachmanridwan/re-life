-- M1 RLS behaviour: users only see their own rows; events are written by the service role only;
-- a user-entered sample can never be stored as a verified tier.
begin;
select plan(12);

insert into auth.users (id, instance_id, aud, role, email)
values ('aaaaaaaa-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'a@example.com'),
       ('bbbbbbbb-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'b@example.com');

insert into public.sources (id, user_id, kind) values
  ('a1a1a1a1-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'healthkit'),
  ('b1b1b1b1-0000-0000-0000-000000000002', 'bbbbbbbb-0000-0000-0000-000000000002', 'healthkit');

insert into public.events (id, user_id, source_id, external_id, kind, activity, start_at, end_at, tier) values
  ('e1e1e1e1-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 'x1', 'workout', 'running', now(), now() + interval '30 minutes', 'S'),
  ('e2e2e2e2-0000-0000-0000-000000000002', 'bbbbbbbb-0000-0000-0000-000000000002', 'b1b1b1b1-0000-0000-0000-000000000002', 'x1', 'workout', 'running', now(), now() + interval '30 minutes', 'S');

-- ---- constraint: user-entered data is never verified (runs as the table owner) ---------------
select throws_ok(
  $$ insert into public.events (user_id, source_id, external_id, kind, start_at, end_at, tier, was_user_entered)
     values ('aaaaaaaa-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 'bad', 'workout', now(), now(), 'S', true) $$,
  '23514', null, 'a user-entered event cannot be tier S'
);
select lives_ok(
  $$ insert into public.events (user_id, source_id, external_id, kind, start_at, end_at, tier, was_user_entered)
     values ('aaaaaaaa-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 'ok', 'workout', now(), now(), 'C', true) $$,
  'a user-entered event can be tier C'
);
select throws_ok(
  $$ insert into public.events (user_id, source_id, external_id, kind, start_at, end_at, tier)
     values ('aaaaaaaa-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 'x1', 'workout', now(), now(), 'S') $$,
  '23505', null, 'the same source cannot store an external id twice'
);

-- ---- as user A ---------------------------------------------------------------------------------
set local role authenticated;
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}';

select is((select count(*)::int from public.events where user_id = 'aaaaaaaa-0000-0000-0000-000000000001'), 2, 'A sees A''s events');
select is((select count(*)::int from public.events where user_id = 'bbbbbbbb-0000-0000-0000-000000000002'), 0, 'A cannot see B''s events');
select is((select count(*)::int from public.sources), 1, 'A sees only A''s sources');
select throws_ok(
  $$ insert into public.events (user_id, source_id, external_id, kind, start_at, end_at, tier)
     values ('aaaaaaaa-0000-0000-0000-000000000001', 'a1a1a1a1-0000-0000-0000-000000000001', 'forged', 'workout', now(), now(), 'S') $$,
  '42501', null, 'a client cannot insert events (only the ingest function can)'
);
select throws_ok(
  $$ insert into public.sources (user_id, kind, token_ref) values ('aaaaaaaa-0000-0000-0000-000000000001', 'github', gen_random_uuid()) $$,
  '42501', null, 'a client cannot set a vault token reference'
);
select lives_ok(
  $$ insert into public.profiles (id, display_name, tz) values ('aaaaaaaa-0000-0000-0000-000000000001', 'A', 'Asia/Jakarta') $$,
  'A can create their own profile'
);
select throws_ok(
  $$ insert into public.profiles (id, display_name) values ('bbbbbbbb-0000-0000-0000-000000000002', 'B?') $$,
  '42501', null, 'A cannot create a profile for B'
);
select lives_ok(
  $$ insert into public.consents (user_id, kind, version) values ('aaaaaaaa-0000-0000-0000-000000000001', 'healthkit', '2026-11-27') $$,
  'A can record a consent'
);

-- deleting a source removes its events (PRD §8.6)
delete from public.sources where id = 'a1a1a1a1-0000-0000-0000-000000000001';
select is((select count(*)::int from public.events), 0, 'disconnecting a source deletes its events');

select * from finish();
rollback;
