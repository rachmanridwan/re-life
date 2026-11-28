// Classes, ranks and dormancy (GAME_DESIGN §7). Pure: the day-by-day history in, the state of every class out.
//
// A ranked class is a family (the dominant attributes) plus a specialization skill. A rank is earned
// the first day its skill level, family attribute and WIL requirements are all met, and then kept for
// good. What can lapse is only its attribute and WIL requirement: if the current rank's requirement is
// failed for `dormant_after_days` days in a row, the class goes dormant (greyed out, not the main,
// history kept) and wakes up the day the requirement is met again. Inn days count neither way, and
// skill levels never fall, so they are never part of the check.
// Hybrid and Rare classes have no ranks: they are held while their attribute condition holds, with the
// same dormant rule.
import { dayNumber, dayString } from './project.ts';
import type { AttributeSnapshot, LedgerRow } from './project.ts';
import { levelFromXp } from './curves.ts';
import type { AttrCode, Rules } from './rules.ts';

export interface ClassDef {
  id: string;
  name: string;
  family: string;
  /** Specialization skill of a ranked class; null for Hybrid and Rare. */
  skill: string | null;
}

export interface FamilyDef {
  id: string;
  attrs: AttrCode[];
}

export interface ClassEvent {
  date: string;
  event: 'earned' | 'rank_up' | 'dormant' | 'reactivated';
  rank: number;
}

export interface ClassState {
  class_id: string;
  family: string;
  kind: 'ranked' | 'hybrid' | 'rare';
  /** 0 = not earned yet, 1.. = index into rules.classes.ranks + 1. Hybrid and Rare are 1 once held. */
  rank: number;
  dormant: boolean;
  dormant_since: string | null;
  held_since: string | null;
  rank_since: string | null;
  history: ClassEvent[];
}

export interface ClassInput {
  /** Every day from the first snapshot to today, oldest first. */
  snapshots: Pick<AttributeSnapshot, 'date' | 'attr' | 'shown'>[];
  ledger: Pick<LedgerRow, 'skill_id' | 'day' | 'awarded_xp'>[];
  innStays: { start_date: string; end_date: string }[];
  families: FamilyDef[];
  classes: ClassDef[];
}

/** Level of every skill on every day, from the cumulative awarded XP. */
export function skillLevelsByDay(ledger: ClassInput['ledger'], days: string[], r: Rules): Map<string, Map<string, number>> {
  const byDay = new Map<string, Map<string, number>>();
  for (const l of ledger) {
    const m = byDay.get(l.day) ?? byDay.set(l.day, new Map()).get(l.day)!;
    m.set(l.skill_id, (m.get(l.skill_id) ?? 0) + l.awarded_xp);
  }
  const total = new Map<string, number>();
  // XP from before the first snapshot day still counts
  for (const [d, m] of byDay) if (d < days[0]) for (const [s, x] of m) total.set(s, (total.get(s) ?? 0) + x);
  const out = new Map<string, Map<string, number>>();
  for (const d of days) {
    for (const [s, x] of byDay.get(d) ?? []) total.set(s, (total.get(s) ?? 0) + x);
    out.set(d, new Map([...total].map(([s, x]) => [s, levelFromXp(r.curves.skill, x, r.curves.max_level)])));
  }
  return out;
}

