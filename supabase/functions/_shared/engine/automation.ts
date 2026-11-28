// Habits, quests and linked to-dos (M4): everything that completes itself from verified data.
//
// Pure and deterministic: events + definitions in, results out. The recompute function stores the
// results in the same transaction as the projection, so clients never write derived rows.
//
// Only verified events (a tier that earns XP, not held, not merged) are looked at. Self-reported
// entries can never complete a habit, a quest or a linked task (AGENTS.md rule 1).
import { localDay } from './holds.ts';
import { dayNumber, dayString, overlapsCoding } from './project.ts';
import type { EngineEvent } from './project.ts';
import type { AttrCode, Rules } from './rules.ts';

// ---------------------------------------------------------------- types

export type HabitRule =
  | { type: 'sleep_before'; time: string } // "23:00": judged on the wake-up day
  | { type: 'steps_min'; steps: number }
  | { type: 'workouts_per_week'; count: number } // one check per ISO week, on its Sunday
  | { type: 'active_minutes'; skill: string; minutes: number }
  | { type: 'mindful_min'; minutes: number }
  | { type: 'coding_min'; minutes: number };

export interface HabitDef {
  id: string;
  name: string;
  verified: boolean;
  rule: HabitRule | null;
  /** ISO weekdays the habit is scheduled: 1 = Monday ... 7 = Sunday. */
  weekdays: number[];
  created_on: string;
  archived: boolean;
}

export interface HabitCheckRow {
  habit_id: string;
  date: string;
  passed: boolean;
}

export interface TodoRow {
  id: string;
  kind: 'plain' | 'proof' | 'linked';
  size: 'S' | 'M' | 'L';
  category: string;
  skill_id: string | null;
  link_rule: { kind: string; activity?: string; min_minutes?: number; repo?: string } | null;
  created_at: string;
  done_at: string | null;
  closed_by_event_id: string | null;
}

export interface TodoClosure {
  todo_id: string;
  done_at: string;
  closed_by_event_id: string;
  skill_id: string | null;
}

export type QuestType = 'steps' | 'skill_minutes' | 'sleep_hours' | 'workouts' | 'habit' | 'active_days' | 'active_minutes' | 'first_habit_check' | 'touch_grass' | 'streak_7';

export interface QuestRow {
  id: string;
  scope: 'daily' | 'weekly' | 'first';
  period_start: string;
  period_end: string;
  slot: number;
  type: QuestType;
  title: string;
  params: { skill?: string; habit_id?: string; attr?: string };
  target: number;
  progress: number;
  status: 'open' | 'done';
  completed_on: string | null;
}

export type QuestDraft = Omit<QuestRow, 'id' | 'progress' | 'status' | 'completed_on'>;

export interface QuestUpdate {
  id: string;
  progress: number;
  status: 'open' | 'done';
  completed_on: string | null;
}

export interface RestedGrantDraft {
  quest_id: string;
  at: string;
  xp: number;
  reason: string;
}

export interface AutomationInput {
  tz: string;
  today: string;
  events: EngineEvent[];
  habits: HabitDef[];
  storedChecks: HabitCheckRow[];
  todos: TodoRow[];
  quests: QuestRow[];
  /** Latest shown attribute values from the previous projection (decides the focus quest). */
  attrShown: Partial<Record<AttrCode, number>>;
  focusGoals: string[];
  skillNames: Record<string, string>;
  /** Training was finished or dismissed: the optional First Quests may now appear. */
  trainingDone?: boolean;
}

export interface CosmeticDraft {
  id: string;
  kind: 'title' | 'frame' | 'badge';
}

export interface AutomationOutput {
  /** Checks to write (upserted): the recent window re-judged from current data. */
  habitChecks: HabitCheckRow[];
  /** Every verified-habit check in the history window, ready for the WIL adherence input. */
  verifiedChecks: HabitCheckRow[];
  closures: TodoClosure[];
  newQuests: QuestDraft[];
  questUpdates: QuestUpdate[];
  restedGrants: RestedGrantDraft[];
  cosmetics: CosmeticDraft[];
}

