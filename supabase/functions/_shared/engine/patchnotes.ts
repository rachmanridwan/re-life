// Weekly patch notes (GAME_DESIGN §6, PRD): what changed in a person's character over one Monday-to-Sunday
// week, each change with its reason. Buffs and nerfs are computed from the person's own snapshots,
// never written by hand; only `new content` and `known issues` come from config/patch_notes.json.
// A drop appears here under Nerfs with the reason, and is never pushed as a notification.
// Pure and deterministic.
import { localDay } from './holds.ts';
import { dayNumber, dayString } from './project.ts';
import type { AttributeSnapshot } from './project.ts';
import type { ClassEvent } from './classes.ts';
import type { Rules } from './rules.ts';

export const ATTR_NAMES: Record<string, string> = {
  STR: 'Strength',
  AGI: 'Agility',
  VIT: 'Vitality',
  INT: 'Intelligence',
  DEX: 'Dexterity',
  WIL: 'Willpower',
};

export interface PatchContent {
  releases: { date: string; items: string[] }[];
  known_issues: string[];
}

export interface PatchNoteInput {
  tz: string;
  weekStart: string; // Monday
  snapshots: Pick<AttributeSnapshot, 'date' | 'attr' | 'shown' | 'effort' | 'capability' | 'reason'>[];
  skillLevels: Map<string, Map<string, number>>;
  skillNames: Record<string, string>;
  signals: { kind: string; attr: string; percentile: number; measured_at: string }[];
  classEvents: { class_id: string; class_name: string; rank_name: string | null; events: ClassEvent[] }[];
  achievements: { id: string; name: string; unlocked_on: string }[];
  content: PatchContent;
  innDays: Set<string>;
}

export interface Change {
  attr: string;
  name: string;
  from: number;
  to: number;
  delta: number;
  reasons: string[];
}

export interface PatchNote {
  week_start: string;
  week_end: string;
  buffs: Change[];
  nerfs: Change[];
  at_risk: string[];
  level_ups: { skill: string; name: string; from: number; to: number }[];
  classes: { class_id: string; name: string; event: ClassEvent['event']; rank: string | null; date: string }[];
  achievements: { id: string; name: string }[];
  new_content: string[];
  known_issues: string[];
  quiet: boolean;
}

const r1 = (n: number) => Math.round(n * 10) / 10;

export const weekEndOf = (weekStart: string): string => dayString(dayNumber(weekStart) + 6);

/** Monday of the week a local day falls in. */
export const mondayOf = (day: string): string => {
  const n = dayNumber(day);
  return dayString(n - ((n + 3) % 7)); // 1970-01-01 was a Thursday
};

/**
 * Weeks (Monday starts) whose note should be (re)built today: completed at least `writeAfterDays` ago, so
 * a late HealthKit sync (it only runs when the app is opened) has had time to arrive, and not frozen.
 * A note is frozen once it has been opened; until then it is rebuilt from the latest data.
 */
export function weeksToWrite(today: string, firstDay: string, frozen: Set<string>, weeksBack: number, writeAfterDays = 0): string[] {
  const thisMonday = dayNumber(mondayOf(today));
  const out: string[] = [];
  for (let w = thisMonday - 7; w >= thisMonday - 7 * weeksBack; w -= 7) {
    const start = dayString(w);
    if (dayString(w + 6) < firstDay) break; // the person did not exist yet
    if (dayNumber(today) - (w + 6) < writeAfterDays) continue; // still waiting for late data
    if (!frozen.has(start)) out.push(start);
  }
  return out.reverse();
}

