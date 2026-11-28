import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/analytics/analytics.dart';
import '../../core/analytics/analytics_providers.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/crash/crash_reporting.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../core/health/health_providers.dart';
import '../../core/providers.dart';
import '../../design_system/design_system.dart';
import '../shared_widgets.dart';
import '../../core/backend/backend.dart' show supabaseClientProvider;
import '../../core/notifications/reminders.dart';

/// Minimal settings until the full screen (ROADMAP M9): sync now, sign out, and dev tools.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _status;
  bool _busy = false;

  Future<void> _sync() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final s = await ref.read(healthSyncProvider).syncIncremental();
      ref.read(analyticsProvider).track(AnalyticsEvent.syncFinished, {
        'ok': true,
      });
      await ref.read(projectionProvider.notifier).refresh();
      setState(
        () => _status =
            'Synced: ${s.stored} new, ${s.merged} merged, ${s.held} need a check.',
      );
    } catch (e) {
      setState(
        () => _status = describeError(e, fallback: 'Sync failed. Try again.'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setReminders(ReminderPrefs next) async {
    setState(() => _status = null);
    try {
      final ok = await ref.read(remindersProvider.notifier).set(next);
      if (!ok && mounted) {
        setState(
          () => _status =
              'Notifications are off for ReLife. Turn them on in the iPhone Settings app, then try again.',
        );
      }
    } catch (e) {
      if (mounted)
        setState(
          () => _status = describeError(
            e,
            fallback: 'Could not change the reminder.',
          ),
        );
    }
  }

  Future<void> _pickDailyTime(ReminderPrefs prefs) async {
    final t = await showTimePicker(
      context: context,
      initialTime: prefs.daily ?? const TimeOfDay(hour: 20, minute: 0),
    );
    if (t != null) await _setReminders(prefs.copyWith(daily: t));
  }

  Widget _row(
    String label,
    String detail,
    VoidCallback onTap, {
    String? semantic,
  }) => Semantics(
    button: true,
    label: semantic ?? '$label. $detail',
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label, style: ReText.ui(15, weight: 600)),
                  Text(detail, style: ReText.ui(12, color: ReColors.muted)),
                ],
              ),
            ),
            const ReIcon(ReIconId.back, size: 16, color: ReColors.subtle),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final env = ref.watch(appEnvProvider);
    final d = ref.watch(projectionProvider).value;
    final prefs = ref.watch(remindersProvider).value ?? const ReminderPrefs();
    final email = env.hasSupabase
        ? ref.watch(supabaseClientProvider).auth.currentUser?.email
        : null;
    final name = (d?.displayName ?? '').trim();
    final level = d?.character?.level;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(
              title: 'Settings',
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? 'Adventurer' : name,
                    style: ReText.heading(20),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (level != null) 'Lv $level',
                      'Free plan',
                      ?email,
                    ].join(' · '),
                    style: ReText.ui(13, color: ReColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notifications', style: ReText.heading(16)),
                  const SizedBox(height: 4),
                  Text(
                    'Reminders are set on this phone. They never mention your health or money, and a drop in a stat is never announced.',
                    style: ReText.ui(12, color: ReColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  ReCheckbox(
                    label: prefs.daily == null
                        ? 'Daily check-in'
                        : 'Daily check-in at ${prefs.daily!.format(context)}',
                    value: prefs.daily != null,
                    onChanged: (on) => on
                        ? _pickDailyTime(prefs)
                        : _setReminders(prefs.copyWith(clearDaily: true)),
                  ),
                  if (prefs.daily != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => _pickDailyTime(prefs),
                        child: const Text('Change the time'),
                      ),
                    ),
                  const SizedBox(height: 4),
                  ReCheckbox(
                    label: 'Weekly patch notes (Tuesday morning)',
                    value: prefs.patchNotes,
                    onChanged: (on) =>
                        _setReminders(prefs.copyWith(patchNotes: on)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Help improve ReLife', style: ReText.heading(16)),
                  const SizedBox(height: 4),
                  Text(
                    'Off unless you turn it on. Shares counts of what was used (for example, that a Trial was taken) and crash reports. Never your name, stats, health or money, and never your Treasury. Crash reports apply from the next time you open the app.',
                    style: ReText.ui(12, color: ReColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  ReCheckbox(
                    label: 'Share anonymous usage and crash reports',
                    value: ref.watch(analyticsConsentProvider).value ?? false,
                    onChanged: (on) async {
                      await ref.read(analyticsConsentProvider.notifier).set(on);
                      if (!on) await stopCrashReporting();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _row(
                    'The Inn',
                    'Rest without losing ground',
                    () => context.push('/inn'),
                  ),
                  const Divider(height: 1),
                  _row(
                    'Privacy center',
                    'Your data: see, export, delete',
                    () => context.push('/privacy'),
                  ),
                  const Divider(height: 1),
                  _row(
                    'Privacy policy',
                    'How your data is used',
                    () => context.push('/legal/privacy'),
                  ),
                  const Divider(height: 1),
                  _row(
                    'Terms of use',
                    'The rules for using ReLife',
                    () => context.push('/legal/terms'),
                  ),
                  const Divider(height: 1),
                  _row(
                    'Medical disclaimer',
                    'ReLife is not a doctor',
                    () => context.push('/legal/medical'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Data', style: ReText.heading(16)),
                  const SizedBox(height: 12),
                  if (env.hasSupabase)
                    ReButton(
                      label: _busy ? 'Syncing…' : 'Sync Apple Health now',
                      variant: ReButtonVariant.secondary,
                      expand: true,
                      onPressed: _busy ? null : _sync,
                    ),
                  if (_status != null) ...[
                    const SizedBox(height: 10),
                    Semantics(
                      liveRegion: true,
                      child: Text(_status!, style: ReText.caption),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (env.hasSupabase) ...[
              ReButton(
                label: 'Replay Training',
                variant: ReButtonVariant.secondary,
                expand: true,
                onPressed: () => context.push('/training'),
              ),
              const SizedBox(height: 10),
              ReButton(
                label: 'Sign out',
                variant: ReButtonVariant.secondary,
                expand: true,
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
              ),
            ],
            if (env.isDev) ...[
              const SizedBox(height: 10),
              ReButton(
                label: 'Component gallery (dev)',
                variant: ReButtonVariant.tonal,
                expand: true,
                onPressed: () => context.push('/gallery'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
