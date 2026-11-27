import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { dayNumber, dayString, project } from './project.ts';
import type { CapabilitySignal, EngineEvent, EngineInput, Projection, TaskCompletion } from './project.ts';
import { validateRules } from './rules.ts';
import type { Rules } from './rules.ts';
import type { Tier } from './types.ts';

const root = new URL('../../../../', import.meta.url);
const rules: Rules = JSON.parse(readFileSync(new URL('config/rules/v1.json', root), 'utf8'));
const skillIds: string[] = JSON.parse(readFileSync(new URL('config/skills.json', root), 'utf8')).skills.map((s: { id: string }) => s.id);
const clone = <T>(x: T): T => JSON.parse(JSON.stringify(x));

const TZ = 'Asia/Jakarta';
const TODAY = '2026-11-27';

function base(over: Partial<EngineInput> = {}): EngineInput {
  return { tz: TZ, today: TODAY, birthYear: 1996, events: [], signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true, ...over };
}

let n = 0;
function workout(day: string, minutes: number, activity = 'running', tier: Tier = 'S', over: Partial<EngineEvent> = {}): EngineEvent {
  const start = `${day}T01:00:00Z`; // 08:00 in Jakarta, same local day
  return { id: `e${++n}`, kind: 'workout', activity, start_at: start, end_at: new Date(Date.parse(start) + minutes * 60_000).toISOString(), quantity: { duration_min: minutes }, tier, hold_reason: null, merged: false, ...over };
}
const xpOf = (p: Projection, skill: string) => p.skills.find((s) => s.skill_id === skill);
const lastShown = (p: Projection, attr: string) => p.snapshots.filter((s) => s.attr === attr).at(-1)!;

test('rules v1 validates against the skill catalog', () => {
  validateRules(rules, skillIds);
});

test('validateRules reports every problem', () => {
  const bad = clone(rules);
  bad.skill_attribute_weights.running.AGI = 0.9;
  delete bad.skill_attribute_weights.reading;
  bad.tiers.C.xp_weight = 0.2;
  assert.throws(() => validateRules(bad, skillIds), (e: Error) => /running sums to/.test(e.message) && /missing skill 'reading'/.test(e.message) && /tier C/.test(e.message));
});

// ---- XP ------------------------------------------------------------------------------------

test('a verified workout earns minutes x intensity (1.0 without heart rate)', () => {
  const p = project(base({ events: [workout('2026-11-26', 40)] }), rules);
  assert.equal(xpOf(p, 'running')!.verified_xp, 40);
  assert.equal(xpOf(p, 'running')!.total_xp, 40);
  assert.equal(p.ledger[0].counts_to_attr, true);
});

test('the daily soft cap applies per skill per local day and is shared out across events', () => {
  const p = project(base({ events: [workout('2026-11-26', 100), workout('2026-11-26', 100)] }), rules);
  const eff = p.ledger.reduce((a, x) => a + x.eff_xp, 0);
  assert.ok(eff > 90 && eff < 240, `capped total ${eff}`);
  assert.ok(Math.abs(p.ledger[0].eff_xp - p.ledger[1].eff_xp) < 1e-9);
  const otherDay = project(base({ events: [workout('2026-11-25', 100), workout('2026-11-26', 100)] }), rules);
  assert.ok(otherDay.ledger.reduce((a, x) => a + x.eff_xp, 0) > eff, 'two days each get their own cap');
});

test('tier C earns no XP, only ghost XP, and never feeds attributes', () => {
  const p = project(base({ events: [workout('2026-11-26', 60, 'running', 'C')] }), rules);
  assert.equal(xpOf(p, 'running')!.total_xp, 0);
  assert.equal(xpOf(p, 'running')!.ghost_xp, 60);
  assert.equal(p.ledger[0].counts_to_attr, false);
  assert.equal(p.character.total_xp, 0);
});

test('proof (tier B) counts half until reviewed, then fully', () => {
  const e = (reviewed: boolean) => project(base({ events: [workout('2026-11-26', 40, 'study', 'B', { quantity: { duration_min: 40, reviewed } })] }), rules);
  assert.equal(xpOf(e(false), 'study')!.verified_xp, 20);
  assert.equal(xpOf(e(true), 'study')!.verified_xp, 40);
});

test('held and merged-away events earn nothing', () => {
  const p = project(base({ events: [workout('2026-11-26', 40, 'running', 'S', { hold_reason: 'running_pace' }), workout('2026-11-26', 40, 'running', 'S', { merged: true })] }), rules);
  assert.equal(p.ledger.length, 0);
});

