import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { dedupe, overlapRatio } from './dedupe.ts';
import { applyHolds, localDay } from './holds.ts';
import { ingest, refOf } from './ingest.ts';
import { normalizeHealthKit } from './normalize.ts';
import { assignTier, isWhitelisted } from './tier.ts';
import type { HealthKitPoint, IngestConfig, IngestedEvent, RawEvent } from './types.ts';

const cfgDir = new URL('../../../../config/', import.meta.url);
const read = (p: string) => JSON.parse(readFileSync(new URL(p, cfgDir), 'utf8'));
const cfg: IngestConfig = {
  rules: read('rules/v1.json'),
  whitelist: read('source_whitelist.json'),
  workoutMap: read('workout_map.json'),
};
const TZ = 'Asia/Jakarta';
const WATCH = 'com.apple.health.5F2C3D1A-0000-4000-8000-000000000001';

function hk(over: Partial<HealthKitPoint>): HealthKitPoint {
  return {
    uuid: 'u1',
    type: 'WORKOUT',
    value: null,
    unit: null,
    date_from: '2026-11-20T00:00:00Z',
    date_to: '2026-11-20T00:45:00Z',
    source_id: WATCH,
    recording_method: 'automatic',
    workout: { type: 'RUNNING', distance_m: 7000, avg_hr: 150 },
    ...over,
  };
}

function ev(over: Partial<RawEvent>): RawEvent {
  return {
    external_id: 'e1',
    source_kind: 'healthkit',
    kind: 'workout',
    activity: 'running',
    start_at: '2026-11-20T00:00:00Z',
    end_at: '2026-11-20T00:45:00Z',
    quantity: { duration_min: 45, distance_km: 7 },
    was_user_entered: false,
    source_bundle: WATCH,
    device: null,
    ...over,
  };
}

// ---- tiers (GAME_DESIGN §3) -------------------------------------------------------------

test('tier: watch workout is S, manual entry is C, unknown source is C', () => {
  assert.equal(assignTier(ev({}), cfg.whitelist), 'S');
  assert.equal(assignTier(ev({ was_user_entered: true }), cfg.whitelist), 'C');
  assert.equal(assignTier(ev({ source_bundle: 'com.example.sketchy' }), cfg.whitelist), 'C');
  assert.equal(assignTier(ev({ source_bundle: null }), cfg.whitelist), 'C');
});

test('tier: a whitelisted source never rescues a user-entered sample', () => {
  for (const bundle of [WATCH, ...cfg.whitelist.bundle_ids]) {
    assert.equal(assignTier(ev({ was_user_entered: true, source_bundle: bundle }), cfg.whitelist), 'C', bundle);
  }
});

test('tier: platforms are A, proof is B, manual is C', () => {
  assert.equal(assignTier(ev({ source_kind: 'github', source_bundle: null }), cfg.whitelist), 'A');
  assert.equal(assignTier(ev({ source_kind: 'wakatime', source_bundle: null }), cfg.whitelist), 'A');
  assert.equal(assignTier(ev({ source_kind: 'strava', source_bundle: null }), cfg.whitelist), 'A');
  assert.equal(assignTier(ev({ source_kind: 'proof', source_bundle: null }), cfg.whitelist), 'B');
  assert.equal(assignTier(ev({ source_kind: 'manual', source_bundle: null }), cfg.whitelist), 'C');
});

test('whitelist: prefix and exact ids, look-alikes rejected', () => {
  assert.ok(isWhitelisted('com.apple.health.ABC', cfg.whitelist));
  assert.ok(isWhitelisted('com.garmin.connect.mobile', cfg.whitelist));
  assert.ok(!isWhitelisted('com.apple.healthy', cfg.whitelist));
  assert.ok(!isWhitelisted('evil.com.apple.health.x', cfg.whitelist));
});

// ---- normalization ----------------------------------------------------------------------

