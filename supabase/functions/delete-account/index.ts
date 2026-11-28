// POST /functions/v1/delete-account { confirm: "DELETE" } — removes the caller's account and every row of theirs.
//
// Order: secrets in the Vault (not covered by the cascade), then the auth user (every user table cascades from
// it), then a check that nothing is left. The app wipes the on-phone data (cache, Treasury file and key) itself.
import { createClient } from 'npm:@supabase/supabase-js@2';

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  let body: { confirm?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  // A deliberate, typed confirmation: a stray tap or a retry of another request cannot delete an account.
  if (body.confirm !== 'DELETE') return json({ error: 'confirmation_required' }, 400);

  const { data: tables } = await db.rpc('user_data_tables');
  if (!tables) return json({ error: 'delete_failed' }, 500);

  // TODO(owner): Apple requires the Sign in with Apple token to be revoked (Apple's REST API, with the app's
  // client secret) when an account that signed in with Apple is deleted. It depends on the Apple provider
  // setup that is still the owner's; until then deleting removes our account but not Apple's grant.
  await db.rpc('delete_user_secrets', { p_user: userId });
  const { error } = await db.auth.admin.deleteUser(userId);
  if (error) return json({ error: 'delete_failed' }, 500);

  let remaining = 0;
  for (const t of tables as { table_name: string; key_column: string }[]) {
    const { count } = await db.from(t.table_name).select('*', { count: 'exact', head: true }).eq(t.key_column, userId);
    remaining += count ?? 0;
  }
  // Rows should be gone with the cascade; if any survived, say so loudly instead of claiming success.
  if (remaining > 0) return json({ error: 'rows_remain', remaining }, 500);
  return json({ deleted: true, remaining: 0 });
});
