import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { comebackArc, beatPushupRecord, evaluateAchievements, longestStreak, longestWhoRun, nightOwlReformed } from './achievements.ts';
import type { AchievementDef, AchievementInput } from './achievements.ts';
import type { DayStats, NightStat } from './automation.ts';
import { evaluateClasses, mainClass } from './classes.ts';
import type { ClassDef, ClassInput, FamilyDef } from './classes.ts';
import { totalXpForLevel } from './curves.ts';
import { buildPatchNote, mondayOf, weekEndOf, weeksToWrite } from './patchnotes.ts';
import type { PatchNoteInput } from './patchnotes.ts';
import { dayNumber, dayString, project } from './project.ts';
import type { EngineEvent } from './project.ts';
import { validateRules } from './rules.ts';
import type { AttrCode, Rules } from './rules.ts';

const root = new URL('../../../../', import.meta.url);
const rules: Rules = JSON.parse(readFileSync(new URL('config/rules/v1.json', root), 'utf8'));
const classCfg = JSON.parse(readFileSync(new URL('config/classes.json', root), 'utf8'));
const achievementCatalog: AchievementDef[] = JSON.parse(readFileSync(new URL('config/achievements.json', root), 'utf8')).achievements;
const skillIds: string[] = JSON.parse(readFileSync(new URL('config/skills.json', root), 'utf8')).skills.map((s: { id: string }) => s.id);
const clone = <T>(x: T): T => JSON.parse(JSON.stringify(x));

const families: FamilyDef[] = classCfg.families.map((f: { id: string; attrs: AttrCode[] }) => ({ id: f.id, attrs: f.attrs }));
const classes: ClassDef[] = classCfg.families.flatMap((f: { id: string; classes: { id: string; name: string; skill: string | null }[] }) => f.classes.map((c) => ({ id: c.id, name: c.name, family: f.id, skill: c.skill })));
const START = '2026-01-01';
const ATTRS: AttrCode[] = ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'];
const day = (i: number) => dayString(dayNumber(START) + i);

/** Daily snapshots where `values(i)` gives each attribute's shown value on day i. */
function snaps(n: number, values: (i: number) => Partial<Record<AttrCode, number>>) {
  const out: ClassInput['snapshots'] = [];
  for (let i = 0; i < n; i++) {
    const v = values(i);
    for (const a of ATTRS) out.push({ date: day(i), attr: a, shown: v[a] ?? 0 });
  }
  return out;
}
/** Ledger rows that take `skill` to exactly `level` on day `onDay`. */
const levelUp = (skill: string, level: number, onDay: number) => ({ skill_id: skill, day: day(onDay), awarded_xp: totalXpForLevel(rules.curves.skill, level) + 0.001 });
const input = (n: number, values: (i: number) => Partial<Record<AttrCode, number>>, ledger: ClassInput['ledger'] = [], innStays: ClassInput['innStays'] = []): ClassInput => ({ snapshots: snaps(n, values), ledger, innStays, families, classes });
const runner = (states: ReturnType<typeof evaluateClasses>) => states.find((s) => s.class_id === 'runner')!;

test('rules v1 (with class ranks) validates', () => {
  validateRules(rules, skillIds);
  const bad = clone(rules);
  bad.classes.ranks[2].skill_level = 5;
  assert.throws(() => validateRules(bad, skillIds), /classes\.ranks\.locked_in/);
});

test('Rookie needs the skill level only; Grinder adds the family attribute', () => {
  const inp = input(40, (i) => ({ AGI: i < 20 ? 10 : 45, WIL: 60 }), [levelUp('running', 10, 5), levelUp('running', 30, 25)]);
  const s = runner(evaluateClasses(inp, rules));
  assert.deepEqual(s.history.map((h) => [h.date, h.event, h.rank]), [
    [day(5), 'earned', 1],
    [day(25), 'rank_up', 2],
  ]);
  assert.equal(s.rank, 2);
  assert.equal(s.dormant, false);
});

test('a rank is earned only when ALL its requirements hold on the same day', () => {
  // level 30 reached on day 5, but AGI only reaches 40 on day 12
  const st = runner(evaluateClasses(input(20, (i) => ({ AGI: i < 12 ? 20 : 41 }), [levelUp('running', 30, 5)]), rules));
  assert.equal(st.history[0].date, day(5));
  assert.equal(st.history[0].rank, 1, 'Rookie on day 5 (level only)');
  assert.deepEqual(st.history[1], { date: day(12), event: 'rank_up', rank: 2 });
});

