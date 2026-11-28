import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/analytics/analytics.dart';
import '../../core/analytics/analytics_providers.dart';
import '../../core/auth/auth_providers.dart';
import '../../core/cache/privacy_service.dart';
import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../core/providers.dart';
import '../../design_system/design_system.dart';
import '../shared_widgets.dart';
import '../treasury/treasury_export.dart';
import '../treasury/treasury_repository.dart';
import 'privacy_providers.dart';

String sourceName(String kind) => switch (kind) {
  'healthkit' => 'Apple Health',
  'github' => 'GitHub',
  'wakatime' => 'WakaTime',
  'strava' => 'Strava',
  'app' => 'Trials and focus sessions',
  _ => kind,
};

String _sourceDeletes(String kind) => switch (kind) {
  'healthkit' =>
    'Deletes every workout, step, sleep and heart-rate record that came from Apple Health, and the XP, levels and stats built on them. Your Apple Health data itself is not touched.',
  'app' =>
    'Deletes your Trial results and focus sessions, and the ratings and XP they gave.',
  _ =>
    'Deletes everything that came from this source, and the XP and stats built on it.',
};

String _say(Object e) => e is PrivacyFailure
    ? e.message
    : describeError(e, fallback: 'Something went wrong. Try again.');

/// What the app holds about you, where, and the controls: see it, delete a source, export, erase Treasury,
/// delete the account.
class PrivacyCenterScreen extends ConsumerStatefulWidget {
  const PrivacyCenterScreen({super.key});

  @override
  ConsumerState<PrivacyCenterScreen> createState() =>
      _PrivacyCenterScreenState();
}

