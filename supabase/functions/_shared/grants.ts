// One-time rewards (Rested XP and cosmetics). Every grant has a unique key, so repeating an action
// (a replay, a double tap, a retry) never grants twice. Rewards never touch stats (AGENTS.md rule 4).
// deno-lint-ignore no-explicit-any
type Db = any;

export async function grantRested(db: Db, userId: string, key: string, xp: number, reason: string): Promise<void> {
  if (!(xp > 0)) return;
  const { error } = await db.from('rested_grants').upsert({ user_id: userId, xp, reason, grant_key: key }, { onConflict: 'user_id,grant_key', ignoreDuplicates: true });
  if (error) throw new Error('grant_failed');
}

export async function grantCosmetic(db: Db, userId: string, id: string, kind: 'title' | 'frame' | 'badge'): Promise<void> {
  const { error } = await db.from('user_cosmetics').upsert({ user_id: userId, id, kind }, { onConflict: 'user_id,id', ignoreDuplicates: true });
  if (error) throw new Error('grant_failed');
}
