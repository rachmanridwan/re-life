// POST /functions/v1/attach-proof { event_id, url } — "Upgrade with proof" (GAME_DESIGN §3).
//
// A self-reported (tier C) event becomes tier B (proof, half XP until reviewed) when the user links
// evidence, and enters the review queue. Only this function can change a tier; clients cannot write
// events. Links only: photo or file proof needs Storage and is waiting for the owner.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { validProofUrl } from '../_shared/proof.ts';
import { loadRules, recomputeUser } from '../_shared/recompute.ts';

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);

  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  let body: { event_id?: string; url?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  const url = validProofUrl(body.url);
  if (!url) return json({ error: 'bad_url' }, 400);
  if (typeof body.event_id !== 'string') return json({ error: 'bad_event' }, 400);

  // Same answer for "not yours" and "does not exist": no probing of other users' event ids.
  const { data: ev } = await db
    .from('events')
    .select('id, kind, tier, hold_reason, event_links!event_links_event_id_fkey(merged_into_event_id)')
    .eq('id', body.event_id)
    .eq('user_id', userId)
    .maybeSingle();
  if (!ev) return json({ error: 'not_found' }, 404);
  if (ev.kind === 'metric') return json({ error: 'not_upgradable' }, 409);
  if (ev.tier !== 'C') return json({ error: 'not_self_reported' }, 409);
  if (ev.hold_reason !== null) return json({ error: 'held' }, 409);
  if (ev.event_links != null) return json({ error: 'merged' }, 409);

  // The tier-C guard in the filter makes a double tap or a race a no-op instead of a second upgrade.
  const { data: updated, error } = await db.from('events').update({ tier: 'B', proof_ref: url.toString() }).eq('id', ev.id).eq('tier', 'C').select('id');
  if (error) return json({ error: 'write_failed' }, 500);
  if (!updated?.length) return json({ error: 'not_self_reported' }, 409);
  await db.from('review_queue').upsert({ user_id: userId, item_type: 'event_proof', item_id: ev.id }, { onConflict: 'item_type,item_id', ignoreDuplicates: true });

  let projected = false;
  try {
    const rules = await loadRules(db);
    const { data: profile } = await db.from('profiles').select('id, tz, birth_year').eq('id', userId).maybeSingle();
    if (rules && profile) {
      await recomputeUser(db, rules, profile, new Date(), false);
      projected = true;
    }
  } catch {
    // The daily run picks it up; the upgrade itself already succeeded.
  }
  return json({ tier: 'B', projected });
});