test('steps earn 1 XP per 150 steps into Walking; walking workouts add no minute XP on top (guard)', () => {
  const steps: EngineEvent = { id: 's1', kind: 'steps', activity: 'walking', start_at: '2026-11-25T17:00:00Z', end_at: '2026-11-26T17:00:00Z', quantity: { steps: 9000 }, tier: 'S', hold_reason: null, merged: false };
  const p = project(base({ events: [steps, workout('2026-11-26', 60, 'walking')] }), rules);
  assert.equal(xpOf(p, 'walking')!.verified_xp, 60);
  const unguarded = clone(rules);
  unguarded.double_count_guard.walking_workouts_earn_minute_xp = true;
  assert.equal(xpOf(project(base({ events: [steps, workout('2026-11-26', 60, 'walking')] }), unguarded), 'walking')!.verified_xp > 60, true);
});

test('sleep: a night is credited as a whole (40 XP at 7 h, scaled below), split back across its segments', () => {
  const seg = (id: string, from: string, to: string): EngineEvent => ({ id, kind: 'sleep', activity: 'sleep', start_at: from, end_at: to, quantity: {}, tier: 'S', hold_reason: null, merged: false });
  const full = project(base({ events: [seg('a', '2026-11-25T16:00:00Z', '2026-11-25T20:00:00Z'), seg('b', '2026-11-25T20:30:00Z', '2026-11-25T23:30:00Z')] }), rules); // 4h + 3h = 7h
  assert.ok(Math.abs(xpOf(full, 'sleep')!.verified_xp - 40) < 1e-9);
  assert.equal(full.ledger.length, 2);
  const short = project(base({ events: [seg('a', '2026-11-25T16:00:00Z', '2026-11-25T22:00:00Z')] }), rules); // 6h -> halfway between 5h and 7h
  assert.ok(Math.abs(xpOf(short, 'sleep')!.verified_xp - 20) < 1e-9);
});

test('plain to-dos earn character XP only, capped per day; no skill, no attribute change', () => {
  const tasks: TaskCompletion[] = ['L', 'L', 'L'].map((size, i) => ({ id: `t${i}`, completed_at: `2026-11-26T0${i + 1}:00:00Z`, kind: 'plain', size: size as 'L', skill_id: null }));
  const p = project(base({ tasks }), rules);
  assert.equal(p.character.total_xp, 100, 'three L tasks (150) are capped at the daily cap');
  assert.equal(p.skills.length, 0);
  assert.equal(p.snapshots.length, 0, 'no attribute rows without verified data');
});

test('newcomer boost: 2x skill and character XP for 7 days after the Prologue, never on attributes', () => {
  const events = [workout('2026-11-26', 40), workout('2026-12-10'.replace('12-10', '11-20'), 40)];
  const p = project(base({ events, prologueCompletedAt: '2026-11-24T03:00:00Z' }), rules);
  const day = (d: string) => p.ledger.find((x) => x.day === d)!;
  assert.equal(day('2026-11-26').awarded_xp, 80);
  assert.equal(day('2026-11-20').awarded_xp, 40, 'before the Prologue: no boost');
  const plain = project(base({ events }), rules);
  assert.deepEqual(p.snapshots.map((s) => s.raw), plain.snapshots.map((s) => s.raw), 'attributes ignore the boost');
});

test('Rested XP is off by default; with a multiplier it draws down the pool and is not stacked with the newcomer boost', () => {
  const events = [workout('2026-11-26', 40)];
  const off = project(base({ events, restedGrants: [{ at: '2026-11-25T00:00:00Z', xp: 100 }] }), rules);
  assert.equal(off.ledger[0].awarded_xp, 40);
  assert.equal(off.character.rested_pool, 100);
  const on = clone(rules);
  on.rested_xp.multiplier = 1.5;
  const p = project(base({ events, restedGrants: [{ at: '2026-11-25T00:00:00Z', xp: 100 }] }), on);
  assert.equal(p.ledger[0].awarded_xp, 60);
  assert.equal(p.character.rested_pool, 80);
  const both = project(base({ events, restedGrants: [{ at: '2026-11-25T00:00:00Z', xp: 100 }], prologueCompletedAt: '2026-11-25T00:00:00Z' }), on);
  assert.equal(both.ledger[0].awarded_xp, 80, 'the higher of the two applies, not both');
  assert.equal(both.character.rested_pool, 100);
});

