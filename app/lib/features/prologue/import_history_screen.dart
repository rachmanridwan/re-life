import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors.dart';
import '../../core/onboarding_gate.dart';
import '../../core/health/health_backend.dart';
import '../../core/health/health_providers.dart';
import '../../core/health/health_sync.dart';
import '../../design_system/design_system.dart';
import 'prologue_widgets.dart';

enum _Phase { running, done, empty, failed }

/// Prologue step 3: import history. Shows progress, then a plain summary. iOS never says whether
/// Health read access was denied, so "nothing found" gets a help panel that explains where to look.
class ImportHistoryScreen extends ConsumerStatefulWidget {
  const ImportHistoryScreen({super.key});

  @override
  ConsumerState<ImportHistoryScreen> createState() =>
      _ImportHistoryScreenState();
}

class _ImportHistoryScreenState extends ConsumerState<ImportHistoryScreen> {
  _Phase _phase = _Phase.running;
  double _fraction = 0;
  IngestSummary _summary = const IngestSummary();
  String? _error;
  StreamSubscription<SyncProgress>? _sub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _phase = _Phase.running;
      _fraction = 0;
      _error = null;
    });
    _sub?.cancel();
    _sub = ref
        .read(healthSyncProvider)
        .importHistory()
        .listen(
          (p) => setState(() {
            _fraction = p.fraction;
            _summary = p.summary;
          }),
          onDone: () {
            if (!mounted || _phase == _Phase.failed) return;
            setState(
              () =>
                  _phase = _summary.received == 0 ? _Phase.empty : _Phase.done,
            );
          },
          onError: (Object e) {
            if (!mounted) return;
            setState(() {
              _phase = _Phase.failed;
              _error = describeError(
                e,
                fallback:
                    'The import was interrupted. Your progress is saved; try again.',
              );
            });
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            const PrologueProgress(step: 3),
            const SizedBox(height: 18),
            Text(
              'Importing your history',
              style: ReText.heading(
                30,
                color: ReColors.darkText,
              ).copyWith(height: 1.1),
            ),
            const SizedBox(height: 6),
            Text(
              'Past activity becomes your first XP. Only data from trusted sources counts.',
              style: ReText.ui(14, color: ReColors.darkMuted, height: 1.5),
            ),
            const SizedBox(height: 24),
            ReProgressBar(
              value: _phase == _Phase.done ? 1 : _fraction,
              color: ReColors.darkText,
              semanticLabel: 'Import progress',
            ),
            const SizedBox(height: 18),
            _Counts(summary: _summary),
            const SizedBox(height: 18),
            if (_phase == _Phase.empty) ...[
              const PrivacyNote(
                'No Health data came through. If you tapped "Don\'t allow", open Settings › Health › Data Access & Devices › ReLife and turn the categories on. New users may also simply have no history yet.',
              ),
              const SizedBox(height: 12),
              _TextAction(
                label: 'Open Settings',
                onTap: () => launchUrl(Uri.parse('app-settings:')),
              ),
              _TextAction(label: 'Try again', onTap: _start),
            ],
            if (_phase == _Phase.failed) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  _error ?? 'Something went wrong.',
                  style: ReText.ui(13, color: const Color(0xFFFBBF24)),
                ),
              ),
              const SizedBox(height: 12),
              _TextAction(label: 'Try again', onTap: _start),
            ],
            const SizedBox(height: 24),
            DarkPrimaryButton(
              label: _phase == _Phase.running ? 'Importing…' : 'Continue',
              onPressed: _phase == _Phase.running
                  ? null
                  : () => context.go(
                      ref.read(onboardingGateProvider) == GateState.ready
                          ? '/'
                          : '/reveal',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.summary});
  final IngestSummary summary;

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, int n) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ReColors.darkRaised,
          borderRadius: BorderRadius.circular(ReRadius.tile),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$n', style: ReText.mono(22, color: ReColors.darkText)),
            const SizedBox(height: 4),
            Text(label, style: ReText.ui(12, color: ReColors.darkMuted)),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      label:
          '${summary.stored} events stored, ${summary.merged} duplicates merged, ${summary.held} need a check',
      excludeSemantics: true,
      child: Row(
        children: [
          cell('Events', summary.stored),
          const SizedBox(width: 8),
          cell('Duplicates merged', summary.merged),
          const SizedBox(width: 8),
          cell('Need a check', summary.held),
        ],
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: ReText.ui(14, weight: 600, color: ReColors.darkIcon),
      ),
    ),
  );
}
