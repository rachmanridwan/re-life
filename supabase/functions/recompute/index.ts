// POST /functions/v1/recompute — rebuild users' projections from their events with the active rules.
//
// Service-role only (called by pg_cron through pg_net, and by operators after a rules change).
//   { "mode": "user",  "user_id": "<uuid>" }   one user
//   { "mode": "all" }                           everyone (after a new rules version)
//   { "mode": "daily" }                         users whose local 04:00 has passed since their last daily run
// Each user is replaced atomically through public.apply_projection (one transaction), so a failure
// never leaves a half-written projection. Privacy: no health values are logged.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { localDay } from '../_shared/engine/holds.ts';
import { project } from '../_shared/engine/project.ts';
import type { EngineEvent, EngineInput } from '../_shared/engine/project.ts';
import { validateRules } from '../_shared/engine/rules.ts';
import type { Rules } from '../_shared/engine/rules.ts';

const PAGE = 1000;
const DAILY_HOUR = 4; // GAME_DESIGN §6 / rules.attributes.recompute_local_time = "04:00"

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

// deno-lint-ignore no-explicit-any
type Db = any;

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
  let targets: { id: string; tz: string; birth_year: number | null; last_daily: string | null }[];
  const [{ data: profiles, error }, { data: states }] = await Promise.all([
    db.from('profiles').select('id, tz, birth_year'),
    db.from('projection_state').select('user_id, last_daily_recompute_on'),
  ]);
  if (error) return json({ error: 'read_failed' }, 500);
  const lastDaily = new Map<string, string | null>((states ?? []).map((s: { user_id: string; last_daily_recompute_on: string | null }) => [s.user_id, s.last_daily_recompute_on]));
  const all = (profiles ?? []).map((p: { id: string; tz: string; birth_year: number | null }) => ({ id: p.id, tz: p.tz, birth_year: p.birth_year, last_daily: lastDaily.get(p.id) ?? null }));

  if (body.mode === 'user' && body.user_id) targets = all.filter((p: { id: string }) => p.id === body.user_id);
  else if (body.mode === 'all') targets = all;
  else if (body.mode === 'daily') {
    // "Today's period" starts at 04:00 local: shifting back 4 h gives the date whose run is due.
    targets = all.filter((p: { tz: string; last_daily: string | null }) => p.last_daily === null || p.last_daily < localDay(new Date(now.getTime() - DAILY_HOUR * 3_600_000).toISOString(), p.tz));
  } else return json({ error: 'bad_mode' }, 400);

  let done = 0;
  let failed = 0;
  for (const t of targets) {
    try {
      await recomputeUser(db, rules, t, now, body.mode === 'daily');
      done++;
    } catch {
      failed++; // never log payloads; the user is retried by the next daily run
    }
  }
  return json({ rules_version: rules.version, users: done, failed });
});

async function loadRules(db: Db): Promise<Rules | null> {
  const [{ data: r }, { data: skills }] = await Promise.all([
    db.from('rules').select('json').lte('active_from', new Date().toISOString()).order('version', { ascending: false }).limit(1),
    db.from('skills').select('id'),
  ]);
  if (!r?.length) return null;
  const rules = r[0].json as Rules;
  try {
    validateRules(rules, (skills ?? []).map((s: { id: string }) => s.id)); // a bad rules version never reaches users
  } catch {
    return null;
  }
  return rules;
}

async function all<T>(query: (from: number, to: number) => Promise<{ data: T[] | null; error: unknown }>): Promise<T[]> {
  const out: T[] = [];
  for (let from = 0; ; from += PAGE) {
    const { data, error } = await query(from, from + PAGE - 1);
    if (error) throw new Error('read_failed');
    out.push(...(data ?? []));
    if (!data || data.length < PAGE) return out;
  }
}

async function recomputeUser(db: Db, rules: Rules, u: { id: string; tz: string; birth_year: number | null }, now: Date, daily: boolean) {
  const events = await all<Record<string, unknown>>((a, b) =>
    db
      .from('events')
      .select('id, kind, activity, start_at, end_at, quantity, tier, hold_reason, event_links!event_links_event_id_fkey(merged_into_event_id)')
      .eq('user_id', u.id)
      .order('start_at')
      .order('id')
      .range(a, b),
  );
  const [{ data: signals }, { data: inn }, { data: grants }, { data: state }] = await Promise.all([
    db.from('capability_signals').select('id, attr, kind, value, percentile, measured_at').eq('user_id', u.id),
    db.from('inn_stays').select('start_date, end_date').eq('user_id', u.id),
    db.from('rested_grants').select('at, xp').eq('user_id', u.id),
    db.from('projection_state').select('prologue_completed_at').eq('user_id', u.id).maybeSingle(),
  ]);

  const engineEvents: EngineEvent[] = events.map((e) => ({
    id: e.id as string,
    kind: e.kind as string,
    activity: e.activity as string | null,
    start_at: e.start_at as string,
    end_at: e.end_at as string,
    quantity: e.quantity as EngineEvent['quantity'],
    tier: e.tier as EngineEvent['tier'],
    hold_reason: e.hold_reason as string | null,
    merged: e.event_links != null,
  }));

  const today = localDay(now.toISOString(), u.tz);
  const since = now.getTime() - rules.attributes.window_days * 86_400_000;
  // A watch is evidenced by resting-HR / HRV samples from a verified source (caps VIT without one).
  const hasWearable = engineEvents.some(
    (e) => e.kind === 'metric' && e.tier === 'S' && Date.parse(e.end_at) >= since && ['RESTING_HEART_RATE', 'HEART_RATE_VARIABILITY_SDNN'].includes(String(e.quantity.metric)),
  );

  const input: EngineInput = {
    tz: u.tz,
    today,
    birthYear: u.birth_year,
    events: engineEvents,
    signals: signals ?? [],
    tasks: [], // TODO(M4): to-dos table
    innStays: inn ?? [],
    prologueCompletedAt: state?.prologue_completed_at ?? null,
    restedGrants: grants ?? [],
    habitChecks: [], // TODO(M4): habit checks
    credentials: [], // TODO(v1.5): credential vault
    hasWearable,
  };

  const p = project(input, rules);
  const { error } = await db.rpc('apply_projection', {
    p_user: u.id,
    p_payload: { rules_version: rules.version, ledger: p.ledger, skills: p.skills, character: p.character, snapshots: p.snapshots },
  });
  if (error) throw new Error('write_failed');
  if (daily) {
    await db.from('projection_state').upsert({ user_id: u.id, last_daily_recompute_on: localDay(new Date(now.getTime() - DAILY_HOUR * 3_600_000).toISOString(), u.tz) });
  }
}