// ---- attributes ----------------------------------------------------------------------------

function activeUntil(lastDay: string, days: number, activity = 'running', minutes = 45): EngineEvent[] {
  const out: EngineEvent[] = [];
  for (let i = 0; i < days; i++) out.push(workout(dayString(dayNumber(lastDay) - i), minutes, activity));
  return out;
}
const signal = (attr: 'STR' | 'AGI' | 'VIT', pct: number, at: string, id = `sig-${attr}-${at}`): CapabilitySignal => ({ id, attr, kind: 'test', value: 1, percentile: pct, measured_at: at });

test('measured attribute: capability + effort; without a capability signal it is flagged Unrated and counts as 0', () => {
  const events = activeUntil('2026-11-26', 40);
  const rated = lastShown(project(base({ events, signals: [signal('AGI', 60, '2026-11-20T00:00:00Z')] }), rules), 'AGI');
  const unrated = lastShown(project(base({ events }), rules), 'AGI');
  assert.equal(unrated.reason.unrated, true);
  assert.equal(rated.reason.unrated, false);
  assert.ok(rated.raw > unrated.raw);
  assert.ok(Math.abs(rated.raw - unrated.raw - 99 * 0.5 * 0.6) < 1e-9);
});

test('capability signals age: full for 60 days, then slide to 50% at 180 days', () => {
  const events = activeUntil('2026-11-26', 5);
  const at = (days: number) => dayString(dayNumber(TODAY) - days) + 'T12:00:00Z';
  const w = (days: number) => lastShown(project(base({ events, signals: [signal('AGI', 80, at(days))] }), rules), 'AGI').reason.capability!.age_weight;
  assert.equal(w(30), 1);
  assert.ok(Math.abs(w(120) - 0.75) < 0.01);
  assert.equal(w(300), 0.5);
});

test('VIT is capped at 60 without a wearable', () => {
  const events = activeUntil('2026-11-26', 200, 'sleep', 480);
  const sig = [signal('VIT', 99, '2026-11-20T00:00:00Z')];
  const lim = rules.attributes.measured.VIT.cap_without_wearable!;
  assert.ok(lastShown(project(base({ events, signals: sig, hasWearable: false }), rules), 'VIT').raw <= lim);
  assert.ok(lastShown(project(base({ events, signals: sig, hasWearable: true }), rules), 'VIT').raw > lim);
});

test('earned attributes use effort + consistency, not capability', () => {
  const events = activeUntil('2026-11-26', 60, 'programming', 120);
  const dex = lastShown(project(base({ events }), rules), 'DEX');
  assert.equal(dex.capability, null);
  assert.ok(dex.raw > 0 && dex.raw <= 99);
  assert.ok(dex.shown > lastShown(project(base({ events: activeUntil('2026-11-26', 5, 'programming', 120) }), rules), 'DEX').shown);
});

test('decline: grace, then at most 2 points per week, never below the floor; the Inn pauses it', () => {
  const events = activeUntil('2026-09-30', 120); // active until 30 Sep, then nothing
  const p = project(base({ events, signals: [signal('AGI', 70, '2026-09-01T00:00:00Z')] }), rules);
  const agi = p.snapshots.filter((s) => s.attr === 'AGI');
  const at = (d: string) => agi.find((s) => s.date === d)!;
  const peak = Math.max(...agi.map((s) => s.shown));
  assert.equal(at('2026-10-05').reason.kind, 'held_grace');
  assert.equal(at('2026-10-05').shown, at('2026-09-30').shown, 'no drop in the first 7 days');
  for (let i = 1; i < agi.length; i++) assert.ok(agi[i - 1].shown - agi[i].shown <= 2 / 7 + 1e-9, 'never faster than 2 per 7 days');
  assert.ok(agi.at(-1)!.shown >= 0.6 * peak - 1e-9, 'soft floor');
  const inn = project(base({ events, signals: [signal('AGI', 70, '2026-09-01T00:00:00Z')], innStays: [{ start_date: '2026-10-01', end_date: '2026-11-26' }] }), rules);
  const frozen = inn.snapshots.filter((s) => s.attr === 'AGI' && s.date >= '2026-10-01' && s.date <= '2026-11-26');
  assert.ok(frozen.every((s) => s.shown === frozen[0].shown), 'Inn pauses decline');
  assert.ok(frozen.every((s) => s.reason.inn));
});

