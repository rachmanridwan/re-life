import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../backend/backend.dart';
import 'legal.dart';

/// Records the terms and privacy agreements (separate from the per-source health consent).
abstract class ConsentRepository {
  Future<void> recordCoreConsents();
}

class SupabaseConsentRepository implements ConsentRepository {
  SupabaseConsentRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> recordCoreConsents() async {
    final uid = _client.auth.currentUser!.id;
    for (final (kind, version) in [
      (ConsentKind.terms, LegalVersions.terms),
      (ConsentKind.privacy, LegalVersions.privacy),
    ]) {
      final existing = await _client
          .from('consents')
          .select('id')
          .eq('user_id', uid)
          .eq('kind', kind)
          .eq('version', version)
          .isFilter('revoked_at', null)
          .limit(1);
      if (existing.isEmpty) {
        await _client.from('consents').insert({
          'user_id': uid,
          'kind': kind,
          'version': version,
        });
      }
    }
  }
}

final consentRepositoryProvider = Provider<ConsentRepository>(
  (ref) => SupabaseConsentRepository(ref.watch(supabaseClientProvider)),
);

/// Set when the user ticked "I agree" on the sign-up screen. Consent is written as soon as a
/// session exists (immediately for email sign-up, after the redirect for Apple/Google).
class CoreConsentPending extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}

final coreConsentPendingProvider = NotifierProvider<CoreConsentPending, bool>(
  CoreConsentPending.new,
);