function reasonsFor(attr: string, start: Input1, end: Input1, up: boolean, inp: PatchNoteInput, weekEnd: string): string[] {
  const out: string[] = [];
  const e0 = start.effort;
  const e1 = end.effort;
  const c0 = start.capability;
  const c1 = end.capability;
  const newSignals = inp.signals.filter((s) => s.attr === attr && localDay(s.measured_at, inp.tz) >= inp.weekStart && localDay(s.measured_at, inp.tz) <= weekEnd);
  if (e0 !== null && e1 !== null && Math.abs(e1 - e0) >= 0.01) {
    out.push(
      up
        ? `Effort rose from ${Math.round(e0 * 100)}% to ${Math.round(e1 * 100)}%: more verified activity in the last 90 days.`
        : `Effort eased from ${Math.round(e0 * 100)}% to ${Math.round(e1 * 100)}%: older activity is leaving the 90-day window and little new verified activity replaced it.`,
    );
  }
  if (newSignals.length) {
    const s = newSignals[newSignals.length - 1];
    out.push(`A new ${s.kind.replace(/_/g, ' ')} reading (${Math.round(s.percentile)}th percentile) updated the capability half.`);
  } else if (c0 !== null && c1 !== null && Math.abs(c1 - c0) >= 1 && !up) {
    out.push('Your last measurement is getting old and counts for less until you take a new one.');
  }
  if (!up && end.reason.kind === 'declined') out.push('No verified activity for a while: the 7-day grace ended, so it eases by at most 2 points a week.');
  if (up && e0 === null && attr === 'WIL') out.push('Verified habit checks passed more often.');
  if (!out.length) out.push(up ? 'More verified activity.' : 'Less verified activity.');
  return out;
}

type Input1 = PatchNoteInput['snapshots'][number];

export function buildPatchNote(inp: PatchNoteInput, rules: Rules): PatchNote {
  const weekEnd = weekEndOf(inp.weekStart);
  const prevDay = dayString(dayNumber(inp.weekStart) - 1);
  const byAttr = new Map<string, Input1[]>();
  for (const s of inp.snapshots) (byAttr.get(s.attr) ?? byAttr.set(s.attr, []).get(s.attr)!).push(s);

  const buffs: Change[] = [];
  const nerfs: Change[] = [];
  const atRisk: string[] = [];
  for (const [attr, list] of byAttr) {
    list.sort((a, b) => a.date.localeCompare(b.date));
    const inWeek = list.filter((s) => s.date >= inp.weekStart && s.date <= weekEnd);
    if (!inWeek.length) continue;
    const end = inWeek[inWeek.length - 1];
    const before = list.filter((s) => s.date <= prevDay).pop();
    const start = before ?? inWeek[0];
    const delta = end.shown - start.shown;
    if (end.reason.at_risk) atRisk.push(attr);
    if (Math.abs(delta) < rules.patch_notes.min_attr_delta) continue;
    const up = delta > 0;
    (up ? buffs : nerfs).push({ attr, name: ATTR_NAMES[attr] ?? attr, from: r1(start.shown), to: r1(end.shown), delta: r1(delta), reasons: reasonsFor(attr, start, end, up, inp, weekEnd) });
  }
  const order = (a: Change, b: Change) => Math.abs(b.delta) - Math.abs(a.delta) || a.attr.localeCompare(b.attr);
  buffs.sort(order);
  nerfs.sort(order);

  const levels = (day: string) => inp.skillLevels.get(day) ?? new Map<string, number>();
  const startLv = levels(prevDay).size ? levels(prevDay) : levels(inp.weekStart);
  const endLv = levels(weekEnd);
  const level_ups = [...endLv]
    .filter(([s, l]) => l > (startLv.get(s) ?? 1))
    .map(([skill, to]) => ({ skill, name: inp.skillNames[skill] ?? skill, from: startLv.get(skill) ?? 1, to }))
    .sort((a, b) => a.skill.localeCompare(b.skill));

  const classes = inp.classEvents
    .flatMap((c) => c.events.filter((e) => e.date >= inp.weekStart && e.date <= weekEnd).map((e) => ({ class_id: c.class_id, name: c.class_name, event: e.event, rank: c.rank_name, date: e.date })))
    .sort((a, b) => a.date.localeCompare(b.date) || a.class_id.localeCompare(b.class_id));

  const achievements = inp.achievements.filter((a) => a.unlocked_on >= inp.weekStart && a.unlocked_on <= weekEnd).map(({ id, name }) => ({ id, name })).sort((a, b) => a.id.localeCompare(b.id));
  const new_content = inp.content.releases.filter((x) => x.date >= inp.weekStart && x.date <= weekEnd).flatMap((x) => x.items);
  const max = rules.patch_notes.max_items;
  return {
    week_start: inp.weekStart,
    week_end: weekEnd,
    buffs: buffs.slice(0, max),
    nerfs: nerfs.slice(0, max),
    at_risk: atRisk.sort(),
    level_ups,
    classes,
    achievements,
    new_content,
    known_issues: inp.content.known_issues,
    quiet: !buffs.length && !nerfs.length && !level_ups.length && !classes.length && !achievements.length,
  };
}