test('the highest satisfied rank is awarded at once', () => {
  const st = runner(evaluateClasses(input(5, () => ({ AGI: 95, WIL: 95 }), [levelUp('running', 99, 2)]), rules));
  assert.equal(st.rank, 6);
  assert.equal(st.history.length, 1);
});

test('failing the attribute requirement for 14 days in a row makes the rank dormant, and meeting it wakes it up', () => {
  // Grinder from day 3; AGI falls below 40 on day 10 and recovers on day 40
  const inp = input(50, (i) => ({ AGI: i >= 10 && i < 40 ? 30 : 50 }), [levelUp('running', 30, 3)]);
  const st = runner(evaluateClasses(inp, rules));
  const dormant = st.history.find((h) => h.event === 'dormant')!;
  assert.equal(dormant.date, day(23), 'the 14th failed day (days 10..23)');
  const woke = st.history.find((h) => h.event === 'reactivated')!;
  assert.equal(woke.date, day(40), 'the day the requirement is met again');
  assert.equal(st.rank, 2, 'the rank itself is kept');
  assert.equal(st.dormant, false);
  assert.equal(st.dormant_since, null);
});

test('13 failed days is not enough', () => {
  const st = runner(evaluateClasses(input(40, (i) => ({ AGI: i >= 10 && i < 23 ? 30 : 50 }), [levelUp('running', 30, 3)]), rules));
  assert.equal(st.history.some((h) => h.event === 'dormant'), false);
});

test('a good day in the middle restarts the count', () => {
  const st = runner(evaluateClasses(input(60, (i) => ({ AGI: i === 20 ? 50 : i >= 10 && i < 33 ? 30 : 50 }), [levelUp('running', 30, 3)]), rules));
  assert.equal(st.history.some((h) => h.event === 'dormant'), false, 'two runs of 10 and 12 failed days');
});

test('Inn days count neither for nor against: they pause the clock', () => {
  // fail from day 10, Inn on days 12..19 (8 days): the 14th counted fail day is 8 days later than without the stay
  const inp = input(40, (i) => ({ AGI: i >= 10 && i < 40 ? 30 : 50 }), [levelUp('running', 30, 3)], [{ start_date: day(12), end_date: day(19) }]);
  const st = runner(evaluateClasses(inp, rules));
  assert.equal(st.history.find((h) => h.event === 'dormant')!.date, day(31));
});

test('WIL is part of the Locked In requirement', () => {
  const inp = input(60, (i) => ({ AGI: 70, WIL: i < 10 ? 60 : 40 }), [levelUp('running', 50, 2)]);
  const st = runner(evaluateClasses(inp, rules));
  assert.equal(st.rank, 3);
  assert.equal(st.dormant, true);
  assert.equal(st.dormant_since, day(23));
});

test('skill levels never lapse, so they never cause dormancy', () => {
  const st = runner(evaluateClasses(input(60, () => ({ AGI: 80, WIL: 80 }), [levelUp('running', 10, 1)]), rules));
  assert.equal(st.dormant, false);
});

test('earning a higher rank while dormant wakes the class at that rank', () => {
  const inp = input(60, (i) => ({ AGI: i >= 10 && i < 45 ? 30 : 70, WIL: 60 }), [levelUp('running', 30, 3), levelUp('running', 50, 40)]);
  const st = runner(evaluateClasses(inp, rules));
  const events = st.history.map((h) => `${h.event}:${h.rank}`);
  assert.deepEqual(events, ['earned:2', 'dormant:2', 'rank_up:3', 'reactivated:3'].filter((e) => events.includes(e)));
  assert.equal(st.rank, 3);
  assert.equal(st.dormant, false);
});

test('Hybrid Coach needs two families at 60; it can go dormant like the rest', () => {
  const inp = input(60, (i) => ({ AGI: i < 5 ? 10 : 65, INT: i < 5 ? 10 : i < 30 ? 65 : 20 }));
  const coach = evaluateClasses(inp, rules).find((s) => s.class_id === 'coach')!;
  assert.equal(coach.held_since, day(5));
  assert.equal(coach.kind, 'hybrid');
  assert.equal(coach.dormant, true);
  assert.equal(evaluateClasses(inp, rules).find((s) => s.class_id === 'founder')!.rank, 0);
});

