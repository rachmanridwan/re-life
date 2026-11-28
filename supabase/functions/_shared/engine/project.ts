// Full recompute: events + signals + tasks + Inn stays -> ledger, skill/character projections and
// daily attribute snapshots. Pure and deterministic; the same input and rules always give the same
// output, which is what makes "change the rules, recompute everyone" safe.
import { capabilityAgeWeight, earnedBreakdown, effort, initialSmoothState, measuredBreakdown, rhythm, smooth, wilBreakdown } from './attributes.ts';
import type { Adjustment, Breakdown, ChangeKind, Part, SmoothState } from './attributes.ts';
import { levelFromXp, totalXpForLevel } from './curves.ts';
import { localDay } from './holds.ts';
import { ATTRS } from './rules.ts';
import type { AttrCode, Rules } from './rules.ts';
import type { Quantity, Tier } from './types.ts';
import { countsToAttributes, deviceBonus, intensityFromHr, sleepNightXp, softCap, tierWeight } from './xp.ts';

// ---------------------------------------------------------------- input / output types

export interface EngineEvent {
  id: string;
  kind: string;
  activity: string | null;
  start_at: string;
  end_at: string;
  quantity: Quantity;
  tier: Tier;
  hold_reason: string | null;
  /** Merged into a better event (event_links): never credited. */
  merged: boolean;
}

export interface CapabilitySignal {
  id: string;
  attr: 'STR' | 'AGI' | 'VIT';
  kind: string;
  value: number;
  /** 0..100 against age/sex norms, computed where the signal is created (Trials, wearables). */
  percentile: number;
  measured_at: string;
}

export interface TaskCompletion {
  id: string;
  completed_at: string;
  kind: 'plain' | 'proof' | 'linked';
  size: 'S' | 'M' | 'L';
  /** Skill the XP goes to (proof and linked tasks only). */
  skill_id: string | null;
  reviewed?: boolean;
}

export interface HabitCheck {
  date: string; // local YYYY-MM-DD
  passed: boolean;
}

export interface Credential {
  id: string;
  attr: AttrCode;
  /** Bonus points for this credential (1-5 from the credential map), before aging and photo ratio. */
  points: number;
  verified_at: string;
  photo_unreviewed: boolean;
}

export interface EngineInput {
  tz: string;
  /** Local date (YYYY-MM-DD) the projection is computed for. */
  today: string;
  birthYear: number | null;
  events: EngineEvent[];
  signals: CapabilitySignal[];
  tasks: TaskCompletion[];
  innStays: { start_date: string; end_date: string }[];
  prologueCompletedAt: string | null;
  restedGrants: { at: string; xp: number }[];
  habitChecks: HabitCheck[];
  credentials: Credential[];
  hasWearable: boolean;
}

export interface LedgerRow {
  event_id: string | null;
  task_id: string | null;
  skill_id: string;
  day: string;
  /** Tier-weighted XP before the daily soft cap. */
  raw_xp: number;
  /** After the soft cap; the basis for attributes. */
  eff_xp: number;
  /** After newcomer/rested boost; what skill and character levels use. */
  awarded_xp: number;
  /** What a tier-C (self-reported) entry would have earned; shown as the ghost bar, counts for nothing. */
  ghost_xp: number;
  tier: Tier;
  counts_to_attr: boolean;
}

export interface SnapshotReason {
  kind: ChangeKind;
  unrated: boolean;
  at_risk: boolean;
  inn: boolean;
  capability: { signal_id: string; percentile: number; age_days: number; age_weight: number } | null;
  /** The weighted inputs of `raw` on the 0-99 scale (latest day only): raw = sum(weight x value) + sum(adjustments). */
  parts?: Part[];
  adjustments?: Adjustment[];
  /** Effort inputs (latest day only): E90 is the decayed 90-day attribute XP; effort = min(1, sqrt(E90 / E_ref)). */
  effort_inputs?: { e90: number; e_ref: number };
  /**
   * Where E90 came from (latest day only): each event's share of the decayed 90-day window, so the
   * shares add up to `effort_inputs.e90`. Events are listed top 5 per skill; `e90` per skill is complete.
   */
  contributing?: { skill: string; e90: number; events: { id: string; e90: number }[] }[];
}

export interface AttributeSnapshot {
  date: string;
  attr: AttrCode;
  effort: number | null;
  capability: number | null;
  raw: number;
  shown: number;
  peak: number;
  floor: number | null;
  reason: SnapshotReason;
}

