import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/auth/auth_providers.dart';
import 'package:relife/core/config/env.dart';
import 'package:relife/core/notifications/reminders.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/core/session/session_bootstrap.dart';

import '../support/fakes.dart';
import '../support/projection_fixture.dart';

class _Reminders implements ReminderService {
  int cancelled = 0;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> apply(ReminderPrefs prefs) async {}
  @override
  Future<void> cancelAll() async => cancelled++;
}

void main() {
  test(
    'signing out wipes the on-device projection and the sync cursor',
    () async {
      final t = newRepo();
      await t.repo.refresh();
      await t.db.setMeta(
        'healthkit.synced_to:u-sample',
        '2026-11-26T00:00:00Z',
      );
      expect(await t.repo.read(), isNotNull);

      final auth = FakeAuth();
      final reminders = _Reminders();
      final c = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(
            const AppEnv(
              flavor: 'dev',
              supabaseUrl: 'http://127.0.0.1',
              supabaseAnonKey: 'k',
            ),
          ),
          authRepositoryProvider.overrideWithValue(auth),
          appDatabaseProvider.overrideWithValue(t.db),
          reminderServiceProvider.overrideWithValue(reminders),
        ],
      );
      addTearDown(c.dispose);
      c.listen(sessionBootstrapProvider, (_, _) {});
      c.listen(signedInProvider, (_, _) {});

      auth.emit(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        await t.repo.read(),
        isNotNull,
        reason: 'signing in keeps the cache',
      );

      auth.emit(false);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(
        await t.repo.read(),
        isNull,
        reason: 'health-derived rows must not stay on the phone after sign-out',
      );
      expect(await t.db.getMeta('healthkit.synced_to:u-sample'), isNull);
      expect(
        reminders.cancelled,
        1,
        reason: 'scheduled reminders are cancelled, not only forgotten',
      );
    },
  );

  test('the Apple Health cursor is per user', () async {
    final t = newRepo();
    await t.db.setMeta('healthkit.synced_to:alice', '2026-11-01T00:00:00Z');
    expect(
      await t.db.getMeta('healthkit.synced_to:bob'),
      isNull,
      reason: 'a second account on the same phone starts its own import',
    );
  });
}
