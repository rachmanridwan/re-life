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
      await grantCosmetic(db, inp.userId, `title:${id}`, 'title'); // a title, never a stat
    }
  }

  // ---- weekly patch notes (one per completed week, written once)
  if (!p.snapshots.length) return;
  const firstDay = p.snapshots.reduce((m, s) => (s.date < m ? s.date : m), p.snapshots[0].date);
  const { data: written } = await db.from('patch_notes').select('week_start').eq('user_id', inp.userId);
  const existing = new Set<string>((written ?? []).map((w: { week_start: string }) => w.week_start));
  const weeks = weeksToWrite(inp.today, firstDay, existing, rules.patch_notes.weeks_back);
  if (!weeks.length) return;
  const days = [...new Set(p.snapshots.map((s) => s.date))].sort();
  const levels = skillLevelsByDay(p.ledger, days, rules);
  const className = new Map(classes.map((c) => [c.id, c.name]));
  const achName = new Map(achCat.map((a) => [a.id, a.name]));
  const rows = weeks.map((weekStart) => ({
    user_id: inp.userId,
    week_start: weekStart,
    json: buildPatchNote(
      {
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
    ),
  }));
  const { error } = await db.from('patch_notes').upsert(rows, { onConflict: 'user_id,week_start', ignoreDuplicates: true });
  if (error) throw new Error('write_failed');
}
