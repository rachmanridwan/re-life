import { dedupe } from './dedupe.ts';
import { applyHolds } from './holds.ts';
import { assignTier } from './tier.ts';
import type { EventLink, IngestConfig, IngestedEvent, RawEvent } from './types.ts';

export function refOf(e: Pick<RawEvent, 'source_kind' | 'external_id'>): string {
  return `${e.source_kind}:${e.external_id}`;
}

export interface IngestResult {
  /** New events to store (tier and hold decided). Merged-away events are still stored, but linked. */
  events: IngestedEvent[];
  /** Links for new events and for stored events superseded by a new one. */
  links: EventLink[];
}

/**
 * Authoritative ingestion: decide tier, merge duplicates, apply plausibility holds.
 * `existing` are already-stored events in the same time window (so duplicates across syncs and
 * across sources are merged). Pure and deterministic.
 */
export function ingest(raw: RawEvent[], existing: IngestedEvent[], cfg: IngestConfig, tz: string): IngestResult {
  const known = new Set(existing.map((e) => e.ref));
  const fresh: IngestedEvent[] = [];
  for (const r of raw) {
    const ref = refOf(r);
    if (known.has(ref)) continue; // retry of an event we already have
    known.add(ref);
    fresh.push({ ...r, ref, tier: assignTier(r, cfg.whitelist), hold_reason: r.hold_reason ?? null });
  }

  const { links } = dedupe([...existing, ...fresh], cfg.rules.dedupe.min_overlap);
  const merged = new Set(links.map((l) => l.event));
  const freshRefs = new Set(fresh.map((e) => e.ref));
  const relevantLinks = links.filter((l) => freshRefs.has(l.event) || freshRefs.has(l.merged_into));

  // Holds are judged on the events that still count after merging.
  const survivors = [...existing, ...fresh].filter((e) => !merged.has(e.ref));
  const held = new Map(applyHolds(survivors, cfg.rules, tz).map((e) => [e.ref, e]));
  const events = fresh.map((e) => held.get(e.ref) ?? e);
  return { events, links: relevantLinks };
}
