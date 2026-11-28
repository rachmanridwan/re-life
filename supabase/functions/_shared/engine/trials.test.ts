import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { dayStats, questProgress } from './automation.ts';
import { wearableSignals } from './capability.ts';
import { cooperVo2max, interpolate, plankPercentile, pushupPercentile, vo2maxPercentile } from './norms.ts';
import { project } from './project.ts';
import type { EngineEvent, EngineInput } from './project.ts';
import { validateRules } from './rules.ts';
import type { Rules } from './rules.ts';
import { checkCooperTrack, cooldownRemainingDays, evaluateFocus, evaluateTrial, haversine } from './trials.ts';
import type { Tier } from './types.ts';

const root = new URL('../../../../', import.meta.url);
const rules: Rules = JSON.parse(readFileSync(new URL('config/rules/v1.json', root), 'utf8'));
const clone = <T>(x: T): T => JSON.parse(JSON.stringify(x));
const YEAR = 2026;
const TZ = 'Asia/Jakarta';

// ---------------------------------------------------------------- norms

test('interpolate is piecewise linear and flat beyond the ends', () => {
  const a: [number, number][] = [[0, 0], [10, 50], [20, 100]];
  assert.equal(interpolate(a, -5), 0);
  assert.equal(interpolate(a, 5), 25);
  assert.equal(interpolate(a, 15), 75);
  assert.equal(interpolate(a, 99), 100);
});

test('push-up percentile hits the ACSM category edges for a man aged 20-29', () => {
  // born 2000 -> 26 -> band 20. thresholds [20, 24, 30, 39, 47] at percentiles [5, 20, 40, 60, 80]
  const p = (reps: number) => pushupPercentile(reps, 2000, 'male', YEAR, rules);
  assert.equal(p(0), 0);
  assert.equal(p(20), 5);
  assert.equal(p(24), 20);
  assert.equal(p(30), 40);
  assert.equal(p(39), 60);
  assert.equal(p(47), 80);
  assert.equal(p(47 * 1.5), 99);
  assert.equal(p(500), 99, 'capped at 99');
  assert.ok(p(35) > p(30) && p(35) < p(39));
});

test('push-up norms differ by age and sex, and are monotonic', () => {
  const young = pushupPercentile(30, 2000, 'male', YEAR, rules);
  const older = pushupPercentile(30, 1970, 'male', YEAR, rules);
  assert.ok(older > young, 'the same 30 reps is a better result at 56 than at 26');
  const woman = pushupPercentile(30, 2000, 'female', YEAR, rules);
  assert.ok(woman > young, 'and for a 26-year-old woman than a man');
  let last = -1;
  for (let r = 0; r <= 80; r++) {
    const v = pushupPercentile(r, 2000, 'male', YEAR, rules);
    assert.ok(v >= last, `monotonic at ${r}`);
    last = v;
  }
});

test('unknown sex averages both sexes; unknown age uses the default age', () => {
  const m = pushupPercentile(30, 2000, 'male', YEAR, rules);
  const f = pushupPercentile(30, 2000, 'female', YEAR, rules);
  const u = pushupPercentile(30, 2000, null, YEAR, rules);
  assert.ok(u > Math.min(m, f) && u < Math.max(m, f));
  assert.equal(pushupPercentile(30, null, 'male', YEAR, rules), pushupPercentile(30, YEAR - rules.norms.default_age, 'male', YEAR, rules));
});

test('VO2max percentile hits the Cooper Institute anchors', () => {
  const p = (v: number) => vo2maxPercentile(v, 1996, 'male', YEAR, rules); // 30 -> band 30
  assert.equal(p(40.5), 40);
  assert.equal(p(44.0), 60);
  assert.equal(p(48.3), 80);
  assert.equal(p(54.0), 95);
  assert.equal(p(10), 0);
  assert.equal(p(90), 99);
  assert.ok(p(30) > 0 && p(30) < 40, 'a poor reading is a low percentile, not zero');
});

test('plank percentile follows the published quartiles by sex', () => {
  assert.equal(plankPercentile(110, 'male', rules), 50);
  assert.equal(plankPercentile(95, 'female', rules), 50);
  assert.equal(plankPercentile(73.5, 'female', rules), 25);
  assert.equal(plankPercentile(10_000, 'male', rules), 99);
});

test('Cooper formula: VO2max = (m - 504.9) / 44.73', () => {
  assert.ok(Math.abs(cooperVo2max(2400, rules) - 42.4) < 0.05);
  assert.ok(Math.abs(cooperVo2max(504.9, rules)) < 1e-9);
});