// ---------------------------------------------------------------- day statistics

export interface DayStats {
  steps: number | null;
  /** Verified minutes per skill (workouts, mindfulness, coding). */
  minutes: Record<string, number>;
  workouts: number;
  workoutMinutes: number;
  /** A verified Cooper Trial happened this day (counts for Touch grass). */
  cooper: boolean;
}

export interface NightStat {
  hours: number;
  /** Minutes after local midnight of falling asleep; after-midnight onsets count past 24:00 (01:00 = 1500). */
  onset: number;
}

function earns(e: EngineEvent, r: Rules): boolean {
  return !e.merged && e.hold_reason === null && r.tiers[e.tier].xp_weight > 0;
}

export function dayStats(events: EngineEvent[], tz: string, r: Rules): Map<string, DayStats> {
  const out = new Map<string, DayStats>();
  const get = (d: string) => out.get(d) ?? out.set(d, { steps: null, minutes: {}, workouts: 0, workoutMinutes: 0, cooper: false }).get(d)!;
  for (const e of events) {
    if (!earns(e, r)) continue;
    const day = localDay(e.start_at, tz);
    const mins = typeof e.quantity.duration_min === 'number' ? e.quantity.duration_min : (Date.parse(e.end_at) - Date.parse(e.start_at)) / 60_000;
    if (e.kind === 'steps') {
      const s = get(day);
      s.steps = (s.steps ?? 0) + (typeof e.quantity.steps === 'number' ? e.quantity.steps : 0);
    } else if (e.kind === 'trial' && e.quantity.trial === 'cooper') {
      get(day).cooper = true;
    } else if (e.activity && e.kind === 'focus') {
      // Focus minutes feed the skill's minutes unless WakaTime already counted the same hours.
      if (r.focus.coding_overlap_guard && overlapsCoding(e, events, r)) continue;
      const s = get(day);
      s.minutes[e.activity] = (s.minutes[e.activity] ?? 0) + mins;
    } else if (e.activity && (e.kind === 'workout' || e.kind === 'mindful' || e.kind === 'coding')) {
      const s = get(day);
      s.minutes[e.activity] = (s.minutes[e.activity] ?? 0) + mins;
      if (e.kind === 'workout') {
        s.workouts += 1;
        s.workoutMinutes += mins;
      }
    }
  }
  return out;
}

/** Nights keyed by the local wake-up day. A night is the stage segments that started in the same evening. */
export function nightStats(events: EngineEvent[], tz: string, r: Rules): Map<string, NightStat> {
  const groups = new Map<string, { start: number; end: number; mins: number }>();
  for (const e of events) {
    if (e.kind !== 'sleep' || !earns(e, r)) continue;
    const key = localDay(new Date(Date.parse(e.start_at) - r.sleep.night_boundary_hours * 3_600_000).toISOString(), tz);
    const g = groups.get(key) ?? { start: Infinity, end: -Infinity, mins: 0 };
    g.start = Math.min(g.start, Date.parse(e.start_at));
    g.end = Math.max(g.end, Date.parse(e.end_at));
    g.mins += (Date.parse(e.end_at) - Date.parse(e.start_at)) / 60_000;
    groups.set(key, g);
  }
  const fmt = new Intl.DateTimeFormat('en-GB', { timeZone: tz, hour: '2-digit', minute: '2-digit', hour12: false });
  const out = new Map<string, NightStat>();
  for (const g of groups.values()) {
    const [h, m] = fmt.format(new Date(g.start)).split(':').map(Number);
    let onset = (h % 24) * 60 + m;
    if (onset < 12 * 60) onset += 1440;
    const wake = localDay(new Date(g.end).toISOString(), tz);
    const prev = out.get(wake);
    out.set(wake, prev ? { hours: prev.hours + g.mins / 60, onset: Math.min(prev.onset, onset) } : { hours: g.mins / 60, onset });
  }
  return out;
}

// ---------------------------------------------------------------- habits

const isoWeekday = (day: string) => ((dayNumber(day) % 7) + 3) % 7 + 1; // 1 = Monday ... 7 = Sunday

