import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'cache/projection_providers.dart';
import 'providers.dart';

/// Where a signed-in user belongs: still in the Prologue, or in the app.
enum GateState { loading, unreachable, needsCharacter, inPrologue, ready }

/// Derived from the cached profile, so it works offline once a first sync happened. A signed-in user
/// who has not finished the Prologue is sent back to it, including after a relaunch.
final onboardingGateProvider = Provider<GateState>((ref) {
  if (!ref.watch(appEnvProvider).hasSupabase ||
      ref.watch(currentUserIdProvider) == null)
    return GateState.ready;
  final state = ref.watch(projectionProvider);
  final sync = ref.watch(syncStatusProvider);
  final ob = state.value?.onboarding;
  if (ob != null && ob.prologueDone) return GateState.ready;
  if (state.isLoading && state.value == null) return GateState.loading;
  if (ob == null)
    return sync.error != null && !sync.refreshing
        ? GateState.unreachable
        : GateState.loading;
  return ob.hasCharacter ? GateState.inPrologue : GateState.needsCharacter;
});