class _PrivacyCenterScreenState extends ConsumerState<PrivacyCenterScreen> {
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Training chapter 6 asks the person to look here; remember that they did, on this phone only.
    Future(() async {
      await ref.read(appDatabaseProvider).setMeta(privacyOpenedKey, '1');
      ref.invalidate(privacyOpenedProvider);
    });
  }

  Future<void> _run(Future<String> Function() job) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final done = await job();
      if (mounted) setState(() => _message = done);
    } catch (e) {
      if (mounted) setState(() => _message = _say(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm(String title, String body, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _export() => _run(() async {
    ref.read(analyticsProvider).track(AnalyticsEvent.exportRequested);
    final data = await ref.read(privacyServiceProvider).exportAll();
    await ref
        .read(fileSharerProvider)
        .share(exportFiles(data), subject: 'ReLife data export');
    final tables = (data['tables'] as Map).length;
    return 'Your export is ready: $tables kinds of data in one JSON file, plus your activity as a CSV.';
  });

  Future<void> _exportTreasury() => _run(() async {
    final d = ref.read(treasuryProvider).value;
    if (d == null || d.isEmpty)
      return 'Your Treasury is empty, so there is nothing to export.';
    await ref
        .read(fileSharerProvider)
        .share(treasuryFiles(d), subject: 'ReLife Treasury export');
    return 'Your Treasury export is ready. It was made on this phone and was not uploaded.';
  });

  Future<void> _eraseTreasury(String uid) async {
    final ok = await _confirm(
      'Erase Treasury?',
      'This deletes every entry, budget, goal and bill on this phone, and its encryption key. It cannot be undone, and there is no copy anywhere else.',
      'Erase',
    );
    if (!ok) return;
    await _run(() async {
      await ref.read(treasuryProvider.notifier).startOver();
      return 'Treasury erased. You have a new, empty one.';
    });
  }

  Future<void> _deleteSource(SourceInfo s) async {
    final ok = await _confirm(
      'Delete ${sourceName(s.kind)} data?',
      _sourceDeletes(s.kind),
      'Delete',
    );
    if (!ok) return;
    await _run(() async {
      final r = await ref.read(privacyServiceProvider).deleteSource(s.kind);
      ref.read(analyticsProvider).track(AnalyticsEvent.sourceDeleted, {
        'kind': s.kind,
      });
      if (s.kind == 'healthkit') {
        // The next connection imports your history again from the start.
        final uid = ref.read(authRepositoryProvider).userId;
        if (uid != null)
          await ref
              .read(appDatabaseProvider)
              .deleteMeta('healthkit.synced_to:$uid');
      }
      await ref.read(projectionProvider.notifier).refresh();
      return '${sourceName(s.kind)} deleted (${r.events} records). ${r.projected ? 'Your stats were rebuilt without it.' : 'Your stats catch up shortly.'}';
    });
  }

  Future<String?> _askPassword() async {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm it is you'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'For your safety, enter your password to continue deleting your account.',
            ),
            const SizedBox(height: 12),
            ReTextField(label: 'Password', controller: c, obscureText: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final uid = ref.read(authRepositoryProvider).userId;
    if (uid == null) return;
    final typed = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Text('Delete your account?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This permanently deletes your account and everything we hold about you, and your Treasury and cache on this phone. It cannot be undone.',
              ),
              const SizedBox(height: 12),
              ReTextField(
                label: 'Type DELETE to confirm',
                controller: typed,
                onChanged: (_) => set(() {}),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: typed.text == 'DELETE'
                  ? () => Navigator.pop(ctx, true)
                  : null,
              child: const Text('Delete everything'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await _run(() async {
      try {
        await ref.read(privacyServiceProvider).deleteAccount();
      } on ReauthRequired {
        // A recent sign-in is required. Password accounts confirm here; Apple and Google accounts sign in again.
        final auth = ref.read(authRepositoryProvider);
        if ((auth.provider ?? 'email') != 'email' || auth.email == null) {
          final via = auth.provider == 'apple' ? 'Apple' : 'Google';
          return 'For your safety, sign out, sign in again with $via, then delete your account. Nothing was removed.';
        }
        final pw = await _askPassword();
        if (pw == null) return 'Nothing was removed.';
        await ref.read(authRepositoryProvider).signInWithEmail(auth.email!, pw);
        await ref.read(privacyServiceProvider).deleteAccount();
      }
      await wipeThisPhone(ref, uid);
      // The server no longer knows this login; ending the session returns to the welcome screen.
      await ref.read(authRepositoryProvider).signOut();
      return 'Your account was deleted.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final uid = ref.watch(authRepositoryProvider).userId;
    final sources = d?.sources ?? const <SourceInfo>[];
    final events = d?.events.length ?? 0;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            DetailHeader(
              title: 'Privacy center',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/settings'),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Where your data lives', style: ReText.heading(16)),
                  const SizedBox(height: 8),
                  _fact(
                    'On our server',
                    'Your character, your activity log ($events recent records on this phone) and the stats built from them. Only you can read them.',
                  ),
                  _fact(
                    'Only on this phone',
                    'Treasury (encrypted, key in the iOS Keychain) and a cache of your character.',
                  ),
                  _fact(
                    'Never',
                    'Sold, used for advertising, or shared. Treasury never reaches our server.',
                  ),
                  const SizedBox(height: 8),
                  ReButton(
                    label: 'See my raw activity',
                    variant: ReButtonVariant.secondary,
                    expand: true,
                    onPressed: () => context.push('/log'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Connected sources', style: ReText.heading(16)),
                  const SizedBox(height: 4),
                  if (sources.isEmpty)
                    Text(
                      'Nothing is connected yet.',
                      style: ReText.ui(13, color: ReColors.muted),
                    ),
                  for (final s in sources)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sourceName(s.kind),
                                  style: ReText.ui(14, weight: 600),
                                ),
                                Text(
                                  s.lastSyncAt == null
                                      ? s.status
                                      : '${s.status} · last sync ${s.lastSyncAt!.toLocal().toString().substring(0, 16)}',
                                  style: ReText.ui(12, color: ReColors.muted),
                                ),
                              ],
                            ),
                          ),
                          ReButton(
                            label: 'Delete data',
                            variant: ReButtonVariant.secondary,
                            onPressed: _busy ? null : () => _deleteSource(s),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Export my data', style: ReText.heading(16)),
                  const SizedBox(height: 4),
                  Text(
                    'Everything the server holds about you as one JSON file, plus your activity as a CSV. You choose where it goes.',
                    style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  ReButton(
                    label: _busy ? 'Working…' : 'Export my data',
                    expand: true,
                    onPressed: _busy ? null : _export,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Treasury', style: ReText.heading(16)),
                  const SizedBox(height: 4),
                  Text(
                    'Encrypted on this phone with a key that never leaves it. It is not in our backups or on our server, so a new phone starts empty: export first if you want to keep it.',
                    style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  ReButton(
                    label: 'Export Treasury (CSV)',
                    variant: ReButtonVariant.secondary,
                    expand: true,
                    onPressed: _busy ? null : _exportTreasury,
                  ),
                  const SizedBox(height: 8),
                  ReButton(
                    label: 'Erase Treasury',
                    variant: ReButtonVariant.secondary,
                    expand: true,
                    onPressed: _busy || uid == null
                        ? null
                        : () => _eraseTreasury(uid),
                  ),
                ],
              ),
            ),
            if (_message != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _message!,
                  style: ReText.ui(
                    14,
                    color: ReColors.bodyOnLight,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ReCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delete my account', style: ReText.heading(16)),
                  const SizedBox(height: 4),
                  Text(
                    'Removes your account and all of your data from our server, and wipes this phone. This cannot be undone.',
                    style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  ReButton(
                    label: 'Delete my account',
                    variant: ReButtonVariant.secondary,
                    expand: true,
                    onPressed: _busy ? null : _deleteAccount,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final l in const [
              ('Privacy policy', '/legal/privacy'),
              ('Terms of use', '/legal/terms'),
              ('Medical disclaimer', '/legal/medical'),
            ])
              Semantics(
                button: true,
                label: l.$1,
                excludeSemantics: true,
                onTap: () => context.push(l.$2),
                child: InkWell(
                  onTap: () => context.push(l.$2),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l.$1,
                      style: ReText.ui(
                        14,
                        weight: 600,
                        color: ReColors.accentText,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _fact(String title, String body) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: ReText.ui(13, weight: 600)),
        Text(body, style: ReText.ui(13, color: ReColors.muted, height: 1.4)),
      ],
    ),
  );
}
