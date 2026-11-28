-- M6: Trials and focus sessions are readable only by their owner and writable by no client; app-measured events need the `app` source kind.
begin;
select plan(9);

insert into auth.users (id, instance_id, aud, role, email)
values ('aaaaaaaa-0000-0000-0000-00000000000a', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'ta@example.com'),
       ('bbbbbbbb-0000-0000-0000-00000000000b', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'tb@example.com');

insert into public.trial_results (user_id, client_id, trial, value, duration_s, percentile)
values ('aaaaaaaa-0000-0000-0000-00000000000a', gen_random_uuid(), 'pushups', 30, 60, 50);
insert into public.focus_sessions (user_id, client_id, tag, skill_id, planned_min, actual_min, started_at, ended_at, verified)
values ('aaaaaaaa-0000-0000-0000-00000000000a', gen_random_uuid(), 'study', 'study', 25, 25, now() - interval '1 hour', now() - interval '35 minutes', true);

select lives_ok($$insert into public.sources (user_id, kind) values ('aaaaaaaa-0000-0000-0000-00000000000a', 'app')$$, 'the app source kind exists');
select throws_ok($$insert into public.sources (user_id, kind) values ('bbbbbbbb-0000-0000-0000-00000000000b', 'fitbit')$$, '23514', null, 'and unknown kinds are still refused');
select throws_ok($$insert into public.trial_results (user_id, client_id, trial, value, duration_s, percentile)
  values ('aaaaaaaa-0000-0000-0000-00000000000a', gen_random_uuid(), 'sprint', 30, 60, 50)$$, '23514', null, 'an unknown Trial is refused');

set local role authenticated;
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-0000-0000-00000000000a","role":"authenticated"}';
select is((select count(*)::int from public.trial_results), 1, 'A sees their own Trial result');
select is((select count(*)::int from public.focus_sessions), 1, 'and their own focus session');
select throws_ok($$insert into public.trial_results (user_id, client_id, trial, value, duration_s, percentile)
  values ('aaaaaaaa-0000-0000-0000-00000000000a', gen_random_uuid(), 'pushups', 99, 60, 99)$$, '42501', null, 'a user cannot insert a Trial result');
select throws_ok($$insert into public.focus_sessions (user_id, client_id, tag, skill_id, planned_min, actual_min, started_at, ended_at, verified)
  values ('aaaaaaaa-0000-0000-0000-00000000000a', gen_random_uuid(), 'study', 'study', 600, 600, now() - interval '11 hours', now() - interval '1 hour', true)$$, '42501', null, 'nor a focus session');

set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-0000-0000-00000000000b","role":"authenticated"}';
select is((select count(*)::int from public.trial_results), 0, 'B sees none of A''s Trials');
select is((select count(*)::int from public.focus_sessions), 0, 'nor A''s focus sessions');

select * from finish();
rollback;
