// Typed view of config/rules/*.json (the `rules` table). Every number the engine uses comes from
// here (AGENTS.md rule 2). Pure types + validation; runs on Deno and Node.

import type { Tier } from './types.ts';

export type AttrCode = 'STR' | 'AGI' | 'VIT' | 'INT' | 'DEX' | 'WIL';
export const ATTRS: AttrCode[] = ['STR', 'AGI', 'VIT', 'INT', 'DEX', 'WIL'];

export interface CurveParams {
  a: number;
  p: number;
}

export interface MeasuredAttr {
  w_cap: number;
  w_eff: number;
  E_ref: number;
  cap_without_wearable?: number;
}

export interface RankDef {
  id: string;
  name: string;
  skill_level: number;
  attr_min: number | null;
  wil_min: number | null;
}

export interface ClassRules {
  dormant_after_days: number;
  /** How a family with several attributes (Body) becomes one number. */
  family_value: 'max';
  ranks: RankDef[];
  hybrid: { family_min: number; pairs: Record<string, [string, string]> };
  rare: { all_min: number; max_spread: number };
}

export interface AchievementRules {
  who_weekly_minutes: number;
  night_owl: { late_onset_min: number; early_onset_max: number; nights: number };
  comeback_drop: number;
  sleep_window_hours: [number, number];
}

export type TrialId = 'pushups' | 'plank' | 'cooper';
export type Sex = 'male' | 'female';

export interface TrialRules {
  retake_cooldown_days: number;
  cooper_vo2max: { intercept_m: number; m_per_ml: number };
  skill: Record<TrialId, string>;
  attr: Record<TrialId, 'STR' | 'AGI' | 'VIT'>;
  signal_kind: Record<TrialId, string>;
  pushups: { duration_s: number; duration_tolerance_s: number; min_confidence: number; max_reps: number; max_reps_per_s: number };
  plank: { min_s: number; max_s: number; min_confidence: number };
  cooper: {
    duration_s: number;
    duration_tolerance_s: number;
    max_gap_total_s: number;
    gap_after_s: number;
    max_speed_m_s: number;
    min_points: number;
    min_distance_m: number;
    max_distance_m: number;
    max_points: number;
  };
}

export interface FocusRules {
  min_minutes: number;
  max_minutes: number;
  max_interruptions: number;
  max_interruption_s: number;
  /** A session must be reported within this many minutes of ending: the server cannot see the past. */
  max_report_delay_min: number;
  tag_skill: Record<string, string>;
  coding_overlap_guard: boolean;
}

export interface NormRules {
  default_age: number;
  unknown_sex: 'average';
  vo2max_floor: number;
  vo2max_top_headroom_ratio: number;
  pushups: {
    category_percentiles: Record<string, number>;
    top_ratio: number;
    age_bands: number[];
    min_reps: Record<Sex, Record<string, number[]>>;
    min_reps_order: string[];
  };
  plank: { percentile_seconds: Record<Sex, Record<string, number>>; top_ratio: number };
  vo2max: { percentiles: number[]; age_bands: number[]; male: Record<string, number[]>; female: Record<string, number[]> };
  wearable_vo2max_max_age_days: number;
}

export interface Rules {
  version: number;
  tiers: Record<Tier, { xp_weight: number; xp_weight_after_review?: number; counts_to_attributes: boolean; ghost?: boolean }>;
  intensity: {
    default: number;
    hr_zone_2: number;
    hr_zone_3: number;
    hr_zone_4_plus: number;
    max_device_uplift: number;
    hr_zone_floor_pct_max_hr: { z2: number; z3: number; z4: number };
    max_hr_age_offset: number;
  };
  device_bonus: { wearable: number };
  soft_cap_per_skill_per_day: { full: number; extra_asymptote: number };
  non_minute_xp: {
    steps_per_xp: number;
    sleep_full_night_xp: number;
    sleep_min_hours_full: number;
    sleep_zero_below_hours: number;
    [k: string]: number;
  };
  double_count_guard: { walking_workouts_earn_minute_xp: boolean };
  sleep: { target_window_required: boolean; night_boundary_hours: number };
  dedupe: { min_overlap: number };
  plausibility_holds: {
    steps_per_day_max: number;
    running_pace_min_sec_per_km: number;
    running_pace_min_distance_km: number;
    cycling_speed_max_kmh: number;
    single_skill_hours_per_day_max: number;
    zone4_requires_hr: boolean;
  };
  curves: { skill: CurveParams; character: CurveParams; max_level: number };
  task_xp: { size: Record<'S' | 'M' | 'L', number>; daily_cap: number; proof_ratio_before_review: number };
  attributes: {
    window_days: number;
    effort_half_life_days: number;
    measured: Record<'STR' | 'AGI' | 'VIT', MeasuredAttr>;
    earned: {
      INT: { w_eff: number; w_consistency: number; E_ref: number };
      DEX: { w_eff: number; w_consistency: number; E_ref: number };
      consistency_min_minutes_per_day: number;
      event_equivalent_minutes: { pr_merged: number; review: number };
    };
    WIL: { ios: { adherence: number; rhythm: number } };
    credential_bonus: { max_per_attribute: number; full_months: number; after_ratio: number; photo_ratio_before_review: number };
    capability_aging: { full_days: number; min_weight: number; min_weight_at_days: number };
    rhythm: { max_stddev_minutes: number; min_nights: number };
    recompute_local_time: string;
  };
  decline: { grace_days: number; max_drop_per_7_days: number; floor_ratio_of_peak: number; floor_includes_day0: boolean; at_risk_days: number };
  inn: { days_per_rolling_year: number; min_stay_days: number };
  newcomer_boost: { multiplier: number; duration_days: number };
  rested_xp: { multiplier: number };
  skill_attribute_weights: Record<string, Partial<Record<AttrCode, number>>>;
  quests: {
    daily_count: number;
    weekly_count: number;
    history_days: number;
    steps_target_ratio_of_14d_median: number;
    steps_target_cap: number;
    steps_round_to: number;
    default_steps_target: number;
    minutes_target_ratio: number;
    minutes_round_to: number;
    min_minutes: number;
    default_minutes: number;
    easy_win_min_rate: number;
    sleep_hours_target: number;
    weekly_active_days_default: number;
    weekly_active_days_min: number;
    weekly_active_days_max: number;
    weekly_minutes_default: number;
    weekly_minutes_cap: number;
    active_day_min_minutes: number;
    focus_quests: Record<AttrCode, { skill?: string; type?: string }>;
    rested_xp: { daily: number; weekly: number };
  };
  habits: { late_sync_days: number; history_days: number };
  todo_categories: Record<string, string[]>;
  todo_link_kinds: string[];
  prologue: { rested_xp: number };
  training: { rested_xp_per_chapter: number; rested_xp_complete: number; lock_in_min_minutes: number; chapters: { n: number; id: string; available: boolean; arrives?: string }[] };
  first_quests: { streak_days: number; touch_grass_minutes: number; rested_xp: number };
  trials: TrialRules;
  account: { delete_reauth_minutes: number };
  classes: ClassRules;
  achievements: AchievementRules;
  patch_notes: { weeks_back: number; min_attr_delta: number; max_items: number; write_after_days: number };
  focus: FocusRules;
  norms: NormRules;
  cosmetics: Record<string, string>;
}

