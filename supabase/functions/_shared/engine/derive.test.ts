// Runs the derive step (classes, achievements, patch notes) against a fake database, so the file that
// glues the engine to Supabase is loaded and exercised by CI: a syntax slip there once reached the live
// functions server because nothing in the Node suite imported it.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { derive } from '../derive.ts';
import { dayNumber, dayString, project } from './project.ts';
import type { EngineEvent } from './project.ts';
import type { Rules } from './rules.ts';

const root = new URL('../../../../', import.meta.url);
const rules: Rules = JSON.parse(readFileSync(new URL('config/rules/v1.json', root), 'utf8'));
const catalogs = ['classes', 'achievements', 'patch_notes'].map((name) => ({ name, json: JSON.parse(readFileSync(new URL(`config/${name}.json`, root), 'utf8')) }));

interface Call {
  table: string;
  op: string;
  arg: unknown;
  opts?: unknown;
  filters: [string, string, unknown][];
}

class FakeDb {
  calls: Call[] = [];
  rpcs: { name: string; args: Record<string, unknown> }[] = [];
  tables: Record<string, unknown[]>;
  constructor(tables: Record<string, unknown[]>) {
    this.tables = tables;
  }
  rpc(name: string, args: Record<string, unknown>) {
    this.rpcs.push({ name, args });
    return Promise.resolve({ error: null });
  }
  from(table: string) {
    const call: Call = { table, op: 'select', arg: null, filters: [] };
    const b = {
      select: () => b,
      upsert: (arg: unknown, opts?: unknown) => ((call.op = 'upsert'), (call.arg = arg), (call.opts = opts), b),
      update: (arg: unknown) => ((call.op = 'update'), (call.arg = arg), b),
      eq: (k: string, v: unknown) => (call.filters.push([k, 'eq', v]), b),
      in: (k: string, v: unknown) => (call.filters.push([k, 'in', v]), b),
      is: (k: string, v: unknown) => (call.filters.push([k, 'is', v]), b),
      then: (resolve: (v: unknown) => void) => {
        this.calls.push(call);
        const data = call.op === 'select' ? (this.tables[table] ?? []).filter((r) => call.filters.every(([k, op, v]) => op !== 'in' || (v as unknown[]).includes((r as Record<string, unknown>)[k]))) : null;
        resolve({ data, error: null });
      },
    };
    return b;
  }
  where(table: string, op: string) {
    return this.calls.filter((c) => c.table === table && c.op === op);
  }
}

const TZ = 'Asia/Jakarta';
const TODAY = '2026-11-25'; // a Wednesday
const day = (i: number) => dayString(dayNumber('2026-09-20') + i);
const events: EngineEvent[] = Array.from({ length: 60 }, (_, i) => ({
  id: `r${i}`, kind: 'workout', activity: 'running', start_at: `${day(i)}T01:00:00Z`, end_at: `${day(i)}T02:30:00Z`, quantity: { duration_min: 90 }, tier: 'S', hold_reason: null, merged: false,
}));
const proj = () => project({ tz: TZ, today: TODAY, birthYear: 1996, events, signals: [], tasks: [], innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: [], credentials: [], hasWearable: true }, rules);
const inp = () => ({ userId: 'u1', tz: TZ, today: TODAY, events, signals: [], innStays: [], habits: [], prologueCompleted: true, trainingFinished: false, skillNames: { running: 'Running' } });

