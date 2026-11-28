// Pure types for the ingestion engine. No runtime-specific imports: this module runs under
// Deno (Edge Functions) and Node (tests, `node --test`). No enums or parameter properties,
// so Node can strip the types.

export type Tier = 'S' | 'A' | 'B' | 'C';

/** 'app' = measured by ReLife itself (Trials, focus sessions). The tier is set by the verifying function, never by tier.ts. */
export type SourceKind = 'healthkit' | 'github' | 'wakatime' | 'strava' | 'proof' | 'manual' | 'app';

export type Quantity = Record<string, number | string | boolean | null>;

/** An event as the ingest function stores it (before tier/hold are decided). */
export interface RawEvent {
  /** Unique within the source; with source_id it is the dedupe-on-retry key. */
  external_id: string;
  source_kind: SourceKind;
  /** workout | steps | sleep | mindful | metric | pr_merged | review | coding | proof */
  kind: string;
  /** Skill id from config/skills.json, or null when nothing earns XP from it. */
  activity: string | null;
  start_at: string; // ISO 8601 UTC
  end_at: string;
  quantity: Quantity;
  /** HKMetadataKeyWasUserEntered (HealthKit) / manual flag. */
  was_user_entered: boolean;
  /** Source bundle id (HealthKit) used for the whitelist. */
  source_bundle: string | null;
  device: string | null;
  /** Set by the normalizer when it cannot credit the event at all. */
  hold_reason?: string | null;
}

export interface IngestedEvent extends RawEvent {
  /** Stable reference used in links: `${source_kind}:${external_id}`. */
  ref: string;
  tier: Tier;
  hold_reason: string | null;
}

export interface EventLink {
  /** ref of the event that was merged away. */
  event: string;
  /** ref of the event that absorbed it. */
  merged_into: string;
}

export interface SourceWhitelist {
  version: number;
  prefixes: string[];
  bundle_ids: string[];
}

export interface WorkoutMap {
  version: number;
  map: Record<string, string | null>;
}

/** The subset of rules v1 the ingestion engine reads. All values come from config. */
export interface IngestRules {
  tiers: Record<Tier, { xp_weight: number }>;
  dedupe: { min_overlap: number };
  plausibility_holds: {
    steps_per_day_max: number;
    running_pace_min_sec_per_km: number;
    running_pace_min_distance_km: number;
    cycling_speed_max_kmh: number;
    single_skill_hours_per_day_max: number;
    zone4_requires_hr: boolean;
  };
}

export interface IngestConfig {
  rules: IngestRules;
  whitelist: SourceWhitelist;
  workoutMap: WorkoutMap;
}

/** A HealthKit point as the app uploads it (shape of the Flutter `health` package). */
export interface HealthKitPoint {
  uuid: string;
  /** HealthDataType name, e.g. STEPS, WORKOUT, SLEEP_ASLEEP, HEART_RATE. */
  type: string;
  value: number | null;
  unit: string | null;
  date_from: string;
  date_to: string;
  source_id: string;
  source_name?: string;
  /** 'manual' mirrors HKMetadataKeyWasUserEntered == true. */
  recording_method: 'manual' | 'automatic' | 'active' | 'unknown';
  device_model?: string | null;
  workout?: {
    type: string;
    distance_m?: number | null;
    energy_kcal?: number | null;
    avg_hr?: number | null;
    max_hr?: number | null;
  } | null;
}