test('normalize: workout maps to a skill and carries distance and duration', () => {
  const e = normalizeHealthKit(hk({}), cfg)!;
  assert.equal(e.activity, 'running');
  assert.equal(e.kind, 'workout');
  assert.equal(e.quantity.duration_min, 45);
  assert.equal(e.quantity.distance_km, 7);
  assert.equal(e.was_user_entered, false);
});

test('normalize: recording_method manual becomes was_user_entered', () => {
  assert.equal(normalizeHealthKit(hk({ recording_method: 'manual' }), cfg)!.was_user_entered, true);
});

test('normalize: unmapped and unknown workout types are held, not credited', () => {
  assert.equal(normalizeHealthKit(hk({ workout: { type: 'GOLF' } }), cfg)!.hold_reason, 'unmapped_activity');
  assert.equal(normalizeHealthKit(hk({ workout: { type: 'NOT_A_REAL_TYPE' } }), cfg)!.hold_reason, 'unmapped_activity');
  assert.equal(normalizeHealthKit(hk({ workout: { type: 'constructor' } }), cfg)!.hold_reason, 'unmapped_activity');
});

test('normalize: steps, sleep, mindful, metrics; other types ignored', () => {
  assert.deepEqual(normalizeHealthKit(hk({ type: 'STEPS', value: 4200.4, workout: null }), cfg)!.quantity, { steps: 4200 });
  assert.equal(normalizeHealthKit(hk({ type: 'SLEEP_ASLEEP', workout: null, date_to: '2026-11-20T07:30:00Z' }), cfg)!.quantity.duration_min, 450);
  assert.equal(normalizeHealthKit(hk({ type: 'MINDFULNESS', workout: null }), cfg)!.activity, 'mindfulness');
  const m = normalizeHealthKit(hk({ type: 'RESTING_HEART_RATE', value: 55, unit: 'BEATS_PER_MINUTE', workout: null }), cfg)!;
  assert.equal(m.kind, 'metric');
  assert.equal(m.activity, null);
  assert.equal(normalizeHealthKit(hk({ type: 'BLOOD_GLUCOSE', workout: null }), cfg), null);
});

test('every workout_map target is a known skill', () => {
  const skills = new Set(read('skills.json').skills.map((s: { id: string }) => s.id));
  for (const [t, skill] of Object.entries(cfg.workoutMap.map)) {
    assert.ok(skill === null || skills.has(skill), `${t} -> ${skill}`);
  }
});

test('rules skill_attribute_weights: keys are exactly the skill ids and every row sums to 1.0', () => {
  const ids = read('skills.json').skills.map((s: { id: string }) => s.id).sort();
  const weights = cfg.rules as unknown as { skill_attribute_weights: Record<string, Record<string, number>> };
  assert.deepEqual(Object.keys(weights.skill_attribute_weights).sort(), ids);
  for (const [skill, row] of Object.entries(weights.skill_attribute_weights)) {
    const sum = Object.values(row).reduce((a, b) => a + b, 0);
    assert.ok(Math.abs(sum - 1) < 1e-9, skill);
  }
});

// ---- dedupe (acceptance: duplicate workouts from two sources are merged) -----------------

test('ingest: the same run from Watch and Strava is merged; Strava (A) vs Watch (S): S wins', () => {
  const watch = ev({ external_id: 'w1' });
  const strava = ev({ external_id: 's1', source_kind: 'strava', source_bundle: null, start_at: '2026-11-20T00:01:00Z', end_at: '2026-11-20T00:46:00Z' });
  const r = ingest([strava, watch], [], cfg, TZ);
  assert.equal(r.links.length, 1);
  assert.deepEqual(r.links[0], { event: 'strava:s1', merged_into: 'healthkit:w1' });
  assert.equal(r.events.length, 2); // both stored, one linked
});

test('ingest: result does not depend on input order', () => {
  const a = ev({ external_id: 'a' });
  const b = ev({ external_id: 'b', source_kind: 'strava', source_bundle: null });
  const c = ev({ external_id: 'c', source_bundle: 'com.example.other' });
  const one = ingest([a, b, c], [], cfg, TZ);
  const two = ingest([c, b, a], [], cfg, TZ);
  assert.deepEqual(one.links, two.links);
});