test('Main Character needs all six at 50 and within 10 of each other', () => {
  const ok = evaluateClasses(input(3, () => ({ STR: 55, AGI: 58, VIT: 52, INT: 60, DEX: 56, WIL: 51 })), rules).find((s) => s.class_id === 'main_character')!;
  assert.equal(ok.rank, 1);
  const spread = evaluateClasses(input(3, () => ({ STR: 55, AGI: 80, VIT: 52, INT: 60, DEX: 56, WIL: 51 })), rules).find((s) => s.class_id === 'main_character')!;
  assert.equal(spread.rank, 0);
});

test('the main class is the pick if it is awake, otherwise the best awake class', () => {
  const states = evaluateClasses(input(60, (i) => ({ AGI: i < 20 ? 60 : 10, INT: 60 }), [levelUp('running', 30, 1), levelUp('study', 10, 1)]), rules);
  assert.equal(runner(states).dormant, true);
  assert.equal(mainClass(states, 'runner'), 'scholar', 'a dormant pick is not the main');
  assert.equal(mainClass(states, 'scholar'), 'scholar');
  assert.equal(mainClass(states, null), 'scholar');
  assert.equal(mainClass([], 'runner'), null);
});

test('LEAK: self-reported (tier C) time never earns a class', () => {
  const events: EngineEvent[] = Array.from({ length: 60 }, (_, i) => ({
    id: `c${i}`, kind: 'workout', activity: 'running', start_at: `${day(i)}T01:00:00Z`, end_at: `${day(i)}T04:00:00Z`, quantity: { duration_min: 180 }, tier: 'C', hold_reason: null, merged: false,
  }));
  const p = project({ tz: 'UTC', today: day(60), birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true }, rules);
  const states = evaluateClasses({ snapshots: p.snapshots, ledger: p.ledger, innStays: [], families, classes }, rules);
  assert.ok(states.every((s) => s.rank === 0), 'ghost XP is not awarded XP');
});

// ---------------------------------------------------------------- achievements

const stat = (over: Partial<DayStats> = {}): DayStats => ({ steps: 5000, minutes: {}, workouts: 0, workoutMinutes: 0, cooper: false, ...over });
const empty: AchievementInput = {
  skillLevels: [1], characterLevel: 1, characterXp: 0, vo2Percentiles: [], stats: new Map(), nights: new Map(), habits: [], trials: [],
  prologueCompleted: false, trainingFinished: false, snapshots: [], innStays: [],
};
const earned = (over: Partial<AchievementInput>) => evaluateAchievements(achievementCatalog, { ...empty, ...over }, rules);

test('the catalog is complete and every available achievement can be evaluated', () => {
  const ids = achievementCatalog.map((a) => a.id);
  assert.equal(new Set(ids).size, ids.length);
  assert.equal(ids.length, 30);
  assert.deepEqual(earned({}), [], 'nothing is earned from nothing');
  assert.ok(achievementCatalog.filter((a) => !a.available).every((a) => a.rule.type === 'credential'));
  assert.equal(achievementCatalog.find((a) => a.id === 'tut_prologue')!.title, 'title:prologue_complete', 'the Prologue reuses its existing title instead of adding a second one');
});

test('milestones, tutorial, trial and standard achievements', () => {
  const got = earned({ skillLevels: [12, 31], characterLevel: 26, characterXp: 1_200_000, vo2Percentiles: [82], prologueCompleted: true, trainingFinished: true, habits: [{ verified: true }], trials: [{ trial: 'cooper', value: 2400, taken_at: '2026-11-01T00:00:00Z' }] });
  for (const id of ['ms_skill_10', 'ms_skill_30', 'ms_char_25', 'ms_total_1m', 'std_vo2_good', 'std_vo2_excellent', 'tut_prologue', 'tut_placed', 'cons_habit_auto', 'trial_first', 'trial_cooper']) assert.ok(got.includes(id), id);
  for (const id of ['ms_skill_50', 'ms_char_50', 'std_vo2_superior', 'trial_pushup_pb']) assert.ok(!got.includes(id), id);
});

test('streaks count consecutive verified days only', () => {
  const stats = new Map<string, DayStats>();
  for (let i = 0; i < 8; i++) stats.set(day(i), stat());
  stats.set(day(9), stat());
  assert.equal(longestStreak(stats, new Map()), 8);
  assert.ok(earned({ stats }).includes('cons_streak_7'));
  assert.ok(!earned({ stats }).includes('cons_streak_30'));
  assert.equal(longestStreak(new Map([[day(0), stat({ steps: null })]]), new Map()), 0, 'a day with nothing in it is not active');
});

