// Everything that is derived from a finished projection and written beside it: class ranks, achievements
// and the weekly patch notes. Called by recomputeUser after apply_projection. None of it feeds back into
// XP, attributes or levels (AGENTS rule 4), and all of it reads only what the verified projection holds.
import { evaluateAchievements } from './engine/achievements.ts';
import type { AchievementDef } from './engine/achievements.ts';
import { dayStats, nightStats } from './engine/automation.ts';
import type { HabitDef } from './engine/automation.ts';
import { evaluateClasses, skillLevelsByDay } from './engine/classes.ts';
import type { ClassDef, ClassState, FamilyDef } from './engine/classes.ts';
import { buildPatchNote, weeksToWrite } from './engine/patchnotes.ts';
import type { PatchContent } from './engine/patchnotes.ts';
import type { CapabilitySignal, EngineEvent, Projection } from './engine/project.ts';
import type { AttrCode, Rules } from './engine/rules.ts';
import { grantCosmetic } from './grants.ts';

// deno-lint-ignore no-explicit-any
type Db = any;

/** JSON with sorted keys: jsonb returns keys in its own order, so plain stringify cannot compare. */
function canon(x: unknown): string {
  if (Array.isArray(x)) return `[${x.map(canon).join(',')}]`;
  if (x && typeof x === 'object') return `{${Object.keys(x).sort().map((k) => `${JSON.stringify(k)}:${canon((x as Record<string, unknown>)[k])}`).join(',')}}`;
  return JSON.stringify(x) ?? 'null';
}

export interface DeriveInput {
  userId: string;
  tz: string;
  today: string;
  events: EngineEvent[];
  signals: CapabilitySignal[];
  innStays: { start_date: string; end_date: string }[];
  habits: Pick<HabitDef, 'verified'>[];
  prologueCompleted: boolean;
  trainingFinished: boolean;
  skillNames: Record<string, string>;
}

interface ClassCatalog {
  families: { id: string; attrs: AttrCode[]; classes: { id: string; name: string; skill: string | null }[] }[];
}