export interface Projection {
  ledger: LedgerRow[];
  skills: { skill_id: string; total_xp: number; verified_xp: number; ghost_xp: number; level: number; level_floor_xp: number; next_level_xp: number | null }[];
  character: { total_xp: number; task_xp_today: number; level: number; rested_pool: number; level_floor_xp: number; next_level_xp: number | null };
  snapshots: AttributeSnapshot[];
}

// ---------------------------------------------------------------- date helpers

const DAY_MS = 86_400_000;
export const dayNumber = (d: string): number => Date.UTC(+d.slice(0, 4), +d.slice(5, 7) - 1, +d.slice(8, 10)) / DAY_MS;
export const dayString = (n: number): string => new Date(n * DAY_MS).toISOString().slice(0, 10);

// ---------------------------------------------------------------- step 1: candidate XP

interface Candidate {
  event_id: string | null;
  task_id: string | null;
  skill: string;
  day: string;
  base: number;
  tier: Tier;
  reviewed: boolean;
  /** Verified minutes of activity (for the consistency measure). */
  minutes: number;
}

function num(v: unknown): number | null {
  return typeof v === 'number' && Number.isFinite(v) ? v : null;
}

function minutesOf(e: EngineEvent): number {
  return num(e.quantity.duration_min) ?? Math.max(0, (Date.parse(e.end_at) - Date.parse(e.start_at)) / 60_000);
}

/**
 * Sleep segments of one night are credited together (XP depends on the night's total), then split
 * back by minutes. Verified and self-reported segments form SEPARATE totals: typed sleep must never
 * lift a verified night over a threshold (AGENTS.md rule 1).
 */
function sleepCandidates(events: EngineEvent[], r: Rules, tz: string): Candidate[] {
  const earns = (e: EngineEvent) => r.tiers[e.tier].xp_weight > 0;
  const nights = new Map<string, EngineEvent[]>();
  for (const e of events) {
    // A night belongs to the evening it started in: shifting back `night_boundary_hours` puts 23:00 and 03:00 under one key.
    const key = `${earns(e) ? 'v' : 'g'}|${localDay(new Date(Date.parse(e.start_at) - r.sleep.night_boundary_hours * 3_600_000).toISOString(), tz)}`;
    (nights.get(key) ?? nights.set(key, []).get(key)!).push(e);
  }
  const out: Candidate[] = [];
  for (const segs of nights.values()) {
    const total = segs.reduce((a, e) => a + minutesOf(e), 0);
    if (total <= 0) continue;
    const xp = sleepNightXp(total / 60, r);
    const wakeDay = localDay(new Date(Math.max(...segs.map((e) => Date.parse(e.end_at)))).toISOString(), tz);
    for (const e of segs) {
      const m = minutesOf(e);
      out.push({ event_id: e.id, task_id: null, skill: 'sleep', day: wakeDay, base: xp * (m / total), tier: e.tier, reviewed: false, minutes: m });
    }
  }
  return out;
}

/** True when a verified coding event for the same skill covers at least `dedupe.min_overlap` of the focus session. */
export function overlapsCoding(focus: EngineEvent, all: EngineEvent[], r: Rules): boolean {
  const a0 = Date.parse(focus.start_at);
  const a1 = Date.parse(focus.end_at);
  const len = a1 - a0;
  if (len <= 0) return false;
  return all.some((c) => {
    if (c.kind !== 'coding' || c.activity !== focus.activity || c.merged || c.hold_reason !== null || r.tiers[c.tier].xp_weight <= 0) return false;
    const b0 = Date.parse(c.start_at);
    const b1 = Date.parse(c.end_at);
    const shorter = Math.min(len, b1 - b0);
    return shorter > 0 && Math.max(0, Math.min(a1, b1) - Math.max(a0, b0)) / shorter >= r.dedupe.min_overlap;
  });
}

