// POST /functions/v1/delete-account { confirm: "DELETE" } — removes the caller's account and every row of theirs.
//
// Safeguards, in order:
//   1. a valid session, checked with the auth server (not just a decoded token);
//   2. a deliberate typed confirmation (a stray tap or a retried request cannot delete);
//   3. a RECENT sign-in (rules.account.delete_reauth_minutes): a stolen or left-open session cannot delete the account;
//   4. then Vault secrets (not covered by the cascade), the auth user (every user table cascades from it), and a
//      check that nothing is left, answered loudly if anything is;
//   5. only after that, a receipt: a one-way hash of the account id and a time, nothing else.
// The app wipes the on-phone data (cache, Treasury file and key) itself.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { loadRules } from '../_shared/recompute.ts';

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });

async function sha256Hex(text: string): Promise<string> {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const user = auth.user;
  const userId = user.id;

  let body: { confirm?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  if (body.confirm !== 'DELETE') return json({ error: 'confirmation_required' }, 400);

  // A recent sign-in is required. The app answers `reauth_required` by asking the person to sign in again.
  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);
  const lastSignIn = Date.parse(user.last_sign_in_at ?? user.created_at ?? '');
  const windowMs = rules.account.delete_reauth_minutes * 60_000;
  if (!Number.isFinite(lastSignIn) || Date.now() - lastSignIn > windowMs) {
    return json({ error: 'reauth_required', within_minutes: rules.account.delete_reauth_minutes }, 403);
  }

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

  // The receipt is best effort: the deletion has happened, and a failure here must not turn it into an error.
  try {
    const pepper = Deno.env.get('ACCOUNT_DELETION_PEPPER') ?? 'relife';
    await db.from('account_deletions').insert({ id_hash: await sha256Hex(`${pepper}:${userId}`) });
  } catch {
    // ignored on purpose
  }
  return json({ deleted: true, remaining: 0 });
});
