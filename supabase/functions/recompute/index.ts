// POST /functions/v1/recompute — rebuild users' projections from their events with the active rules.
//
// Service-role only: the caller's key must equal this function's SUPABASE_SERVICE_ROLE_KEY
// (pg_cron reaches it through pg_net with the key stored in Vault; any other key gets a 403).
//   { "mode": "user",  "user_id": "<uuid>" }   one user
//   { "mode": "all" }                           users not yet on the active rules version (after a rules change)
//   { "mode": "daily" }                         users whose local 04:00 has passed since their last daily run
// `all` and `daily` work in bounded batches against a time budget and report `remaining`; call again
// until it is false. Each user is replaced atomically (public.apply_projection), and a user that
// fails is skipped for this call and retried by the next one. No health values are logged.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { dailyOffsetMinutes, loadRules, recomputeUser } from '../_shared/recompute.ts';
import type { Db, UserRef } from '../_shared/recompute.ts';

const BATCH = 25; // users fetched per query (operational limit, not a game number)
const BUDGET_MS = 30_000; // wall-clock budget per invocation

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  if (req.headers.get('authorization') !== `Bearer ${serviceKey}`) return json({ error: 'forbidden' }, 403);

  const db: Db = createClient(Deno.env.get('SUPABASE_URL')!, serviceKey, { auth: { persistSession: false } });
  let body: { mode?: string; user_id?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }

  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);
  const now = new Date();

  if (body.mode === 'user' && body.user_id) {
    const { data: p } = await db.from('profiles').select('id, tz, birth_year').eq('id', body.user_id).maybeSingle();
    if (!p) return json({ error: 'unknown_user' }, 404);
    try {
      await recomputeUser(db, rules, p, now, false);
      return json({ rules_version: rules.version, users: 1, failed: 0, remaining: false });
    } catch {
      return json({ rules_version: rules.version, users: 0, failed: 1, remaining: false });
    }
  }

  if (body.mode !== 'all' && body.mode !== 'daily') return json({ error: 'bad_mode' }, 400);
  const daily = body.mode === 'daily';
  const offset = dailyOffsetMinutes(rules);
  const started = Date.now();
  const skip: string[] = []; // users that failed in this call
  let done = 0;
  let remaining = true;

  while (Date.now() - started < BUDGET_MS) {
    const { data: batch, error } = daily
      ? await db.rpc('users_due_daily', { p_offset_minutes: offset, p_exclude: skip, p_limit: BATCH })
      : await db.rpc('users_needing_rules', { p_version: rules.version, p_exclude: skip, p_limit: BATCH });
    if (error) return json({ error: 'read_failed' }, 500);
    if (!batch?.length) {
      remaining = false;
      break;
    }
    for (const u of batch as UserRef[]) {
      if (Date.now() - started >= BUDGET_MS) break;
      try {
        await recomputeUser(db, rules, u, now, daily);
        done++;
      } catch {
        skip.push(u.id);
      }
    }
  }
  return json({ rules_version: rules.version, users: done, failed: skip.length, remaining });
});
