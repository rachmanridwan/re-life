// Norm lookups: a measured value -> percentile (0..99) against age/sex tables (GAME_DESIGN §5.1).
// Pure. Every table and anchor comes from rules.norms (AGENTS rule 2).
//
// Missing profile data never blocks a result: no birth year -> `default_age`; no sex -> the
// thresholds of both sexes are averaged. Body weight is never used (DECISIONS: no BMI / body fat).
import type { NormRules, Rules, Sex } from './rules.ts';

/** Piecewise-linear interpolation through (x, percentile) anchors sorted by x; flat beyond the ends. */
export function interpolate(anchors: [number, number][], x: number): number {
  if (!(x > anchors[0][0])) return anchors[0][1];
  for (let i = 1; i < anchors.length; i++) {
    const [x1, p1] = anchors[i];
    const [x0, p0] = anchors[i - 1];
    if (x <= x1) return x1 === x0 ? p1 : p0 + ((p1 - p0) * (x - x0)) / (x1 - x0);
  }
  return anchors[anchors.length - 1][1];
}

/** The band whose lower bound is the largest one <= age (ages below the first band use the first). */
export function ageBand(age: number, bands: number[]): number {
  let out = bands[0];
  for (const b of bands) if (age >= b) out = b;
  return out;
}

function ageOf(birthYear: number | null, year: number, n: NormRules): number {
  return birthYear === null ? n.default_age : Math.max(0, year - birthYear);
}

function sexes(sex: Sex | null): Sex[] {
  return sex === null ? ['male', 'female'] : [sex];
}

function mean(xs: number[]): number {
  return xs.reduce((a, b) => a + b, 0) / xs.length;
}

/** Thresholds for the user's sex, or the element-wise mean of both sexes when unknown. */
function thresholds(table: Record<Sex, Record<string, number[]>>, band: number, sex: Sex | null): number[] {
  const rows = sexes(sex).map((s) => table[s][String(band)]);
  return rows[0].map((_, i) => mean(rows.map((r) => r[i])));
}

const cap99 = (p: number) => Math.max(0, Math.min(99, p));

/** Push-up reps (full push-ups) -> percentile. */
export function pushupPercentile(reps: number, birthYear: number | null, sex: Sex | null, year: number, r: Rules): number {
  const n = r.norms;
  const band = ageBand(ageOf(birthYear, year, n), n.pushups.age_bands);
  const min = thresholds(n.pushups.min_reps, band, sex);
  const anchors: [number, number][] = [[0, 0]];
  n.pushups.min_reps_order.forEach((cat, i) => anchors.push([min[i], n.pushups.category_percentiles[cat]]));
  anchors.push([min[min.length - 1] * n.pushups.top_ratio, 99]);
  return cap99(interpolate(anchors, reps));
}

/** Plank hold (seconds) -> percentile. Sex only: the published norms are college-age (owner question O27). */
export function plankPercentile(seconds: number, sex: Sex | null, r: Rules): number {
  const n = r.norms.plank;
  const keys = ['25', '50', '75'];
  const sec = keys.map((k) => mean(sexes(sex).map((s) => n.percentile_seconds[s][k])));
  const anchors: [number, number][] = [[0, 0], ...keys.map((k, i): [number, number] => [sec[i], Number(k)]), [sec[2] * n.top_ratio, 99]];
  return cap99(interpolate(anchors, seconds));
}

/** VO2max (mL/kg/min) -> percentile against the Cooper Institute table. */
export function vo2maxPercentile(vo2: number, birthYear: number | null, sex: Sex | null, year: number, r: Rules): number {
  const n = r.norms;
  const band = ageBand(ageOf(birthYear, year, n), n.vo2max.age_bands);
  const t = thresholds({ male: n.vo2max.male, female: n.vo2max.female }, band, sex);
  const pct = n.vo2max.percentiles;
  const anchors: [number, number][] = [[n.vo2max_floor, 0], ...t.map((v, i): [number, number] => [v, pct[i]])];
  anchors.push([t[t.length - 1] * (1 + n.vo2max_top_headroom_ratio), 99]);
  return cap99(interpolate(anchors, vo2));
}

/** Cooper 12-minute run: VO2max = (metres - intercept) / m_per_ml (GAME_DESIGN §5.1). */
export function cooperVo2max(meters: number, r: Rules): number {
  const c = r.trials.cooper_vo2max;
  return (meters - c.intercept_m) / c.m_per_ml;
}
