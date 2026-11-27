// normalize -> ingest -> project, with manual (user-entered) HealthKit points mixed in.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { ingest } from './ingest.ts';
import { normalizeHealthKit } from './normalize.ts';
import { project } from './project.ts';
import type { EngineEvent } from './project.ts';
import type { Rules } from './rules.ts';
import type { HealthKitPoint, IngestConfig, IngestedEvent } from './types.ts';

const root = new URL('../../../../', import.meta.url);
const read = (p: string) => JSON.parse(readFileSync(new URL(p, root), 'utf8'));
const rules: Rules = read('config/rules/v1.json');
const cfg: IngestConfig = { rules: read('config/rules/v1.json'), whitelist: read('config/source_whitelist.json'), workoutMap: read('config/workout_map.json') };
const TZ = 'Asia/Jakarta';
const WATCH = 'com.apple.health.5F2C3D1A-0000-4000-8000-000000000001';
const TODAY = '2026-11-27';

function rng(seed: number) {
  return () => {
    seed = (seed * 1664525 + 1013904223) >>> 0;
    return seed / 4294967296;
  };
}

/** The full server path for a set of uploaded points, as `ingest` + `recompute` run it. */
function pipeline(points: HealthKitPoint[]) {
  const raw = points.map((p) => normalizeHealthKit(p, cfg)).filter((e) => e !== null);
  const r = ingest(raw, [], cfg, TZ);
  const merged = new Set(r.links.map((l) => l.event));
  const events: EngineEvent[] = r.events.map((e: IngestedEvent) => ({ id: e.ref, kind: e.kind, activity: e.activity, start_at: e.start_at, end_at: e.end_at, quantity: e.quantity, tier: e.tier, hold_reason: e.hold_reason, merged: merged.has(e.ref) }));
  return project({ tz: TZ, today: TODAY, birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true }, rules);
}

test('PROPERTY (end to end): manual HealthKit points never change attributes, skills, levels or character level', () => {
  const types = ['WORKOUT', 'STEPS', 'SLEEP_ASLEEP', 'MINDFULNESS'];
  const workouts = ['RUNNING', 'BIKING', 'TRADITIONAL_STRENGTH_TRAINING', 'YOGA', 'WALKING', 'HIGH_INTENSITY_INTERVAL_TRAINING'];
  for (let seed = 1; seed <= 40; seed++) {
    const rand = rng(seed);
    const point = (id: string, manual: boolean): HealthKitPoint => {
      const type = types[Math.floor(rand() * types.length)];
      const day = 1 + Math.floor(rand() * 25);
      const start = new Date(Date.UTC(2026, 10, day, Math.floor(rand() * 22), 0));
      const mins = type === 'SLEEP_ASLEEP' ? 60 + Math.floor(rand() * 300) : 10 + Math.floor(rand() * (manual ? 600 : 120));
      return {
        uuid: id,
        type,
        value: type === 'STEPS' ? (manual ? 80000 : 3000 + Math.floor(rand() * 9000)) : null,
        unit: null,
        date_from: start.toISOString(),
        date_to: new Date(start.getTime() + mins * 60_000).toISOString(),
        source_id: WATCH,
        recording_method: manual ? 'manual' : 'automatic',
        workout: type === 'WORKOUT' ? { type: workouts[Math.floor(rand() * workouts.length)], distance_m: manual ? 90000 : 1000 + rand() * 9000 } : null,
      };
    };
    const verified = Array.from({ length: 12 + Math.floor(rand() * 20) }, (_, i) => point(`v${i}`, false));
    const typed = Array.from({ length: 5 + Math.floor(rand() * 30) }, (_, i) => point(`m${i}`, true));
    const a = pipeline(verified);
    const b = pipeline([...verified, ...typed]);

    assert.deepEqual(b.snapshots, a.snapshots, `seed ${seed}: attributes changed`);
    const strip = (p: typeof a) => p.skills.map(({ ghost_xp: _g, ...s }) => s).filter((s) => s.total_xp > 0 || s.verified_xp > 0);
    assert.deepEqual(strip(b), strip(a), `seed ${seed}: skills changed`);
    assert.equal(b.character.total_xp, a.character.total_xp, `seed ${seed}: character XP changed`);
    assert.equal(b.character.level, a.character.level, `seed ${seed}: character level changed`);
    assert.ok(b.ledger.filter((x) => x.tier === 'C').every((x) => x.eff_xp === 0 && x.awarded_xp === 0 && !x.counts_to_attr));
  }
});