test('ingest: manual entry of the same run is merged away and never outranks sensor data', () => {
  const watch = ev({ external_id: 'w1' });
  const typed = ev({ external_id: 'm1', was_user_entered: true, quantity: { duration_min: 45, distance_km: 7, extra: 1, more: 2 } });
  const r = ingest([typed, watch], [], cfg, TZ);
  assert.deepEqual(r.links, [{ event: 'healthkit:m1', merged_into: 'healthkit:w1' }]);
  assert.equal(r.events.find((e) => e.external_id === 'm1')!.tier, 'C');
});

test('ingest: a new higher-tier event supersedes a stored lower-tier one', () => {
  const stored = { ...ev({ external_id: 'old', was_user_entered: true }), ref: 'healthkit:old', tier: 'C', hold_reason: null } as IngestedEvent;
  const r = ingest([ev({ external_id: 'new' })], [stored], cfg, TZ);
  assert.deepEqual(r.links, [{ event: 'healthkit:old', merged_into: 'healthkit:new' }]);
});

test('ingest: resending a known event is a no-op', () => {
  const first = ingest([ev({})], [], cfg, TZ);
  const again = ingest([ev({})], first.events, cfg, TZ);
  assert.equal(again.events.length, 0);
  assert.equal(again.links.length, 0);
});

test('dedupe: different activities and non-overlapping times are not merged', () => {
  const mk = (id: string, activity: string, s: string, e: string) => ({ ...ev({ external_id: id, activity, start_at: s, end_at: e }), ref: id, tier: 'S', hold_reason: null }) as IngestedEvent;
  const { links } = dedupe(
    [
      mk('run', 'running', '2026-11-20T00:00:00Z', '2026-11-20T01:00:00Z'),
      mk('ride', 'cycling', '2026-11-20T00:00:00Z', '2026-11-20T01:00:00Z'),
      mk('later', 'running', '2026-11-20T02:00:00Z', '2026-11-20T03:00:00Z'),
    ],
    0.5,
  );
  assert.equal(links.length, 0);
});

test('overlap ratio is measured against the shorter event; threshold comes from rules', () => {
  const mk = (s: string, e: string) => ({ ...ev({ start_at: s, end_at: e }), ref: s, tier: 'S', hold_reason: null }) as IngestedEvent;
  const long = mk('2026-11-20T00:00:00Z', '2026-11-20T02:00:00Z');
  const inside = mk('2026-11-20T00:30:00Z', '2026-11-20T01:00:00Z');
  assert.equal(overlapRatio(long, inside), 1);
  const half = mk('2026-11-20T01:45:00Z', '2026-11-20T02:15:00Z'); // 15 of 30 min overlap
  assert.equal(overlapRatio(long, half), 0.5);
  assert.equal(cfg.rules.dedupe.min_overlap, 0.5);
});

// ---- plausibility holds (GAME_DESIGN §4) -------------------------------------------------

function hold(events: RawEvent[]): IngestedEvent[] {
  return ingest(events, [], cfg, TZ).events;
}

test('holds: impossible running pace (< 2:50/km over > 1 km) is held', () => {
  const [fast] = hold([ev({ end_at: '2026-11-20T00:20:00Z', quantity: { duration_min: 20, distance_km: 8 } })]); // 2:30/km
  assert.equal(fast.hold_reason, 'running_pace');
  const [ok] = hold([ev({ external_id: 'ok', end_at: '2026-11-20T00:30:00Z', quantity: { duration_min: 30, distance_km: 8 } })]); // 3:45/km
  assert.equal(ok.hold_reason, null);
  const [sprint] = hold([ev({ external_id: 'sp', end_at: '2026-11-20T00:02:00Z', quantity: { duration_min: 2, distance_km: 0.9 } })]);
  assert.equal(sprint.hold_reason, null); // not over 1 km
});