// ---------------------------------------------------------------- Trials

const profile = { birth_year: 2000, sex_for_norms: 'male' as const };

test('push-up Trial: counts, duration, confidence and rate are all checked', () => {
  const ok = evaluateTrial({ trial: 'pushups', value: 32, duration_s: 60, confidence: 0.9 }, profile, YEAR, rules);
  assert.ok(ok.ok);
  if (ok.ok) assert.ok(ok.percentile > 40 && ok.percentile < 60);

  const reasons = (over: object) => {
    const r = evaluateTrial({ trial: 'pushups', value: 32, duration_s: 60, confidence: 0.9, ...over }, profile, YEAR, rules);
    return r.ok ? 'ok' : r.reason;
  };
  assert.equal(reasons({ value: 0 }), 'no_reps');
  assert.equal(reasons({ value: 12.5 }), 'no_reps');
  assert.equal(reasons({ duration_s: 20 }), 'wrong_duration');
  assert.equal(reasons({ confidence: 0.3 }), 'low_confidence');
  assert.equal(reasons({ confidence: undefined }), 'low_confidence');
  assert.equal(reasons({ value: 190 }), 'implausible_count');
  assert.equal(reasons({ value: 201 }), 'implausible_count');
});

test('plank Trial', () => {
  const r = evaluateTrial({ trial: 'plank', value: 110, confidence: 0.9 }, profile, YEAR, rules);
  assert.ok(r.ok && r.percentile === 50);
  assert.equal((evaluateTrial({ trial: 'plank', value: 2, confidence: 0.9 }, profile, YEAR, rules) as { reason: string }).reason, 'too_short');
  assert.equal((evaluateTrial({ trial: 'plank', value: 9000, confidence: 0.9 }, profile, YEAR, rules) as { reason: string }).reason, 'implausible_duration');
});

/** A straight run north at `speed` m/s, one point every `every` seconds for `seconds`. */
function run(speed: number, seconds = 720, every = 5): [number, number, number][] {
  const mPerDegLat = 111_195;
  const pts: [number, number, number][] = [];
  for (let t = 0; t <= seconds; t += every) pts.push([t, -6.2 + (speed * t) / mPerDegLat, 106.8]);
  return pts;
}

test('Cooper Trial: the server measures the distance from the track and ignores any client number', () => {
  const r = evaluateTrial({ trial: 'cooper', track: run(3.3), value: 99_999 }, profile, YEAR, rules);
  assert.ok(r.ok);
  if (r.ok) {
    assert.ok(Math.abs(r.value - 3.3 * 720) < 15, `meters ${r.value}`);
    assert.ok(r.vo2max !== null && Math.abs(r.vo2max - (r.value - 504.9) / 44.73) < 0.1);
    assert.equal(r.gap_s, 0);
    assert.ok(r.percentile > 0 && r.percentile <= 99);
  }
});

test('Cooper Trial rejects teleporting, car speed, GPS gaps, short runs and wrong lengths', () => {
  const reason = (track: [number, number, number][]) => {
    const r = evaluateTrial({ trial: 'cooper', track }, profile, YEAR, rules);
    return r.ok ? 'ok' : r.reason;
  };
  assert.equal(reason(run(15)), 'implausible_speed', 'a car');
  const jump = run(3.3);
  jump[50] = [jump[50][0], jump[50][1] + 0.05, jump[50][2]];
  assert.equal(reason(jump), 'implausible_speed', 'a teleport');
  const gaps = run(3.3).filter((p) => !(p[0] > 100 && p[0] < 140)); // a 45 s hole
  assert.equal(reason(gaps), 'gps_gaps');
  assert.equal(reason(run(3.3, 600)), 'wrong_duration');
  assert.equal(reason(run(0.2)), 'too_short');
  assert.equal(reason([]), 'too_few_points');
  const bad = run(3.3) as unknown[][];
  bad[3] = [3, 'x', 1];
  assert.equal(reason(bad as [number, number, number][]), 'bad_point');
});

test('small GPS gaps under the threshold are free; total gap over the limit fails', () => {
  const t = run(3.3, 720, 5).filter((p) => p[0] % 10 !== 5); // every other point: 10 s steps, each costs 5 s -> well over 20
  const c = checkCooperTrack(t, rules);
  assert.equal(c.ok, false);
  const fine = checkCooperTrack(run(3.3, 720, 4), rules);
  assert.equal(fine.ok, true);
  assert.equal(fine.gap_s, 0);
});

