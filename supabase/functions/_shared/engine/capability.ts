// Capability signals that come from data we already ingest (wearables), as opposed to Trials which the
// `trial` function stores. Pure. Only verified events count: a typed-in VO2max (tier C) is ignored
// (AGENTS rule 1).
import { vo2maxPercentile } from './norms.ts';
import type { CapabilitySignal, EngineEvent } from './project.ts';
import type { Rules, Sex } from './rules.ts';

const VO2_SANE: [number, number] = [10, 90];

/**
 * The latest verified VO2MAX reading (Apple Watch) as an AGI capability signal. The same kind as the
 * Cooper Trial ('vo2max'), so the more recent of the two wins. Returns [] when there is none in range.
 */
export function wearableSignals(events: EngineEvent[], profile: { birth_year: number | null; sex_for_norms: Sex | null }, now: Date, r: Rules): CapabilitySignal[] {
  const since = now.getTime() - r.norms.wearable_vo2max_max_age_days * 86_400_000;
  let best: EngineEvent | null = null;
  for (const e of events) {
    if (e.kind !== 'metric' || e.quantity.metric !== 'VO2MAX' || e.merged || e.hold_reason !== null) continue;
    if (!r.tiers[e.tier].counts_to_attributes) continue;
    const v = e.quantity.value;
    if (typeof v !== 'number' || !Number.isFinite(v) || v < VO2_SANE[0] || v > VO2_SANE[1]) continue;
    const at = Date.parse(e.end_at);
    if (at < since || at > now.getTime() + 86_400_000) continue;
    if (!best || at > Date.parse(best.end_at) || (at === Date.parse(best.end_at) && e.id > best.id)) best = e;
  }
  if (!best) return [];
  const value = best.quantity.value as number;
  return [
    {
      id: `hk:${best.id}`,
      attr: 'AGI',
      kind: 'vo2max',
      value,
      percentile: vo2maxPercentile(value, profile.birth_year, profile.sex_for_norms, now.getUTCFullYear(), r),
      measured_at: best.end_at,
    },
  ];
}
