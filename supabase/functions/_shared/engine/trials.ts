// Server-side verification of Trials and focus sessions. Pure; thresholds come from rules.
//
// The app measures (camera pose counts, GPS, foreground time) and reports. The server never trusts
// a client "verified" flag or a client distance: it re-checks the evidence and decides the tier.
//   - a result that fails the checks is rejected (Trials) or stored as tier C, a ghost (focus)
//   - a result that passes is tier S (GAME_DESIGN §9: recorded by the device)
import { cooperVo2max, plankPercentile, pushupPercentile, vo2maxPercentile } from './norms.ts';
import type { Rules, Sex, TrialId } from './rules.ts';
import type { Tier } from './types.ts';

// ---------------------------------------------------------------- Trials

export interface TrialSubmission {
  trial: TrialId;
  /** Push-ups: reps. Plank: hold seconds. Cooper: ignored (the server measures the track). */
  value?: number;
  duration_s?: number;
  /** 0..1 average pose confidence (push-ups, plank). */
  confidence?: number;
  /** Cooper only: [seconds since start, latitude, longitude]. Used for the check, then discarded. */
  track?: [number, number, number][];
}

export interface TrialOutcome {
  ok: true;
  trial: TrialId;
  /** Reps, seconds or metres: the measured value that is stored. */
  value: number;
  duration_s: number;
  /** Cooper only. */
  vo2max: number | null;
  /** The number the percentile was looked up with (reps, seconds or VO2max). */
  norm_value: number;
  percentile: number;
  gap_s: number | null;
}

export interface TrialRejection {
  ok: false;
  reason: string;
}

const finite = (v: unknown): v is number => typeof v === 'number' && Number.isFinite(v);

