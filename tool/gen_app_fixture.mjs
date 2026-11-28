// Writes app/test/fixtures/projection_sample.json: a projection computed by the REAL engine, shaped
// like the rows the app reads from Supabase. Run: node tool/gen_app_fixture.mjs
import { readFileSync, writeFileSync } from 'node:fs';

const root = new URL('../', import.meta.url);
const read = (p) => JSON.parse(readFileSync(new URL(p, root), 'utf8'));
const { project, dayNumber, dayString } = await import(new URL('supabase/functions/_shared/engine/project.ts', root));
const { ingest } = await import(new URL('supabase/functions/_shared/engine/ingest.ts', root));
const { normalizeHealthKit } = await import(new URL('supabase/functions/_shared/engine/normalize.ts', root));
const { automate, dayStats, nightStats } = await import(new URL('supabase/functions/_shared/engine/automation.ts', root));
const { evaluateClasses, skillLevelsByDay } = await import(new URL('supabase/functions/_shared/engine/classes.ts', root));
const { evaluateAchievements } = await import(new URL('supabase/functions/_shared/engine/achievements.ts', root));
const { buildPatchNote, weeksToWrite } = await import(new URL('supabase/functions/_shared/engine/patchnotes.ts', root));

const rules = read('config/rules/v1.json');
const cfg = { rules, whitelist: read('config/source_whitelist.json'), workoutMap: read('config/workout_map.json') };
const skills = read('config/skills.json').skills;
const TZ = 'Asia/Jakarta';
const TODAY = '2026-11-26';
const WATCH = 'com.apple.health.5F2C3D1A-0000-4000-8000-000000000001';

// ---- raw HealthKit points: 45 days of a plausible life --------------------------------------------------
const pts = [];
const at = (dayOffset, hour, minute = 0) => new Date(Date.UTC(2026, 10, 26) + dayOffset * 86_400_000 + hour * 3_600_000 + minute * 60_000);
const add = (uuid, type, from, mins, extra = {}) => pts.push({ uuid, type, value: null, unit: null, date_from: from.toISOString(), date_to: new Date(from.getTime() + mins * 60_000).toISOString(), source_id: WATCH, recording_method: 'automatic', ...extra });
for (let d = -45; d <= -1; d++) {
  if (d % 2 === 0) add(`run${d}`, 'WORKOUT', at(d, 23, 10), 40, { workout: { type: 'RUNNING', distance_m: 7000 } }); // 06:10 Jakarta
  if (d % 3 === 0) add(`lift${d}`, 'WORKOUT', at(d, 10), 50, { workout: { type: 'TRADITIONAL_STRENGTH_TRAINING' } });
  add(`steps${d}`, 'STEPS', at(d - 1, 17), 24 * 60, { value: 6000 + ((d * 37) % 4000), source_id: 'com.apple.health.aggregate' });
  // a night in five stage segments, 22:50 - 06:00 Jakarta
  let t = at(d - 1, 15, 50);
  for (let s = 0; s < 5; s++) { add(`sleep${d}-${s}`, 'SLEEP_ASLEEP', t, 80 + (s % 2) * 10); t = new Date(t.getTime() + (90 + (s % 2) * 10) * 60_000); }
}
// a typed (self-reported) badminton game, a typed duplicate of a run, an impossible run and a proof upgrade candidate
add('typed-badminton', 'WORKOUT', at(-2, 11), 60, { recording_method: 'manual', workout: { type: 'BADMINTON' } });
add('typed-run-dup', 'WORKOUT', at(-2, 23, 20), 30, { recording_method: 'manual', workout: { type: 'RUNNING', distance_m: 5000 } });
add('fast-run', 'WORKOUT', at(-5, 8), 10, { workout: { type: 'RUNNING', distance_m: 9000 } });
add('typed-yoga', 'WORKOUT', at(-1, 9), 45, { recording_method: 'manual', workout: { type: 'YOGA' } });

const raw = pts.map((p) => normalizeHealthKit(p, cfg)).filter(Boolean);
const r = ingest(raw, [], cfg, TZ);

const id = (n) => `e0000000-0000-4000-8000-${String(n).padStart(12, '0')}`;
const events = r.events.map((e, i) => ({ ...e, id: id(i + 1) }));
const idOf = new Map(events.map((e) => [e.ref, e.id]));
const merged = new Map(r.links.map((l) => [idOf.get(l.event), idOf.get(l.merged_into)]));
const proofEvent = events.find((e) => e.external_id === 'typed-yoga');
proofEvent.tier = 'B';
proofEvent.proof_ref = 'https://www.strava.com/activities/123';