test('haversine sanity', () => {
  const d = haversine([-6.2, 106.8], [-6.2 + 0.001, 106.8]);
  assert.ok(Math.abs(d - 111.2) < 1);
});

test('the retake cooldown is 7 days', () => {
  const now = new Date('2026-11-28T12:00:00Z');
  assert.equal(cooldownRemainingDays(null, now, rules), 0);
  assert.equal(cooldownRemainingDays('2026-11-27T12:00:00Z', now, rules), 6);
  assert.equal(cooldownRemainingDays('2026-11-21T12:00:00Z', now, rules), 0);
  assert.equal(cooldownRemainingDays('2026-11-22T12:00:00Z', now, rules), 1);
});

// ---------------------------------------------------------------- focus sessions

const NOW = new Date('2026-11-28T10:00:00Z');
const focus = (over: Partial<Parameters<typeof evaluateFocus>[0]> = {}) => ({
  tag: 'study',
  planned_min: 25,
  started_at: '2026-11-28T08:00:00Z',
  ended_at: '2026-11-28T08:25:00Z',
  interruptions: [],
  ...over,
});

test('a clean focus session is verified (tier S) and credited its minutes', () => {
  const v = evaluateFocus(focus(), NOW, rules);
  assert.ok(v.ok);
  assert.equal(v.tier, 'S');
  assert.equal(v.skill, 'study');
  assert.equal(v.actual_min, 25);
});

test('up to two short interruptions keep it verified; time away is not credited', () => {
  const v = evaluateFocus(focus({ interruptions: [{ at_s: 100, away_s: 20 }, { at_s: 600, away_s: 29 }] }), NOW, rules);
  assert.equal(v.tier, 'S');
  assert.ok(Math.abs(v.actual_min! - (25 - 49 / 60)) < 0.01);
});

test('three interruptions, or one of 30 s or more, make it unverified (tier C)', () => {
  const three = evaluateFocus(focus({ interruptions: [1, 2, 3].map((i) => ({ at_s: i * 100, away_s: 5 })) }), NOW, rules);
  assert.equal(three.tier, 'C');
  assert.equal(three.unverified_reason, 'too_many_interruptions');
  const long = evaluateFocus(focus({ interruptions: [{ at_s: 100, away_s: 30 }] }), NOW, rules);
  assert.equal(long.tier, 'C');
  assert.equal(long.unverified_reason, 'interruption_too_long');
});

test('focus sessions that cannot be real are refused', () => {
  const why = (over: object) => {
    const v = evaluateFocus(focus(over), NOW, rules);
    return v.ok ? 'ok' : v.reason;
  };
  assert.equal(why({ tag: 'gaming' }), 'unknown_tag');
  assert.equal(why({ tag: '__proto__' }), 'unknown_tag');
  assert.equal(why({ ended_at: '2026-11-28T07:00:00Z' }), 'bad_times');
  assert.equal(why({ started_at: '2026-11-29T08:00:00Z', ended_at: '2026-11-29T08:25:00Z' }), 'in_the_future');
  assert.equal(why({ started_at: '2026-11-28T01:00:00Z', ended_at: '2026-11-28T09:00:00Z' }), 'too_long');
  assert.equal(why({ planned_min: 0 }), 'bad_plan');
  assert.equal(why({ started_at: '2026-11-28T01:00:00Z', ended_at: '2026-11-28T01:25:00Z' }), 'too_old', 'reported long after it ended');
  assert.equal(why({ interruptions: [{ at_s: 5000, away_s: 1 }] }), 'bad_interruptions');
  assert.equal(why({ interruptions: [{ at_s: 1, away_s: -5 }] }), 'bad_interruptions');
  assert.equal(why({ started_at: '2026-11-28T08:00:00Z', ended_at: '2026-11-28T08:00:20Z' }), 'too_short');
});

// ---------------------------------------------------------------- rule 1 and the engine

let n = 0;
const event = (over: Partial<EngineEvent>): EngineEvent => ({
  id: `m${++n}`,
  kind: 'focus',
  activity: 'study',
  start_at: '2026-11-26T02:00:00Z',
  end_at: '2026-11-26T02:25:00Z',
  quantity: { duration_min: 25 },
  tier: 'S',
  hold_reason: null,
  merged: false,
  ...over,
});
const input = (events: EngineEvent[], over: Partial<EngineInput> = {}): EngineInput => ({
  tz: TZ, today: '2026-11-27', birthYear: 2000, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true, ...over,
});
const skillXp = (events: EngineEvent[], skill: string) => project(input(events), rules).skills.find((s) => s.skill_id === skill)?.total_xp ?? 0;
// A baseline verified run on the same day, so snapshots exist for every attribute even with no other events.
const baseline = event({ id: 'base', kind: 'workout', activity: 'running', start_at: '2026-11-26T01:00:00Z', end_at: '2026-11-26T01:30:00Z', quantity: { duration_min: 30 } });
const attr = (events: EngineEvent[], a: string, over: Partial<EngineInput> = {}) => project(input([baseline, ...events], over), rules).snapshots.filter((s) => s.attr === a).at(-1)!;

