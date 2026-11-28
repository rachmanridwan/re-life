// POST /functions/v1/source { action: "delete", kind } — remove one source and everything that came only from it.
//
// Disconnecting deletes the source's events (and, for the app's own Trials and focus sessions, the results that
// reference them), then rebuilds the projection so levels, attributes, classes and notes no longer include it.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { loadRules, recomputeUser } from '../_shared/recompute.ts';

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });
const KINDS = ['healthkit', 'github', 'wakatime', 'strava', 'app'];

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  let body: { action?: string; kind?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  if (body.action !== 'delete' || typeof body.kind !== 'string' || !KINDS.includes(body.kind)) return json({ error: 'bad_request' }, 400);

  const { data: result, error } = await db.rpc('delete_source_data', { p_user: userId, p_kind: body.kind });
  if (error) return json({ error: 'delete_failed' }, 500);
  if (!result?.deleted) return json({ error: 'not_found' }, 404);

  let projected = false;
  try {
    const { data: profile } = await db.from('profiles').select('id, tz, birth_year').eq('id', userId).maybeSingle();
    const rules = await loadRules(db);
    if (profile && rules) {
      await recomputeUser(db, rules, profile, new Date(), false);
      projected = true;
    }
  } catch {
    // the daily run catches up; the deletion itself already happened
  }
  return json({ ...result, projected });
});
