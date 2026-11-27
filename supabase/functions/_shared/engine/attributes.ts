import type { AttrCode, MeasuredAttr, Rules } from './rules.ts';

/**
 * Effort (GAME_DESIGN §5.1): exponentially weighted 90-day attribute XP, scaled to a 90-day sum,
 * then min(1, sqrt(E90 / E_ref)).
 *
 * `history` is the daily attribute XP, oldest first; `end` (exclusive, default all) is the index after today. The scale factor uses ALL
 * window weights even when fewer days exist (exactly as the reference simulation does).
 */
export function effort(history: number[], eRef: number, r: Rules, end = history.length): number {
  const w = r.attributes.window_days;
  const decay = 0.5 ** (1 / r.attributes.effort_half_life_days);
  let sumAll = 0;
  for (let k = 0; k < w; k++) sumAll += decay ** k;
  let e = 0;
  const n = Math.min(w, end);
  for (let k = 0; k < n; k++) e += history[end - 1 - k] * decay ** k;
  e *= w / sumAll;
  return Math.min(1, Math.sqrt(e / eRef));
}

/** Capability weight from the age of the signal: full for `full_days`, then linear to `min_weight`. */
export function capabilityAgeWeight(ageDays: number, r: Rules): number {
  const a = r.attributes.capability_aging;
  if (ageDays <= a.full_days) return 1;
  if (ageDays >= a.min_weight_at_days) return a.min_weight;
  const t = (ageDays - a.full_days) / (a.min_weight_at_days - a.full_days);
  return 1 - t * (1 - a.min_weight);
}

/** One weighted input of an attribute, on the 0-99 scale. `weight x value` is its contribution. */
export interface Part {
  key: string;
  label: string;
  weight: number;
  value: number;
}

/** A signed correction applied after the weighted parts (credential bonus, wearable cap, clamp). */
export interface Adjustment {
  key: string;
  label: string;
  delta: number;
}

/** raw = sum(weight x value) + sum(delta), exactly: the Breakdown screen shows this arithmetic. */
export interface Breakdown {
  raw: number;
  parts: Part[];
  adjustments: Adjustment[];
}

const sumParts = (parts: Part[]) => parts.reduce((a, p) => a + p.weight * p.value, 0);

/**
 * Measured attribute (STR, AGI, VIT). A missing capability counts as 0 (Unrated, flagged by the
 * caller). Without a wearable VIT is capped (`cap_without_wearable`), shown as its own adjustment.
 */
export function measuredBreakdown(code: 'STR' | 'AGI' | 'VIT', effortValue: number, capabilityPct: number | null, hasWearable: boolean, r: Rules): Breakdown {
  const m: MeasuredAttr = r.attributes.measured[code];
  const parts: Part[] = [
    { key: 'capability', label: 'Capability', weight: m.w_cap, value: capabilityPct === null ? 0 : (Math.min(capabilityPct, 99) / 100) * 99 },
    { key: 'effort', label: 'Effort, 90 days', weight: m.w_eff, value: 99 * effortValue },
  ];
  let raw = sumParts(parts);
  const adjustments: Adjustment[] = [];
  if (m.cap_without_wearable !== undefined && !hasWearable && raw > m.cap_without_wearable) {
    adjustments.push({ key: 'wearable_cap', label: 'Capped without a wearable', delta: m.cap_without_wearable - raw });
    raw = m.cap_without_wearable;
  }
  return { raw, parts, adjustments };
}

export function earnedBreakdown(code: 'INT' | 'DEX', effortValue: number, consistency: number, credentialBonus: number, r: Rules): Breakdown {
  const e = r.attributes.earned[code];
  const parts: Part[] = [
    { key: 'effort', label: 'Effort, 90 days', weight: e.w_eff, value: 99 * effortValue },
    { key: 'consistency', label: 'Consistency', weight: e.w_consistency, value: 99 * consistency },
  ];
  const adjustments: Adjustment[] = [];
  let raw = sumParts(parts);
  const bonus = Math.min(credentialBonus, r.attributes.credential_bonus.max_per_attribute);
  if (bonus > 0) {
    adjustments.push({ key: 'credential_bonus', label: 'Credentials', delta: bonus });
    raw += bonus;
  }
  if (raw > 99) {
    adjustments.push({ key: 'max', label: 'Maximum is 99', delta: 99 - raw });
    raw = 99;
  }
  return { raw, parts, adjustments };
}