test('a worse real measurement can go below the floor (inactivity alone cannot)', () => {
  const events = activeUntil('2026-03-31', 120); // then 240 days of nothing
  const inactiveOnly = project(base({ events, signals: [signal('AGI', 95, '2026-03-01T00:00:00Z')] }), rules).snapshots.filter((s) => s.attr === 'AGI');
  const worse = project(base({ events, signals: [signal('AGI', 95, '2026-03-01T00:00:00Z'), signal('AGI', 5, '2026-03-30T00:00:00Z')] }), rules).snapshots.filter((s) => s.attr === 'AGI');
  const peak = Math.max(...inactiveOnly.map((s) => s.shown));
  assert.ok(inactiveOnly.at(-1)!.shown >= 0.6 * peak - 1e-9, 'inactivity alone stops at the soft floor');
  assert.ok(worse.at(-1)!.shown < 0.6 * Math.max(...worse.map((s) => s.shown)) - 1e-9, 'a real drop in measured ability can go lower');
});

test('at-risk marker appears in the 3 days before the grace period ends', () => {
  const events = activeUntil('2026-11-20', 80);
  const p = project(base({ events, signals: [signal('AGI', 70, '2026-10-01T00:00:00Z')] }), rules);
  const agi = p.snapshots.filter((s) => s.attr === 'AGI');
  const risk = Object.fromEntries(agi.filter((s) => s.date >= '2026-11-21').map((s) => [s.date, s.reason.at_risk]));
  assert.equal(risk['2026-11-22'], false); // 2 days since activity: 5 days of grace left
  assert.equal(risk['2026-11-24'], true);
  assert.equal(risk['2026-11-26'], true);
});

test('explainability: the latest snapshot lists the skills and event ids behind each attribute', () => {
  const events = activeUntil('2026-11-26', 10);
  const ids = new Set(events.map((e) => e.id));
  const agi = lastShown(project(base({ events }), rules), 'AGI');
  const c = agi.reason.contributing!;
  assert.ok(c.length > 0 && c[0].skill === 'running');
  for (const e of c.flatMap((x) => x.events)) assert.ok(ids.has(e.id), `unknown event id ${e.id}`);
});

test('WIL combines habit adherence and sleep rhythm; Inn days are excluded from adherence', () => {
  const checks = (fn: (i: number) => boolean) => Array.from({ length: 30 }, (_, i) => ({ date: dayString(dayNumber(TODAY) - i), passed: fn(i) }));
  const w = (c: ReturnType<typeof checks>, inn: EngineInput['innStays'] = []) => lastShown(project(base({ events: activeUntil('2026-11-26', 3), habitChecks: c, innStays: inn }), rules), 'WIL').raw;
  assert.ok(Math.abs(w(checks(() => true)) - 99 * 0.7 * (30 / 90 > 1 ? 1 : 1)) < 1e-9, 'all checks passed -> adherence 1');
  assert.ok(w(checks((i) => i % 2 === 0)) < w(checks(() => true)));
  const missedDuringInn = checks((i) => i >= 10);
  assert.ok(w(missedDuringInn, [{ start_date: dayString(dayNumber(TODAY) - 9), end_date: TODAY }]) > w(missedDuringInn), 'missed checks inside the Inn do not count');
});

// ---- determinism, versioning, Rule 1 --------------------------------------------------------

test('same input and rules always give the same projection', () => {
  const input = base({ events: activeUntil('2026-11-26', 50), signals: [signal('AGI', 60, '2026-11-01T00:00:00Z')] });
  assert.deepEqual(project(input, rules), project(clone(input), clone(rules)));
});

test('rules v2 (a changed weight) changes every projection built from the same events (recompute)', () => {
  const v2 = clone(rules);
  v2.version = 2;
  v2.skill_attribute_weights.running = { STR: 0.3, AGI: 0.5, VIT: 0.2 };
  validateRules(v2, skillIds);
  const input = base({ events: activeUntil('2026-11-26', 60), signals: [signal('AGI', 60, '2026-11-01T00:00:00Z')] });
  const a = project(input, rules);
  const b = project(input, v2);
  assert.notDeepEqual(lastShown(a, 'AGI').raw, lastShown(b, 'AGI').raw);
  assert.ok(lastShown(b, 'STR').raw > lastShown(a, 'STR').raw);
  assert.deepEqual(a.skills, b.skills, 'XP and levels do not depend on attribute weights');
});

