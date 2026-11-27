import type { HealthKitPoint, IngestConfig, RawEvent } from './types.ts';

const MS_PER_MIN = 60_000;

function minutes(p: HealthKitPoint): number {
  return Math.max(0, (Date.parse(p.date_to) - Date.parse(p.date_from)) / MS_PER_MIN);
}

/**
 * Turn one uploaded HealthKit point into an event. Returns null for types we do not ingest.
 * Tier is NOT decided here (see tier.ts); this only maps type -> kind/skill/quantity.
 */
export function normalizeHealthKit(p: HealthKitPoint, cfg: Pick<IngestConfig, 'workoutMap'>): RawEvent | null {
  const base = {
    external_id: p.uuid,
    source_kind: 'healthkit' as const,
    start_at: new Date(p.date_from).toISOString(),
    end_at: new Date(p.date_to).toISOString(),
    was_user_entered: p.recording_method === 'manual',
    source_bundle: p.source_id,
    device: p.device_model ?? null,
  };

  switch (p.type) {
    case 'WORKOUT': {
      const t = p.workout?.type ?? '';
      const activity = Object.hasOwn(cfg.workoutMap.map, t) ? cfg.workoutMap.map[t] : null;
      const w = p.workout;
      return {
        ...base,
        kind: 'workout',
        activity,
        quantity: {
          workout_type: t,
          duration_min: round(minutes(p)),
          distance_km: w?.distance_m != null ? round(w.distance_m / 1000, 3) : null,
          energy_kcal: w?.energy_kcal ?? null,
          avg_hr: w?.avg_hr ?? null,
          max_hr: w?.max_hr ?? null,
        },
        hold_reason: activity === null ? 'unmapped_activity' : null,
      };
    }
    case 'STEPS':
      return { ...base, kind: 'steps', activity: 'walking', quantity: { steps: Math.round(p.value ?? 0) } };
    case 'SLEEP_ASLEEP':
      return { ...base, kind: 'sleep', activity: 'sleep', quantity: { duration_min: round(minutes(p)) } };
    case 'MINDFULNESS':
      return { ...base, kind: 'mindful', activity: 'mindfulness', quantity: { duration_min: round(minutes(p)) } };
    case 'HEART_RATE':
    case 'RESTING_HEART_RATE':
    case 'HEART_RATE_VARIABILITY_SDNN':
    case 'VO2MAX':
      // Capability signals; the rules engine (M2) reads these. They never earn skill XP.
      return { ...base, kind: 'metric', activity: null, quantity: { metric: p.type, value: p.value, unit: p.unit } };
    default:
      return null;
  }
}

function round(n: number, digits = 2): number {
  const f = 10 ** digits;
  return Math.round(n * f) / f;
}
