// POST /functions/v1/focus { client_id, tag, planned_min, started_at, ended_at, interruptions }
//
// A finished focus session (GAME_DESIGN §9). The app reports when it left the foreground and for how
// long; the server recomputes the verdict: verified (tier S) with at most 2 interruptions, each under
// 30 s; anything else is stored as tier C (a ghost: visible, worth nothing). Sessions cannot overlap,
// and one skill's verified focus per local day is capped like any other source.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { appSourceId, UUID } from '../_shared/app_events.ts';
import { localDay } from '../_shared/engine/holds.ts';
import { evaluateFocus, focusDayLimitExceeded, overlapsSession } from '../_shared/engine/trials.ts';
import type { FocusSubmission } from '../_shared/engine/trials.ts';
import { loadRules, recomputeUser } from '../_shared/recompute.ts';

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });
const DAY_MS = 86_400_000;

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  const text = await req.text();
  if (text.length > 50_000) return json({ error: 'too_large' }, 413);
  let body: FocusSubmission & { client_id?: string };
  try {
    body = JSON.parse(text);
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  if (typeof body.client_id !== 'string' || !UUID.test(body.client_id)) return json({ error: 'bad_client_id' }, 400);

  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);
  const { data: profile } = await db.from('profiles').select('id, tz, birth_year').eq('id', userId).maybeSingle();
  if (!profile) return json({ error: 'no_character' }, 409);

  const view = (r: Record<string, unknown>) => ({ verified: r.verified, actual_min: r.actual_min, tag: r.tag, unverified_reason: r.unverified_reason ?? null });
  const now = new Date();

  const { data: existing } = await db.from('focus_sessions').select('*').eq('user_id', userId).eq('client_id', body.client_id).maybeSingle();
  let row = existing as Record<string, unknown> | null;
  if (!row) {
    const verdict = evaluateFocus(body, now, rules);
    if (!verdict.ok) return json({ error: 'rejected', reason: verdict.reason }, 422);

    const { data: near } = await db
      .from('focus_sessions')
      .select('started_at, ended_at, skill_id, actual_min, verified')
      .eq('user_id', userId)
      .gte('started_at', new Date(Date.parse(body.started_at) - 2 * DAY_MS).toISOString())
      .lte('started_at', new Date(Date.parse(body.ended_at) + 2 * DAY_MS).toISOString());
    const prior = (near ?? []) as { started_at: string; ended_at: string; skill_id: string; actual_min: number; verified: boolean }[];
    if (overlapsSession(prior, body.started_at, body.ended_at)) return json({ error: 'overlaps_session' }, 409);

    let tier = verdict.tier!;
    let reason = verdict.unverified_reason ?? null;
    if (tier === 'S') {
      const day = localDay(body.started_at, profile.tz);
      const used = prior.filter((p) => p.verified).map((p) => ({ skill: p.skill_id, day: localDay(p.started_at, profile.tz), minutes: p.actual_min }));
      if (focusDayLimitExceeded(used, verdict.skill!, day, verdict.actual_min!, rules)) {
        tier = 'C';
        reason = 'skill_hours_per_day';
      }
    }

    const sourceId = await appSourceId(db, userId);
    if (!sourceId) return json({ error: 'write_failed' }, 500);
    const { data: ev, error: evErr } = await db
      .from('events')
      .upsert(
        {
          user_id: userId,
          source_id: sourceId,
          external_id: `focus:${body.client_id}`,
          kind: 'focus',
          activity: verdict.skill,
          start_at: body.started_at,
          end_at: body.ended_at,
          quantity: { tag: body.tag, duration_min: verdict.actual_min!, interruptions: body.interruptions.length },
          tier,
          was_user_entered: false,
        },
        { onConflict: 'source_id,external_id' },
      )
      .select('id')
      .single();
    if (evErr || !ev) return json({ error: 'write_failed' }, 500);

    const { data: inserted, error } = await db
      .from('focus_sessions')
      .insert({
        user_id: userId,
        client_id: body.client_id,
        tag: body.tag,
        skill_id: verdict.skill,
        planned_min: Math.round(body.planned_min),
        actual_min: verdict.actual_min,
        started_at: body.started_at,
        ended_at: body.ended_at,
        interruptions: body.interruptions.map((i) => ({ at_s: Math.round(i.at_s), away_s: Math.round(i.away_s) })),
        verified: tier === 'S',
        unverified_reason: reason,
        event_id: ev.id,
      })
      .select('*')
      .single();
    if (error || !inserted) return json({ error: 'write_failed' }, 500);
    row = inserted;
  }

  let projected = false;
  try {
    await recomputeUser(db, rules, profile, now, false);
    projected = true;
  } catch {
    // The daily run picks it up.
  }
  return json({ session: view(row), projected, repeated: Boolean(existing) });
});
