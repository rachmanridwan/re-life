import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import '../backend/backend.dart';
import '../providers.dart';
import 'health_backend.dart';
import 'health_reader.dart';
import 'health_sync.dart';

final healthReaderProvider = Provider<HealthReader>(
  (ref) => PackageHealthReader(),
);

final healthBackendProvider = Provider<HealthBackend>(
  (ref) => SupabaseHealthBackend(ref.watch(supabaseClientProvider)),
);

final healthSyncProvider = Provider<HealthSyncService>(
  (ref) => HealthSyncService(
    reader: ref.watch(healthReaderProvider),
    backend: ref.watch(healthBackendProvider),
    db: ref.watch(appDatabaseProvider),
    userId: ref.watch(authRepositoryProvider).userId!,
  ),
);

/// Result of pressing "Connect" on Apple Health.
class HealthConnectResult {
  const HealthConnectResult({required this.sheetShown});

  /// False when iOS could not show the permission sheet (e.g. Health unavailable).
  final bool sheetShown;
}

/// Consent first, then the source row, then Apple's permission sheet (PRD §6.1: separate,
/// per-source consent for health data).
Future<HealthConnectResult> connectHealth({
  required HealthBackend backend,
  required HealthReader reader,
}) async {
  await backend.recordConsent();
  await backend.ensureSource();
  final shown = await reader.requestAccess();
  return HealthConnectResult(sheetShown: shown);
}