export async function derive(db: Db, rules: Rules, p: Projection, inp: DeriveInput): Promise<void> {
  const { data: cats } = await db.from('catalogs').select('name, json').in('name', ['classes', 'achievements', 'patch_notes']);
  const cat = (name: string) => (cats ?? []).find((c: { name: string }) => c.name === name)?.json;
  const classCat = cat('classes') as ClassCatalog | undefined;
  const achCat = (cat('achievements') as { achievements: AchievementDef[] } | undefined)?.achievements ?? [];
  const content = (cat('patch_notes') as PatchContent | undefined) ?? { releases: [], known_issues: [] };
  if (!classCat) return;

  // ---- classes
  const families: FamilyDef[] = classCat.families.map((f) => ({ id: f.id, attrs: f.attrs }));
  const classes: ClassDef[] = classCat.families.flatMap((f) => f.classes.map((c) => ({ id: c.id, name: c.name, family: f.id, skill: c.skill })));
  const states: ClassState[] = evaluateClasses({ snapshots: p.snapshots, ledger: p.ledger, innStays: inp.innStays, families, classes }, rules);
  const { error: classErr } = await db.rpc('apply_classes', {
    p_user: inp.userId,
    p_states: states.map((s) => ({ class_id: s.class_id, family: s.family, kind: s.kind, rank: s.rank, dormant: s.dormant, dormant_since: s.dormant_since, held_since: s.held_since, rank_since: s.rank_since, history: s.history })),
  });
  if (classErr) throw new Error('write_failed');

  // ---- achievements (insert-only)
  const [{ data: have }, { data: trialRows }] = await Promise.all([
    db.from('user_achievements').select('achievement_id, unlocked_on').eq('user_id', inp.userId),
    db.from('trial_results').select('trial, value, taken_at').eq('user_id', inp.userId),
  ]);
  const stats = dayStats(inp.events, inp.tz, rules);
  const nights = nightStats(inp.events, inp.tz, rules);
  const earnedNow = evaluateAchievements(
    achCat,
    {
      skillLevels: p.skills.map((s) => s.level),
      characterLevel: p.character.level,
      characterXp: p.character.total_xp,
      vo2Percentiles: inp.signals.filter((s) => s.kind === 'vo2max').map((s) => s.percentile),
      stats,
      nights,
      habits: inp.habits,
      trials: (trialRows ?? []) as { trial: string; value: number; taken_at: string }[],
      prologueCompleted: inp.prologueCompleted,
      trainingFinished: inp.trainingFinished,
      snapshots: p.snapshots,
      innStays: inp.innStays,
    },
    rules,
  );
  const known = new Map<string, string>((have ?? []).map((a: { achievement_id: string; unlocked_on: string }) => [a.achievement_id, a.unlocked_on]));
  const fresh = earnedNow.filter((id) => !known.has(id));
  if (fresh.length) {
    const { error } = await db.from('user_achievements').upsert(
      fresh.map((id) => ({ user_id: inp.userId, achievement_id: id, unlocked_on: inp.today })),
      { onConflict: 'user_id,achievement_id', ignoreDuplicates: true },
    );
    if (error) throw new Error('write_failed');
    for (const id of fresh) {
      known.set(id, inp.today);
      await grantCosmetic(db, inp.userId, achCat.find((a) => a.id === id)?.title ?? `title:${id}`, 'title'); // a title, never a stat
    }
  }

  // ---- weekly patch notes (one per completed week, written once)
  if (!p.snapshots.length) return;
  const firstDay = p.snapshots.reduce((m, s) => (s.date < m ? s.date : m), p.snapshots[0].date);
  // A note is rebuilt from the latest data until the person opens it (a HealthKit sync only runs when the
  // app is opened, so a week's data can arrive days late); once opened it is frozen.
  const { data: written } = await db.from('patch_notes').select('week_start, opened_at, json').eq('user_id', inp.userId);
  const notes = new Map<string, { opened: boolean; json: string }>((written ?? []).map((w: { week_start: string; opened_at: string | null; json: unknown }) => [w.week_start, { opened: w.opened_at !== null, json: canon(w.json) }]));
  const frozen = new Set([...notes].filter(([, v]) => v.opened).map(([k]) => k));
  const weeks = weeksToWrite(inp.today, firstDay, frozen, rules.patch_notes.weeks_back, rules.patch_notes.write_after_days);
  if (!weeks.length) return;
  const days = [...new Set(p.snapshots.map((s) => s.date))].sort();
  const levels = skillLevelsByDay(p.ledger, days, rules);
  const className = new Map(classes.map((c) => [c.id, c.name]));
  const achName = new Map(achCat.map((a) => [a.id, a.name]));
  for (const weekStart of weeks) {
    const note = buildPatchNote(
      {
        tz: inp.tz,
        weekStart,
        snapshots: p.snapshots,
        skillLevels: levels,
        skillNames: inp.skillNames,
        signals: inp.signals,
        classEvents: states.map((s) => ({ class_id: s.class_id, class_name: className.get(s.class_id) ?? s.class_id, rank_name: s.rank > 0 && s.kind === 'ranked' ? rules.classes.ranks[s.rank - 1]?.name ?? null : null, events: s.history })),
        achievements: [...known].map(([id, unlocked_on]) => ({ id, name: achName.get(id) ?? id, unlocked_on })),
        content,
        innDays: new Set(),
      },
      rules,
    );
    const prior = notes.get(weekStart);
    if (!prior) {
      const { error } = await db.from('patch_notes').upsert({ user_id: inp.userId, week_start: weekStart, json: note }, { onConflict: 'user_id,week_start', ignoreDuplicates: true });
      if (error) throw new Error('write_failed');
    } else if (prior.json !== canon(note)) {
      // Only while unopened: the filter makes a note opened a moment ago keep what the person read.
      const { error } = await db.from('patch_notes').update({ json: note }).eq('user_id', inp.userId).eq('week_start', weekStart).is('opened_at', null);
      if (error) throw new Error('write_failed');
    }
  }
}
