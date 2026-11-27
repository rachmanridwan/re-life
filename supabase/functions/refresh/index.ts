// POST /functions/v1/refresh — rebuild the caller's own projection now.
//
// The app calls this after something changed that is not an upload: ticking a to-do, saving a habit,
// attaching proof. It only ever recomputes the signed-in user, and it is throttled so it cannot be
// used to burn server time.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { loadRules, recomputeUser } from '../_shared/recompute.ts';

const THROTTLE_MS = 3_000;

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);

  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  const { data: state } = await db.from('projection_state').select('projected_at').eq('user_id', userId).maybeSingle();
  if (state?.projected_at && Date.now() - Date.parse(state.projected_at) < THROTTLE_MS) {
    return json({ projected: false, throttled: true });
  }
  const { data: profile } = await db.from('profiles').select('id, tz, birth_year').eq('id', userId).maybeSingle();
  if (!profile) return json({ error: 'no_profile' }, 409);
  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);
  try {
    await recomputeUser(db, rules, profile, new Date(), false);
    return json({ projected: true });
  } catch {
    return json({ error: 'recompute_failed' }, 500);
  }
});