function isScheduled(h: HabitDef, day: string): boolean {
  if (day < h.created_on) return false;
  if (h.rule?.type === 'workouts_per_week') return isoWeekday(day) === 7;
  return h.weekdays.includes(isoWeekday(day));
}

function hhmm(t: string): number {
  const [h, m] = t.split(':').map(Number);
  return (h < 12 ? h + 24 : h) * 60 + (m || 0);
}

export type Verdict = 'passed' | 'missed' | 'open';

/**
 * One day of one verified habit. A pass is recorded as soon as the data shows it. A miss is final
 * only once late-arriving data can no longer change it: a night's bedtime is known when the night
 * exists; everything else waits until `late_sync_days` have passed. A day with no data at all counts
 * as missed after that window, so skipping the watch cannot dodge a check.
 */
export function evaluateHabit(h: HabitDef, day: string, stats: Map<string, DayStats>, nights: Map<string, NightStat>, today: string, r: Rules): Verdict {
  const rule = h.rule;
  if (!rule) return 'open';
  const settled = dayNumber(day) <= dayNumber(today) - r.habits.late_sync_days;
  const s = stats.get(day);
  const miss = settled ? 'missed' : 'open';

  switch (rule.type) {
    case 'sleep_before': {
      const n = nights.get(day);
      if (!n) return miss;
      return n.onset <= hhmm(rule.time) ? 'passed' : 'missed';
    }
    case 'steps_min':
      return (s?.steps ?? 0) >= rule.steps ? 'passed' : miss;
    case 'active_minutes':
      return (s?.minutes[rule.skill] ?? 0) >= rule.minutes ? 'passed' : miss;
    case 'mindful_min':
      return (s?.minutes.mindfulness ?? 0) >= rule.minutes ? 'passed' : miss;
    case 'coding_min':
      return (s?.minutes.programming ?? 0) >= rule.minutes ? 'passed' : miss;
    case 'workouts_per_week': {
      let n = 0;
      for (let k = 0; k < 7; k++) n += stats.get(dayString(dayNumber(day) - k))?.workouts ?? 0;
      return n >= rule.count ? 'passed' : miss;
    }
  }
}

function habitChecks(inp: AutomationInput, r: Rules, stats: Map<string, DayStats>, nights: Map<string, NightStat>): HabitCheckRow[] {
  const out: HabitCheckRow[] = [];
  const first = dayNumber(inp.today) - r.habits.history_days;
  for (const h of inp.habits) {
    if (!h.verified || h.archived || !h.rule) continue;
    for (let n = Math.max(first, dayNumber(h.created_on)); n <= dayNumber(inp.today); n++) {
      const day = dayString(n);
      if (!isScheduled(h, day)) continue;
      const v = evaluateHabit(h, day, stats, nights, inp.today, r);
      if (v !== 'open') out.push({ habit_id: h.id, date: day, passed: v === 'passed' });
    }
  }
  return out;
}

// ---------------------------------------------------------------- linked to-dos

/** Closes linked tasks with the first verified (sensor or platform) outcome that happened after the task was created. */
export function closeLinkedTasks(todos: TodoRow[], events: EngineEvent[], r: Rules): TodoClosure[] {
  const outcomes = events
    .filter((e) => earns(e, r) && (e.tier === 'S' || e.tier === 'A'))
    .sort((a, b) => a.end_at.localeCompare(b.end_at) || a.id.localeCompare(b.id));
  // An outcome that already closed a task (on an earlier pass) can never close another one.
  const used = new Set<string>(todos.map((t) => t.closed_by_event_id).filter((x): x is string => x !== null));
  const out: TodoClosure[] = [];
  const open = todos.filter((t) => t.kind === 'linked' && t.done_at === null && t.link_rule).sort((a, b) => a.created_at.localeCompare(b.created_at) || a.id.localeCompare(b.id));
  for (const t of open) {
    const rule = t.link_rule!;
    const hit = outcomes.find((e) => {
      if (used.has(e.id) || e.kind !== rule.kind) return false;
      if (Date.parse(e.end_at) < Date.parse(t.created_at)) return false;
      if (rule.activity && e.activity !== rule.activity) return false;
      if (rule.repo && e.quantity.repo !== rule.repo) return false;
      if (rule.min_minutes !== undefined) {
        const mins = typeof e.quantity.duration_min === 'number' ? e.quantity.duration_min : (Date.parse(e.end_at) - Date.parse(e.start_at)) / 60_000;
        if (mins < rule.min_minutes) return false;
      }
      return true;
    });
    if (!hit) continue;
    used.add(hit.id);
    out.push({ todo_id: t.id, done_at: hit.end_at, closed_by_event_id: hit.id, skill_id: hit.activity ?? t.skill_id });
  }
  return out;
}

