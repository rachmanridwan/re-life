// POST /functions/v1/training { action, chapter? } — Training progress (JWT, caller only).
//   start    remember the attribute values Training began with (once)
//   clear    a chapter is done; the server checks the real rows, then grants its reward once
//   skip     a chapter is skipped (no reward)
//   finish   every available chapter is cleared or skipped; grants the completion reward once
//   dismiss  skip all of Training
// Chapters and their availability come from the rules (`training.chapters`). Prove it needs a real
// push-up Trial result and Lock in a verified focus session, both written only by the server. Replaying Training grants nothing new.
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

  let body: { action?: string; chapter?: number };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'bad_json' }, 400);
  }
  const rules = await loadRules(db);
  if (!rules) return json({ error: 'rules_invalid_or_missing' }, 500);
  const { data: profile } = await db.from('profiles').select('id, tz, birth_year, target_class_id').eq('id', userId).maybeSingle();
  if (!profile) return json({ error: 'no_character' }, 409);
  const { data: state } = await db.from('projection_state').select('prologue_completed_at, training_started_at, training_before, training_finished_at, training_dismissed_at').eq('user_id', userId).maybeSingle();
  if (!state?.prologue_completed_at) return json({ error: 'prologue_not_complete' }, 409);

  const chapters = rules.training.chapters;
  const chapter = chapters.find((c) => c.n === body.chapter);
  const progress = async () => ((await db.from('training_progress').select('chapter, status').eq('user_id', userId)).data ?? []) as { chapter: number; status: string }[];
  const recompute = async () => {
    try {
      await recomputeUser(db, rules, profile, new Date(), false);
      return true;
    } catch {
      return false;
    }
  };

  switch (body.action) {
    case 'start': {
      if (!state.training_started_at) {
        const { data: snaps } = await db.from('attribute_snapshots').select('attr, shown, date').eq('user_id', userId).order('date', { ascending: false }).limit(6);
        const before: Record<string, number> = {};
        for (const s of (snaps ?? []) as { attr: string; shown: number }[]) if (!(s.attr in before)) before[s.attr] = s.shown;
        await db.from('projection_state').update({ training_started_at: new Date().toISOString(), training_before: before }).eq('user_id', userId);
      }
      return json({ started: true });
    }

    case 'clear': {
      if (!chapter) return json({ error: 'bad_chapter' }, 400);
      if (!chapter.available) return json({ error: 'not_available', arrives: chapter.arrives ?? null }, 409);

      // Each chapter completes on its setup action; the server looks at the real rows.
      let ready = true;
      if (chapter.n === 2) {
        // Prove it: a push-up Trial the server accepted (it only stores results that passed its checks).
        const { count } = await db.from('trial_results').select('id', { count: 'exact', head: true }).eq('user_id', userId).eq('trial', 'pushups');
        ready = (count ?? 0) > 0;
      } else if (chapter.n === 3) {
        // Lock in: a verified focus session of at least the configured length (the server re-checked it).
        const { count } = await db.from('focus_sessions').select('id', { count: 'exact', head: true }).eq('user_id', userId).eq('verified', true).gte('actual_min', rules.training.lock_in_min_minutes);
        ready = (count ?? 0) > 0;
      } else if (chapter.n === 4) {
        const { count } = await db.from('habits').select('id', { count: 'exact', head: true }).eq('user_id', userId).eq('verified', true).is('archived_at', null);
        ready = (count ?? 0) > 0;
      } else if (chapter.n === 5) {
        ready = Boolean(profile.target_class_id);
      } else if (chapter.n === 6) {
        const { count } = await db.from('todos').select('id', { count: 'exact', head: true }).eq('user_id', userId);
        ready = (count ?? 0) > 0;
      } // chapter 1 (the status tour) is attested by the app: its reward is only cosmetic and Rested XP
      if (!ready) return json({ error: 'not_ready' }, 409);

      await db.from('training_progress').upsert({ user_id: userId, chapter: chapter.n, status: 'cleared', at: new Date().toISOString() }, { onConflict: 'user_id,chapter' });
      await grantRested(db, userId, `training:ch${chapter.n}`, rules.training.rested_xp_per_chapter, `training:ch${chapter.n}`);
      if (chapter.n === 4) await grantCosmetic(db, userId, rules.cosmetics.autopilot_badge, 'badge');
      return json({ cleared: true, projected: await recompute() });
    }

    case 'skip': {
      if (!chapter) return json({ error: 'bad_chapter' }, 400);
      if (!chapter.available) return json({ error: 'not_available', arrives: chapter.arrives ?? null }, 409);
      const existing = (await progress()).find((p) => p.chapter === chapter.n);
      if (!existing) await db.from('training_progress').insert({ user_id: userId, chapter: chapter.n, status: 'skipped' });
      return json({ skipped: true });
    }

    case 'finish': {
      const done = new Set((await progress()).map((p) => p.chapter));
      const open = chapters.filter((c) => c.available && !done.has(c.n)).map((c) => c.n);
      if (open.length) return json({ error: 'chapters_open', open }, 409);
      if (!state.training_finished_at) {
        await db.from('projection_state').update({ training_finished_at: new Date().toISOString() }).eq('user_id', userId);
      }
      await grantRested(db, userId, 'training:complete', rules.training.rested_xp_complete, 'training:complete');
      await grantCosmetic(db, userId, rules.cosmetics.placed_frame, 'frame');
      return json({ finished: true, projected: await recompute() });
    }

    case 'dismiss': {
      if (!state.training_dismissed_at && !state.training_finished_at) {
        await db.from('projection_state').update({ training_dismissed_at: new Date().toISOString() }).eq('user_id', userId);
      }
      return json({ dismissed: true, projected: await recompute() });
    }

    default:
      return json({ error: 'bad_action' }, 400);
  }
});
