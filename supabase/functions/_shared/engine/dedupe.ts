import type { EventLink, IngestedEvent } from './types.ts';
import { tierRank } from './tier.ts';

function ms(iso: string): number {
  return Date.parse(iso);
}

/** Overlap as a share of the SHORTER event (an event inside a longer one counts as 100%). */
export function overlapRatio(a: IngestedEvent, b: IngestedEvent): number {
  const start = Math.max(ms(a.start_at), ms(b.start_at));
  const end = Math.min(ms(a.end_at), ms(b.end_at));
  const overlap = Math.max(0, end - start);
  const shorter = Math.min(ms(a.end_at) - ms(a.start_at), ms(b.end_at) - ms(b.start_at));
  if (shorter <= 0) return 0;
  return overlap / shorter;
}

function richness(e: IngestedEvent): number {
  return Object.values(e.quantity).filter((v) => v !== null && v !== undefined).length;
}

/** Winner first: higher tier, then richer data, then a stable tie-break on ref. */
export function compareForMerge(a: IngestedEvent, b: IngestedEvent): number {
  return tierRank(b.tier, a.tier) || richness(b) - richness(a) || (a.ref < b.ref ? -1 : a.ref > b.ref ? 1 : 0);
}

/**
 * Merge events that overlap >= minOverlap in time and share the same activity (GAME_DESIGN §4).
 * Only workouts and sleep are merged: step and metric samples are already de-duplicated by
 * HealthKit statistics, and a tiny sample must not swallow a workout.
 * Input must contain both new and previously stored events so a better new event can supersede
 * an old one. Deterministic: the result does not depend on input order.
 */
export function dedupe(events: IngestedEvent[], minOverlap: number): { kept: IngestedEvent[]; links: EventLink[] } {
  const mergeable = (e: IngestedEvent) => (e.kind === 'workout' || e.kind === 'sleep') && e.activity !== null;
  const sorted = [...events].filter(mergeable).sort(compareForMerge);
  const kept: IngestedEvent[] = [];
  const links: EventLink[] = [];
  for (const e of sorted) {
    const winner = kept.find((k) => k.activity === e.activity && overlapRatio(k, e) >= minOverlap);
    if (winner) links.push({ event: e.ref, merged_into: winner.ref });
    else kept.push(e);
  }
  const pass = events.filter((e) => !mergeable(e));
  return { kept: [...kept, ...pass], links: links.sort((a, b) => (a.event < b.event ? -1 : 1)) };
}