// ---------------------------------------------------------------- quests

const median = (xs: number[]) => {
  if (xs.length === 0) return null;
  const s = [...xs].sort((a, b) => a - b);
  const m = s.length >> 1;
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
};
const quantile = (xs: number[], q: number) => {
  const s = [...xs].sort((a, b) => a - b);
  return s.length ? s[Math.min(s.length - 1, Math.floor(q * s.length))] : null;
};
const roundTo = (v: number, step: number) => Math.round(v / step) * step;
const fmt = (n: number) => n.toLocaleString('en-US');

interface Ctx {
  inp: AutomationInput;
  r: Rules;
  stats: Map<string, DayStats>;
  nights: Map<string, NightStat>;
  checks: HabitCheckRow[];
  history: string[]; // the last N completed days before today, oldest first
}

function historyDays(today: string, r: Rules): string[] {
  const out: string[] = [];
  for (let k = r.quests.history_days; k >= 1; k--) out.push(dayString(dayNumber(today) - k));
  return out;
}

function stepsTarget(c: Ctx): number {
  const q = c.r.quests;
  const vals = c.history.map((d) => c.stats.get(d)?.steps).filter((v): v is number => typeof v === 'number' && v > 0);
  const med = median(vals);
  if (med === null) return q.default_steps_target;
  return Math.min(q.steps_target_cap, Math.max(q.steps_round_to, roundTo(q.steps_target_ratio_of_14d_median * med, q.steps_round_to)));
}

function minutesTarget(c: Ctx, skill: string): number {
  const q = c.r.quests;
  const vals = c.history.map((d) => c.stats.get(d)?.minutes[skill]).filter((v): v is number => typeof v === 'number' && v > 0);
  const med = median(vals);
  if (med === null) return q.default_minutes;
  return Math.max(q.min_minutes, roundTo(q.minutes_target_ratio * med, q.minutes_round_to));
}

function focusDraft(c: Ctx, attr: AttrCode, periodStart: string): QuestDraft | null {
  const f = c.r.quests.focus_quests[attr];
  if (!f) return null;
  if (f.type === 'sleep_hours') {
    return { scope: 'daily', period_start: periodStart, period_end: periodStart, slot: 1, type: 'sleep_hours', title: `Sleep ${c.r.quests.sleep_hours_target} hours`, params: { attr }, target: c.r.quests.sleep_hours_target };
  }
  if (f.type === 'habit') return null;
  const skill = f.skill!;
  const target = minutesTarget(c, skill);
  return { scope: 'daily', period_start: periodStart, period_end: periodStart, slot: 1, type: 'skill_minutes', title: `${c.inp.skillNames[skill] ?? skill} ${target} min`, params: { skill, attr }, target };
}

