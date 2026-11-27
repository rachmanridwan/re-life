// POST /functions/v1/ingest — authoritative ingestion of HealthKit points.
//
// The app uploads raw points; this function decides tier, merges duplicates, applies holds and
// writes events with the service role. Clients cannot insert events (RLS), so a forged tier is
// impossible. Privacy: health values are never logged; errors carry codes, not payloads.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { ingest, refOf } from '../_shared/engine/ingest.ts';
import { loadRules, recomputeUser } from '../_shared/recompute.ts';
import { normalizeHealthKit } from '../_shared/engine/normalize.ts';
import type { HealthKitPoint, IngestConfig, IngestedEvent, RawEvent } from '../_shared/engine/types.ts';

const MAX_POINTS = 2000; // per request; the app uploads history in batches
const WINDOW_MS = 24 * 3_600_000; // look this far around a batch for events to merge with

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);

  const url = Deno.env.get('SUPABASE_URL')!;
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);

  const db = createClient(url, serviceKey, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  // `final: true` on the last batch of a sync rebuilds the user's skills, level and attributes now
  // (PRD §8.4: skills and level update on ingestion). Earlier batches skip it: a 365-day import is many batches.
  let body: { points?: HealthKitPoint[]; final?: boolean };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  const points = body.points;
  const final = body.final === true;
  if (!Array.isArray(points) || (points.length === 0 && !final)) return json({ error: 'no_points' }, 400);
  if (points.length > MAX_POINTS) return json({ error: 'too_many_points', max: MAX_POINTS }, 413);
  if (!points.every(validPoint)) return json({ error: 'bad_point' }, 400);

  // Source and consent must exist: health data needs its own explicit, unrevoked consent.
  const { data: source } = await db.from('sources').select('id, kind, status').eq('user_id', userId).eq('kind', 'healthkit').maybeSingle();
  if (!source || source.status !== 'connected') return json({ error: 'source_not_connected' }, 409);
  const { data: consent } = await db.from('consents').select('id').eq('user_id', userId).eq('kind', 'healthkit').is('revoked_at', null).limit(1);
  if (!consent?.length) return json({ error: 'consent_required' }, 403);

  const [{ data: profile }, cfg] = await Promise.all([db.from('profiles').select('tz, birth_year').eq('id', userId).maybeSingle(), loadConfig(db)]);
  if (!cfg) return json({ error: 'config_missing' }, 500);
  const tz = profile?.tz ?? 'UTC';

  const raw = points.map((p) => normalizeHealthKit(p, cfg)).filter((e): e is RawEvent => e !== null);
  if (raw.length === 0) {
    const projected = final && (await project(db, userId, profile?.tz ?? 'UTC', profile?.birth_year ?? null));
    return json({ received: points.length, stored: 0, merged: 0, held: 0, projected });
  }

  const lo = new Date(Math.min(...raw.map((e) => Date.parse(e.start_at))) - WINDOW_MS).toISOString();
  const hi = new Date(Math.max(...raw.map((e) => Date.parse(e.end_at))) + WINDOW_MS).toISOString();
  const { data: stored, error: readErr } = await db
    .from('events')
    .select('id, external_id, kind, activity, start_at, end_at, quantity, tier, device, was_user_entered, source_bundle, hold_reason, sources(kind)')
    .eq('user_id', userId)
    .lte('start_at', hi)
    .gte('end_at', lo);
  if (readErr) return json({ error: 'read_failed' }, 500);

  const idByRef = new Map<string, string>();
  const existing: IngestedEvent[] = (stored ?? []).map((r) => {
    const sourceKind = (r.sources as unknown as { kind: RawEvent['source_kind'] }).kind;
    const e = { ...r, source_kind: sourceKind } as unknown as IngestedEvent;
    e.ref = refOf(e);
    idByRef.set(e.ref, r.id);
    return e;
  });

  const result = ingest(raw, existing, cfg, tz);

  if (result.events.length > 0) {
    const rows = result.events.map((e) => ({
      user_id: userId,
      source_id: source.id,
      external_id: e.external_id,
      kind: e.kind,
      activity: e.activity,
      start_at: e.start_at,
      end_at: e.end_at,
      quantity: e.quantity,
      tier: e.tier,
      device: e.device,
      was_user_entered: e.was_user_entered,
      source_bundle: e.source_bundle,
      hold_reason: e.hold_reason,
    }));
    const { data: inserted, error: insErr } = await db.from('events').upsert(rows, { onConflict: 'source_id,external_id', ignoreDuplicates: true }).select('id, external_id');
    if (insErr) return json({ error: 'write_failed' }, 500);
    for (const r of inserted ?? []) idByRef.set(`healthkit:${r.external_id}`, r.id);
  }

  const linkRows = result.links
    .map((l) => ({ event_id: idByRef.get(l.event), merged_into_event_id: idByRef.get(l.merged_into) }))
    .filter((l) => l.event_id && l.merged_into_event_id);
  if (linkRows.length > 0) {
    const { error: linkErr } = await db.from('event_links').upsert(linkRows, { onConflict: 'event_id' });
    if (linkErr) return json({ error: 'link_failed' }, 500);
  }

  await db.from('sources').update({ last_sync_at: new Date().toISOString() }).eq('id', source.id);

  const projected = final && (await project(db, userId, tz, profile?.birth_year ?? null));
  return json({
    received: points.length,
    stored: result.events.length,
    merged: result.links.length,
    held: result.events.filter((e) => e.hold_reason !== null).length,
    projected,
  });
});

/** Rebuilds the user's projection with the active rules; a failure here never fails the upload. */
// deno-lint-ignore no-explicit-any
async function project(db: any, userId: string, tz: string, birthYear: number | null): Promise<boolean> {
  try {
    const rules = await loadRules(db);
    if (!rules) return false;
    await recomputeUser(db, rules, { id: userId, tz, birth_year: birthYear }, new Date(), false);
    return true;
  } catch {
    return false;
  }
}

function validPoint(p: HealthKitPoint): boolean {
  return (
    p !== null &&
    typeof p === 'object' &&
    typeof p.uuid === 'string' && p.uuid.length > 0 && p.uuid.length <= 128 &&
    typeof p.type === 'string' &&
    typeof p.source_id === 'string' &&
    Number.isFinite(Date.parse(p.date_from)) &&
    Number.isFinite(Date.parse(p.date_to)) &&
    Date.parse(p.date_to) >= Date.parse(p.date_from)
  );
}

// deno-lint-ignore no-explicit-any
async function loadConfig(db: any): Promise<IngestConfig | null> {
  const [{ data: rules }, { data: cats }] = await Promise.all([
    db.from('rules').select('json').lte('active_from', new Date().toISOString()).order('version', { ascending: false }).limit(1),
    db.from('catalogs').select('name, json').in('name', ['source_whitelist', 'workout_map']),
  ]);
  const byName = new Map<string, unknown>((cats ?? []).map((c: { name: string; json: unknown }) => [c.name, c.json]));
  if (!rules?.length || !byName.has('source_whitelist') || !byName.has('workout_map')) return null;
  return {
    rules: rules[0].json,
    whitelist: byName.get('source_whitelist') as IngestConfig['whitelist'],
    workoutMap: byName.get('workout_map') as IngestConfig['workoutMap'],
  };
}