/** Great-circle distance in metres. */
export function haversine(a: [number, number], b: [number, number]): number {
  const R = 6_371_000;
  const rad = Math.PI / 180;
  const dLat = (b[0] - a[0]) * rad;
  const dLon = (b[1] - a[1]) * rad;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(a[0] * rad) * Math.cos(b[0] * rad) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

export interface TrackCheck {
  ok: boolean;
  reason?: string;
  meters: number;
  duration_s: number;
  gap_s: number;
}

/** Cooper run: distance comes from the track, never from the client. */
export function checkCooperTrack(track: [number, number, number][] | undefined, r: Rules): TrackCheck {
  const c = r.trials.cooper;
  const bad = (reason: string): TrackCheck => ({ ok: false, reason, meters: 0, duration_s: 0, gap_s: 0 });
  if (!Array.isArray(track) || track.length < c.min_points) return bad('too_few_points');
  if (track.length > c.max_points) return bad('too_many_points');
  let meters = 0;
  let gap = 0;
  for (let i = 0; i < track.length; i++) {
    const p = track[i];
    if (!Array.isArray(p) || p.length !== 3 || !p.every(finite)) return bad('bad_point');
    if (Math.abs(p[1]) > 90 || Math.abs(p[2]) > 180) return bad('bad_point');
    if (i === 0) continue;
    const q = track[i - 1];
    const dt = p[0] - q[0];
    if (!(dt > 0)) return bad('time_not_increasing');
    const d = haversine([q[1], q[2]], [p[1], p[2]]);
    if (d / dt > c.max_speed_m_s) return bad('implausible_speed');
    if (dt > c.gap_after_s) gap += dt - c.gap_after_s;
    meters += d;
  }
  const duration = track[track.length - 1][0] - track[0][0];
  if (Math.abs(duration - c.duration_s) > c.duration_tolerance_s) return { ok: false, reason: 'wrong_duration', meters, duration_s: duration, gap_s: gap };
  if (gap > c.max_gap_total_s) return { ok: false, reason: 'gps_gaps', meters, duration_s: duration, gap_s: gap };
  if (meters < c.min_distance_m) return { ok: false, reason: 'too_short', meters, duration_s: duration, gap_s: gap };
  if (meters > c.max_distance_m) return { ok: false, reason: 'implausible_distance', meters, duration_s: duration, gap_s: gap };
  return { ok: true, meters, duration_s: duration, gap_s: gap };
}

export interface Profile {
  birth_year: number | null;
  sex_for_norms: Sex | null;
}

/** Validate a submitted Trial and look up its percentile. `year` is the current calendar year. */
export function evaluateTrial(s: TrialSubmission, profile: Profile, year: number, r: Rules): TrialOutcome | TrialRejection {
  const t = r.trials;
  const reject = (reason: string): TrialRejection => ({ ok: false, reason });
  if (s.trial === 'pushups') {
    const p = t.pushups;
    if (!finite(s.value) || !Number.isInteger(s.value) || s.value < 1) return reject('no_reps');
    if (!finite(s.duration_s) || Math.abs(s.duration_s - p.duration_s) > p.duration_tolerance_s) return reject('wrong_duration');
    if (!finite(s.confidence) || s.confidence < p.min_confidence) return reject('low_confidence');
    if (s.value > p.max_reps || s.value / s.duration_s > p.max_reps_per_s) return reject('implausible_count');
    const pct = pushupPercentile(s.value, profile.birth_year, profile.sex_for_norms, year, r);
    return { ok: true, trial: 'pushups', value: s.value, duration_s: s.duration_s, vo2max: null, norm_value: s.value, percentile: pct, gap_s: null };
  }
  if (s.trial === 'plank') {
    const p = t.plank;
    if (!finite(s.value) || s.value < p.min_s) return reject('too_short');
    if (s.value > p.max_s) return reject('implausible_duration');
    if (!finite(s.confidence) || s.confidence < p.min_confidence) return reject('low_confidence');
    const pct = plankPercentile(s.value, profile.sex_for_norms, r);
    return { ok: true, trial: 'plank', value: s.value, duration_s: s.value, vo2max: null, norm_value: s.value, percentile: pct, gap_s: null };
  }
  if (s.trial === 'cooper') {
    const chk = checkCooperTrack(s.track, r);
    if (!chk.ok) return reject(chk.reason ?? 'bad_track');
    const meters = Math.round(chk.meters);
    const vo2 = Math.max(0, cooperVo2max(meters, r));
    const pct = vo2maxPercentile(vo2, profile.birth_year, profile.sex_for_norms, year, r);
    return { ok: true, trial: 'cooper', value: meters, duration_s: Math.round(chk.duration_s), vo2max: Math.round(vo2 * 10) / 10, norm_value: vo2, percentile: pct, gap_s: Math.round(chk.gap_s) };
  }
  return reject('unknown_trial');
}

/** Days left before a Trial can be retaken; 0 when it can be taken now. */
export function cooldownRemainingDays(lastTakenAt: string | null, now: Date, r: Rules): number {
  if (!lastTakenAt) return 0;
  const readyAt = Date.parse(lastTakenAt) + r.trials.retake_cooldown_days * 86_400_000;
  return Math.max(0, Math.ceil((readyAt - now.getTime()) / 86_400_000));
}

// ---------------------------------------------------------------- focus sessions

export interface FocusInterruption {
  /** Seconds since the session started when the app left the foreground. */
  at_s: number;
  /** How long it stayed away, in seconds. */
  away_s: number;
}

export interface FocusSubmission {
  tag: string;
  planned_min: number;
  started_at: string;
  ended_at: string;
  interruptions: FocusInterruption[];
}

export interface FocusVerdict {
  ok: boolean;
  /** Why the session was refused outright (nothing is stored). */
  reason?: string;
  tier?: Tier;
  /** Why a stored session is not verified (tier C): too many or too long interruptions. */
  unverified_reason?: string | null;
  skill?: string;
  actual_min?: number;
}

/**
 * GAME_DESIGN §9: verified (tier S) when the app stayed in the foreground with at most
 * `max_interruptions` interruptions, each shorter than `max_interruption_s`. Anything else is stored
 * as tier C so the user sees it, but it moves nothing (AGENTS rule 1). Time away counts out of the
 * session: a 30-minute session with 10 minutes away is credited 20.
 */
export function evaluateFocus(s: FocusSubmission, now: Date, r: Rules): FocusVerdict {
  const f = r.focus;
  const skill = Object.hasOwn(f.tag_skill, s.tag) ? f.tag_skill[s.tag] : undefined;
  if (!skill) return { ok: false, reason: 'unknown_tag' };
  const start = Date.parse(s.started_at);
  const end = Date.parse(s.ended_at);
  if (!Number.isFinite(start) || !Number.isFinite(end) || end <= start) return { ok: false, reason: 'bad_times' };
  if (end > now.getTime() + 60_000) return { ok: false, reason: 'in_the_future' };
  // The server cannot see the past: a session must be reported soon after it ends, so history cannot be written later.
  if (end < now.getTime() - f.max_report_delay_min * 60_000) return { ok: false, reason: 'too_old' };
  const wallMin = (end - start) / 60_000;
  if (wallMin > f.max_minutes) return { ok: false, reason: 'too_long' };
  if (!finite(s.planned_min) || s.planned_min < f.min_minutes || s.planned_min > f.max_minutes) return { ok: false, reason: 'bad_plan' };
  if (!Array.isArray(s.interruptions) || s.interruptions.length > 200) return { ok: false, reason: 'bad_interruptions' };
  let awayS = 0;
  for (const i of s.interruptions) {
    if (!i || !finite(i.at_s) || !finite(i.away_s) || i.at_s < 0 || i.away_s < 0 || i.at_s > wallMin * 60 + 1) return { ok: false, reason: 'bad_interruptions' };
    awayS += i.away_s;
  }
  const actualMin = Math.max(0, wallMin - awayS / 60);
  if (actualMin < f.min_minutes) return { ok: false, reason: 'too_short' };
  let unverified: string | null = null;
  if (s.interruptions.length > f.max_interruptions) unverified = 'too_many_interruptions';
  else if (s.interruptions.some((i) => i.away_s >= f.max_interruption_s)) unverified = 'interruption_too_long';
  return { ok: true, tier: unverified ? 'C' : 'S', unverified_reason: unverified, skill, actual_min: Math.round(actualMin * 100) / 100 };
}

/**
 * Verified focus minutes for one skill on one local day are limited like any other source
 * (plausibility_holds.single_skill_hours_per_day_max). `prior` are the user's stored verified sessions.
 * Returns true when adding `minutes` would pass the limit, so the session is stored as tier C.
 */
export function focusDayLimitExceeded(prior: { skill: string; day: string; minutes: number }[], skill: string, day: string, minutes: number, r: Rules): boolean {
  const used = prior.filter((p) => p.skill === skill && p.day === day).reduce((a, p) => a + p.minutes, 0);
  return used + minutes > r.plausibility_holds.single_skill_hours_per_day_max * 60;
}

/** True when [start, end) overlaps any stored session: one person cannot focus twice at the same time. */
export function overlapsSession(prior: { started_at: string; ended_at: string }[], start: string, end: string): boolean {
  const a = Date.parse(start);
  const b = Date.parse(end);
  return prior.some((p) => Date.parse(p.started_at) < b && Date.parse(p.ended_at) > a);
}