/** The daily quests for one local day: a focus quest, one from a habit, and an easy win. Chosen once and stored. */
export function planDaily(inp: AutomationInput, r: Rules, periodStart: string): QuestDraft[] {
  const stats = dayStats(inp.events, inp.tz, r);
  const nights = nightStats(inp.events, inp.tz, r);
  const c: Ctx = { inp, r, stats, nights, checks: [], history: historyDays(inp.today, r) };
  const out: QuestDraft[] = [];
  const used = new Set<string>();
  const push = (d: QuestDraft | null, slot: number) => {
    if (!d) return false;
    const key = `${d.type}|${d.params.skill ?? d.params.habit_id ?? ''}`;
    if (used.has(key)) return false;
    used.add(key);
    out.push({ ...d, slot });
    return true;
  };

  // 1. the weakest focus attribute (the user's own focus goals first)
  const goals = inp.focusGoals.filter((g): g is AttrCode => g in r.quests.focus_quests);
  const byWeakness = (Object.keys(r.quests.focus_quests) as AttrCode[]).sort((a, b) => (inp.attrShown[a] ?? 0) - (inp.attrShown[b] ?? 0) || a.localeCompare(b));
  const focusOrder = [...goals.sort((a, b) => (inp.attrShown[a] ?? 0) - (inp.attrShown[b] ?? 0)), ...byWeakness.filter((a) => !goals.includes(a))];
  for (const attr of focusOrder) {
    if (push(focusDraft(c, attr, periodStart), 1)) break;
  }

  // 2. from an existing verified habit scheduled today
  const habit = inp.habits.find((h) => h.verified && !h.archived && h.rule && h.rule.type !== 'workouts_per_week' && isScheduled(h, periodStart));
  if (habit) {
    push({ scope: 'daily', period_start: periodStart, period_end: periodStart, slot: 2, type: 'habit', title: habit.name, params: { habit_id: habit.id }, target: 1 }, 2);
  } else {
    for (const attr of focusOrder) {
      const d = focusDraft(c, attr, periodStart);
      if (d && push(d, 2)) break;
    }
  }

  // 3. an easy win: a steps goal met on at least `easy_win_min_rate` of recent days
  const q = r.quests;
  const stepVals = c.history.map((d) => stats.get(d)?.steps).filter((v): v is number => typeof v === 'number' && v > 0);
  const easy = stepVals.length >= 7 ? quantile(stepVals, 1 - q.easy_win_min_rate) : null;
  const easyTarget = easy === null ? Math.round(q.default_steps_target / 2 / q.steps_round_to) * q.steps_round_to : Math.min(q.steps_target_cap, Math.max(q.steps_round_to, roundTo(easy, q.steps_round_to)));
  push({ scope: 'daily', period_start: periodStart, period_end: periodStart, slot: 3, type: 'steps', title: `Walk ${fmt(easyTarget)} steps`, params: { skill: 'walking' }, target: easyTarget }, 3);
  // Any slot still empty (a duplicate was skipped) gets a plain workout goal.
  let slot = 1;
  while (out.length < q.daily_count) {
    while (out.some((o) => o.slot === slot)) slot++;
    out.push({ scope: 'daily', period_start: periodStart, period_end: periodStart, slot, type: 'workouts', title: 'Complete 1 workout', params: {}, target: 1 });
  }
  return out.sort((a, b) => a.slot - b.slot).slice(0, q.daily_count);
}

/** The weekly quests for the ISO week starting on `weekStart` (a Monday). */
export function planWeekly(inp: AutomationInput, r: Rules, weekStart: string): QuestDraft[] {
  const q = r.quests;
  const stats = dayStats(inp.events, inp.tz, r);
  const weeks: { days: number; minutes: number }[] = [];
  for (let w = 1; w <= 4; w++) {
    let days = 0;
    let minutes = 0;
    for (let k = 0; k < 7; k++) {
      const s = stats.get(dayString(dayNumber(weekStart) - 7 * w + k));
      if (!s) continue;
      if (s.workoutMinutes >= q.active_day_min_minutes) days++;
      minutes += Object.values(s.minutes).reduce((a, b) => a + b, 0);
    }
    weeks.push({ days, minutes });
  }
  const known = weeks.filter((w) => w.minutes > 0);
  const avgDays = known.length ? known.reduce((a, w) => a + w.days, 0) / known.length : null;
  const avgMin = known.length ? known.reduce((a, w) => a + w.minutes, 0) / known.length : null;
  const days = avgDays === null ? q.weekly_active_days_default : Math.min(q.weekly_active_days_max, Math.max(q.weekly_active_days_min, Math.round(q.minutes_target_ratio * avgDays)));
  const minutes = avgMin === null ? q.weekly_minutes_default : Math.min(q.weekly_minutes_cap, Math.max(q.weekly_minutes_default, roundTo(q.minutes_target_ratio * avgMin, q.minutes_round_to)));
  const end = dayString(dayNumber(weekStart) + 6);
  return [
    { scope: 'weekly', period_start: weekStart, period_end: end, slot: 1, type: 'active_days', title: `Be active on ${days} days`, params: {}, target: days },
    { scope: 'weekly', period_start: weekStart, period_end: end, slot: 2, type: 'active_minutes', title: `${minutes} active minutes`, params: {}, target: minutes },
  ].slice(0, q.weekly_count) as QuestDraft[];
}

