import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/onboarding_gate.dart';
import '../../design_system/design_system.dart';
import 'prologue_widgets.dart';

/// Shown while the app finds out where a signed-in user belongs (Prologue or app). If the server
/// cannot be reached and nothing is cached yet, it says so and offers a retry.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gate = ref.watch(onboardingGateProvider);
    final unreachable = gate == GateState.unreachable;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ReLife',
                  style: ReText.heading(28, color: ReColors.darkText),
                ),
                const SizedBox(height: 24),
                if (unreachable) ...[
                  Text(
                    'Could not reach the server',
                    style: ReText.ui(16, weight: 600, color: ReColors.darkText),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Check your connection. Nothing is lost.',
                    style: ReText.ui(14, color: ReColors.darkMuted),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  DarkPrimaryButton(
                    label: 'Try again',
                    onPressed: () =>
                        ref.read(projectionProvider.notifier).refresh(),
                  ),
                ] else
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ReColors.darkText,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