test('holds: cycling above 60 km/h is held', () => {
  const [e] = hold([ev({ activity: 'cycling', end_at: '2026-11-20T01:00:00Z', quantity: { duration_min: 60, distance_km: 70 } })]);
  assert.equal(e.hold_reason, 'cycling_speed');
});

test('holds: more than 60,000 steps in a local day holds that day', () => {
  const steps = (id: string, n: number, from: string, to: string) => ev({ external_id: id, kind: 'steps', activity: 'walking', start_at: from, end_at: to, quantity: { steps: n } });
  const r = hold([steps('a', 35000, '2026-11-20T01:00:00Z', '2026-11-20T05:00:00Z'), steps('b', 30000, '2026-11-20T06:00:00Z', '2026-11-20T10:00:00Z')]);
  assert.deepEqual(r.map((e) => e.hold_reason), ['steps_per_day', 'steps_per_day']);
  const fine = hold([steps('c', 20000, '2026-11-20T01:00:00Z', '2026-11-20T05:00:00Z')]);
  assert.equal(fine[0].hold_reason, null);
});

test('holds: the day boundary follows the user time zone', () => {
  // 17:30Z on the 20th is 00:30 on the 21st in Jakarta (UTC+7).
  assert.equal(localDay('2026-11-20T17:30:00Z', 'Asia/Jakarta'), '2026-11-21');
  assert.equal(localDay('2026-11-20T17:30:00Z', 'UTC'), '2026-11-20');
});

test('holds: more than 10 h of one skill in a day is held; mixed skills are not', () => {
  const study = (id: string, from: string, to: string) => ev({ external_id: id, kind: 'workout', activity: 'strength', start_at: from, end_at: to, quantity: {} });
  const r = hold([study('a', '2026-11-20T00:00:00Z', '2026-11-20T06:00:00Z'), study('b', '2026-11-20T07:00:00Z', '2026-11-20T12:00:00Z')]);
  assert.deepEqual(r.map((e) => e.hold_reason), ['skill_hours_per_day', 'skill_hours_per_day']);
});

test('holds: zone 4+ claimed without heart rate is held', () => {
  const [e] = hold([ev({ quantity: { duration_min: 45, claimed_zone: 4, avg_hr: null } })]);
  assert.equal(e.hold_reason, 'zone4_without_hr');
  const [ok] = hold([ev({ external_id: 'ok', quantity: { duration_min: 45, claimed_zone: 4, avg_hr: 170 } })]);
  assert.equal(ok.hold_reason, null);
});

test('holds read thresholds from rules, not constants', () => {
  const tight = { ...cfg.rules, plausibility_holds: { ...cfg.rules.plausibility_holds, running_pace_min_sec_per_km: 400 } };
  const fresh = [{ ...ev({}), ref: 'x', tier: 'S', hold_reason: null }] as IngestedEvent[]; // 6:25/km
  assert.equal(applyHolds(fresh, tight, TZ)[0].hold_reason, 'running_pace');
  assert.equal(applyHolds(fresh, cfg.rules, TZ)[0].hold_reason, null);
});

test('merged duplicates do not double count toward a hold', () => {
  const a = ev({ external_id: 'a', activity: 'strength', start_at: '2026-11-20T00:00:00Z', end_at: '2026-11-20T06:00:00Z', quantity: {} });
  const dupe = ev({ external_id: 'b', source_kind: 'strava', source_bundle: null, activity: 'strength', start_at: '2026-11-20T00:00:00Z', end_at: '2026-11-20T06:00:00Z', quantity: {} });
  const r = ingest([a, dupe], [], cfg, TZ);
  assert.ok(r.events.every((e) => e.hold_reason === null)); // 6 h, not 12 h
});

test('refOf is source:external_id', () => {
  assert.equal(refOf({ source_kind: 'github', external_id: 'pr-1' }), 'github:pr-1');
});

