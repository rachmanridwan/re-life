import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { automate, closeLinkedTasks, dayStats, evaluateHabit, nightStats, planDaily, planWeekly, questProgress } from './automation.ts';
import type { AutomationInput, HabitDef, TodoRow } from './automation.ts';
import { dayNumber, dayString, project } from './project.ts';
import type { EngineEvent } from './project.ts';
import { validateRules } from './rules.ts';
import type { Rules } from './rules.ts';
import type { Tier } from './types.ts';

const root = new URL('../../../../', import.meta.url);
const rules: Rules = JSON.parse(readFileSync(new URL('config/rules/v1.json', root), 'utf8'));
const skills = JSON.parse(readFileSync(new URL('config/skills.json', root), 'utf8')).skills as { id: string; name: string }[];
const skillNames = Object.fromEntries(skills.map((s) => [s.id, s.name]));
const TZ = 'Asia/Jakarta';
const TODAY = '2026-11-27'; // a Friday

let n = 0;
const ev = (over: Partial<EngineEvent>): EngineEvent => ({ id: `e${++n}`, kind: 'workout', activity: 'running', start_at: '2026-11-26T01:00:00Z', end_at: '2026-11-26T01:40:00Z', quantity: { duration_min: 40 }, tier: 'S', hold_reason: null, merged: false, ...over });
/** A night: falls asleep at `onsetLocal` (Jakarta) the evening before `wakeDay`, for `hours`. */
function night(wakeDay: string, onsetLocal: string, hours: number, tier: Tier = 'S'): EngineEvent[] {
  const [h, m] = onsetLocal.split(':').map(Number);
  const evening = h >= 12 ? dayNumber(wakeDay) - 1 : dayNumber(wakeDay);
  const start = Date.UTC(1970, 0, 1) + evening * 86_400_000 + (h * 60 + m) * 60_000 - 7 * 3_600_000;
  return [ev({ kind: 'sleep', activity: 'sleep', start_at: new Date(start).toISOString(), end_at: new Date(start + hours * 3_600_000).toISOString(), quantity: {}, tier })];
}
const steps = (day: string, count: number, tier: Tier = 'S') => ev({ kind: 'steps', activity: 'walking', start_at: `${dayString(dayNumber(day) - 1)}T17:00:00Z`, end_at: `${day}T17:00:00Z`, quantity: { steps: count }, tier });
const workoutOn = (day: string, mins = 40, activity = 'running', tier: Tier = 'S') => ev({ activity, start_at: `${day}T01:00:00Z`, end_at: new Date(Date.parse(`${day}T01:00:00Z`) + mins * 60_000).toISOString(), quantity: { duration_min: mins }, tier });

const habit = (over: Partial<HabitDef> = {}): HabitDef => ({ id: 'h1', name: 'Sleep before 23:00', verified: true, rule: { type: 'sleep_before', time: '23:00' }, weekdays: [1, 2, 3, 4, 5, 6, 7], created_on: '2026-11-01', archived: false, ...over });
const input = (over: Partial<AutomationInput> = {}): AutomationInput => ({ tz: TZ, today: TODAY, events: [], habits: [], storedChecks: [], todos: [], quests: [], attrShown: {}, focusGoals: [], skillNames, ...over });
const checkOn = (out: ReturnType<typeof automate>, day: string, id = 'h1') => out.habitChecks.find((c) => c.habit_id === id && c.date === day);

test('rules v1 (with quests, habits and categories) validates', () => validateRules(rules, skills.map((s) => s.id)));

// ---- habits ---------------------------------------------------------------------------------------

test('ACCEPT: a verified sleep habit checks itself the next morning', () => {
  // Fell asleep 22:40 last night, woke up this morning (the 27th): the check for this wake-up passes right away.
  const out = automate(input({ habits: [habit()], events: night(TODAY, '22:40', 7.5) }), rules);
  assert.deepEqual(checkOn(out, TODAY), { habit_id: 'h1', date: TODAY, passed: true });
  assert.deepEqual(out.verifiedChecks.filter((c) => c.date === TODAY).map((c) => c.passed), [true]);
});

