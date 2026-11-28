import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'analytics.dart';

/// Whether the person allows anonymous usage and crash reports. Off until they say yes; stored on the phone
/// (and wiped with the rest of the local data when they sign out).
const analyticsConsentKey = 'analytics.enabled';
const _installIdKey = 'analytics.install_id';

class AnalyticsConsent extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref.read(appDatabaseProvider).getMeta(analyticsConsentKey) == '1';

  Future<void> set(bool on) async {
    final db = ref.read(appDatabaseProvider);
    if (on) {
      await db.setMeta(analyticsConsentKey, '1');
      await db.setMeta(_installIdKey, newInstallId());
    } else {
      // Turning it off forgets the id, so turning it on later starts a new, unrelated one.
      await db.deleteMeta(analyticsConsentKey);
      await db.deleteMeta(_installIdKey);
    }
    state = AsyncData(on);
  }
}

final analyticsConsentProvider = AsyncNotifierProvider<AnalyticsConsent, bool>(
  AnalyticsConsent.new,
);

final analyticsSinkProvider = Provider<AnalyticsSink>(
  (ref) => NoopAnalyticsSink(),
); // TODO(owner): PostHog adapter once there is a key

final analyticsProvider = Provider<Analytics>((ref) {
  // Watching the consent rebuilds this when the person turns it on or off, so the id is read again (it is new
  // after every turn-on and gone after a turn-off). Until it is read, events are held back rather than sent
  // without one.
  final on = ref.watch(analyticsConsentProvider).value ?? false;
  var id = '';
  if (on) {
    ref
        .read(appDatabaseProvider)
        .getMeta(_installIdKey)
        .then((v) => id = v ?? '');
  }
  return Analytics(
    sink: ref.watch(analyticsSinkProvider),
    enabled: () => on && id.isNotEmpty,
    installId: () => id,
    strict: kDebugMode,
  );
});