/** Throws with every problem found, so a bad rules version never reaches a recompute. */
export function validateRules(r: Rules, skillIds: string[]): void {
  const problems: string[] = [];
  const ids = new Set(skillIds);
  const weightIds = Object.keys(r.skill_attribute_weights);
  for (const id of weightIds) if (!ids.has(id)) problems.push(`skill_attribute_weights: unknown skill '${id}'`);
  for (const id of ids) if (!(id in r.skill_attribute_weights)) problems.push(`skill_attribute_weights: missing skill '${id}'`);
  for (const [id, row] of Object.entries(r.skill_attribute_weights)) {
    const sum = Object.values(row).reduce((a, b) => a + (b ?? 0), 0);
    if (Math.abs(sum - 1) > 1e-9) problems.push(`skill_attribute_weights.${id} sums to ${sum}, expected 1`);
    for (const k of Object.keys(row)) if (!ATTRS.includes(k as AttrCode)) problems.push(`skill_attribute_weights.${id}: unknown attribute '${k}'`);
  }
  for (const [name, c] of Object.entries({ skill: r.curves.skill, character: r.curves.character })) {
    if (!(c.a > 0) || !(c.p > 0)) problems.push(`curves.${name}: a and p must be positive`);
  }
  if (r.tiers.C.xp_weight !== 0 || r.tiers.C.counts_to_attributes) problems.push('tier C must weigh 0 and never count toward attributes (AGENTS rule 1)');
  if (r.rested_xp.multiplier < 1) problems.push('rested_xp.multiplier must be >= 1');
  for (const [cat, list] of Object.entries(r.todo_categories)) {
    for (const id of list) if (!ids.has(id)) problems.push(`todo_categories.${cat}: unknown skill '${id}'`);
  }
  for (const [t, id] of Object.entries(r.trials.skill)) if (!ids.has(id)) problems.push(`trials.skill.${t}: unknown skill '${id}'`);
  for (const [tag, id] of Object.entries(r.focus.tag_skill)) if (!ids.has(id)) problems.push(`focus.tag_skill.${tag}: unknown skill '${id}'`);
  for (const [t, a] of Object.entries(r.trials.attr)) if (!['STR', 'AGI', 'VIT'].includes(a)) problems.push(`trials.attr.${t}: '${a}' is not a measured attribute`);
  for (const t of ['pushups', 'plank', 'cooper'] as const) if (!(t in r.trials.signal_kind)) problems.push(`trials.signal_kind.${t}: missing`);
  if (!(r.account.delete_reauth_minutes > 0)) problems.push('account.delete_reauth_minutes must be positive');
  if (!(r.focus.max_report_delay_min > 0)) problems.push('focus.max_report_delay_min must be positive');
  const ranks = r.classes.ranks;
  if (!ranks.length) problems.push('classes.ranks: at least one rank is required');
  ranks.forEach((k, i) => {
    if (i > 0 && (k.skill_level <= ranks[i - 1].skill_level || (k.attr_min ?? 0) < (ranks[i - 1].attr_min ?? 0) || (k.wil_min ?? 0) < (ranks[i - 1].wil_min ?? 0))) {
      problems.push(`classes.ranks.${k.id}: every requirement must be at least that of the rank below`);
    }
  });
  if (!(r.classes.dormant_after_days >= 1)) problems.push('classes.dormant_after_days must be at least 1');
  if (r.classes.rare.max_spread < 0) problems.push('classes.rare.max_spread must not be negative');
  if (r.quests.daily_count < 1 || r.quests.weekly_count < 1) problems.push('quests: counts must be at least 1');
  if (problems.length) throw new Error(`Invalid rules v${r.version}:\n- ${problems.join('\n- ')}`);
}