test('By the Book: 12 consecutive Monday-to-Sunday weeks of 150 minutes', () => {
  const stats = new Map<string, DayStats>();
  const monday = dayNumber('2026-01-05');
  for (let w = 0; w < 12; w++) stats.set(dayString(monday + w * 7 + 2), stat({ workoutMinutes: 150 }));
  assert.equal(longestWhoRun(stats, 150), 12);
  assert.ok(earned({ stats }).includes('cons_who_12'));
  stats.set(dayString(monday + 5 * 7 + 2), stat({ workoutMinutes: 149 }));
  assert.equal(longestWhoRun(stats, 150), 6, 'one short week breaks the run');
});

test('Well Rested counts only 7 to 9 hour nights', () => {
  const nights = new Map<string, NightStat>();
  for (let i = 0; i < 30; i++) nights.set(day(i), { hours: 7.5, onset: 1400 });
  assert.ok(earned({ nights }).includes('std_sleep_30'));
  nights.set(day(0), { hours: 9.6, onset: 1400 });
  assert.ok(!earned({ nights }).includes('std_sleep_30'));
});

test('Night Owl Reformed: 14 nights after 01:00, then 14 before 23:00', () => {
  const nights = new Map<string, NightStat>();
  for (let i = 0; i < 14; i++) nights.set(day(i), { hours: 7, onset: 1530 });
  for (let i = 14; i < 27; i++) nights.set(day(i), { hours: 7, onset: 1350 });
  assert.equal(nightOwlReformed(nights, rules), false, '13 early nights');
  nights.set(day(27), { hours: 7, onset: 1340 });
  assert.equal(nightOwlReformed(nights, rules), true);
  const wrongOrder = new Map<string, NightStat>();
  for (let i = 0; i < 14; i++) wrongOrder.set(day(i), { hours: 7, onset: 1350 });
  for (let i = 14; i < 28; i++) wrongOrder.set(day(i), { hours: 7, onset: 1530 });
  assert.equal(nightOwlReformed(wrongOrder, rules), false);
});

test('Comeback Arc: a drop of 5 from the peak, then back to it', () => {
  const series = (vals: number[]) => vals.map((v, i) => ({ date: day(i), attr: 'AGI' as const, shown: v }));
  assert.equal(comebackArc(series([50, 60, 54, 57, 60]), 5), true);
  assert.equal(comebackArc(series([50, 60, 54, 57, 59]), 5), false);
  assert.equal(comebackArc(series([50, 60, 57, 60]), 5), false, 'a drop of 3 is not enough');
});

test('New PB needs a later push-up Trial that beats every earlier one', () => {
  const t = (v: number, d: number) => ({ trial: 'pushups', value: v, taken_at: `2026-11-${10 + d}T00:00:00Z` });
  assert.equal(beatPushupRecord([t(20, 0)]), false);
  assert.equal(beatPushupRecord([t(20, 0), t(18, 1)]), false);
  assert.equal(beatPushupRecord([t(20, 0), t(18, 1), t(25, 2)]), true);
});

test('Well Rested Traveller: verified activity inside an Inn stay', () => {
  const stats = new Map([[day(3), stat()]]);
  assert.ok(earned({ stats, innStays: [{ start_date: day(2), end_date: day(5) }] }).includes('hid_inn'));
  assert.ok(!earned({ stats, innStays: [{ start_date: day(6), end_date: day(8) }] }).includes('hid_inn'));
});

test('achievements never change a stat: evaluating them cannot touch a projection', () => {
  const events: EngineEvent[] = [{ id: 'e', kind: 'workout', activity: 'running', start_at: `${day(1)}T01:00:00Z`, end_at: `${day(1)}T02:00:00Z`, quantity: { duration_min: 60 }, tier: 'S', hold_reason: null, merged: false }];
  const mk = () => project({ tz: 'UTC', today: day(5), birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true }, rules);
  const before = JSON.stringify(mk());
  // the engine has no input that takes an achievement, and the result is only a list of ids
  const ids = earned({ skillLevels: [99], characterLevel: 99, characterXp: 9e9 });
  assert.ok(ids.length > 5);
  assert.equal(JSON.stringify(mk()), before);
});

