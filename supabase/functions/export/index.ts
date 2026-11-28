// POST /functions/v1/export — everything the server holds about the caller, as one JSON document.
//
// The list of tables is read from the database (`user_data_tables`), so a table added later is exported
// without anyone remembering to add it. Treasury is not here: it never reaches the server, and is exported
// on the phone. Health values are not logged; only counts are returned in headers for the app.
import { createClient } from 'npm:@supabase/supabase-js@2';

const PAGE = 1000;
const json = (body: unknown, status = 200, headers: Record<string, string> = {}) =>
  new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json', ...headers } });

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const user = auth.user;

  const { data: tables, error: listErr } = await db.rpc('user_data_tables');
  if (listErr || !tables) return json({ error: 'export_failed' }, 500);

  const out: Record<string, unknown[]> = {};
  for (const t of tables as { table_name: string; key_column: string; pk_columns: string[] | null }[]) {
    // Paging needs a total order, or rows can repeat or go missing between pages: order by the whole primary key.
    if (!t.pk_columns?.length) return json({ error: 'export_failed' }, 500);
    const rows: unknown[] = [];
    for (let from = 0; ; from += PAGE) {
      let q = db.from(t.table_name).select('*').eq(t.key_column, user.id);
      for (const c of t.pk_columns) q = q.order(c);
      const { data, error } = await q.range(from, from + PAGE - 1);
      if (error) return json({ error: 'export_failed' }, 500);
      rows.push(...(data ?? []));
      if (!data || data.length < PAGE) break;
    }
    out[t.table_name] = rows;
  }
  // Source tokens are never part of an export: they are secrets, and the table only holds a reference.
  return json(
    {
      exported_at: new Date().toISOString(),
      user: { id: user.id, email: user.email ?? null, created_at: user.created_at },
      note: 'Treasury (money tracking) is stored only on your phone and is exported from the Privacy center on the phone.',
      tables: out,
    },
    200,
    { 'content-disposition': 'attachment; filename="relife-export.json"' },
  );
});
