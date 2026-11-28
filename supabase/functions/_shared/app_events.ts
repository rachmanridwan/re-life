// Events the app measures itself (Trials, focus sessions) live under one `app` source per user.
import type { Db } from './recompute.ts';

/** The user's `app` source id, created on first use. Null on a database error. */
export async function appSourceId(db: Db, userId: string): Promise<string | null> {
  const { data: found } = await db.from('sources').select('id').eq('user_id', userId).eq('kind', 'app').maybeSingle();
  if (found) return found.id as string;
  const { error } = await db.from('sources').insert({ user_id: userId, kind: 'app', status: 'connected' });
  // A parallel request may have created it between the read and the insert (unique user_id, kind).
  const { data } = await db.from('sources').select('id').eq('user_id', userId).eq('kind', 'app').maybeSingle();
  if (error && !data) return null;
  return (data?.id as string | undefined) ?? null;
}

export const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