test('derive writes classes, achievements (with their titles) and patch notes', async () => {
  const db = new FakeDb({ catalogs, user_achievements: [], trial_results: [], patch_notes: [] });
  await derive(db, rules, proj(), inp());

  assert.equal(db.rpcs.length, 1);
  assert.equal(db.rpcs[0].name, 'apply_classes');
  const states = db.rpcs[0].args.p_states as { class_id: string; rank: number }[];
  assert.ok(states.find((s) => s.class_id === 'runner')!.rank >= 1, 'the runner earned a rank from verified running');

  const ach = db.where('user_achievements', 'upsert')[0].arg as { achievement_id: string; unlocked_on: string }[];
  assert.ok(ach.some((a) => a.achievement_id === 'ms_skill_10' && a.unlocked_on === TODAY));
  assert.ok(ach.some((a) => a.achievement_id === 'tut_prologue'));

  const titles = db.where('user_cosmetics', 'upsert').map((c) => (c.arg as { id: string }).id);
  assert.ok(titles.includes('title:ms_skill_10'));
  assert.ok(titles.includes('title:prologue_complete'), 'the Prologue reuses its existing title');
  assert.ok(!titles.includes('title:tut_prologue'), 'so a person never sees two identical titles');

  const notes = db.where('patch_notes', 'upsert').map((c) => c.arg as { week_start: string; json: { week_start: string } });
  assert.ok(notes.length >= 2);
  assert.ok(notes.every((n) => n.week_start === n.json.week_start));
  assert.ok(notes.every((n) => dayNumber(n.week_start) + 6 + rules.patch_notes.write_after_days <= dayNumber(TODAY)), 'only weeks old enough for late syncs');
  assert.ok(notes.every((n) => (db.where('patch_notes', 'upsert').find((c) => (c.arg as { week_start: string }).week_start === n.week_start)!.opts as { ignoreDuplicates: boolean }).ignoreDuplicates));
});

test('an unopened note is rebuilt from the latest data; an opened note is never touched', async () => {
  const first = new FakeDb({ catalogs, user_achievements: [], trial_results: [], patch_notes: [] });
  await derive(first, rules, proj(), inp());
  const built = first.where('patch_notes', 'upsert').map((c) => c.arg as { week_start: string; json: unknown });
  assert.ok(built.length >= 3);
  const [a, b, c] = built;
  const db = new FakeDb({
    catalogs,
    user_achievements: [],
    trial_results: [],
    patch_notes: [
      { week_start: a.week_start, opened_at: '2026-11-24T00:00:00Z', json: { stale: true } }, // opened: frozen even though it differs
      { week_start: b.week_start, opened_at: null, json: { stale: true } }, // unopened and out of date: rebuilt
      { week_start: c.week_start, opened_at: null, json: JSON.parse(JSON.stringify(c.json)) }, // unopened and current: left alone
    ],
  });
  await derive(db, rules, proj(), inp());
  const updates = db.where('patch_notes', 'update');
  assert.equal(updates.length, 1, 'only the stale, unopened note is rewritten');
  assert.ok(updates[0].filters.some(([k, op, v]) => k === 'week_start' && op === 'eq' && v === b.week_start));
  assert.ok(updates[0].filters.some(([k, op, v]) => k === 'opened_at' && op === 'is' && v === null), 'guarded so a note opened a moment ago keeps what was read');
  assert.ok(!updates.some((u) => u.filters.some(([, , v]) => v === a.week_start)), 'the opened note is not touched');
  const inserted = db.where('patch_notes', 'upsert').map((u) => (u.arg as { week_start: string }).week_start);
  assert.ok(!inserted.includes(a.week_start) && !inserted.includes(b.week_start) && !inserted.includes(c.week_start), 'existing weeks are not re-inserted');
});

test('unlocks are insert-only and a title is granted once', async () => {
  const db = new FakeDb({ catalogs, user_achievements: [{ achievement_id: 'ms_skill_10', unlocked_on: '2026-10-01' }], trial_results: [], patch_notes: [] });
  await derive(db, rules, proj(), inp());
  const ach = (db.where('user_achievements', 'upsert')[0].arg as { achievement_id: string }[]).map((a) => a.achievement_id);
  assert.ok(!ach.includes('ms_skill_10'), 'already unlocked: nothing written, so its date cannot move');
});

test('with no classes catalog there is nothing to derive and nothing is written', async () => {
  const db = new FakeDb({ catalogs: [], user_achievements: [], trial_results: [], patch_notes: [] });
  await derive(db, rules, proj(), inp());
  assert.equal(db.rpcs.length, 0);
  assert.equal(db.calls.filter((c) => c.op !== 'select').length, 0);
});