test('LEAK: an unverified focus session (tier C) earns nothing and moves no attribute', () => {
  assert.equal(skillXp([event({ tier: 'C' })], 'study'), 0);
  assert.equal(attr([event({ tier: 'C' })], 'INT').effort, attr([], 'INT').effort);
});

test('a verified focus session earns minute XP for its skill and moves INT', () => {
  assert.ok(skillXp([event({})], 'study') > 0);
  assert.ok(attr([event({})], 'INT').effort! > attr([], 'INT').effort!);
});

test('LEAK: an unverified Trial earns no XP and its tier-C row cannot become a capability', () => {
  const trial = (tier: Tier) => event({ kind: 'trial', activity: 'calisthenics', tier, quantity: { trial: 'pushups', value: 30 } });
  assert.equal(skillXp([trial('C')], 'calisthenics'), 0);
  assert.equal(skillXp([trial('S')], 'calisthenics'), rules.non_minute_xp.trial_completed);
});

test('a focus session that WakaTime already counted is not paid twice', () => {
  const coding = event({ kind: 'coding', activity: 'programming', tier: 'A', start_at: '2026-11-26T02:00:00Z', end_at: '2026-11-26T02:30:00Z', quantity: { duration_min: 30 } });
  const session = event({ activity: 'programming', start_at: '2026-11-26T02:02:00Z', end_at: '2026-11-26T02:27:00Z' });
  assert.equal(skillXp([coding, session], 'programming'), skillXp([coding], 'programming'));
  const elsewhere = event({ activity: 'programming', start_at: '2026-11-26T05:00:00Z', end_at: '2026-11-26T05:25:00Z' });
  assert.ok(skillXp([coding, elsewhere], 'programming') > skillXp([coding], 'programming'));
  const typedCoding = { ...coding, tier: 'C' as Tier };
  assert.ok(skillXp([typedCoding, session], 'programming') > 0, 'a typed-in coding entry cannot hide a real session');
  const stats = dayStats([coding, session], TZ, rules);
  assert.equal(Object.values(Object.fromEntries(stats))[0].minutes.programming, 30, 'minutes are not doubled either');
});

// ---------------------------------------------------------------- capability signals

const sig = (attrName: 'STR' | 'AGI' | 'VIT', kind: string, pct: number, at: string) => ({ id: `${kind}-${at}`, attr: attrName, kind, value: 1, percentile: pct, measured_at: at });

test('push-up and plank both feed STR: the attribute uses the mean of the latest of each kind', () => {
  const one = attr([], 'STR', { signals: [sig('STR', 'pushup_trial', 80, '2026-11-25T01:00:00Z')] });
  const two = attr([], 'STR', { signals: [sig('STR', 'pushup_trial', 80, '2026-11-25T01:00:00Z'), sig('STR', 'plank_trial', 40, '2026-11-25T02:00:00Z')] });
  assert.ok(two.capability! < one.capability!);
  assert.ok(Math.abs(two.capability! - 0.6) < 0.02 || Math.abs(two.capability! - 60) < 2, `capability ${two.capability}`);
  const retaken = attr([], 'STR', { signals: [sig('STR', 'pushup_trial', 20, '2026-11-20T01:00:00Z'), sig('STR', 'pushup_trial', 80, '2026-11-25T01:00:00Z')] });
  assert.equal(retaken.capability, one.capability, 'a retake replaces the earlier result of the same kind');
});

test('an unrated STR becomes rated after a push-up Trial', () => {
  assert.equal((attr([], 'STR').reason as { unrated: boolean }).unrated, true);
  assert.equal((attr([], 'STR', { signals: [sig('STR', 'pushup_trial', 60, '2026-11-26T01:00:00Z')] }).reason as { unrated: boolean }).unrated, false);
});

const metric = (value: number, tier: Tier, end = '2026-11-25T01:00:00Z', over: Partial<EngineEvent> = {}): EngineEvent =>
  event({ kind: 'metric', activity: null, start_at: end, end_at: end, quantity: { metric: 'VO2MAX', value, unit: 'mL/min·kg' }, tier, ...over });