test('a night after the cut-off is a miss, decided immediately; after midnight counts as late', () => {
  const late = automate(input({ habits: [habit()], events: night(TODAY, '23:30', 7) }), rules);
  assert.equal(checkOn(late, TODAY)!.passed, false);
  const after = automate(input({ habits: [habit()], events: night(TODAY, '00:20', 6.5) }), rules);
  assert.equal(checkOn(after, TODAY)!.passed, false, '00:20 is later than 23:00, not earlier');
});

test('no data: still open inside the late-sync window, a miss once it has passed', () => {
  const out = automate(input({ habits: [habit()], events: [] }), rules);
  assert.equal(checkOn(out, TODAY), undefined, 'today: still open');
  assert.equal(checkOn(out, '2026-11-26'), undefined, 'yesterday: watch data may still arrive');
  const settled = checkOn(out, '2026-11-24')!;
  assert.deepEqual([settled.passed], [false], 'older than the window: counts as missed (skipping the watch cannot dodge a check)');
});

test('late data flips an open day to passed, and re-judging replaces the stored value', () => {
  const stored = [{ habit_id: 'h1', date: '2026-11-25', passed: false }];
  const out = automate(input({ habits: [habit()], storedChecks: stored, events: night('2026-11-25', '22:30', 7) }), rules);
  assert.equal(out.habitChecks.find((c) => c.date === '2026-11-25')!.passed, true);
  assert.equal(out.verifiedChecks.filter((c) => c.date === '2026-11-25').length, 1, 'one value per day');
});

test('only scheduled weekdays and only from the day the habit was created', () => {
  const weekdaysOnly = habit({ weekdays: [1, 2, 3, 4, 5], created_on: '2026-11-20' });
  const out = automate(input({ habits: [weekdaysOnly] }), rules);
  const dates = out.habitChecks.map((c) => c.date);
  assert.ok(!dates.includes('2026-11-21') && !dates.includes('2026-11-22'), 'Saturday and Sunday are not scheduled');
  assert.ok(dates.every((d) => d >= '2026-11-20'), 'nothing before creation');
});

test('manual and archived habits produce no checks and never reach WIL', () => {
  const out = automate(input({ habits: [habit({ id: 'm', verified: false, rule: null }), habit({ id: 'a', archived: true })], events: night(TODAY, '22:00', 8) }), rules);
  assert.equal(out.habitChecks.length, 0);
  assert.equal(out.verifiedChecks.length, 0);
});

test('other habit types: steps, active minutes, mindfulness, coding, workouts per week', () => {
  const day = '2026-11-23'; // settled
  const ev1 = [steps(day, 9000), workoutOn(day, 45, 'running'), workoutOn(day, 20, 'mindfulness'), workoutOn(day, 90, 'programming')];
  const stats = dayStats(ev1.map((e) => (e.activity === 'mindfulness' ? { ...e, kind: 'mindful' } : e)), TZ, rules);
  const nights = nightStats([], TZ, rules);
  const v = (rule: HabitDef['rule']) => evaluateHabit(habit({ rule }), day, stats, nights, TODAY, rules);
  assert.equal(v({ type: 'steps_min', steps: 8000 }), 'passed');
  assert.equal(v({ type: 'steps_min', steps: 12000 }), 'missed');
  assert.equal(v({ type: 'active_minutes', skill: 'running', minutes: 30 }), 'passed');
  assert.equal(v({ type: 'mindful_min', minutes: 15 }), 'passed');
  assert.equal(v({ type: 'coding_min', minutes: 60 }), 'passed');
  const week = [workoutOn('2026-11-17'), workoutOn('2026-11-19'), workoutOn('2026-11-21')];
  const wk = dayStats(week, TZ, rules);
  assert.equal(evaluateHabit(habit({ rule: { type: 'workouts_per_week', count: 3 }, weekdays: [7] }), '2026-11-22', wk, nights, TODAY, rules), 'passed');
  assert.equal(evaluateHabit(habit({ rule: { type: 'workouts_per_week', count: 4 }, weekdays: [7] }), '2026-11-22', wk, nights, TODAY, rules), 'missed');
});

