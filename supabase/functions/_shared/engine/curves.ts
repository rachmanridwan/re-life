import type { CurveParams } from './rules.ts';

/** Total XP needed to reach level L (L = 1 needs 0): a * (L-1)^p. */
export function totalXpForLevel(c: CurveParams, level: number): number {
  return c.a * (level - 1) ** c.p;
}

/**
 * Level for a total XP. Walks the thresholds exactly like the reference simulation's `level_at`,
 * so boundary values agree bit for bit.
 */
export function levelFromXp(c: CurveParams, totalXp: number, maxLevel: number): number {
  let level = 1;
  for (let l = 2; l <= maxLevel; l++) {
    if (totalXp >= totalXpForLevel(c, l)) level = l;
    else break;
  }
  return level;
}

/** Progress 0..1 through the current level (for XP bars). 1 at max level. */
export function levelProgress(c: CurveParams, totalXp: number, maxLevel: number): number {
  const level = levelFromXp(c, totalXp, maxLevel);
  if (level >= maxLevel) return 1;
  const lo = totalXpForLevel(c, level);
  const hi = totalXpForLevel(c, level + 1);
  return hi > lo ? Math.min(1, Math.max(0, (totalXp - lo) / (hi - lo))) : 0;
}