// ---------------------------------------------------------------- patch notes

const note = (over: Partial<PatchNoteInput> = {}): PatchNoteInput => ({
  tz: 'Asia/Jakarta',
  weekStart: '2026-11-16',
  snapshots: [],
  skillLevels: new Map(),
  skillNames: { running: 'Running' },
  signals: [],
  classEvents: [],
  achievements: [],
  content: { releases: [{ date: '2026-11-18', items: ['Trials'] }, { date: '2026-12-01', items: ['Later'] }], known_issues: ['An issue'] },
  innDays: new Set(),
  ...over,
});
const snap = (date: string, attr: AttrCode, shown: number, over: { effort?: number | null; capability?: number | null; kind?: string; at_risk?: boolean } = {}) => ({
  date, attr, shown, effort: over.effort ?? null, capability: over.capability ?? null,
  reason: { kind: (over.kind ?? 'raised') as 'raised', unrated: false, at_risk: over.at_risk ?? false, inn: false, capability: null },
});

test('weeks are Monday to Sunday', () => {
  assert.equal(mondayOf('2026-11-22'), '2026-11-16');
  assert.equal(mondayOf('2026-11-16'), '2026-11-16');
  assert.equal(mondayOf('2026-11-23'), '2026-11-23');
  assert.equal(weekEndOf('2026-11-16'), '2026-11-22');
});

test('weeksToWrite lists completed weeks after the first day of data, oldest first, skipping frozen ones', () => {
  assert.deepEqual(weeksToWrite('2026-11-25', '2026-11-01', new Set(), 8), ['2026-10-26', '2026-11-02', '2026-11-09', '2026-11-16']);
  assert.deepEqual(weeksToWrite('2026-11-25', '2026-11-01', new Set(['2026-11-09']), 8), ['2026-10-26', '2026-11-02', '2026-11-16']);
  assert.deepEqual(weeksToWrite('2026-11-25', '2026-11-20', new Set(), 8), ['2026-11-16'], 'a person who joined on the 20th gets the week that contains it');
  assert.deepEqual(weeksToWrite('2026-11-18', '2026-11-17', new Set(), 8), [], 'no completed week yet');
});

test('a week waits for late syncs: its note is not built until write_after_days after its Sunday', () => {
  // the week of Nov 16-22 ends on Sunday the 22nd
  assert.deepEqual(weeksToWrite('2026-11-23', '2026-11-01', new Set(), 1, 2), [], 'Monday: the week may still be syncing');
  assert.deepEqual(weeksToWrite('2026-11-24', '2026-11-01', new Set(), 1, 2), ['2026-11-16'], 'Tuesday: two days after');
  assert.equal(rules.patch_notes.write_after_days, rules.habits.late_sync_days, 'the same late-sync allowance as habits');
});

test('an opened note is frozen and an unopened one is rebuilt', () => {
  const frozen = new Set(['2026-11-09']);
  assert.ok(!weeksToWrite('2026-11-25', '2026-11-01', frozen, 8, 2).includes('2026-11-09'));
  assert.ok(weeksToWrite('2026-11-25', '2026-11-01', frozen, 8, 2).includes('2026-11-16'));
});

test('a new reading counts in the week of the person\'s own calendar, not UTC', () => {
  // Monday 00:30 in Jakarta is still Sunday in UTC
  const sig = { kind: 'pushup_trial', attr: 'STR', percentile: 52, measured_at: '2026-11-22T17:30:00Z' };
  const snaps = (w: string[]) => [snap(w[0], 'STR', 30, { effort: 0.3 }), snap(w[1], 'STR', 40, { effort: 0.3, capability: 50 })];
  const prev = buildPatchNote(note({ snapshots: snaps(['2026-11-15', '2026-11-22']), signals: [sig] }), rules);
  assert.ok(!prev.buffs[0].reasons.join(' ').includes('new pushup trial'), 'it belongs to the week that starts on the 23rd');
  const next = buildPatchNote(note({ weekStart: '2026-11-23', snapshots: snaps(['2026-11-22', '2026-11-29']), signals: [sig] }), rules);
  assert.match(next.buffs[0].reasons.join(' '), /new pushup trial reading/);
});

