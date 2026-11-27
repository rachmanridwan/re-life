// A realistic year must project well inside an Edge Function CPU budget (hosted limits are a few
// seconds of CPU per request). This is a regression guard, not a benchmark.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { dayNumber, dayString, project } from './project.ts';
import type { EngineEvent } from './project.ts';
import type { Rules } from './rules.ts';

const rules: Rules = JSON.parse(readFileSync(new URL('../../../../config/rules/v1.json', import.meta.url), 'utf8'));

test('a year with ~10 sleep stages per night, steps, workouts and heart-rate metrics projects quickly', () => {
  const events: EngineEvent[] = [];
  const today = '2026-11-27';
  let id = 0;
  const push = (kind: string, activity: string | null, start: number, mins: number, q: EngineEvent['quantity']) =>
    events.push({ id: `e${++id}`, kind, activity, start_at: new Date(start).toISOString(), end_at: new Date(start + mins * 60_000).toISOString(), quantity: q, tier: 'S', hold_reason: null, merged: false });
  for (let d = 365; d >= 1; d--) {
    const day0 = dayNumber(today) * 86_400_000 - d * 86_400_000;
    let t = day0 - 2 * 3_600_000; // asleep from ~22:00 UTC (05:00 Jakarta... close enough for load)
    for (let s = 0; s < 10; s++) {
      push('sleep', 'sleep', t, 40, {});
      t += 45 * 60_000;
    }
    push('steps', 'walking', day0, 1440, { steps: 4000 + (d % 7) * 1500 });
    push('workout', d % 3 === 0 ? 'running' : 'strength', day0 + 9 * 3_600_000, 45, { duration_min: 45 });
    if (d % 2 === 0) push('workout', 'programming', day0 + 12 * 3_600_000, 90, { duration_min: 90 });
    push('metric', null, day0 + 3_600_000, 1, { metric: 'RESTING_HEART_RATE', value: 55 });
  }
  const t0 = performance.now();
  const p = project(
    { tz: 'Asia/Jakarta', today, birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true },
    rules,
  );
  const ms = performance.now() - t0;
  console.log(`  ${events.length} events, ${p.ledger.length} ledger rows, ${p.snapshots.length} snapshots in ${ms.toFixed(0)} ms`);
  assert.ok(p.snapshots.length >= 365 * 6);
  assert.ok(ms < 2000, `projection took ${ms.toFixed(0)} ms`);
  assert.equal(p.snapshots.at(-1)!.date, dayString(dayNumber(today)));
});