// Seeded generator so a failure is reproducible.
function rng(seed: number) {
  return () => {
    seed |= 0;
    seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

test('PROPERTY: tier C (self-reported) data never changes attributes, skill XP, levels or character level (AGENTS rule 1)', () => {
  const activities = ['running', 'walking', 'cycling', 'strength', 'programming', 'study', 'reading', 'sleep', 'yoga', 'music'];
  for (let seed = 1; seed <= 40; seed++) {
    const rand = rng(seed);
    const pick = <T>(xs: T[]) => xs[Math.floor(rand() * xs.length)];
    const day = () => dayString(dayNumber(TODAY) - Math.floor(rand() * 120));
    const verified: EngineEvent[] = [];
    const m = 5 + Math.floor(rand() * 40);
    for (let i = 0; i < m; i++) {
      const tier = pick<Tier>(['S', 'A', 'B']);
      verified.push(workout(day(), 10 + Math.floor(rand() * 120), pick(activities), tier, { hold_reason: rand() < 0.1 ? 'running_pace' : null, merged: rand() < 0.1, quantity: { duration_min: 20, reviewed: rand() < 0.5 } }));
    }
    const selfReported: EngineEvent[] = [];
    const k = 1 + Math.floor(rand() * 60);
    for (let i = 0; i < k; i++) {
      const kind = pick(['workout', 'mindful', 'steps']);
      selfReported.push({ ...workout(day(), 1 + Math.floor(rand() * 600), pick(activities), 'C', { hold_reason: rand() < 0.1 ? 'steps_per_day' : null, merged: rand() < 0.1 }), kind, quantity: { duration_min: 300, steps: 90000 } });
    }
    const sigs = rand() < 0.5 ? [signal('AGI', Math.floor(rand() * 100), dayString(dayNumber(TODAY) - 20) + 'T00:00:00Z')] : [];
    const without = project(base({ events: verified, signals: sigs }), rules);
    const withC = project(base({ events: [...verified, ...selfReported], signals: sigs }), rules);

    assert.deepEqual(withC.snapshots, without.snapshots, `seed ${seed}: attributes changed`);
    assert.deepEqual(withC.skills.map(({ ghost_xp: _g, ...s }) => s).filter((s) => s.total_xp > 0 || s.verified_xp > 0), without.skills.map(({ ghost_xp: _g, ...s }) => s).filter((s) => s.total_xp > 0 || s.verified_xp > 0), `seed ${seed}: skills changed`);
    assert.equal(withC.character.total_xp, without.character.total_xp, `seed ${seed}: character XP changed`);
    assert.equal(withC.character.level, without.character.level, `seed ${seed}: character level changed`);
    for (const row of withC.ledger.filter((x) => x.tier === 'C')) {
      assert.equal(row.eff_xp, 0);
      assert.equal(row.awarded_xp, 0);
      assert.equal(row.counts_to_attr, false);
    }
  }
});

// ---- tier C must not leak through shared aggregates (sleep nights, per-day caps) -------------

test('LEAK: typed sleep in the same night does not lift the verified night over a threshold', () => {
  const seg = (id: string, from: string, to: string, tier: Tier): EngineEvent => ({ id, kind: 'sleep', activity: 'sleep', start_at: from, end_at: to, quantity: {}, tier, hold_reason: null, merged: false });
  const verifiedOnly = [seg('w', '2026-11-25T16:00:00Z', '2026-11-25T21:00:00Z', 'S')]; // 5 h of watch sleep
  const withTyped = [...verifiedOnly, seg('t', '2026-11-25T21:30:00Z', '2026-11-26T04:30:00Z', 'C')]; // + 7 h typed in the same night
  const a = project(base({ events: verifiedOnly }), rules);
  const b = project(base({ events: withTyped }), rules);
  assert.equal(xpOf(b, 'sleep')!.verified_xp, xpOf(a, 'sleep')!.verified_xp, 'verified sleep XP must not move');
  assert.equal(xpOf(b, 'sleep')!.total_xp, xpOf(a, 'sleep')!.total_xp);
  assert.ok(xpOf(b, 'sleep')!.ghost_xp > 0, 'the typed sleep still shows in the ghost bar');
});

test('LEAK: typed PRs/reviews do not use up the daily cap of verified ones', () => {
  const pr = (id: string, hour: number, tier: Tier): EngineEvent => ({ id, kind: 'pr_merged', activity: 'programming', start_at: `2026-11-26T0${hour}:00:00Z`, end_at: `2026-11-26T0${hour}:05:00Z`, quantity: {}, tier, hold_reason: null, merged: false });
  const real = [1, 2, 3].map((h) => pr(`r${h}`, h + 4, 'A'));
  const typed = [1, 2, 3, 4, 5].map((h) => pr(`t${h}`, h > 3 ? h - 1 : h, 'C')); // earlier in the day than the real ones
  const a = project(base({ events: real }), rules);
  const b = project(base({ events: [...real, ...typed] }), rules);
  assert.equal(xpOf(b, 'programming')!.verified_xp, xpOf(a, 'programming')!.verified_xp);
});


// ---- the numbers on the Breakdown screen reconcile (M3 acceptance) -------------------------------

test('parts reconcile: raw = sum(weight x value) + adjustments, for every attribute', () => {
  const events = [...activeUntil('2026-11-26', 60, 'programming', 120), ...activeUntil('2026-11-26', 40, 'running'), ...activeUntil('2026-11-26', 30, 'sleep', 450)];
  const checks = Array.from({ length: 20 }, (_, i) => ({ date: dayString(dayNumber(TODAY) - i), passed: i % 3 !== 0 }));
  for (const hasWearable of [true, false]) {
    const p = project(base({ events, signals: [signal('AGI', 70, '2026-11-10T00:00:00Z'), signal('VIT', 99, '2026-11-10T00:00:00Z')], habitChecks: checks, hasWearable, credentials: [{ id: 'c1', attr: 'DEX', points: 4, verified_at: '2026-10-01T00:00:00Z', photo_unreviewed: false }] }), rules);
    for (const snap of p.snapshots.filter((s) => s.date === TODAY)) {
      const sum = snap.reason.parts!.reduce((a, x) => a + x.weight * x.value, 0) + snap.reason.adjustments!.reduce((a, x) => a + x.delta, 0);
      assert.ok(Math.abs(sum - snap.raw) < 1e-9, `${snap.attr}: parts ${sum} vs raw ${snap.raw}`);
    }
    if (!hasWearable) assert.ok(lastShown(p, 'VIT').reason.adjustments!.some((a) => a.key === 'wearable_cap'), 'VIT cap is shown as its own line');
  }
  const p = project(base({ events, hasWearable: true, credentials: [{ id: 'c1', attr: 'DEX', points: 4, verified_at: '2026-10-01T00:00:00Z', photo_unreviewed: false }] }), rules);
  assert.ok(lastShown(p, 'DEX').reason.adjustments!.some((a) => a.key === 'credential_bonus' && a.delta === 4));
});

test('event shares add up to E90 and reproduce the effort bar', () => {
  const events = [...activeUntil('2026-11-26', 70, 'running', 50), ...activeUntil('2026-11-20', 30, 'walking', 60)];
  const p = project(base({ events }), rules);
  for (const attr of ['AGI', 'VIT', 'STR']) {
    const snap = lastShown(p, attr);
    const inputs = snap.reason.effort_inputs!;
    const total = snap.reason.contributing!.reduce((a, c) => a + c.e90, 0);
    assert.ok(Math.abs(total - inputs.e90) < 1e-9);
    assert.ok(Math.abs(Math.min(1, Math.sqrt(inputs.e90 / inputs.e_ref)) - snap.effort!) < 1e-9, `${attr}: effort bar follows from the listed events`);
    for (const c of snap.reason.contributing!) assert.ok(Math.abs(c.events.reduce((a, e) => a + e.e90, 0) - c.e90) < c.e90 + 1e-9);
  }
});

test('events older than the 90-day window are not listed as contributing', () => {
  const p = project(base({ events: [workout('2026-06-01', 60, 'running'), workout('2026-11-26', 30, 'running')] }), rules);
  const ids = lastShown(p, 'AGI').reason.contributing!.flatMap((c) => c.events.map((e) => e.id));
  assert.equal(ids.length, 1);
});

test('level bounds come with the projection: floor <= total < next', () => {
  const p = project(base({ events: activeUntil('2026-11-26', 30, 'running', 60) }), rules);
  for (const s of p.skills) {
    assert.ok(s.level_floor_xp <= s.total_xp + 1e-9);
    assert.ok(s.next_level_xp === null || s.total_xp < s.next_level_xp);
  }
  assert.ok(p.character.level_floor_xp <= p.character.total_xp + 1e-9 && p.character.total_xp < p.character.next_level_xp!);
});