function candidates(inp: EngineInput, r: Rules): Candidate[] {
  const age = inp.birthYear === null ? null : Number(inp.today.slice(0, 4)) - inp.birthYear;
  const live = inp.events.filter((e) => !e.merged && e.hold_reason === null && e.activity !== null);
  const out: Candidate[] = [];
  const perDay = new Map<string, number>();
  // Per-day caps (PRs, reviews) only count events that can earn XP, so a typed entry cannot use up a real one's slot.
  const capped = (key: string, max: number, tier: Tier): boolean => {
    if (r.tiers[tier].xp_weight <= 0) return false;
    const n = perDay.get(key) ?? 0;
    perDay.set(key, n + 1);
    return n >= max;
  };

  for (const e of [...live].sort((a, b) => a.start_at.localeCompare(b.start_at) || a.id.localeCompare(b.id))) {
    const day = localDay(e.start_at, inp.tz);
    const skill = e.activity!;
    const reviewed = e.quantity.reviewed === true;
    switch (e.kind) {
      case 'workout': {
        if (skill === 'walking' && !r.double_count_guard.walking_workouts_earn_minute_xp) break;
        const mins = minutesOf(e);
        const avgHr = num(e.quantity.avg_hr);
        const intensity = intensityFromHr(avgHr, age, r);
        out.push({ event_id: e.id, task_id: null, skill, day, base: mins * intensity * deviceBonus(avgHr !== null, r), tier: e.tier, reviewed, minutes: mins });
        break;
      }
      case 'mindful': {
        const mins = minutesOf(e);
        out.push({ event_id: e.id, task_id: null, skill, day, base: mins * r.intensity.default, tier: e.tier, reviewed, minutes: mins });
        break;
      }
      case 'steps': {
        const steps = num(e.quantity.steps) ?? 0;
        out.push({ event_id: e.id, task_id: null, skill: 'walking', day, base: steps / r.non_minute_xp.steps_per_xp, tier: e.tier, reviewed, minutes: 0 });
        break;
      }
      case 'pr_merged': {
        if (capped(`pr|${day}`, r.non_minute_xp.github_pr_max_per_day, e.tier)) break;
        const bonus = e.quantity.reviewed_by_other === true ? r.non_minute_xp.github_pr_reviewed_bonus : 0;
        out.push({ event_id: e.id, task_id: null, skill, day, base: r.non_minute_xp.github_pr_merged + bonus, tier: e.tier, reviewed, minutes: r.attributes.earned.event_equivalent_minutes.pr_merged });
        break;
      }
      case 'review': {
        if (capped(`rev|${day}`, r.non_minute_xp.github_review_max_per_day, e.tier)) break;
        out.push({ event_id: e.id, task_id: null, skill, day, base: r.non_minute_xp.github_review_given, tier: e.tier, reviewed, minutes: r.attributes.earned.event_equivalent_minutes.review });
        break;
      }
      case 'focus': {
        // A focus session and WakaTime coding time for the same hours are one stretch of work.
        if (r.focus.coding_overlap_guard && overlapsCoding(e, live, r)) break;
        const mins = minutesOf(e);
        out.push({ event_id: e.id, task_id: null, skill, day, base: mins * r.intensity.default, tier: e.tier, reviewed, minutes: mins });
        break;
      }
      case 'trial':
        out.push({ event_id: e.id, task_id: null, skill, day, base: r.non_minute_xp.trial_completed, tier: e.tier, reviewed, minutes: 0 });
        break;
      case 'credential':
        out.push({ event_id: e.id, task_id: null, skill, day, base: r.non_minute_xp.credential_verified, tier: e.tier, reviewed, minutes: 0 });
        break;
      default:
        break; // sleep is handled below; metrics earn no XP
    }
  }
  out.push(...sleepCandidates(live.filter((e) => e.kind === 'sleep'), r, inp.tz));

  // Proof and linked tasks feed their skill like events (plain tasks only earn capped task XP).
  for (const t of inp.tasks) {
    if (t.kind === 'plain' || !t.skill_id) continue;
    out.push({
      event_id: null,
      task_id: t.id,
      skill: t.skill_id,
      day: localDay(t.completed_at, inp.tz),
      base: r.task_xp.size[t.size],
      tier: t.kind === 'proof' ? 'B' : 'A',
      reviewed: t.reviewed === true,
      minutes: 0,
    });
  }
  return out.sort((a, b) => a.day.localeCompare(b.day) || a.skill.localeCompare(b.skill) || (a.event_id ?? a.task_id!).localeCompare(b.event_id ?? b.task_id!));
}

// ---------------------------------------------------------------- the projection