export function wilBreakdown(adherence: number, rhythmValue: number, r: Rules): Breakdown {
  const w = r.attributes.WIL.ios;
  const parts: Part[] = [
    { key: 'adherence', label: 'Habit adherence', weight: w.adherence, value: 99 * adherence },
    { key: 'rhythm', label: 'Sleep rhythm', weight: w.rhythm, value: 99 * rhythmValue },
  ];
  return { raw: sumParts(parts), parts, adjustments: [] };
}

export const measuredRaw = (code: 'STR' | 'AGI' | 'VIT', effortValue: number, capabilityPct: number | null, hasWearable: boolean, r: Rules): number =>
  measuredBreakdown(code, effortValue, capabilityPct, hasWearable, r).raw;

export const earnedRaw = (code: 'INT' | 'DEX', effortValue: number, consistency: number, credentialBonus: number, r: Rules): number =>
  earnedBreakdown(code, effortValue, consistency, credentialBonus, r).raw;

export const wilRaw = (adherence: number, rhythmValue: number, r: Rules): number => wilBreakdown(adherence, rhythmValue, r).raw;

/** Rhythm 0..1 from the spread of sleep onset/wake times (minutes after midnight, circular-safe via caller). */
export function rhythm(stddevMinutes: number, r: Rules): number {
  return Math.max(0, 1 - stddevMinutes / r.attributes.rhythm.max_stddev_minutes);
}

export type ChangeKind = 'initial' | 'raised' | 'unchanged' | 'held_grace' | 'held_inn' | 'declined' | 'at_floor';

export interface SmoothState {
  shown: number | null;
  peak: number;
  day0: number | null;
  /** Day index of the last activity (Inn days count as active, so the grace clock restarts after a stay). */
  lastActive: number;
}

export interface SmoothInput {
  dayIndex: number;
  raw: number;
  /** The attribute received XP / a passed check today. */
  active: boolean;
  inn: boolean;
  /** False when the real measurement itself got worse: then the soft floor does not apply (GAME_DESIGN §6). */
  floorApplies: boolean;
}

export interface SmoothOut {
  state: SmoothState;
  shown: number;
  floor: number | null;
  kind: ChangeKind;
  /** The attribute would drop soon: grace ends within `atRiskDays` and the raw value is below what is shown. */
  atRisk: boolean;
}

export const initialSmoothState = (): SmoothState => ({ shown: null, peak: 0, day0: null, lastActive: 0 });

/**
 * Display smoothing (GAME_DESIGN §6): increases show immediately; no decrease during the grace
 * period; at most `max_drop_per_7_days` per week afterwards; never below max(day 0, 60% of peak)
 * through inactivity alone; no decrease during an Inn stay. Mirrors the reference simulation.
 */
export function smooth(prev: SmoothState, inp: SmoothInput, r: Rules): SmoothOut {
  const d = r.decline;
  let lastActive = prev.lastActive;
  if (inp.active || inp.inn) lastActive = inp.dayIndex;

  let val: number;
  let kind: ChangeKind;
  let floor: number | null = null;
  let day0 = prev.day0;

  if (prev.shown === null) {
    val = inp.raw;
    day0 = inp.raw;
    kind = 'initial';
  } else if (inp.raw >= prev.shown) {
    val = inp.raw;
    kind = inp.raw > prev.shown ? 'raised' : 'unchanged';
  } else if (inp.inn) {
    val = prev.shown;
    kind = 'held_inn';
  } else if (inp.dayIndex - lastActive < d.grace_days) {
    val = prev.shown;
    kind = 'held_grace';
  } else {
    floor = inp.floorApplies ? Math.max(d.floor_includes_day0 ? (day0 ?? 0) : 0, d.floor_ratio_of_peak * prev.peak) : Number.NEGATIVE_INFINITY;
    val = Math.max(inp.raw, prev.shown - d.max_drop_per_7_days / 7, Math.min(prev.shown, floor));
    kind = prev.shown - val > 1e-12 ? 'declined' : 'at_floor';
    if (floor === Number.NEGATIVE_INFINITY) floor = null;
  }

  const sinceActive = inp.dayIndex - lastActive;
  const graceLeft = d.grace_days - sinceActive;
  const atRisk = prev.shown !== null && !inp.inn && inp.raw < val && graceLeft > 0 && graceLeft <= d.at_risk_days;

  return {
    state: { shown: val, peak: Math.max(prev.peak, val), day0, lastActive },
    shown: val,
    floor,
    kind,
    atRisk,
  };
}

export function attrCodes(): AttrCode[] {
  return ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'];
}