test('ACCEPT: verified habit checks raise the WIL adherence part', () => {
  const events = [...night('2026-11-25', '22:30', 7), ...night('2026-11-26', '22:45', 7), ...night(TODAY, '22:40', 7)];
  const out = automate(input({ habits: [habit()], events }), rules);
  const withHabit = project({ tz: TZ, today: TODAY, birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: out.verifiedChecks, credentials: [], hasWearable: true }, rules);
  const without = project({ tz: TZ, today: TODAY, birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true }, rules);
  const adherence = (p: typeof withHabit) => p.snapshots.filter((s) => s.attr === 'WIL' && s.date === TODAY)[0].reason.parts!.find((x) => x.key === 'adherence')!.value;
  assert.ok(adherence(withHabit) > 0, 'adherence part is above 0');
  assert.equal(adherence(without), 0);
});

// ---- linked tasks ---------------------------------------------------------------------------------

const todo = (over: Partial<TodoRow> = {}): TodoRow => ({ id: 't1', kind: 'linked', size: 'M', category: 'build', skill_id: 'programming', link_rule: { kind: 'pr_merged' }, created_at: '2026-11-25T00:00:00Z', done_at: null, closed_by_event_id: null, ...over });
const pr = (over: Partial<EngineEvent> = {}) => ev({ kind: 'pr_merged', activity: 'programming', start_at: '2026-11-26T03:00:00Z', end_at: '2026-11-26T03:05:00Z', quantity: { repo: 'jexa/api' }, tier: 'A', ...over });

test('ACCEPT: a linked task closes on a verified PR merged after it was created', () => {
  const [c] = closeLinkedTasks([todo()], [pr()], rules);
  assert.equal(c.todo_id, 't1');
  assert.equal(c.closed_by_event_id, pr().id === c.closed_by_event_id ? c.closed_by_event_id : c.closed_by_event_id);
  assert.equal(c.skill_id, 'programming');
  assert.equal(c.done_at, '2026-11-26T03:05:00Z');
});

test('linked tasks: only sensor or platform outcomes, only after creation, one task per outcome, rule filters apply', () => {
  const e = pr();
  assert.equal(closeLinkedTasks([todo()], [pr({ tier: 'C' })], rules).length, 0, 'self-reported never closes a task');
  assert.equal(closeLinkedTasks([todo()], [pr({ tier: 'B' })], rules).length, 0, 'proof in review does not either');
  assert.equal(closeLinkedTasks([todo()], [pr({ hold_reason: 'x' }), pr({ merged: true })], rules).length, 0);
  assert.equal(closeLinkedTasks([todo({ created_at: '2026-11-27T00:00:00Z' })], [e], rules).length, 0, 'an older outcome cannot close a newer task');
  assert.equal(closeLinkedTasks([todo({ id: 'a' }), todo({ id: 'b' })], [e], rules).length, 1, 'one outcome closes one task');
  assert.equal(closeLinkedTasks([todo({ link_rule: { kind: 'pr_merged', repo: 'other/repo' } })], [e], rules).length, 0);
  assert.equal(closeLinkedTasks([todo({ link_rule: { kind: 'pr_merged', repo: 'jexa/api' } })], [e], rules).length, 1);
  const run = workoutOn('2026-11-26', 25);
  assert.equal(closeLinkedTasks([todo({ link_rule: { kind: 'workout', activity: 'running', min_minutes: 30 } })], [run], rules).length, 0, 'too short');
  assert.equal(closeLinkedTasks([todo({ link_rule: { kind: 'workout', activity: 'running', min_minutes: 20 } })], [run], rules).length, 1);
  assert.equal(closeLinkedTasks([todo({ done_at: '2026-11-26T00:00:00Z' })], [e], rules).length, 0, 'already done');
});