export function evaluateClasses(inp: ClassInput, r: Rules): ClassState[] {
  const days = [...new Set(inp.snapshots.map((s) => s.date))].sort();
  if (days.length === 0) return [];
  const shown = new Map<string, Map<string, number>>();
  for (const s of inp.snapshots) (shown.get(s.date) ?? shown.set(s.date, new Map()).get(s.date)!).set(s.attr, s.shown);
  const levels = skillLevelsByDay(inp.ledger, days, r);
  const inn = new Set<string>();
  for (const st of inp.innStays) for (let d = dayNumber(st.start_date); d <= dayNumber(st.end_date); d++) inn.add(dayString(d));

  const cr = r.classes;
  const fam = new Map(inp.families.map((f) => [f.id, f]));
  const famValue = (id: string, day: string): number => {
    const f = fam.get(id);
    const m = shown.get(day);
    if (!f || !m || f.attrs.length === 0) return 0;
    return Math.max(...f.attrs.map((a) => m.get(a) ?? 0));
  };

  const states: ClassState[] = [];
  for (const c of inp.classes) {
    const kind = c.skill ? 'ranked' : cr.hybrid.pairs[c.id] ? 'hybrid' : c.family === 'rare' ? 'rare' : null;
    if (!kind) continue;
    const st: ClassState = { class_id: c.id, family: c.family, kind, rank: 0, dormant: false, dormant_since: null, held_since: null, rank_since: null, history: [] };
    let failRun = 0;

    for (const day of days) {
      const m = shown.get(day) ?? new Map<string, number>();
      const wil = m.get('WIL') ?? 0;
      const innDay = inn.has(day);

      if (kind === 'ranked') {
        const fv = famValue(c.family, day);
        const lvl = levels.get(day)?.get(c.skill!) ?? 1;
        const attrOk = (k: { attr_min: number | null; wil_min: number | null }) => (k.attr_min === null || fv >= k.attr_min) && (k.wil_min === null || wil >= k.wil_min);
        // earn: the highest rank above the current one whose requirements are all met today
        let best = st.rank;
        for (let i = st.rank; i < cr.ranks.length; i++) if (lvl >= cr.ranks[i].skill_level && attrOk(cr.ranks[i])) best = i + 1;
        if (best > st.rank) {
          st.history.push({ date: day, event: st.rank === 0 ? 'earned' : 'rank_up', rank: best });
          if (st.rank === 0) st.held_since = day;
          st.rank = best;
          st.rank_since = day;
          if (st.dormant) {
            st.history.push({ date: day, event: 'reactivated', rank: best });
            st.dormant = false;
            st.dormant_since = null;
          }
          failRun = 0;
          continue;
        }
        if (st.rank === 0 || innDay) continue;
        if (attrOk(cr.ranks[st.rank - 1])) {
          failRun = 0;
          if (st.dormant) {
            st.dormant = false;
            st.dormant_since = null;
            st.history.push({ date: day, event: 'reactivated', rank: st.rank });
          }
        } else if (++failRun >= cr.dormant_after_days && !st.dormant) {
          st.dormant = true;
          st.dormant_since = day;
          st.history.push({ date: day, event: 'dormant', rank: st.rank });
        }
      } else {
        const met =
          kind === 'hybrid'
            ? cr.hybrid.pairs[c.id].every((f) => famValue(f, day) >= cr.hybrid.family_min)
            : (() => {
                const vals = ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'].map((a) => m.get(a) ?? 0);
                return Math.min(...vals) >= cr.rare.all_min && Math.max(...vals) - Math.min(...vals) <= cr.rare.max_spread;
              })();
        if (st.rank === 0) {
          if (met) {
            st.rank = 1;
            st.held_since = day;
            st.rank_since = day;
            st.history.push({ date: day, event: 'earned', rank: 1 });
            failRun = 0;
          }
          continue;
        }
        if (innDay) continue;
        if (met) {
          failRun = 0;
          if (st.dormant) {
            st.dormant = false;
            st.dormant_since = null;
            st.history.push({ date: day, event: 'reactivated', rank: 1 });
          }
        } else if (++failRun >= cr.dormant_after_days && !st.dormant) {
          st.dormant = true;
          st.dormant_since = day;
          st.history.push({ date: day, event: 'dormant', rank: 1 });
        }
      }
    }
    states.push(st);
  }
  return states;
}

/** The class shown as the main one: the person's pick if it is earned and awake, else the best awake class. */
export function mainClass(states: ClassState[], picked: string | null): string | null {
  const awake = states.filter((s) => s.rank > 0 && !s.dormant);
  if (picked && awake.some((s) => s.class_id === picked)) return picked;
  const best = [...awake].sort((a, b) => b.rank - a.rank || (a.held_since ?? '').localeCompare(b.held_since ?? '') || a.class_id.localeCompare(b.class_id))[0];
  return best?.class_id ?? null;
}
