// Shared by the `recompute` and `ingest` Edge Functions: rebuild one user's projection.
import { wearableSignals } from './engine/capability.ts';
import { derive } from './derive.ts';
import { automate } from './engine/automation.ts';
import type { HabitDef, QuestRow, TodoRow } from './engine/automation.ts';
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
  const today = localDay(now.toISOString(), u.tz);
  const since14 = new Date(now.getTime() - 14 * 86_400_000).toISOString().slice(0, 10);
  const [signals, inn, grants, { data: state }, habits, checks, todos, quests, { data: profile }, { data: lastAttrs }, { data: skillRows }] = await Promise.all([
    readAll<Record<string, unknown>>((a, b) => db.from('capability_signals').select('id, attr, kind, value, percentile, measured_at').eq('user_id', u.id).order('id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('inn_stays').select('id, start_date, end_date').eq('user_id', u.id).order('id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('rested_grants').select('id, at, xp, quest_id').eq('user_id', u.id).order('id').range(a, b)),
    db.from('projection_state').select('prologue_completed_at, training_finished_at, training_dismissed_at').eq('user_id', u.id).maybeSingle(),
    readAll<Record<string, unknown>>((a, b) => db.from('habits').select('id, name, verified, rule, weekdays, created_on, archived_at').eq('user_id', u.id).order('id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('habit_checks').select('habit_id, date, passed').eq('user_id', u.id).eq('source', 'auto').order('date').order('habit_id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('todos').select('id, kind, size, category, skill_id, link_rule, created_at, done_at, closed_by_event_id').eq('user_id', u.id).order('id').range(a, b)),
    readAll<Record<string, unknown>>((a, b) => db.from('quests').select('*').eq('user_id', u.id).gte('period_end', since14).order('id').range(a, b)),
    db.from('profiles').select('focus_goals, sex_for_norms').eq('id', u.id).maybeSingle(),
    db.from('attribute_snapshots').select('attr, shown, date').eq('user_id', u.id).order('date', { ascending: false }).limit(6),
    db.from('skills').select('id, name'),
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

  const attrShown: Record<string, number> = {};
  const seen = new Set<string>();
  for (const r of (lastAttrs ?? []) as { attr: string; shown: number }[]) {
    if (!seen.has(r.attr)) {
      seen.add(r.attr);
      attrShown[r.attr] = r.shown;
    }
  }
  const auto = automate(
    {
      tz: u.tz,
      today,
      events: engineEvents,
      habits: habits.map((h) => ({ id: h.id as string, name: h.name as string, verified: h.verified as boolean, rule: h.rule as HabitDef['rule'], weekdays: h.weekdays as number[], created_on: h.created_on as string, archived: h.archived_at != null })),
      storedChecks: checks as unknown as { habit_id: string; date: string; passed: boolean }[],
      todos: todos as unknown as TodoRow[],
      quests: quests as unknown as QuestRow[],
      attrShown,
      focusGoals: ((profile?.focus_goals as string[] | null) ?? []),
      trainingDone: Boolean(state?.training_finished_at || state?.training_dismissed_at),
      skillNames: Object.fromEntries((skillRows ?? []).map((s: { id: string; name: string }) => [s.id, s.name])),
    },
    rules,
  );

  // Done tasks feed the engine: ticked plain tasks, plus linked tasks this pass just closed.
  const closure = new Map(auto.closures.map((c) => [c.todo_id, c]));
  const tasks = (todos as unknown as TodoRow[])
    .map((t) => ({ t, c: closure.get(t.id) }))
    .filter(({ t, c }) => t.done_at !== null || c !== undefined)
    .map(({ t, c }) => ({ id: t.id, completed_at: (c?.done_at ?? t.done_at)!, kind: t.kind, size: t.size, skill_id: c?.skill_id ?? t.skill_id }));
  // Grants already stored count once; new ones (first completion of a quest) are added.
  const storedQuestGrants = new Set((grants as { quest_id: string | null }[]).map((g) => g.quest_id).filter(Boolean));
  const restedGrants = [
    ...(grants as { at: string; xp: number }[]).map((g) => ({ at: g.at, xp: g.xp })),
    ...auto.restedGrants.filter((g) => !storedQuestGrants.has(g.quest_id)).map((g) => ({ at: g.at, xp: g.xp })),
  ];

  const input: EngineInput = {
    tz: u.tz,
    today,
    birthYear: u.birth_year,
    events: engineEvents,
    // Trial results are stored; a wearable's VO2max is derived from verified events each pass.
    signals: [...(signals as unknown as EngineInput['signals']), ...wearableSignals(engineEvents, { birth_year: u.birth_year, sex_for_norms: (profile?.sex_for_norms as 'male' | 'female' | null) ?? null }, now, rules)],
    tasks,
    innStays: inn as unknown as EngineInput['innStays'],
    prologueCompletedAt: (state?.prologue_completed_at as string | null) ?? null,
    restedGrants,
    habitChecks: auto.verifiedChecks.map((c) => ({ date: c.date, passed: c.passed })),
    credentials: [], // TODO(v1.5): credential vault
    hasWearable,
  };

  const p = project(input, rules);
  const { error } = await db.rpc('apply_projection', {
    p_user: u.id,
    p_payload: {
      rules_version: rules.version,
      ledger: p.ledger,
      skills: p.skills,
      character: p.character,
      snapshots: p.snapshots,
      automation: { habit_checks: auto.habitChecks, new_quests: auto.newQuests, quest_updates: auto.questUpdates, closures: auto.closures, rested: auto.restedGrants, cosmetics: auto.cosmetics },
    },
  });
  if (error) throw new Error('write_failed');

  // Classes, achievements and patch notes read the finished projection. A failure here must not undo it:
  // the daily run tries again, and only an error code is logged (never a payload).
  try {
    await derive(db, rules, p, {
      userId: u.id,
      tz: u.tz,
      today,
      events: engineEvents,
      signals: input.signals,
      innStays: inn as unknown as { start_date: string; end_date: string }[],
      habits: habits.map((h) => ({ verified: h.verified as boolean })),
      prologueCompleted: Boolean(state?.prologue_completed_at),
      trainingFinished: Boolean(state?.training_finished_at),
      skillNames: Object.fromEntries((skillRows ?? []).map((s: { id: string; name: string }) => [s.id, s.name])),
    });
  } catch {
    console.error('derive_failed');
  }

  if (markDaily) {
    const shifted = new Date(now.getTime() - dailyOffsetMinutes(rules) * 60_000);
    await db.from('projection_state').upsert({ user_id: u.id, last_daily_recompute_on: localDay(shifted.toISOString(), u.tz) });
  }
}
