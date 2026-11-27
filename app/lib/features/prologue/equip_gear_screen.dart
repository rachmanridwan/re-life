import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors.dart';
import '../../core/onboarding_gate.dart';
import '../../core/health/health_providers.dart';
import '../../design_system/design_system.dart';
import 'prologue_widgets.dart';

enum _GearState { idle, connecting, equipped, failed }

/// TODO(owner): GitHub, WakaTime and Strava rows are placeholders until their OAuth connectors
/// exist (ROADMAP M1 "Deferred to owner").
///
/// Prologue step 2: connect sources. Only Apple Health works in M1; the platform connectors
/// (GitHub, WakaTime, Strava) need OAuth credentials and arrive later in M1.
class EquipGearScreen extends ConsumerStatefulWidget {
  const EquipGearScreen({super.key});

  @override
  ConsumerState<EquipGearScreen> createState() => _EquipGearScreenState();
}

class _EquipGearScreenState extends ConsumerState<EquipGearScreen> {
  _GearState _health = _GearState.idle;
  String? _error;

  Future<void> _connectHealth() async {
    setState(() {
      _health = _GearState.connecting;
      _error = null;
    });
    try {
      final result = await connectHealth(
        backend: ref.read(healthBackendProvider),
        reader: ref.read(healthReaderProvider),
      );
      if (!mounted) return;
      setState(() {
        _health = result.sheetShown ? _GearState.equipped : _GearState.failed;
        if (!result.sheetShown) {
          _error = 'Apple Health is not available on this device.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _health = _GearState.failed;
        _error = describeError(
          e,
          fallback: 'Could not connect Apple Health. Try again.',
        );
      });
    }
  }

  /// Skipping while the Prologue is open goes to the stat reveal; later it just returns to the app.
  String _nextAfterSkip() =>
      ref.read(onboardingGateProvider) == GateState.ready ? '/' : '/reveal';

  @override
  Widget build(BuildContext context) {
    final equipped = _health == _GearState.equipped;
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            const PrologueProgress(step: 2),
            const SizedBox(height: 18),
            Text(
              'Equip your gear',
              style: ReText.heading(
                30,
                color: ReColors.darkText,
              ).copyWith(height: 1.1),
            ),
            const SizedBox(height: 6),
            Text(
              'Each source is gear. It verifies your stats and unlocks attributes.',
              style: ReText.ui(14, color: ReColors.darkMuted, height: 1.5),
            ),
            const SizedBox(height: 18),
            GearRow(
              icon: ReIconId.heart,
              name: 'Apple Health',
              meta: 'Steps, workouts, sleep · STR AGI VIT',
              buttonLabel: switch (_health) {
                _GearState.equipped => 'Equipped',
                _GearState.connecting => 'Connecting…',
                _GearState.failed => 'Retry',
                _GearState.idle => 'Connect',
              },
              on: equipped,
              onPressed: _health == _GearState.connecting || equipped
                  ? null
                  : _connectHealth,
            ),
            const SizedBox(height: 8),
            const GearRow(
              icon: ReIconId.watch,
              name: 'Apple Watch',
              meta: 'Optional · arrives through Apple Health',
              buttonLabel: 'Via Health',
              on: false,
              onPressed: null,
            ),
            const SizedBox(height: 8),
            const GearRow(
              icon: ReIconId.git,
              name: 'GitHub',
              meta: 'Merged PRs, reviews · DEX',
              buttonLabel: 'Soon',
              on: false,
              onPressed: null,
            ),
            const SizedBox(height: 8),
            const GearRow(
              icon: ReIconId.timer,
              name: 'WakaTime',
              meta: 'Active coding time · DEX',
              buttonLabel: 'Soon',
              on: false,
              onPressed: null,
            ),
            const SizedBox(height: 8),
            const GearRow(
              icon: ReIconId.cycling,
              name: 'Strava',
              meta: 'Runs and rides · AGI',
              buttonLabel: 'Soon',
              on: false,
              onPressed: null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: ReText.ui(13, color: const Color(0xFFFBBF24)),
                ),
              ),
            ],
            const SizedBox(height: 18),
            const PrivacyNote(
              'You approve each source on its own. Disconnect any time in the privacy center, and its data stops counting.',
            ),
            const SizedBox(height: 24),
            DarkPrimaryButton(
              label: 'Import my history',
              onPressed: equipped ? () => context.go('/import') : null,
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => context.go(_nextAfterSkip()),
                child: Text(
                  'Skip for now',
                  style: ReText.ui(14, color: ReColors.darkMuted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
