import type { RawEvent, SourceWhitelist, Tier } from './types.ts';

/** True when a HealthKit source bundle id may produce tier S data. */
export function isWhitelisted(bundle: string | null, wl: SourceWhitelist): boolean {
  if (!bundle) return false;
  return wl.bundle_ids.includes(bundle) || wl.prefixes.some((p) => bundle.startsWith(p));
}

/**
 * Authoritative trust tier (GAME_DESIGN §3). The server decides; the client's claim is ignored.
 *  - typed in by the user -> C, always (HKMetadataKeyWasUserEntered)
 *  - HealthKit from a non-whitelisted source -> C
 *  - HealthKit from a whitelisted source -> S
 *  - OAuth platforms (GitHub, WakaTime, Strava) -> A
 *  - proof attachments -> B
 *  - app (Trials, focus sessions) -> C here: only the `trial` and `focus` functions may raise it, after
 *    re-verifying the evidence on the server
 *  - everything else -> C
 */
export function assignTier(e: Pick<RawEvent, 'source_kind' | 'was_user_entered' | 'source_bundle'>, wl: SourceWhitelist): Tier {
  if (e.was_user_entered) return 'C';
  switch (e.source_kind) {
    case 'healthkit':
      return isWhitelisted(e.source_bundle, wl) ? 'S' : 'C';
    case 'github':
    case 'wakatime':
    case 'strava':
      return 'A';
    case 'proof':
      return 'B';
    default:
      return 'C';
  }
}

const RANK: Record<Tier, number> = { S: 3, A: 2, B: 1, C: 0 };

/** Positive when `a` outranks `b`. */
export function tierRank(a: Tier, b: Tier): number {
  return RANK[a] - RANK[b];
}
