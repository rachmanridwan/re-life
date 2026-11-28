import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_providers.dart';
import '../backend/backend.dart';
import '../cache/projection_providers.dart';
import '../legal/consent_repository.dart';
import '../notifications/reminders.dart';
import '../providers.dart';

/// Creates the profile row (with the device time zone, which defines the user's "day" for caps
/// and holds) when a session starts, and records the terms/privacy consent the user just gave.
Future<void> bootstrapSession(
  SupabaseClient client, {
  required bool recordConsent,
  required ConsentRepository consents,
}) async {
  final uid = client.auth.currentUser?.id;
  if (uid == null) return;
  String tz;
  try {
    tz = (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    tz = 'UTC';
  }
  final existing = await client
      .from('profiles')
      .select('id')
      .eq('id', uid)
      .limit(1);
  if (existing.isEmpty) {
    await client.from('profiles').insert({'id': uid, 'tz': tz});
  }
  if (recordConsent) await consents.recordCoreConsents();
}

/// Watches the session; runs [bootstrapSession] on every sign-in. Read once from the app root.
final sessionBootstrapProvider = Provider<void>((ref) {
  if (!ref.watch(appEnvProvider).hasSupabase) return;
  ref.listen(signedInProvider, (prev, next) async {
    if (prev?.value == true && next.value == false) {
      // Signed out: health-derived rows must not stay on the phone, and a second account must start clean.
      await ref.read(appDatabaseProvider).wipeUserData();
      // Scheduled reminders live in iOS, not in our store: cancel them, or a signed-out phone (or the next
      // account) keeps getting them while Settings says they are off.
      try {
        await ref.read(reminderServiceProvider).cancelAll();
      } catch (_) {
        // best effort
      }
      ref.invalidate(remindersProvider);
      ref.invalidate(projectionProvider);
      ref.invalidate(pendingLevelUpProvider);
      return;
    }
    if (next.value != true || prev?.value == true) return;
    final pending = ref.read(coreConsentPendingProvider);
    try {
      await bootstrapSession(
        ref.read(supabaseClientProvider),
        recordConsent: pending,
        consents: ref.read(consentRepositoryProvider),
      );
      if (pending) ref.read(coreConsentPendingProvider.notifier).set(false);
    } catch (_) {
      // Retried on the next sign-in; the pending flag stays set so consent is not lost.
    }
  }, fireImmediately: true);
});
