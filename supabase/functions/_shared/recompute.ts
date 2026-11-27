// Shared by the `recompute` and `ingest` Edge Functions: rebuild one user's projection.
import { localDay } from './engine/holds.ts';
import { project } from './engine/project.ts';
import type { EngineEvent, EngineInput } from './engine/project.ts';
import { validateRules } from './engine/rules.ts';
import type { Rules } from './engine/rules.ts';

const PAGE = 1000;

// deno-lint-ignore no-explicit-any
export type Db = any;

export interface UserRef {
  id: string;
  tz: string;
  birth_year: number | null;
}

/** The rules version in force now, validated against the skill catalog. Null if missing or invalid:
 *  a broken rules version must never reach users. */
export async function loadRules(db: Db): Promise<Rules | null> {
  const [{ data: r }, { data: skills }] = await Promise.all([
    db.from('rules').select('json').lte('active_from', new Date().toISOString()).order('version', { ascending: false }).limit(1),
    db.from('skills').select('id'),
  ]);
  if (!r?.length) return null;
  const rules = r[0].json as Rules;
  try {
    validateRules(rules, (skills ?? []).map((s: { id: string }) => s.id));
  } catch {
    return null;
  }
  return rules;
}

/** Minutes after local midnight at which a user's "day" is recomputed (rules.attributes.recompute_local_time, e.g. "04:00"). */
export function dailyOffsetMinutes(rules: Rules): number {
  const [h, m] = rules.attributes.recompute_local_time.split(':').map(Number);
  return h * 60 + (m || 0);
}

async function readAll<T>(query: (from: number, to: number) => Promise<{ data: T[] | null; error: unknown }>): Promise<T[]> {
  const out: T[] = [];
  for (let from = 0; ; from += PAGE) {
    const { data, error } = await query(from, from + PAGE - 1);
    if (error) throw new Error('read_failed');
    out.push(...(data ?? []));
    if (!data || data.length < PAGE) return out;
  }
}

export async function recomputeUser(db: Db, rules: Rules, u: UserRef, now: Date, markDaily: boolean): Promise<void> {
  const events = await readAll<Record<string, unknown>>((a, b) =>
    db
      .from('events')
      .select('id, kind, activity, start_at, end_at, quantity, tier, hold_reason, event_links!event_links_event_id_fkey(merged_into_event_id)')
      .eq('user_id', u.id)
      .order('start_at')
      .order('id')
      .range(a, b),
  );
  const [signals, inn, grants, { data: state }] = await Promise.all([
    readAll<Record<string, unknown>>((a, b) => db.from('capability_signals').select('id, attr, kind, value, percentile, measured_at').eq('user_id', u.id).order('id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('inn_stays').select('id, start_date, end_date').eq('user_id', u.id).order('id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('rested_grants').select('id, at, xp').eq('user_id', u.id).order('id').range(a, b)),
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

  const since = now.getTime() - rules.attributes.window_days * 86_400_000;
  // A watch is evidenced by resting-HR / HRV samples from a verified source (caps VIT without one).
  const hasWearable = engineEvents.some(
    (e) => e.kind === 'metric' && e.tier === 'S' && Date.parse(e.end_at) >= since && ['RESTING_HEART_RATE', 'HEART_RATE_VARIABILITY_SDNN'].includes(String(e.quantity.metric)),
  );

  const input: EngineInput = {
    tz: u.tz,
    today: localDay(now.toISOString(), u.tz),
    birthYear: u.birth_year,
    events: engineEvents,
    signals: signals as unknown as EngineInput['signals'],
    tasks: [], // TODO(M4): to-dos table
    innStays: inn as unknown as EngineInput['innStays'],
    prologueCompletedAt: (state?.prologue_completed_at as string | null) ?? null,
    restedGrants: grants as unknown as EngineInput['restedGrants'],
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

  if (markDaily) {
    const shifted = new Date(now.getTime() - dailyOffsetMinutes(rules) * 60_000);
    await db.from('projection_state').upsert({ user_id: u.id, last_daily_recompute_on: localDay(shifted.toISOString(), u.tz) });
  }
}
