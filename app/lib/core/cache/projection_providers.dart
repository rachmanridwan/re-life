import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import '../backend/backend.dart';
import '../errors.dart';
import '../providers.dart';
import 'character_service.dart';
import 'inn_service.dart';
import 'level_up.dart';
import 'projection_models.dart';
import 'projection_remote.dart';
import 'measure_service.dart';
import 'onboarding_service.dart';
import 'proof_service.dart';
import 'quests_service.dart';
import 'projection_repository.dart';

final projectionRemoteProvider = Provider<ProjectionRemote>(
  (ref) => SupabaseProjectionRemote(ref.watch(supabaseClientProvider)),
);

final projectionRepositoryProvider = Provider<ProjectionRepository>(
  (ref) => ProjectionRepository(
    db: ref.watch(appDatabaseProvider),
    remote: ref.watch(projectionRemoteProvider),
  ),
);

/// Signed-in user id, or null when signed out or there is no backend configured.
final currentUserIdProvider = Provider<String?>((ref) {
  if (!ref.watch(appEnvProvider).hasSupabase) return null;
  try {
    return ref.watch(authRepositoryProvider).userId;
  } catch (_) {
    return null;
  }
});

/// How the last refresh went; the UI turns this into the "syncing / offline" strip.
class SyncStatus {
  const SyncStatus({this.refreshing = false, this.error});
  final bool refreshing;
  final String? error;
  SyncStatus copyWith({
    bool? refreshing,
    String? error,
    bool clearError = false,
  }) => SyncStatus(
    refreshing: refreshing ?? this.refreshing,
    error: clearError ? null : (error ?? this.error),
  );
}

class SyncStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() => const SyncStatus();
  void set(SyncStatus s) => state = s;
}

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncStatus>(
  SyncStatusNotifier.new,
);

/// The cached projection. First value comes from disk only; [refresh] then replaces it from the
/// server. A failed refresh keeps the cache and records the error in [syncStatusProvider].
class ProjectionController extends AsyncNotifier<ProjectionData?> {
  @override
  Future<ProjectionData?> build() async {
    final uid = ref.watch(currentUserIdProvider);
    if (uid == null) return null;
    return ref.read(projectionRepositoryProvider).read(userId: uid);
  }

  /// Returns true when the refresh succeeded.
  Future<bool> refresh() async {
    final status = ref.read(syncStatusProvider.notifier);
    if (ref.read(syncStatusProvider).refreshing) return false;
    status.set(const SyncStatus(refreshing: true));
    try {
      final data = await ref.read(projectionRepositoryProvider).refresh();
      state = AsyncData(data);
      ref.invalidate(pendingLevelUpProvider);
      status.set(const SyncStatus());
      return true;
    } catch (e) {
      status.set(
        SyncStatus(
          error: describeError(e, fallback: 'Could not reach the server.'),
        ),
      );
      return false;
    }
  }
}

final projectionProvider =
    AsyncNotifierProvider<ProjectionController, ProjectionData?>(
      ProjectionController.new,
    );

final pendingLevelUpProvider = FutureProvider<LevelUp?>((ref) async {
  if (ref.watch(currentUserIdProvider) == null) return null;
  return ref.read(projectionRepositoryProvider).pendingLevelUp();
});

final proofServiceProvider = Provider<ProofService>(
  (ref) => SupabaseProofService(ref.watch(supabaseClientProvider)),
);

final questsServiceProvider = Provider<QuestsService>(
  (ref) => SupabaseQuestsService(ref.watch(supabaseClientProvider)),
);

final measureServiceProvider = Provider<MeasureService>(
  (ref) => SupabaseMeasureService(ref.watch(supabaseClientProvider)),
);

final innServiceProvider = Provider<InnService>(
  (ref) => SupabaseInnService(ref.watch(supabaseClientProvider)),
);

final characterServiceProvider = Provider<CharacterService>(
  (ref) => SupabaseCharacterService(ref.watch(supabaseClientProvider)),
);

final onboardingServiceProvider = Provider<OnboardingService>(
  (ref) => SupabaseOnboardingService(ref.watch(supabaseClientProvider)),
);