const signals = [{ id: 'a0000000-0000-4000-8000-000000000001', attr: 'AGI', kind: 'vo2max', value: 44.1, percentile: 55, measured_at: '2026-11-10T02:00:00Z' }];
const engineEvents = events.map((e) => ({ id: e.id, kind: e.kind, activity: e.activity, start_at: e.start_at, end_at: e.end_at, quantity: e.quantity, tier: e.tier, hold_reason: e.hold_reason, merged: merged.has(e.id) }));
// ---- habits, quests, to-dos ----------------------------------------------------------------------------
const skillNames = Object.fromEntries(skills.map((x) => [x.id, x.name]));
const habits = [
  { id: 'h0000000-0000-4000-8000-000000000001', name: 'Sleep before 23:00', verified: true, rule: { type: 'sleep_before', time: '23:00' }, weekdays: [1, 2, 3, 4, 5, 6, 7], created_on: dayString(dayNumber(TODAY) - 20), archived_at: null },
  { id: 'h0000000-0000-4000-8000-000000000002', name: 'Journal', verified: false, rule: null, weekdays: [1, 2, 3, 4, 5, 6, 7], created_on: dayString(dayNumber(TODAY) - 20), archived_at: null },
];
const todos = [
  { id: 't0000000-0000-4000-8000-000000000001', user_id: 'u-sample', title: 'Call landlord', category: 'life', size: 'M', kind: 'plain', skill_id: null, link_rule: null, due_on: null, done_at: '2026-11-26T03:00:00Z', closed_by_event_id: null, created_at: '2026-11-20T00:00:00Z' },
  { id: 't0000000-0000-4000-8000-000000000002', user_id: 'u-sample', title: 'Renew passport photo', category: 'life', size: 'S', kind: 'plain', skill_id: null, link_rule: null, due_on: '2026-11-29', done_at: null, closed_by_event_id: null, created_at: '2026-11-21T00:00:00Z' },
  { id: 't0000000-0000-4000-8000-000000000003', user_id: 'u-sample', title: 'Ship login feature', category: 'build', size: 'L', kind: 'linked', skill_id: 'programming', link_rule: { kind: 'pr_merged' }, due_on: null, done_at: null, closed_by_event_id: null, created_at: '2026-11-22T00:00:00Z' },
];
const auto = automate({ tz: TZ, today: TODAY, events: engineEvents, habits: habits.map((h) => ({ ...h, archived: false })), storedChecks: [], todos, quests: [], attrShown: { STR: 27, AGI: 53, VIT: 30, INT: 0, DEX: 0, WIL: 30 }, focusGoals: [], skillNames }, rules);
const questRows = auto.newQuests.map((q, i) => ({ ...q, id: `q0000000-0000-4000-8000-${String(i + 1).padStart(12, '0')}`, progress: 0, status: 'open', completed_on: null }));
const auto2 = automate({ tz: TZ, today: TODAY, events: engineEvents, habits: habits.map((h) => ({ ...h, archived: false })), storedChecks: [], todos, quests: questRows, attrShown: {}, focusGoals: [], skillNames }, rules);
for (const u of auto2.questUpdates) Object.assign(questRows.find((q) => q.id === u.id), u);
const checks = auto.habitChecks.map((c) => ({ ...c, source: 'auto' }));
checks.push({ habit_id: habits[1].id, date: dayString(dayNumber(TODAY) - 1), passed: true, source: 'manual' });
const p = project({ tz: TZ, today: TODAY, birthYear: 1996, events: engineEvents, signals, tasks: todos.filter((t) => t.done_at).map((t) => ({ id: t.id, completed_at: t.done_at, kind: t.kind, size: t.size, skill_id: t.skill_id })), innStays: [], prologueCompletedAt: null, restedGrants: [], habitChecks: auto.verifiedChecks, credentials: [], hasWearable: true }, rules);

// ---- classes, achievements and patch notes: computed by the real engine from the same projection -----------------
const classCfg = read('config/classes.json');
const families = classCfg.families.map((f) => ({ id: f.id, attrs: f.attrs }));
const classDefs = classCfg.families.flatMap((f) => f.classes.map((c) => ({ id: c.id, name: c.name, family: f.id, skill: c.skill })));
const classStates = evaluateClasses({ snapshots: p.snapshots, ledger: p.ledger, innStays: [], families, classes: classDefs }, rules);
const achCatalog = read('config/achievements.json');
const earnedIds = evaluateAchievements(achCatalog.achievements, {
  skillLevels: p.skills.map((x) => x.level), characterLevel: p.character.level, characterXp: p.character.total_xp, vo2Percentiles: signals.filter((x) => x.kind === 'vo2max').map((x) => x.percentile),
  stats: dayStats(engineEvents, TZ, rules), nights: nightStats(engineEvents, TZ, rules), habits, trials: [], prologueCompleted: true, trainingFinished: false, snapshots: p.snapshots, innStays: [],
}, rules);
const levels = skillLevelsByDay(p.ledger, [...new Set(p.snapshots.map((x) => x.date))].sort(), rules);
const content = read('config/patch_notes.json');
const firstDay = p.snapshots.reduce((m, x) => (x.date < m ? x.date : m), p.snapshots[0].date);
const className = new Map(classDefs.map((c) => [c.id, c.name]));
const patchRows = weeksToWrite(TODAY, firstDay, new Set(), 3).reverse().map((weekStart, i) => ({
  week_start: weekStart,
  opened_at: i === 1 ? '2026-11-24T05:00:00Z' : null,
  json: buildPatchNote({
    weekStart, snapshots: p.snapshots, skillLevels: levels, skillNames, signals, innDays: new Set(), content,
    classEvents: classStates.map((c) => ({ class_id: c.class_id, class_name: className.get(c.class_id), rank_name: c.rank > 0 && c.kind === 'ranked' ? rules.classes.ranks[c.rank - 1].name : null, events: c.history })),
    achievements: earnedIds.map((id) => ({ id, name: achCatalog.achievements.find((a) => a.id === id).name, unlocked_on: TODAY })),
  }, rules),
}));