export function project(inp: EngineInput, r: Rules): Projection {
  const maxLevel = r.curves.max_level;
  const cands = candidates(inp, r).filter((c) => c.day <= inp.today);

  // --- weights, soft cap per (day, skill), allocated back to rows proportionally
  const rows: LedgerRow[] = cands.map((c) => ({
    event_id: c.event_id,
    task_id: c.task_id,
    skill_id: c.skill,
    day: c.day,
    raw_xp: c.base * tierWeight(c.tier, r, c.reviewed),
    eff_xp: 0,
    awarded_xp: 0,
    ghost_xp: r.tiers[c.tier].ghost ? c.base : 0,
    tier: c.tier,
    counts_to_attr: countsToAttributes(c.tier, r),
  }));
  const groups = new Map<string, LedgerRow[]>();
  for (const row of rows) (groups.get(`${row.day}|${row.skill_id}`) ?? groups.set(`${row.day}|${row.skill_id}`, []).get(`${row.day}|${row.skill_id}`)!).push(row);
  for (const g of groups.values()) {
    const rawSum = g.reduce((a, x) => a + x.raw_xp, 0);
    const eff = softCap(rawSum, r);
    for (const x of g) x.eff_xp = rawSum > 0 ? (x.raw_xp * eff) / rawSum : 0;
  }

  // --- boosts: newcomer or Rested XP (the higher one applies, they never stack); skill + character XP only
  const prologueDay = inp.prologueCompletedAt ? localDay(inp.prologueCompletedAt, inp.tz) : null;
  const grants = [...inp.restedGrants].sort((a, b) => a.at.localeCompare(b.at));
  let pool = 0;
  let grantIdx = 0;
  const byDay = new Map<string, LedgerRow[]>();
  for (const row of rows) (byDay.get(row.day) ?? byDay.set(row.day, []).get(row.day)!).push(row);
  const days = [...byDay.keys()].sort();
  for (const day of days) {
    while (grantIdx < grants.length && localDay(grants[grantIdx].at, inp.tz) <= day) pool += grants[grantIdx++].xp;
    const newcomer = prologueDay !== null && dayNumber(day) >= dayNumber(prologueDay) && dayNumber(day) < dayNumber(prologueDay) + r.newcomer_boost.duration_days;
    for (const row of byDay.get(day)!) {
      let mult = 1;
      if (newcomer && r.newcomer_boost.multiplier >= r.rested_xp.multiplier) mult = r.newcomer_boost.multiplier;
      else if (pool > 0 && r.rested_xp.multiplier > 1) {
        const bonus = Math.min(pool, row.eff_xp * (r.rested_xp.multiplier - 1));
        pool -= bonus;
        row.awarded_xp = row.eff_xp + bonus;
        continue;
      } else if (newcomer) mult = r.newcomer_boost.multiplier;
      row.awarded_xp = row.eff_xp * mult;
    }
  }
  while (grantIdx < grants.length && localDay(grants[grantIdx].at, inp.tz) <= inp.today) pool += grants[grantIdx++].xp;

  // --- skills
  const bySkill = new Map<string, { total: number; verified: number; ghost: number }>();
  for (const x of rows) {
    const s = bySkill.get(x.skill_id) ?? { total: 0, verified: 0, ghost: 0 };
    s.total += x.awarded_xp;
    s.verified += x.eff_xp;
    s.ghost += x.ghost_xp;
    bySkill.set(x.skill_id, s);
  }
  const skills = [...bySkill.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([skill_id, s]) => {
      const level = levelFromXp(r.curves.skill, s.total, maxLevel);
      return { skill_id, total_xp: s.total, verified_xp: s.verified, ghost_xp: s.ghost, level, level_floor_xp: totalXpForLevel(r.curves.skill, level), next_level_xp: level >= maxLevel ? null : totalXpForLevel(r.curves.skill, level + 1) };
    });

  // --- plain tasks: character XP only, capped per local day
  const taskXpByDay = new Map<string, number>();
  for (const t of [...inp.tasks].filter((t) => t.kind === 'plain').sort((a, b) => a.completed_at.localeCompare(b.completed_at) || a.id.localeCompare(b.id))) {
    const day = localDay(t.completed_at, inp.tz);
    if (day > inp.today) continue;
    const used = taskXpByDay.get(day) ?? 0;
    taskXpByDay.set(day, used + Math.max(0, Math.min(r.task_xp.size[t.size], r.task_xp.daily_cap - used)));
  }
  const taskTotal = [...taskXpByDay.values()].reduce((a, b) => a + b, 0);
  const charTotal = skills.reduce((a, s) => a + s.total_xp, 0) + taskTotal;

  const charLevel = levelFromXp(r.curves.character, charTotal, maxLevel);
  const character = {
    total_xp: charTotal,
    task_xp_today: taskXpByDay.get(inp.today) ?? 0,
    level: charLevel,
    rested_pool: pool,
    level_floor_xp: totalXpForLevel(r.curves.character, charLevel),
    next_level_xp: charLevel >= maxLevel ? null : totalXpForLevel(r.curves.character, charLevel + 1),
  };

  return { ledger: rows, skills, character, snapshots: snapshotsFor(inp, r, rows, cands) };
}

