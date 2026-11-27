import type { Rules } from './rules.ts';
import type { Tier } from './types.ts';

/** Daily soft cap per skill (GAME_DESIGN §4): first `full` XP count fully, the rest approaches +asymptote. */
export function softCap(raw: number, r: Rules): number {
  const { full, extra_asymptote: extra } = r.soft_cap_per_skill_per_day;
  if (raw <= full) return raw;
  return full + extra * (1 - Math.exp(-(raw - full) / extra));
}

/** XP weight of a tier. Proof (B) counts half until reviewed. */
export function tierWeight(tier: Tier, r: Rules, reviewed = false): number {
  const t = r.tiers[tier];
  return tier === 'B' && reviewed && t.xp_weight_after_review !== undefined ? t.xp_weight_after_review : t.xp_weight;
}

/** Whether an event of this tier feeds attributes (never true for tier C). */
export function countsToAttributes(tier: Tier, r: Rules): boolean {
  return r.tiers[tier].counts_to_attributes;
}

/**
 * Intensity multiplier from average heart rate (wearable). Without HR, or without age (needed for
 * max HR), intensity is the default 1.0.
 */
export function intensityFromHr(avgHr: number | null, age: number | null, r: Rules): number {
  const i = r.intensity;
  if (avgHr === null || age === null || !(avgHr > 0)) return i.default;
  const maxHr = i.max_hr_age_offset - age;
  const pct = avgHr / maxHr;
  const z = i.hr_zone_floor_pct_max_hr;
  if (pct >= z.z4) return i.hr_zone_4_plus;
  if (pct >= z.z3) return i.hr_zone_3;
  if (pct >= z.z2) return i.hr_zone_2;
  return i.default;
}

/** Device bonus, never above the configured maximum uplift. */
export function deviceBonus(isWearable: boolean, r: Rules): number {
  if (!isWearable) return 1;
  return Math.min(r.device_bonus.wearable, r.intensity.max_device_uplift);
}

/** Sleep XP for one night (GAME_DESIGN §4): full at >= min hours, linear to 0 at the zero threshold. */
export function sleepNightXp(hours: number, r: Rules): number {
  const n = r.non_minute_xp;
  if (hours >= n.sleep_min_hours_full) return n.sleep_full_night_xp;
  if (hours <= n.sleep_zero_below_hours) return 0;
  return (n.sleep_full_night_xp * (hours - n.sleep_zero_below_hours)) / (n.sleep_min_hours_full - n.sleep_zero_below_hours);
}
