import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_providers.dart';
import '../../core/errors.dart';
import '../../core/health/health_providers.dart';
import '../../core/providers.dart';
import '../../design_system/design_system.dart';

/// Placeholder home until the status window (M3). Shows that data is flowing.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _status;
  bool _busy = false;

  Future<void> _sync() async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final s = await ref.read(healthSyncProvider).syncIncremental();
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
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ReLife', style: ReText.h1),
              const SizedBox(height: 6),
              Text(
                'Your status window arrives in the next milestone.',
                style: ReText.ui(14, color: ReColors.muted),
              ),
              const SizedBox(height: 24),
              if (env.hasSupabase) ...[
                ReButton(
                  label: _busy ? 'Syncing…' : 'Sync Apple Health now',
                  variant: ReButtonVariant.secondary,
                  onPressed: _busy ? null : _sync,
                ),
                if (_status != null) ...[
                  const SizedBox(height: 12),
                  Text(_status!, style: ReText.caption),
                ],
                const SizedBox(height: 12),
                ReButton(
                  label: 'Sign out',
                  variant: ReButtonVariant.tonal,
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                ),
              ],
              if (env.isDev) ...[
                const SizedBox(height: 12),
                ReButton(
                  label: 'Component gallery',
                  variant: ReButtonVariant.tonal,
                  onPressed: () => context.push('/gallery'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