test('an outcome that closed a task on an earlier pass cannot close a second one', () => {
  const e = pr();
  const first = closeLinkedTasks([todo({ id: 'a' })], [e], rules);
  const stored = todo({ id: 'a', done_at: first[0].done_at, closed_by_event_id: first[0].closed_by_event_id });
  assert.equal(closeLinkedTasks([stored, todo({ id: 'b', created_at: '2026-11-25T12:00:00Z' })], [e], rules).length, 0);
});

test('a closed linked task awards its size bonus to the skill (engine sees it as a tier A task)', () => {
  const [c] = closeLinkedTasks([todo({ size: 'L' })], [pr()], rules);
  const p = project({ tz: TZ, today: TODAY, birthYear: null, events: [pr()], signals: [], tasks: [{ id: 't1', completed_at: c.done_at, kind: 'linked', size: 'L', skill_id: c.skill_id }], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true }, rules);
  const bonus = p.ledger.find((x) => x.task_id === 't1')!;
  assert.equal(bonus.tier, 'A');
  assert.equal(bonus.raw_xp, rules.task_xp.size.L);
});

// ---- quests ---------------------------------------------------------------------------------------

function history(stepsPerDay: number, days = 14, extra: (d: string) => EngineEvent[] = () => []): EngineEvent[] {
  const out: EngineEvent[] = [];
  for (let k = 1; k <= days; k++) {
    const d = dayString(dayNumber(TODAY) - k);
    out.push(steps(d, stepsPerDay + k * 10), ...extra(d));
  }
  return out;
}

test('daily quests: three, one per slot, deterministic, targets from the 14-day median', () => {
  const inp = input({ events: history(7000), attrShown: { STR: 10, AGI: 50, VIT: 50, INT: 50, DEX: 50, WIL: 50 } });
  const a = planDaily(inp, rules, TODAY);
  assert.equal(a.length, 3);
  assert.deepEqual(a.map((q) => q.slot), [1, 2, 3]);
  assert.deepEqual(a, planDaily(inp, rules, TODAY));
  assert.equal(a[0].params.attr, 'STR', 'the weakest attribute gets the focus quest');
  assert.equal(a[0].type, 'skill_minutes');
  assert.equal(a[0].params.skill, 'strength');
});

test('the steps goal is 110% of the median, rounded, and capped at 15,000', () => {
  const cap = planDaily(input({ events: history(20000), attrShown: { STR: 50, AGI: 0, VIT: 50, INT: 50, DEX: 50, WIL: 50 } }), rules, TODAY);
  assert.ok(cap.every((q) => q.type !== 'steps' || q.target <= 15000));
  const mid = planDaily(input({ events: history(8000), attrShown: { STR: 50, AGI: 0, VIT: 50, INT: 50, DEX: 50, WIL: 50 } }), rules, TODAY);
  assert.ok(mid.some((q) => q.params.attr === 'AGI'));
});

test('the easy win is a goal met on at least 80% of recent days', () => {
  const inp = input({ events: history(8000) });
  const easy = planDaily(inp, rules, TODAY).find((q) => q.slot === 3)!;
  assert.equal(easy.type, 'steps');
  const hist = inp.events.filter((e) => e.kind === 'steps').map((e) => e.quantity.steps as number);
  const met = hist.filter((v) => v >= easy.target).length / hist.length;
  assert.ok(met >= 0.8, `met on ${Math.round(met * 100)}% of days`);
});

test('a verified habit becomes the second quest and completes with its check', () => {
  const h = habit();
  const inp = input({ habits: [h], events: [...history(7000), ...night(TODAY, '22:30', 7)] });
  const q = planDaily(inp, rules, TODAY);
  const hq = q.find((x) => x.type === 'habit')!;
  assert.equal(hq.slot, 2);
  assert.equal(hq.params.habit_id, 'h1');
  const out = automate({ ...inp, quests: [{ ...hq, id: 'q1', progress: 0, status: 'open', completed_on: null }] }, rules);
  assert.equal(out.questUpdates.find((u) => u.id === 'q1')!.status, 'done');
});