// ---- tier C must not influence holds or merges of verified events ---------------------------

test('LEAK: typed steps and hours do not trigger holds on verified events', () => {
  const steps = (id: string, n: number, bundle: string, manual = false) => ev({ external_id: id, kind: 'steps', activity: 'walking', start_at: '2026-11-20T01:00:00Z', end_at: '2026-11-20T10:00:00Z', quantity: { steps: n }, was_user_entered: manual, source_bundle: bundle });
  const real = ingest([steps('real', 20000, WATCH)], [], cfg, TZ).events[0];
  assert.equal(real.hold_reason, null);
  const mixed = ingest([steps('real', 20000, WATCH), steps('typed', 55000, WATCH, true)], [], cfg, TZ).events.find((e) => e.external_id === 'real')!;
  assert.equal(mixed.hold_reason, null, 'typed steps must not push a verified day over the limit');

  const lift = (id: string, h: number, manual: boolean) => ev({ external_id: id, activity: 'strength', start_at: `2026-11-21T0${h}:00:00Z`, end_at: `2026-11-21T0${h + 1}:00:00Z`, quantity: {}, was_user_entered: manual });
  const typedLong = ev({ external_id: 'typed11h', activity: 'strength', start_at: '2026-11-21T12:00:00Z', end_at: '2026-11-21T23:00:00Z', quantity: {}, was_user_entered: true });
  const r = ingest([lift('a', 1, false), lift('b', 3, false), typedLong], [], cfg, TZ);
  assert.equal(r.events.find((e) => e.external_id === 'a')!.hold_reason, null);
  assert.equal(r.events.find((e) => e.external_id === 'b')!.hold_reason, null);
});

test('PROPERTY: adding tier-C raw points never changes the verified events\' holds or links', () => {
  const rand = (() => { let s = 7; return () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296); })();
  const acts = ['running', 'cycling', 'strength', 'walking', 'yoga'];
  for (let round = 0; round < 60; round++) {
    const verified: RawEvent[] = [];
    for (let i = 0; i < 6; i++) {
      const day = 10 + Math.floor(rand() * 5);
      const hour = Math.floor(rand() * 20);
      const mins = 20 + Math.floor(rand() * 180);
      const start = new Date(Date.UTC(2026, 10, day, hour)).toISOString();
      verified.push(ev({ external_id: `v${i}`, activity: acts[Math.floor(rand() * acts.length)], start_at: start, end_at: new Date(Date.parse(start) + mins * 60_000).toISOString(), quantity: { duration_min: mins, distance_km: rand() * 10 } }));
    }
    const typed: RawEvent[] = [];
    for (let i = 0; i < 8; i++) {
      const day = 10 + Math.floor(rand() * 5);
      const hour = Math.floor(rand() * 20);
      const mins = 30 + Math.floor(rand() * 700);
      const start = new Date(Date.UTC(2026, 10, day, hour)).toISOString();
      const steps = rand() < 0.4;
      typed.push(ev({ external_id: `t${i}`, was_user_entered: true, kind: steps ? 'steps' : 'workout', activity: steps ? 'walking' : acts[Math.floor(rand() * acts.length)], start_at: start, end_at: new Date(Date.parse(start) + mins * 60_000).toISOString(), quantity: steps ? { steps: 90000 } : { duration_min: mins, distance_km: 90, claimed_zone: 5 } }));
    }
    const a = ingest(verified, [], cfg, TZ);
    const b = ingest([...verified, ...typed], [], cfg, TZ);
    const pick = (r: typeof a) => r.events.filter((e) => e.external_id.startsWith('v')).map((e) => [e.external_id, e.tier, e.hold_reason]);
    assert.deepEqual(pick(b), pick(a), `round ${round}: verified holds changed`);
    assert.deepEqual(b.links.filter((l) => l.merged_into.startsWith('healthkit:v') && l.event.startsWith('healthkit:v')), a.links, `round ${round}: verified merges changed`);
  }
});