/** Progress of a quest from verified data, and the day it was reached. */
export function questProgress(q: Pick<QuestRow, 'scope' | 'type' | 'params' | 'target' | 'period_start' | 'period_end'>, c: { stats: Map<string, DayStats>; nights: Map<string, NightStat>; checks: HabitCheckRow[]; activeDayMinutes: number; today?: string }): { progress: number; reachedOn: string | null } {
  if (q.scope === 'first') {
    // First Quests only count what happens from the day they appear, never the imported history.
    const from = dayNumber(q.period_start);
    const to = dayNumber(c.today ?? q.period_start);
    if (q.type === 'first_habit_check') {
      const hit = c.checks.filter((k) => k.passed && dayNumber(k.date) >= from).map((k) => k.date).sort()[0];
      return { progress: hit ? 1 : 0, reachedOn: hit ?? null };
    }
    if (q.type === 'touch_grass') {
      let best = 0;
      let on: string | null = null;
      for (let n = from; n <= to; n++) {
        const s = c.stats.get(dayString(n));
        // The Cooper Trial is a 12-minute outdoor run: it completes the quest on its own (GAME_DESIGN §12).
        const m = s?.cooper ? q.target : (s?.minutes.walking ?? 0) + (s?.minutes.running ?? 0);
        best = Math.max(best, m);
        if (on === null && m >= q.target) on = dayString(n);
      }
      return { progress: best, reachedOn: on };
    }
    // streak_7: the longest run of consecutive days with any verified activity
    let run = 0;
    let longest = 0;
    let on: string | null = null;
    for (let n = from; n <= to; n++) {
      const d = dayString(n);
      const s = c.stats.get(d);
      const active = (s?.steps ?? 0) > 0 || (s ? Object.keys(s.minutes).length > 0 : false) || c.nights.has(d);
      run = active ? run + 1 : 0;
      longest = Math.max(longest, run);
      if (on === null && run >= q.target) on = d;
    }
    return { progress: longest, reachedOn: on };
  }
  if (q.scope === 'daily') {
    const s = c.stats.get(q.period_start);
    let p = 0;
    switch (q.type) {
      case 'steps':
        p = s?.steps ?? 0;
        break;
      case 'skill_minutes':
        p = s?.minutes[q.params.skill ?? ''] ?? 0;
        break;
      case 'sleep_hours':
        p = c.nights.get(q.period_start)?.hours ?? 0;
        break;
      case 'workouts':
        p = s?.workouts ?? 0;
        break;
      case 'habit':
        p = c.checks.some((k) => k.habit_id === q.params.habit_id && k.date === q.period_start && k.passed) ? 1 : 0;
        break;
      default:
        break;
    }
    return { progress: p, reachedOn: p >= q.target ? q.period_start : null };
  }
  let total = 0;
  let reachedOn: string | null = null;
  for (let n = dayNumber(q.period_start); n <= dayNumber(q.period_end); n++) {
    const s = c.stats.get(dayString(n));
    if (!s) continue;
    if (q.type === 'active_days') total += s.workoutMinutes >= c.activeDayMinutes ? 1 : 0;
    else total += Object.values(s.minutes).reduce((a, b) => a + b, 0);
    if (reachedOn === null && total >= q.target) reachedOn = dayString(n);
  }
  return { progress: total, reachedOn };
}

