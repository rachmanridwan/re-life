// POST /functions/v1/trial { trial, client_id, value?, duration_s?, confidence?, track? }
//
// A Trial result from the phone (GAME_DESIGN §9). The camera and GPS stay on the device: only a count,
// a duration and a confidence go up. For the Cooper run the GPS points are sent so the server can
// measure the distance itself; they are checked and DISCARDED, never stored or logged.
//
// The server re-checks everything (confidence, rate, GPS speed and gaps, the 7-day cooldown), decides
// the tier, looks up the percentile, and only then writes the event (50 XP to the Trial's skill), the
// capability signal and the result row. The client's own "verified" or distance claims are ignored.
import { createClient } from 'npm:@supabase/supabase-js@2';

import { appSourceId, UUID } from '../_shared/app_events.ts';
import { cooldownRemainingDays, evaluateTrial } from '../_shared/engine/trials.ts';
import type { TrialSubmission } from '../_shared/engine/trials.ts';
import { loadRules, recomputeUser } from '../_shared/recompute.ts';

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { 'content-type': 'application/json' } });
const MAX_BODY = 200_000;

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);
  const token = req.headers.get('authorization')?.replace(/^Bearer\s+/i, '');
  if (!token) return json({ error: 'unauthorized' }, 401);
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: auth, error: authErr } = await db.auth.getUser(token);
  if (authErr || !auth.user) return json({ error: 'unauthorized' }, 401);
  const userId = auth.user.id;

  const text = await req.text();
  if (text.length > MAX_BODY) return json({ error: 'too_large' }, 413);
  let body: TrialSubmission & { client_id?: string };
  try {
    body = JSON.parse(text);
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  if (typeof body.client_id !== 'string' || !UUID.test(body.client_id)) return json({ error: 'bad_client_id' }, 400);

  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);
  const { data: profile } = await db.from('profiles').select('id, tz, birth_year, sex_for_norms').eq('id', userId).maybeSingle();
  if (!profile) return json({ error: 'no_character' }, 409);

  const publicResult = (r: Record<string, unknown>) => ({ trial: r.trial, value: r.value, duration_s: r.duration_s, vo2max: r.vo2max ?? null, percentile: r.percentile, taken_at: r.taken_at });

  // A retry of a submission we already stored: finish any missing piece, never create a second result.
  const { data: existing } = await db.from('trial_results').select('*').eq('user_id', userId).eq('client_id', body.client_id).maybeSingle();
  const now = new Date();

  let row = existing as Record<string, unknown> | null;
  const submission: TrialSubmission | null = row ? null : body;
  if (!row) {
    const id = body.trial;
    if (id !== 'pushups' && id !== 'plank' && id !== 'cooper') return json({ error: 'rejected', reason: 'unknown_trial' }, 422);
    const { data: last } = await db.from('trial_results').select('taken_at').eq('user_id', userId).eq('trial', id).order('taken_at', { ascending: false }).limit(1);
    const wait = cooldownRemainingDays((last?.[0]?.taken_at as string | undefined) ?? null, now, rules);
    if (wait > 0) return json({ error: 'cooldown', days: wait }, 409);

    const outcome = evaluateTrial(submission!, { birth_year: profile.birth_year, sex_for_norms: profile.sex_for_norms }, now.getUTCFullYear(), rules);
    if (!outcome.ok) return json({ error: 'rejected', reason: outcome.reason }, 422);

    const { data: inserted, error } = await db
      .from('trial_results')
      .insert({ user_id: userId, client_id: body.client_id, trial: id, value: outcome.value, duration_s: outcome.duration_s, vo2max: outcome.vo2max, gap_s: outcome.gap_s, percentile: outcome.percentile, taken_at: now.toISOString() })
      .select('*')
      .single();
    if (error || !inserted) return json({ error: 'write_failed' }, 500);
    row = inserted;
  }

  // Event (50 XP to the Trial's skill) and capability signal; each step is skipped if already there.
  const trial = row.trial as 'pushups' | 'plank' | 'cooper';
  const takenAt = new Date(row.taken_at as string);
  let eventId = row.event_id as string | null;
  if (!eventId) {
    const sourceId = await appSourceId(db, userId);
    if (!sourceId) return json({ error: 'write_failed' }, 500);
    const durationS = row.duration_s as number;
    const { data: ev, error } = await db
      .from('events')
      .upsert(
        {
          user_id: userId,
          source_id: sourceId,
          external_id: `trial:${body.client_id}`,
          kind: 'trial',
          activity: rules.trials.skill[trial],
          start_at: new Date(takenAt.getTime() - durationS * 1000).toISOString(),
          end_at: takenAt.toISOString(),
          quantity: { trial, value: row.value as number, duration_min: Math.round((durationS / 60) * 100) / 100, percentile: row.percentile as number },
          tier: 'S', // the server verified the evidence above; a rejected result never reaches this line
          was_user_entered: false,
        },
        { onConflict: 'source_id,external_id' },
      )
      .select('id')
      .single();
    if (error || !ev) return json({ error: 'write_failed' }, 500);
    eventId = ev.id as string;
    await db.from('trial_results').update({ event_id: eventId }).eq('id', row.id);
  }
  if (!row.signal_id) {
    const { data: sig, error } = await db
      .from('capability_signals')
      .insert({
        user_id: userId,
        attr: rules.trials.attr[trial],
        kind: rules.trials.signal_kind[trial],
        value: trial === 'cooper' ? (row.vo2max as number) : (row.value as number),
        percentile: row.percentile,
        measured_at: takenAt.toISOString(),
        source_event_id: eventId,
      })
      .select('id')
      .single();
    if (error || !sig) return json({ error: 'write_failed' }, 500);
    await db.from('trial_results').update({ signal_id: sig.id }).eq('id', row.id);
  }

  let projected = false;
  try {
    await recomputeUser(db, rules, profile, now, false);
    projected = true;
  } catch {
    // The daily run picks it up; the result itself is already stored.
  }
  return json({ result: publicResult(row), projected, repeated: Boolean(existing) });
});
