// Achievements (GAME_DESIGN §11). Pure and cosmetic: the result only unlocks titles. Nothing here is
// ever fed back into XP, attributes or levels (AGENTS rule 4), and only verified data is looked at
// (the stats and nights passed in come from verified events only).
import type { DayStats, HabitDef, NightStat } from './automation.ts';
import { dayNumber, dayString } from './project.ts';
import type { AttributeSnapshot } from './project.ts';
import type { Rules } from './rules.ts';

export type AchievementRule =
  | { type: 'skill_level'; level: number }
  | { type: 'char_level'; level: number }
  | { type: 'total_xp'; xp: number }
  | { type: 'vo2_percentile'; percentile: number }
  | { type: 'credential'; id: string }
  | { type: 'sleep_nights'; nights: number }
  | { type: 'streak'; days: number }
  | { type: 'who_weeks'; weeks: number }
  | { type: 'verified_habit' }
  | { type: 'trial_any' }
  | { type: 'pushup_pb' }
  | { type: 'trial'; trial: string }
  | { type: 'prologue' }
  | { type: 'training_finished' }
  | { type: 'night_owl' }
  | { type: 'comeback' }
  | { type: 'inn_active' };

export interface AchievementDef {
  id: string;
  name: string;
  description: string;
  kind: string;
  rule: AchievementRule;
  hidden: boolean;
  available: boolean;
  /** The cosmetic title it unlocks when that is not simply `title:<id>` (so the Prologue does not show two titles). */
  title?: string;
}

export interface AchievementInput {
  skillLevels: number[];
  characterLevel: number;
  characterXp: number;
  /** Percentiles of every VO2max signal (Cooper run or watch). */
  vo2Percentiles: number[];
  stats: Map<string, DayStats>;
  nights: Map<string, NightStat>;
  habits: Pick<HabitDef, 'verified'>[];
  trials: { trial: string; value: number; taken_at: string }[];
  prologueCompleted: boolean;
  trainingFinished: boolean;
  snapshots: Pick<AttributeSnapshot, 'date' | 'attr' | 'shown'>[];
  innStays: { start_date: string; end_date: string }[];
}

const activeDay = (stats: Map<string, DayStats>, nights: Map<string, NightStat>, d: string): boolean => {
  const s = stats.get(d);
  return (s?.steps ?? 0) > 0 || (s ? Object.keys(s.minutes).length > 0 : false) || nights.has(d);
};

export function longestStreak(stats: Map<string, DayStats>, nights: Map<string, NightStat>): number {
  const days = [...new Set([...stats.keys(), ...nights.keys()])].filter((d) => activeDay(stats, nights, d)).map(dayNumber).sort((a, b) => a - b);
  let best = 0;
  let run = 0;
  let prev = -2;
  for (const d of days) {
    run = d === prev + 1 ? run + 1 : 1;
    prev = d;
    best = Math.max(best, run);
  }
  return best;
}

/** Longest run of consecutive Monday-to-Sunday weeks with at least `minutes` of verified workout time. */
export function longestWhoRun(stats: Map<string, DayStats>, minutes: number): number {
  const weeks = new Map<number, number>();
  for (const [d, s] of stats) {
    const w = Math.floor((dayNumber(d) + 3) / 7); // 1970-01-01 was a Thursday
    weeks.set(w, (weeks.get(w) ?? 0) + s.workoutMinutes);
  }
  const ok = [...weeks].filter(([, m]) => m >= minutes).map(([w]) => w).sort((a, b) => a - b);
  let best = 0;
  let run = 0;
  let prev = -2;
  for (const w of ok) {
    run = w === prev + 1 ? run + 1 : 1;
    prev = w;
    best = Math.max(best, run);
  }
  return best;
}

