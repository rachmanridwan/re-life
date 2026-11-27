-- M3: "Upgrade with proof" (GAME_DESIGN §3): a self-reported (tier C) event can become tier B by
-- attaching evidence. Only the `attach-proof` Edge Function does it (service role), after checking
-- the event is the caller's, is tier C, and is neither held nor merged. Links only for now; photo or
-- file proof needs Storage and a new kind of stored personal data, which waits for the owner.

alter table public.events add column proof_ref text;
comment on column public.events.proof_ref is 'Link attached as proof (tier B). Set only by the attach-proof function.';

create table public.review_queue (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  item_type  text not null check (item_type in ('event_proof', 'credential')),
  item_id    uuid not null,
  status     text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reviewer   text,
  notes      text,
  created_at timestamptz not null default now(),
  unique (item_type, item_id)
);
create index review_queue_status_idx on public.review_queue (status, created_at);
alter table public.review_queue enable row level security;
create policy "own review items: select" on public.review_queue for select to authenticated using (user_id = (select auth.uid()));
-- No client writes: items are created by the attach-proof function and decided by reviewers (service role).