// ---------------------------------------------------------------- attributes day by day

function snapshotsFor(inp: EngineInput, r: Rules, rows: LedgerRow[], cands: Candidate[]): AttributeSnapshot[] {
  // Only verified data may decide when the replay starts (day 0 anchors the soft floor): tier C must not leak in.
  const startDates = [...rows.filter((x) => x.counts_to_attr).map((x) => x.day), ...inp.signals.map((s) => localDay(s.measured_at, inp.tz)), ...inp.habitChecks.map((h) => h.date)];
  if (startDates.length === 0) return [];
  const start = dayNumber(startDates.sort()[0]);
  const end = dayNumber(inp.today);
  const n = end - start + 1;
  if (n <= 0) return [];

  // daily attribute XP (verified tiers only) and verified minutes per skill
  const attrXp = new Map<AttrCode, number[]>(ATTRS.map((a) => [a, new Array<number>(n).fill(0)]));
  const minutes = new Map<string, number[]>(); // skill -> minutes per day
  for (const x of rows) {
    const i = dayNumber(x.day) - start;
    if (i < 0 || i >= n || !x.counts_to_attr) continue;
    for (const [attr, w] of Object.entries(r.skill_attribute_weights[x.skill_id] ?? {}) as [AttrCode, number][]) {
      attrXp.get(attr)![i] += x.eff_xp * w;
    }
  }
  for (const c of cands) {
    if (!countsToAttributes(c.tier, r) || c.minutes <= 0) continue;
    const i = dayNumber(c.day) - start;
    if (i < 0 || i >= n) continue;
    const a = minutes.get(c.skill) ?? new Array<number>(n).fill(0);
    a[i] += c.minutes;
    minutes.set(c.skill, a);
  }

  const innDays = new Set<number>();
  for (const s of inp.innStays) for (let d = dayNumber(s.start_date); d <= dayNumber(s.end_date); d++) innDays.add(d - start);
  const checks = new Map<number, { passed: number; total: number }>();
  for (const h of inp.habitChecks) {
    const i = dayNumber(h.date) - start;
    const c = checks.get(i) ?? { passed: 0, total: 0 };
    c.total += 1;
    if (h.passed) c.passed += 1;
    checks.set(i, c);
  }
  const nights = sleepNights(inp.events.filter((e) => e.kind === 'sleep' && !e.merged && e.hold_reason === null && countsToAttributes(e.tier, r)), inp.tz, r);
  // "Day N" everywhere below means the USER's local calendar day, not UTC.
  const localDayNum = (iso: string) => dayNumber(localDay(iso, inp.tz));
  const signalDay = new Map<string, number>(inp.signals.map((s) => [s.id, localDayNum(s.measured_at)]));
  const credentialDay = new Map<string, number>(inp.credentials.map((c) => [c.id, localDayNum(c.verified_at)]));

  const signalsBy = new Map<string, CapabilitySignal[]>();
  for (const s of [...inp.signals].sort((a, b) => a.measured_at.localeCompare(b.measured_at))) {
    const list = signalsBy.get(s.attr) ?? [];
    list.push(s);
    signalsBy.set(s.attr, list);
  }

  const window = r.attributes.window_days;
  const minMin = r.attributes.earned.consistency_min_minutes_per_day;
  const state = new Map<AttrCode, SmoothState>(ATTRS.map((a) => [a, initialSmoothState()]));
  const out: AttributeSnapshot[] = [];

  for (let i = 0; i < n; i++) {
    const date = dayString(start + i);
    const dayNum = start + i;
    for (const attr of ATTRS) {
      const xp = attrXp.get(attr)!;
      let eff: number | null = null;
      let capPct: number | null = null;
      let capInfo: SnapshotReason['capability'] = null;
      let unrated = false;
      let bd: Breakdown;
      let active = xp[i] > 0;
      let floorApplies = true;

      if (attr === 'STR' || attr === 'AGI' || attr === 'VIT') {
        eff = effort(xp, r.attributes.measured[attr].E_ref, r, i + 1);
        const sigs = (signalsBy.get(attr) ?? []).filter((s) => signalDay.get(s.id)! <= dayNum);
        const latest = sigs[sigs.length - 1];
        if (latest) {
          // The latest signal of each kind (push-up and plank both feed STR) counts, each aged on its own;
          // the attribute uses their mean. With one kind this is simply the latest signal.
          const perKind = new Map<string, CapabilitySignal>();
          for (const sg of sigs) perKind.set(sg.kind, sg);
          const aged = [...perKind.values()].map((sg) => sg.percentile * capabilityAgeWeight(Math.max(0, dayNum - signalDay.get(sg.id)!), r));
          capPct = aged.reduce((a, b) => a + b, 0) / aged.length;
          const ageDays = Math.max(0, dayNum - signalDay.get(latest.id)!);
          capInfo = { signal_id: latest.id, percentile: latest.percentile, age_days: Math.floor(ageDays), age_weight: capabilityAgeWeight(ageDays, r) };
          const prevSig = sigs.slice(0, -1).reverse().find((sg) => sg.kind === latest.kind);
          floorApplies = !(prevSig && latest.percentile < prevSig.percentile);
        } else unrated = true;
        bd = measuredBreakdown(attr, eff, capPct, inp.hasWearable, r);
      } else if (attr === 'INT' || attr === 'DEX') {
        eff = effort(xp, r.attributes.earned[attr].E_ref, r, i + 1);
        const skillsOf = Object.entries(r.skill_attribute_weights).filter(([, w]) => (w[attr] ?? 0) > 0).map(([s]) => s);
        let activeDays = 0;
        for (let k = Math.max(0, i - window + 1); k <= i; k++) {
          if (skillsOf.reduce((a, s) => a + (minutes.get(s)?.[k] ?? 0), 0) >= minMin) activeDays++;
        }
        const bonus = inp.credentials
          .filter((c) => c.attr === attr && credentialDay.get(c.id)! <= dayNum)
          .reduce((a, c) => {
            const months = (dayNum - credentialDay.get(c.id)!) / 30.4375;
            const aged = months > r.attributes.credential_bonus.full_months ? r.attributes.credential_bonus.after_ratio : 1;
            return a + c.points * aged * (c.photo_unreviewed ? r.attributes.credential_bonus.photo_ratio_before_review : 1);
          }, 0);
        bd = earnedBreakdown(attr, eff, activeDays / window, bonus, r);
      } else {
        let passed = 0;
        let total = 0;
        for (let k = Math.max(0, i - window + 1); k <= i; k++) {
          if (innDays.has(k)) continue; // Inn days are excluded from adherence
          const c = checks.get(k);
          if (c) {
            passed += c.passed;
            total += c.total;
          }
        }
        const adherence = total > 0 ? passed / total : 0;
        const inWindow = nights.filter((nt) => nt.wakeDay > dayNum - window && nt.wakeDay <= dayNum);
        const enough = inWindow.length >= r.attributes.rhythm.min_nights; // a few nights are needed to mean anything
        const rh = enough ? rhythm(sleepRegularityMinutes(inWindow), r) : 0;
        unrated = total === 0 && !enough;
        bd = wilBreakdown(adherence, rh, r);
        active = (checks.get(i)?.passed ?? 0) > 0;
      }

      const rawVal = bd.raw;
      const sm = smooth(state.get(attr)!, { dayIndex: i, raw: rawVal, active, inn: innDays.has(i), floorApplies }, r);
      state.set(attr, sm.state);
      out.push({
        date,
        attr,
        effort: eff,
        capability: capPct,
        raw: rawVal,
        shown: sm.shown,
        peak: sm.state.peak,
        floor: sm.floor,
        reason: { kind: sm.kind, unrated, at_risk: sm.atRisk, inn: innDays.has(i), capability: capInfo, ...(i === n - 1 ? { parts: bd.parts, adjustments: bd.adjustments } : {}) },
      });
    }
  }

  // Latest day: attach the events behind each attribute (every number traceable to events, rule 3).
  // Each event's share is its decayed contribution to the 90-day effort window, so shares add up to E90.
  const decay = 0.5 ** (1 / r.attributes.effort_half_life_days);
  let sumAll = 0;
  for (let k = 0; k < window; k++) sumAll += decay ** k;
  const scale = window / sumAll;
  const lastIdx = n - 1;
  const shares = new Map<string, Map<string, Map<string, number>>>(); // attr -> skill -> event id -> E90 share
  for (const x of rows) {
    const age = lastIdx - (dayNumber(x.day) - start);
    if (!x.counts_to_attr || age < 0 || age >= window) continue;
    for (const [attr, w] of Object.entries(r.skill_attribute_weights[x.skill_id] ?? {}) as [AttrCode, number][]) {
      const bySkill = shares.get(attr) ?? shares.set(attr, new Map()).get(attr)!;
      const byEvent = bySkill.get(x.skill_id) ?? bySkill.set(x.skill_id, new Map()).get(x.skill_id)!;
      const id = x.event_id ?? x.task_id!;
      byEvent.set(id, (byEvent.get(id) ?? 0) + x.eff_xp * w * decay ** age * scale);
    }
  }
  for (const snap of out.slice(-ATTRS.length)) {
    const bySkill = shares.get(snap.attr);
    if (!bySkill) continue;
    const contrib: NonNullable<SnapshotReason['contributing']> = [];
    for (const [skill, evs] of bySkill) {
      const top = [...evs.entries()].sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])).slice(0, 5);
      contrib.push({ skill, e90: [...evs.values()].reduce((a, b) => a + b, 0), events: top.map(([id, e90]) => ({ id, e90 })) });
    }
    snap.reason.contributing = contrib.sort((a, b) => b.e90 - a.e90 || a.skill.localeCompare(b.skill));
    snap.reason.effort_inputs = { e90: contrib.reduce((a, c) => a + c.e90, 0), e_ref: eRefFor(snap.attr, r) };
  }
  return out;
}