export function nightOwlReformed(nights: Map<string, NightStat>, r: Rules): boolean {
  const o = r.achievements.night_owl;
  let late = 0;
  let early = 0;
  for (const d of [...nights.keys()].sort()) {
    const n = nights.get(d)!;
    if (late < o.nights) {
      if (n.onset >= o.late_onset_min) late++;
    } else if (n.onset < o.early_onset_max && n.onset >= 1080) early++;
    if (late >= o.nights && early >= o.nights) return true;
  }
  return false;
}

/** An attribute fell at least `drop` below its peak and later got back to that peak. */
export function comebackArc(snapshots: AchievementInput['snapshots'], drop: number): boolean {
  const byAttr = new Map<string, { date: string; shown: number }[]>();
  for (const s of snapshots) (byAttr.get(s.attr) ?? byAttr.set(s.attr, []).get(s.attr)!).push(s);
  for (const series of byAttr.values()) {
    series.sort((a, b) => a.date.localeCompare(b.date));
    let peak = 0;
    let target: number | null = null;
    for (const p of series) {
      if (target !== null && p.shown >= target) return true;
      if (target === null && peak - p.shown >= drop) target = peak;
      if (target === null) peak = Math.max(peak, p.shown);
    }
  }
  return false;
}

export function activeDuringInn(inn: AchievementInput['innStays'], stats: Map<string, DayStats>, nights: Map<string, NightStat>): boolean {
  for (const st of inn) for (let d = dayNumber(st.start_date); d <= dayNumber(st.end_date); d++) if (activeDay(stats, nights, dayString(d))) return true;
  return false;
}

export function beatPushupRecord(trials: AchievementInput['trials']): boolean {
  const p = trials.filter((t) => t.trial === 'pushups').sort((a, b) => a.taken_at.localeCompare(b.taken_at));
  let best = -Infinity;
  for (let i = 0; i < p.length; i++) {
    if (i > 0 && p[i].value > best) return true;
    best = Math.max(best, p[i].value);
  }
  return false;
}

/** The ids of every available achievement the data satisfies right now. */
export function evaluateAchievements(catalog: AchievementDef[], inp: AchievementInput, r: Rules): string[] {
  const streak = longestStreak(inp.stats, inp.nights);
  const who = longestWhoRun(inp.stats, r.achievements.who_weekly_minutes);
  const [lo, hi] = r.achievements.sleep_window_hours;
  const goodNights = [...inp.nights.values()].filter((n) => n.hours >= lo && n.hours <= hi).length;
  const flags = {
    owl: nightOwlReformed(inp.nights, r),
    comeback: comebackArc(inp.snapshots, r.achievements.comeback_drop),
    inn: activeDuringInn(inp.innStays, inp.stats, inp.nights),
    pb: beatPushupRecord(inp.trials),
  };
  const out: string[] = [];
  for (const a of catalog) {
    if (!a.available) continue;
    const k = a.rule;
    const ok = (() => {
      switch (k.type) {
        case 'skill_level': return inp.skillLevels.some((l) => l >= k.level);
        case 'char_level': return inp.characterLevel >= k.level;
        case 'total_xp': return inp.characterXp >= k.xp;
        case 'vo2_percentile': return inp.vo2Percentiles.some((p) => p >= k.percentile);
        case 'sleep_nights': return goodNights >= k.nights;
        case 'streak': return streak >= k.days;
        case 'who_weeks': return who >= k.weeks;
        case 'verified_habit': return inp.habits.some((h) => h.verified);
        case 'trial_any': return inp.trials.length > 0;
        case 'pushup_pb': return flags.pb;
        case 'trial': return inp.trials.some((t) => t.trial === k.trial);
        case 'prologue': return inp.prologueCompleted;
        case 'training_finished': return inp.trainingFinished;
        case 'night_owl': return flags.owl;
        case 'comeback': return flags.comeback;
        case 'inn_active': return flags.inn;
        default: return false; // credentials arrive with the credential vault
      }
    })();
    if (ok) out.push(a.id);
  }
  return out;
}