// ---------------------------------------------------------------- orchestration

export function automate(inp: AutomationInput, r: Rules): AutomationOutput {
  const stats = dayStats(inp.events, inp.tz, r);
  const nights = nightStats(inp.events, inp.tz, r);

  const fresh = habitChecks(inp, r, stats, nights);
  // Old checks stay as stored; anything re-judged this pass replaces its stored value.
  const key = (c: HabitCheckRow) => `${c.habit_id}|${c.date}`;
  const merged = new Map(inp.storedChecks.map((c) => [key(c), c]));
  for (const c of fresh) merged.set(key(c), c);
  const verifiedIds = new Set(inp.habits.filter((h) => h.verified).map((h) => h.id));
  const verifiedChecks = [...merged.values()].filter((c) => verifiedIds.has(c.habit_id)).sort((a, b) => a.date.localeCompare(b.date));

  const closures = closeLinkedTasks(inp.todos, inp.events, r);

  // Quests are chosen once per local day / ISO week and stored; later passes only update progress.
  const weekStart = dayString(dayNumber(inp.today) - (isoWeekday(inp.today) - 1));
  const have = (scope: string, start: string) => inp.quests.some((q) => q.scope === scope && q.period_start === start);
  const newQuests: QuestDraft[] = [];
  if (!have('daily', inp.today)) newQuests.push(...planDaily(inp, r, inp.today));
  if (!have('weekly', weekStart)) newQuests.push(...planWeekly(inp, r, weekStart));

  // The optional First Quests appear once Training is finished or dismissed, and only once.
  const fq = r.first_quests;
  if (inp.trainingDone && !inp.quests.some((q) => q.scope === 'first')) {
    const far = '2999-12-31';
    newQuests.push(
      { scope: 'first', period_start: inp.today, period_end: far, slot: 1, type: 'first_habit_check', title: 'Pass your first habit check', params: {}, target: 1 },
      { scope: 'first', period_start: inp.today, period_end: far, slot: 2, type: 'touch_grass', title: 'Touch grass', params: {}, target: fq.touch_grass_minutes },
      { scope: 'first', period_start: inp.today, period_end: far, slot: 3, type: 'streak_7', title: `First ${fq.streak_days}-day streak`, params: {}, target: fq.streak_days },
    );
  }

  const cutoff = dayNumber(inp.today) - r.habits.late_sync_days;
  const questUpdates: QuestUpdate[] = [];
  const restedGrants: RestedGrantDraft[] = [];
  const cosmetics: CosmeticDraft[] = [];
  for (const q of inp.quests) {
    if (q.scope === 'first' && q.status === 'done') continue; // done once, rewarded once
    if (q.scope !== 'first') {
      if (dayNumber(q.period_end) < cutoff && q.status === 'done') continue; // settled
      if (dayNumber(q.period_end) < cutoff - 7) continue;
    }
    const { progress, reachedOn } = questProgress(q, { stats, nights, checks: verifiedChecks, activeDayMinutes: r.quests.active_day_min_minutes, today: inp.today });
    const done = reachedOn !== null;
    const status = done ? 'done' : 'open';
    if (progress !== q.progress || status !== q.status) questUpdates.push({ id: q.id, progress, status, completed_on: reachedOn });
    if (done) {
      const xp = q.scope === 'first' ? fq.rested_xp : q.scope === 'weekly' ? r.quests.rested_xp.weekly : r.quests.rested_xp.daily;
      restedGrants.push({ quest_id: q.id, at: `${reachedOn}T12:00:00Z`, xp, reason: `quest:${q.scope}` });
      if (q.type === 'touch_grass') cosmetics.push({ id: r.cosmetics.touch_grass_badge, kind: 'badge' });
      if (q.type === 'streak_7') cosmetics.push({ id: r.cosmetics.streak_frame, kind: 'frame' });
    }
  }
  return { habitChecks: fresh, verifiedChecks, closures, newQuests, questUpdates, restedGrants: restedGrants.filter((g) => g.xp > 0), cosmetics };
}