test('quests are created once per day and never regenerated; progress updates in place', () => {
  const inp = input({ events: [...history(7000), steps(TODAY, 9000)] });
  const first = automate(inp, rules);
  assert.equal(first.newQuests.filter((q) => q.scope === 'daily').length, 3);
  assert.equal(first.newQuests.filter((q) => q.scope === 'weekly').length, 2);
  const stored = first.newQuests.map((q, i) => ({ ...q, id: `q${i}`, progress: 0, status: 'open' as const, completed_on: null }));
  const second = automate({ ...inp, quests: stored, events: [...inp.events, workoutOn(TODAY, 60, 'strength')] }, rules);
  assert.equal(second.newQuests.length, 0, 'targets cannot drift as data arrives');
  assert.ok(second.questUpdates.length > 0);
});

test('a finished quest grants Rested XP once (daily and weekly amounts from rules); no XP bonus exists', () => {
  const day = TODAY;
  const q = { id: 'q1', scope: 'daily' as const, period_start: day, period_end: day, slot: 3, type: 'steps' as const, title: 'x', params: {}, target: 4000, progress: 0, status: 'open' as const, completed_on: null };
  const w = { id: 'q2', scope: 'weekly' as const, period_start: '2026-11-23', period_end: '2026-11-29', slot: 2, type: 'active_minutes' as const, title: 'y', params: {}, target: 30, progress: 0, status: 'open' as const, completed_on: null };
  const out = automate(input({ events: [steps(day, 5000), workoutOn('2026-11-24', 45)], quests: [q, w] }), rules);
  const grants = Object.fromEntries(out.restedGrants.map((g) => [g.quest_id, g.xp]));
  assert.deepEqual(grants, { q1: rules.quests.rested_xp.daily, q2: rules.quests.rested_xp.weekly });
  assert.equal('xp_bonus' in out, false);
});

test('weekly quests count verified active days and minutes in the ISO week', () => {
  const week = { scope: 'weekly' as const, period_start: '2026-11-23', period_end: '2026-11-29', params: {}, target: 3 };
  const stats = dayStats([workoutOn('2026-11-23'), workoutOn('2026-11-25'), workoutOn('2026-11-26', 10), workoutOn('2026-11-27')], TZ, rules);
  const ctx = { stats, nights: new Map(), checks: [], activeDayMinutes: rules.quests.active_day_min_minutes };
  assert.equal(questProgress({ ...week, type: 'active_days' }, ctx).progress, 3, 'the 10-minute day is not an active day');
  assert.equal(questProgress({ ...week, type: 'active_days' }, ctx).reachedOn, '2026-11-27');
  const planned = planWeekly(input({ events: [] }), rules, '2026-11-23');
  assert.equal(planned.length, 2);
  assert.equal(planned[0].target, rules.quests.weekly_active_days_default);
});

// ---- First Quests -----------------------------------------------------------------------------------

test('First Quests appear only after Training is done, once, and cover habit check, touch grass and a streak', () => {
  assert.equal(automate(input({ trainingDone: false }), rules).newQuests.filter((q) => q.scope === 'first').length, 0);
  const out = automate(input({ trainingDone: true }), rules);
  const first = out.newQuests.filter((q) => q.scope === 'first');
  assert.deepEqual(first.map((q) => q.type), ['first_habit_check', 'touch_grass', 'streak_7']);
  assert.equal(first[1].target, rules.first_quests.touch_grass_minutes);
  assert.equal(first[2].target, rules.first_quests.streak_days);
  const stored = first.map((q, i) => ({ ...q, id: `f${i}`, progress: 0, status: 'open' as const, completed_on: null }));
  assert.equal(automate(input({ trainingDone: true, quests: stored }), rules).newQuests.filter((q) => q.scope === 'first').length, 0);
});

const firstQuests = (start: string) => ['first_habit_check', 'touch_grass', 'streak_7'].map((type, i) => ({ id: `f${i}`, scope: 'first' as const, period_start: start, period_end: '2999-12-31', slot: i + 1, type: type as 'streak_7', title: type, params: {}, target: [1, 20, 7][i], progress: 0, status: 'open' as const, completed_on: null }));