function eRefFor(attr: AttrCode, r: Rules): number {
  if (attr === 'STR' || attr === 'AGI' || attr === 'VIT') return r.attributes.measured[attr].E_ref;
  if (attr === 'INT' || attr === 'DEX') return r.attributes.earned[attr].E_ref;
  return 0;
}

interface Night {
  wakeDay: number; // local day number of the wake-up
  onset: number; // minutes after local midnight
  wake: number;
}

/** One entry per night (stage segments grouped by the evening they started), computed once per projection. */
function sleepNights(segs: EngineEvent[], tz: string, r: Rules): Night[] {
  const groups = new Map<string, { start: number; end: number }>();
  for (const e of segs) {
    const key = localDay(new Date(Date.parse(e.start_at) - r.sleep.night_boundary_hours * 3_600_000).toISOString(), tz);
    const g = groups.get(key) ?? { start: Infinity, end: -Infinity };
    g.start = Math.min(g.start, Date.parse(e.start_at));
    g.end = Math.max(g.end, Date.parse(e.end_at));
    groups.set(key, g);
  }
  const fmt = new Intl.DateTimeFormat('en-GB', { timeZone: tz, hour: '2-digit', minute: '2-digit', hour12: false });
  const mins = (ms: number) => {
    const [h, m] = fmt.format(new Date(ms)).split(':').map(Number);
    return (h % 24) * 60 + m;
  };
  return [...groups.values()]
    .map((g) => ({ wakeDay: dayNumber(localDay(new Date(g.end).toISOString(), tz)), onset: mins(g.start), wake: mins(g.end) }))
    .sort((a, b) => a.wakeDay - b.wakeDay);
}

/** Std. dev. (minutes) of sleep onset and wake times, treating clock times circularly around midnight. */
function sleepRegularityMinutes(nights: Night[]): number {
  if (nights.length < 2) return 0;
  const circStd = (values: number[]): number => {
    const ang = values.map((v) => (v / 1440) * 2 * Math.PI);
    const c = ang.reduce((a, x) => a + Math.cos(x), 0) / ang.length;
    const s = ang.reduce((a, x) => a + Math.sin(x), 0) / ang.length;
    const rLen = Math.min(1, Math.sqrt(c * c + s * s));
    return (Math.sqrt(-2 * Math.log(Math.max(rLen, 1e-12))) / (2 * Math.PI)) * 1440;
  };
  return (circStd(nights.map((n) => n.onset)) + circStd(nights.map((n) => n.wake))) / 2;
}