test('a watch VO2max becomes an AGI capability signal; a typed one does not (rule 1)', () => {
  const now = new Date('2026-11-27T00:00:00Z');
  const p = { birth_year: 1996, sex_for_norms: 'male' as const };
  const [s] = wearableSignals([metric(44, 'S')], p, now, rules);
  assert.equal(s.attr, 'AGI');
  assert.equal(s.kind, 'vo2max');
  assert.equal(s.percentile, 60);
  assert.deepEqual(wearableSignals([metric(44, 'C')], p, now, rules), []);
  assert.deepEqual(wearableSignals([metric(44, 'S', '2026-01-01T00:00:00Z')], p, now, rules), [], 'too old');
  assert.deepEqual(wearableSignals([metric(400, 'S')], p, now, rules), [], 'not a plausible reading');
  assert.deepEqual(wearableSignals([metric(44, 'S', '2026-11-25T01:00:00Z', { hold_reason: 'x' })], p, now, rules), []);
  const both = wearableSignals([metric(50, 'S', '2026-11-25T01:00:00Z'), metric(40, 'S', '2026-11-20T01:00:00Z')], p, now, rules);
  assert.deepEqual(both.map((x) => x.value), [40, 50], 'every reading is kept, oldest first');
});

test('every watch reading rates AGI from its own day: earlier days stay rated, and a lower reading declines', () => {
  const now = new Date('2026-11-27T00:00:00Z');
  const p = { birth_year: 1996, sex_for_norms: 'male' as const };
  const readings = [metric(54, 'S', '2026-10-01T01:00:00Z'), metric(40.5, 'S', '2026-11-20T01:00:00Z')];
  const run = [baseline, ...readings];
  const proj = project(input(run, { signals: wearableSignals(readings, p, now, rules) }), rules);
  const agi = proj.snapshots.filter((s) => s.attr === 'AGI');
  const day = (list: typeof agi, d: string) => list.find((s) => s.date === d);
  const unrated = (s: (typeof agi)[number] | undefined) => s === undefined || (s.reason as { unrated: boolean }).unrated;
  assert.equal(unrated(day(agi, '2026-10-15')), false, 'rated since the first reading');
  const newestOnly = project(input(run, { signals: wearableSignals([readings[1]], p, now, rules) }), rules).snapshots.filter((s) => s.attr === 'AGI');
  assert.equal(unrated(day(newestOnly, '2026-10-15')), true, 'keeping only the newest reading would leave that day Unrated');
  assert.ok(day(agi, '2026-11-26')!.capability! < day(agi, '2026-11-15')!.capability!, 'the lower, newer reading (40th percentile) replaces the higher one');
});

// ---------------------------------------------------------------- Touch grass

test('a verified Cooper Trial completes Touch grass; a tier-C one does not', () => {
  const cooper = (tier: Tier) => event({ kind: 'trial', activity: 'running', tier, quantity: { trial: 'cooper', duration_min: 12 } });
  const q = { scope: 'first' as const, type: 'touch_grass' as const, params: {}, target: 20, period_start: '2026-11-25', period_end: '2099-01-01' };
  const prog = (tier: Tier) => questProgress(q, { stats: dayStats([cooper(tier)], TZ, rules), nights: new Map(), checks: [], activeDayMinutes: 20, today: '2026-11-27' });
  assert.equal(prog('S').reachedOn, '2026-11-26');
  assert.equal(prog('C').reachedOn, null);
});

test('validateRules catches a bad Trial or focus mapping at load time', () => {
  const skillIds = JSON.parse(readFileSync(new URL('config/skills.json', root), 'utf8')).skills.map((s: { id: string }) => s.id);
  validateRules(rules, skillIds);
  const bad = clone(rules);
  bad.trials.skill.cooper = 'flying';
  bad.focus.tag_skill.study = 'nope';
  bad.trials.attr.plank = 'WIL' as 'STR';
  assert.throws(() => validateRules(bad, skillIds), (e: Error) => /trials\.skill\.cooper/.test(e.message) && /focus\.tag_skill\.study/.test(e.message) && /trials\.attr\.plank/.test(e.message));
});

test('rules: retake cooldown and the Cooper formula live in config, not in code', () => {
  const r = clone(rules);
  r.trials.cooper_vo2max.intercept_m = 600;
  assert.ok(Math.abs(cooperVo2max(2400, r) - 40.24) < 0.05);
});