test('a buff lists the attribute, the change and a real reason; a drop is a nerf with its reason', () => {
  const inp = note({
    snapshots: [
      snap('2026-11-15', 'AGI', 40, { effort: 0.4 }), snap('2026-11-22', 'AGI', 46, { effort: 0.55 }),
      snap('2026-11-15', 'STR', 60, { effort: 0.5, capability: 60 }), snap('2026-11-22', 'STR', 55, { effort: 0.45, capability: 60, kind: 'declined' }),
      snap('2026-11-15', 'VIT', 30), snap('2026-11-22', 'VIT', 30.4),
    ],
  });
  const n = buildPatchNote(inp, rules);
  assert.equal(n.buffs.length, 1);
  assert.deepEqual([n.buffs[0].attr, n.buffs[0].from, n.buffs[0].to, n.buffs[0].delta], ['AGI', 40, 46, 6]);
  assert.match(n.buffs[0].reasons[0], /Effort rose from 40% to 55%/);
  assert.equal(n.nerfs.length, 1);
  assert.equal(n.nerfs[0].attr, 'STR');
  assert.ok(n.nerfs[0].reasons.some((x) => /Effort eased from 50% to 45%/.test(x)));
  assert.ok(n.nerfs[0].reasons.some((x) => /grace/.test(x)), 'the decline names its cause');
  assert.equal(n.quiet, false);
});

test('a small wobble is not a buff or a nerf; a quiet week says so', () => {
  const n = buildPatchNote(note({ snapshots: [snap('2026-11-15', 'AGI', 40), snap('2026-11-22', 'AGI', 40.5)] }), rules);
  assert.equal(n.buffs.length + n.nerfs.length, 0);
  assert.equal(n.quiet, true);
});

test('a new measurement is named as the reason', () => {
  const n = buildPatchNote(note({
    snapshots: [snap('2026-11-15', 'STR', 30, { effort: 0.3 }), snap('2026-11-22', 'STR', 40, { effort: 0.3, capability: 50 })],
    signals: [{ kind: 'pushup_trial', attr: 'STR', percentile: 52, measured_at: '2026-11-19T04:00:00Z' }],
  }), rules);
  assert.match(n.buffs[0].reasons.join(' '), /new pushup trial reading \(52th percentile\)/);
});

test('an old measurement fading is a nerf with that reason', () => {
  const n = buildPatchNote(note({ snapshots: [snap('2026-11-15', 'STR', 50, { capability: 60 }), snap('2026-11-22', 'STR', 47, { capability: 52 })] }), rules);
  assert.match(n.nerfs[0].reasons.join(' '), /getting old/);
});

test('level-ups, class events, achievements, releases and known issues are real and in the week', () => {
  const lv = (d: string, l: number) => [d, new Map([['running', l]])] as const;
  const n = buildPatchNote(note({
    skillLevels: new Map([lv('2026-11-15', 9), lv('2026-11-22', 11)]),
    classEvents: [{ class_id: 'runner', class_name: 'Runner', rank_name: 'Rookie', events: [{ date: '2026-11-20', event: 'earned', rank: 1 }, { date: '2026-10-01', event: 'earned', rank: 1 }] }],
    achievements: [{ id: 'ms_skill_10', name: 'Skill level 10', unlocked_on: '2026-11-20' }, { id: 'old', name: 'Old', unlocked_on: '2026-10-20' }],
  }), rules);
  assert.deepEqual(n.level_ups, [{ skill: 'running', name: 'Running', from: 9, to: 11 }]);
  assert.deepEqual(n.classes.map((c) => [c.name, c.event, c.rank]), [['Runner', 'earned', 'Rookie']]);
  assert.deepEqual(n.achievements, [{ id: 'ms_skill_10', name: 'Skill level 10' }]);
  assert.deepEqual(n.new_content, ['Trials']);
  assert.deepEqual(n.known_issues, ['An issue']);
  assert.equal(n.quiet, false);
});

test('an attribute about to decline is flagged, and nothing is invented without data', () => {
  const n = buildPatchNote(note({ snapshots: [snap('2026-11-22', 'AGI', 40, { at_risk: true })] }), rules);
  assert.deepEqual(n.at_risk, ['AGI']);
  assert.equal(n.buffs.length, 0);
});

test('the same input gives the same note', () => {
  const inp = note({ snapshots: [snap('2026-11-15', 'AGI', 40, { effort: 0.4 }), snap('2026-11-22', 'AGI', 46, { effort: 0.55 })] });
  assert.equal(JSON.stringify(buildPatchNote(inp, rules)), JSON.stringify(buildPatchNote(inp, rules)));
});
