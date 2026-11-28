-- A receipt for account deletions, so a deletion can be shown to have happened (a support dispute, a regulator's
-- question) WITHOUT keeping anything about the person: a one-way hash of the account id and a timestamp. No
-- name, email or data. Written by the `delete-account` function only; nobody else can read or write it.
create table public.account_deletions (
  id         uuid        primary key default gen_random_uuid(),
  deleted_at timestamptz not null default now(),
  id_hash    text        not null
);
alter table public.account_deletions enable row level security;
-- no policies: not readable or writable by any signed-in user; the service role bypasses RLS
revoke all on public.account_deletions from anon, authenticated;
