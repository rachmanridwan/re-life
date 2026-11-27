import type { IngestedEvent, IngestRules } from './types.ts';

/** Local calendar day (YYYY-MM-DD) of an instant in an IANA time zone. */
const dayFormatters = new Map<string, Intl.DateTimeFormat>();
export function localDay(iso: string, tz: string): string {
  let f = dayFormatters.get(tz);
  if (!f) {
    f = new Intl.DateTimeFormat('en-CA', { timeZone: tz, year: 'numeric', month: '2-digit', day: '2-digit' });
    dayFormatters.set(tz, f);
  }
  return f.format(new Date(iso));
}

function num(v: unknown): number | null {
  return typeof v === 'number' && Number.isFinite(v) ? v : null;
}

/**
 * Plausibility holds (GAME_DESIGN §4). Held events are stored but not credited and show up as
 * "Needs a check". Thresholds come from rules (never hard-coded). Returns a new array;
 * an event that already carries a hold_reason keeps it.
 */
export function applyHolds(events: IngestedEvent[], rules: IngestRules, tz: string): IngestedEvent[] {
  const h = rules.plausibility_holds;
  // Day totals are judged on events that can earn XP only: self-reported (tier C) entries must
  // never push a verified day over a limit (AGENTS.md rule 1).
  const live = events.filter((e) => e.hold_reason === null && rules.tiers[e.tier].xp_weight > 0);

  const stepsByDay = new Map<string, number>();
  const hoursByDaySkill = new Map<string, number>();
  for (const e of live) {
    const day = localDay(e.start_at, tz);
    if (e.kind === 'steps') stepsByDay.set(day, (stepsByDay.get(day) ?? 0) + (num(e.quantity.steps) ?? 0));
    if (e.activity && e.kind !== 'steps' && e.kind !== 'metric') {
      const hours = (Date.parse(e.end_at) - Date.parse(e.start_at)) / 3_600_000;
      const k = `${day}|${e.activity}`;
      hoursByDaySkill.set(k, (hoursByDaySkill.get(k) ?? 0) + hours);
    }
  }

  return events.map((e) => {
    if (e.hold_reason !== null) return e;
    const day = localDay(e.start_at, tz);
    const durationH = (Date.parse(e.end_at) - Date.parse(e.start_at)) / 3_600_000;
    const dist = num(e.quantity.distance_km);
    let reason: string | null = null;

    if (e.kind === 'steps' && (stepsByDay.get(day) ?? 0) > h.steps_per_day_max) reason = 'steps_per_day';
    else if (e.activity === 'running' && dist !== null && dist > h.running_pace_min_distance_km && durationH > 0) {
      const secPerKm = (durationH * 3600) / dist;
      if (secPerKm < h.running_pace_min_sec_per_km) reason = 'running_pace';
    } else if (e.activity === 'cycling' && dist !== null && durationH > 0 && dist / durationH > h.cycling_speed_max_kmh) {
      reason = 'cycling_speed';
    } else if (h.zone4_requires_hr && (num(e.quantity.claimed_zone) ?? 0) >= 4 && num(e.quantity.avg_hr) === null) {
      reason = 'zone4_without_hr';
    }
    if (reason === null && e.activity && e.kind !== 'steps' && e.kind !== 'metric') {
      if ((hoursByDaySkill.get(`${day}|${e.activity}`) ?? 0) > h.single_skill_hours_per_day_max) reason = 'skill_hours_per_day';
    }
    return reason === null ? e : { ...e, hold_reason: reason };
  });
}
