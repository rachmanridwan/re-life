// POST /functions/v1/prologue { action: "complete" } — the Prologue is finished (JWT, caller only).
//
// Sets `prologue_completed_at` ONCE, ever: that starts the 2x newcomer boost, which a replay or a
// repeated call must never restart. Grants the Prologue rewards once, then rebuilds the projection.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { grantCosmetic, grantRested } from '../_shared/grants.ts';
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

  let body: { action?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  if (body.action !== 'complete') return json({ error: 'bad_action' }, 400);

  const { data: profile } = await db.from('profiles').select('id, tz, birth_year, display_name').eq('id', userId).maybeSingle();
  if (!profile || !profile.display_name) return json({ error: 'no_character' }, 409);
  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);

  // Only the first call sets the date; later calls leave it untouched.
  const { data: state } = await db.from('projection_state').select('prologue_completed_at').eq('user_id', userId).maybeSingle();
  const first = !state?.prologue_completed_at;
  if (first) {
    await db.from('projection_state').upsert({ user_id: userId, prologue_completed_at: new Date().toISOString() }, { onConflict: 'user_id' });
  }
  await grantRested(db, userId, 'prologue', rules.prologue.rested_xp, 'prologue');
  await grantCosmetic(db, userId, rules.cosmetics.prologue_title, 'title');
  await grantCosmetic(db, userId, rules.cosmetics.prologue_frame, 'frame');

  try {
    await recomputeUser(db, rules, profile, new Date(), false);
  } catch {
    return json({ completed: true, first, projected: false });
  }
  return json({ completed: true, first, projected: true });
});