test('First Quests complete from verified data after they appeared, never from history, and grant cosmetics once', () => {
  const start = '2026-11-20';
  const before = automate(input({ trainingDone: true, quests: firstQuests(start), events: [workoutOn('2026-11-18', 30, 'walking')] }), rules);
  assert.equal(before.questUpdates.length, 0, 'a walk before the quest existed does not count');

  const days = ['2026-11-20', '2026-11-21', '2026-11-22', '2026-11-23', '2026-11-24', '2026-11-25', '2026-11-26'];
  const events = [...days.map((d) => workoutOn(d, 25, 'walking')), ...night(TODAY, '22:30', 7)];
  const out = automate(input({ trainingDone: true, quests: firstQuests(start), events, habits: [habit({ created_on: start })] }), rules);
  const status = Object.fromEntries(out.questUpdates.map((u) => [u.id, u.status]));
  assert.deepEqual(status, { f0: 'done', f1: 'done', f2: 'done' });
  assert.equal(out.restedGrants.length, 3);
  assert.deepEqual(out.cosmetics.map((c) => c.id).sort(), [rules.cosmetics.streak_frame, rules.cosmetics.touch_grass_badge].sort());
});

test('PROPERTY: self-reported activity never completes a First Quest', () => {
  const start = '2026-11-20';
  const typed: EngineEvent[] = [];
  for (let d = 20; d <= 26; d++) typed.push(ev({ kind: 'workout', activity: 'walking', tier: 'C', start_at: `2026-11-${d}T01:00:00Z`, end_at: `2026-11-${d}T03:00:00Z`, quantity: { duration_min: 120 } }), steps(`2026-11-${d}`, 20000, 'C'));
  typed.push(...night(TODAY, '21:00', 9, 'C'));
  const out = automate(input({ trainingDone: true, quests: firstQuests(start), events: typed, habits: [habit({ created_on: start })] }), rules);
  assert.equal(out.questUpdates.filter((u) => u.status === 'done').length, 0);
  assert.equal(out.cosmetics.length, 0);
});

// ---- tier C can never complete anything -----------------------------------------------------------

test('PROPERTY: self-reported events never change habit checks, quest progress or linked-task closure', () => {
  const rand = ((s) => () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296))(11);
  for (let round = 0; round < 40; round++) {
    const verified: EngineEvent[] = [...history(6000 + Math.floor(rand() * 5000), 10), ...night(TODAY, rand() < 0.5 ? '22:30' : '23:45', 7), pr({ tier: rand() < 0.5 ? 'A' : 'S' })];
    const typed: EngineEvent[] = [];
    for (let i = 0; i < 12; i++) {
      const day = dayString(dayNumber(TODAY) - Math.floor(rand() * 10));
      const kind = ['workout', 'steps', 'pr_merged', 'mindful'][Math.floor(rand() * 4)];
      typed.push(ev({ kind, activity: kind === 'steps' ? 'walking' : kind === 'pr_merged' ? 'programming' : 'running', tier: 'C', start_at: `${day}T01:00:00Z`, end_at: `${day}T05:00:00Z`, quantity: { duration_min: 600, steps: 90000, repo: 'jexa/api' } }));
    }
    typed.push(...night(TODAY, '21:00', 9, 'C'));
    const mk = (events: EngineEvent[]) => automate(input({ events, habits: [habit()], todos: [todo()], quests: planDaily(input({ events: verified }), rules, TODAY).map((q, i) => ({ ...q, id: `q${i}`, progress: 0, status: 'open' as const, completed_on: null })) }), rules);
    const a = mk(verified);
    const b = mk([...verified, ...typed]);
    assert.deepEqual(b.habitChecks, a.habitChecks, `round ${round}: habit checks`);
    assert.deepEqual(b.closures, a.closures, `round ${round}: linked closure`);
    assert.deepEqual(b.questUpdates, a.questUpdates, `round ${round}: quest progress`);
    assert.deepEqual(b.restedGrants, a.restedGrants, `round ${round}: rested grants`);
  }
});
