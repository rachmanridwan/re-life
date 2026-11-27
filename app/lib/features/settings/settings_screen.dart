import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../core/health/health_providers.dart';
import '../../core/providers.dart';
import '../../design_system/design_system.dart';
import '../shared_widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    final env = ref.watch(appEnvProvider);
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
                    Text(_status!, style: ReText.caption),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    'The full privacy center, notifications and account settings arrive in a later milestone.',
                    style: ReText.caption,
                  ),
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
            ],
            if (env.hasSupabase)
              ReButton(
                label: 'Sign out',
                variant: ReButtonVariant.secondary,
                expand: true,
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
              ),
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