const sinceSnap = dayString(dayNumber(TODAY) - 35);
const out = {
  user_id: 'u-sample',
  display_name: 'Rachman',
  projected_at: '2026-11-26T09:00:00Z',
  rules_version: 1,
  rules,
  character: { ...p.character },
  catalog: skills.map(({ id, name, family }) => ({ id, name, family })),
  user_skills: p.skills,
  attribute_snapshots: p.snapshots.filter((s) => s.date >= sinceSnap),
  capability_signals: signals,
  sources: [{ id: 's0000000-0000-4000-8000-000000000001', kind: 'healthkit', status: 'connected', last_sync_at: '2026-11-26T08:55:00Z' }],
  events: events.map((e) => ({
    id: e.id, kind: e.kind, activity: e.activity, start_at: e.start_at, end_at: e.end_at, quantity: e.quantity, tier: e.tier, hold_reason: e.hold_reason,
    proof_ref: e.proof_ref ?? null, sources: { kind: 'healthkit' }, event_links: merged.has(e.id) ? { merged_into_event_id: merged.get(e.id) } : null,
  })),
  profile: { display_name: 'Rachman', avatar: { color: 2 }, focus_goals: ['AGI', 'DEX'], target_class_id: 'builder', main_class_id: null, displayed_title: null },
  state: { prologue_completed_at: '2026-11-20T03:00:00Z', training_started_at: '2026-11-20T03:10:00Z', training_before: { STR: 20, AGI: 40, VIT: 25, INT: 0, DEX: 0, WIL: 10 }, training_finished_at: null, training_dismissed_at: null },
  training_progress: [{ chapter: 1, status: 'cleared' }, { chapter: 4, status: 'cleared' }],
  cosmetics: [{ id: 'title:prologue_complete', kind: 'title' }, { id: 'frame:founding', kind: 'frame' }, { id: 'badge:autopilot', kind: 'badge' }, ...earnedIds.map((id) => achCatalog.achievements.find((a) => a.id === id).title ?? `title:${id}`).filter((t) => t !== 'title:prologue_complete').map((id) => ({ id, kind: 'title' }))],
  user_classes: classStates.map((c) => ({ class_id: c.class_id, family: c.family, kind: c.kind, rank: c.rank, dormant: c.dormant, dormant_since: c.dormant_since, held_since: c.held_since, rank_since: c.rank_since, history: c.history })),
  user_achievements: earnedIds.map((id) => ({ achievement_id: id, unlocked_on: TODAY })),
  achievement_catalog: achCatalog,
  patch_notes: patchRows,
  classes: read('config/classes.json'),
  habits,
  habit_checks: checks.filter((c) => c.date >= sinceSnap),
  quests: questRows,
  todos,
  xp_ledger: p.ledger.map((l) => ({ event_id: l.event_id, skill_id: l.skill_id, day: l.day, eff_xp: l.eff_xp, awarded_xp: l.awarded_xp, ghost_xp: l.ghost_xp })),
};
writeFileSync(new URL('app/test/fixtures/projection_sample.json', root), JSON.stringify(out));
console.log('classes', classStates.filter((c) => c.rank > 0).map((c) => `${c.class_id}:${c.rank}${c.dormant ? '(dormant)' : ''}`).join(' '), '| achievements', earnedIds.join(','), '| notes', patchRows.map((n) => `${n.week_start}${n.json.quiet ? '(quiet)' : ''}`).join(' '));
console.log(`events ${out.events.length}, ledger ${out.xp_ledger.length}, snapshots ${out.attribute_snapshots.length}, char level ${p.character.level}`);
console.log(Object.fromEntries(p.snapshots.filter((s) => s.date === TODAY).map((s) => [s.attr, `${s.shown.toFixed(1)} (${s.reason.kind})`])));
