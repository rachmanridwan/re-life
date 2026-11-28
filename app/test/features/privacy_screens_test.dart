import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/auth/auth_providers.dart';
import 'package:relife/core/cache/inn_service.dart';
import 'package:relife/core/cache/measure_service.dart' show clockProvider;
import 'package:relife/core/cache/privacy_service.dart';
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/cache/quests_service.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/inn/inn_screen.dart';
import 'package:relife/features/legal/legal_screens.dart';
import 'package:relife/features/privacy/privacy_center_screen.dart';
import 'package:relife/features/privacy/privacy_providers.dart';
import 'package:relife/core/notifications/reminders.dart';
import 'package:relife/features/settings/settings_screen.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_repository.dart';

import '../support/fakes.dart';
import '../support/fonts.dart';
import '../support/projection_fixture.dart';

final _now = DateTime(2026, 11, 28, 9);

class FakePrivacy implements PrivacyService {
  final calls = <String>[];
  Object? failWith;
  int reauthFirst =
      0; // how many deletes answer 'sign in again' before one succeeds
  @override
  Future<Map<String, dynamic>> exportAll() async {
    calls.add('export');
    if (failWith != null) throw failWith!;
    return {
      'tables': {
        'events': [
          {'kind': 'workout', 'start_at': 'a', 'end_at': 'b', 'tier': 'S'},
        ],
        'profiles': [{}],
      },
    };
  }

  @override
  Future<SourceDeleted> deleteSource(String kind) async {
    calls.add('source:$kind');
    if (failWith != null) throw failWith!;
    return const SourceDeleted(events: 14, projected: true);
  }

  @override
  Future<void> deleteAccount() async {
    calls.add('deleteAccount');
    if (reauthFirst > 0) {
      reauthFirst--;
      throw const ReauthRequired();
    }
    if (failWith != null) throw failWith!;
  }
}

class FakeSharer implements FileSharer {
  final shared = <Map<String, String>>[];
  @override
  Future<void> share(
    Map<String, String> files, {
    required String subject,
  }) async => shared.add(files);
}

class FakeInn implements InnService {
  final calls = <String>[];
  Object? failWith;
  @override
  Future<void> start({required String startDay, required int days}) async {
    calls.add('start:$startDay:$days');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> endNow({
    required String id,
    required String startDay,
    required String today,
  }) async => calls.add('end:$id:$startDay:$today');
}

class FakeReminders implements ReminderService {
  final applied = <ReminderPrefs>[];
  bool allowed = true;
  bool cancelled = false;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> apply(ReminderPrefs prefs) async => applied.add(prefs);
  @override
  Future<void> cancelAll() async => cancelled = true;
}

class _Keys implements TreasuryKeyStore {
  final forgotten = <String>[];
  @override
  Future<String> keyFor(String userId) async => 'a' * 64;
  @override
  Future<void> forget(String userId) async => forgotten.add(userId);
}

class Env {
  Env(
    this.privacy,
    this.sharer,
    this.inn,
    this.reminders,
    this.auth,
    this.treasury,
    this.container,
    this.router,
    this.repo,
  );
  final FakePrivacy privacy;
  final FakeSharer sharer;
  final FakeInn inn;
  final FakeReminders reminders;
  final FakeAuth auth;
  final TreasuryDatabase treasury;
  final ProviderContainer container;
  final GoRouter router;
  final TreasuryRepository repo;
}

Future<Env> boot(
  WidgetTester tester,
  String start, {
  void Function(Map<String, dynamic>)? tweak,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390 * 3, 3000 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
    remote: FakeProjectionRemote(() => sampleRemote(tweak: tweak)),
  );
  await tester.runAsync(() => t.repo.refresh());
  t.remote.failWith = Exception('offline');
  final privacy = FakePrivacy(),
      sharer = FakeSharer(),
      inn = FakeInn(),
      reminders = FakeReminders(),
      auth = FakeAuth();
  final trDb = TreasuryDatabase(NativeDatabase.memory());
  addTearDown(trDb.close);
  final trRepo = TreasuryRepository(trDb, now: () => _now);
  final c = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      appDatabaseProvider.overrideWithValue(t.db),
      privacyServiceProvider.overrideWithValue(privacy),
      fileSharerProvider.overrideWithValue(sharer),
      innServiceProvider.overrideWithValue(inn),
      questsServiceProvider.overrideWithValue(_NoQuests()),
      reminderServiceProvider.overrideWithValue(reminders),
      authRepositoryProvider.overrideWithValue(auth),
      treasuryRepositoryProvider.overrideWithValue(trRepo),
      treasuryStorageProvider.overrideWithValue(
        TreasuryStorage(
          keys: _Keys(),
          directory: () async => throw StateError('no files in this test'),
          background: false,
        ),
      ),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('HOME')),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyCenterScreen()),
      GoRoute(path: '/inn', builder: (_, _) => const InnScreen()),
      GoRoute(
        path: '/log',
        builder: (_, _) => const Scaffold(body: Text('LOG')),
      ),
      GoRoute(
        path: '/training',
        builder: (_, _) => const Scaffold(body: Text('TRAINING')),
      ),
      GoRoute(
        path: '/legal/:doc',
        builder: (_, s) =>
            LegalScreen(doc: LegalScreen.byId(s.pathParameters['doc']!)!),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(theme: buildReTheme(), routerConfig: router),
    ),
  );
  await settle(tester);
  return Env(privacy, sharer, inn, reminders, auth, trDb, c, router, trRepo);
}

class _NoQuests implements QuestsService {
  @override
  Future<void> refreshProjection() async {}
  @override
  noSuchMethod(Invocation i) => throw UnimplementedError();
}

Future<void> settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await settle(tester, rounds: 4);
}

Future<void> tapButton(WidgetTester tester, String label) async {
  final b = find.widgetWithText(ReButton, label);
  await tester.ensureVisible(b);
  await tester.tap(b);
  await settle(tester, rounds: 4);
}

void main() {
  group('Legal screens', () {
    testWidgets('each says it is a draft and has real sections', (
      tester,
    ) async {
      for (final id in ['terms', 'privacy', 'medical']) {
        await boot(tester, '/legal/$id');
        expect(
          find.textContaining('Draft for legal review'),
          findsOneWidget,
          reason: id,
        );
        expect(find.byType(Text).evaluate().length, greaterThan(8));
      }
    });

    testWidgets('the privacy policy says what the app really does', (
      tester,
    ) async {
      await boot(tester, '/legal/privacy');
      expect(
        find.textContaining('Treasury stays on your phone'),
        findsOneWidget,
      );
      expect(find.textContaining('never sold'), findsOneWidget);
      expect(find.textContaining('Singapore'), findsOneWidget);
      expect(find.text('Health data'), findsOneWidget);
    });

    test(
      'an unknown document is not served',
      () => expect(LegalScreen.byId('nope'), isNull),
    );
  });

  group('Settings', () {
    testWidgets(
      'shows the account, links to the privacy centre, the Inn and the legal texts',
      (tester) async {
        await boot(tester, '/settings');
        expect(find.text('Rachman'), findsOneWidget);
        expect(find.textContaining('Free plan'), findsOneWidget);
        for (final t in [
          'The Inn',
          'Privacy center',
          'Privacy policy',
          'Terms of use',
          'Medical disclaimer',
        ]) {
          expect(find.text(t), findsOneWidget, reason: t);
        }
        await tapText(tester, 'Privacy center');
        expect(find.text('Where your data lives'), findsOneWidget);
      },
    );

    testWidgets(
      'reminders: turning one on asks permission and schedules; refusal schedules nothing',
      (tester) async {
        final env = await boot(tester, '/settings');
        await tapText(tester, 'Weekly patch notes (Tuesday morning)');
        expect(env.reminders.applied.last.patchNotes, isTrue);
        await tapText(tester, 'Weekly patch notes (Tuesday morning)');
        expect(env.reminders.applied.last.patchNotes, isFalse);
        env.reminders.allowed = false;
        final n = env.reminders.applied.length;
        await tapText(tester, 'Weekly patch notes (Tuesday morning)');
        expect(
          env.reminders.applied.length,
          n,
          reason: 'nothing is scheduled without permission',
        );
        expect(
          find.textContaining('Notifications are off for ReLife'),
          findsOneWidget,
        );
      },
    );
  });

  group('Privacy center', () {
    testWidgets('lists the connected sources and what the server holds', (
      tester,
    ) async {
      await boot(tester, '/privacy');
      expect(find.text('Apple Health'), findsOneWidget);
      expect(find.text('Delete data'), findsOneWidget);
      expect(
        find.textContaining('Treasury never reaches our server'),
        findsOneWidget,
      );
      await tapText(tester, 'See my raw activity');
      expect(find.text('LOG'), findsOneWidget);
    });

    testWidgets(
      'exporting shares the JSON and the activity CSV and says what it did',
      (tester) async {
        final env = await boot(tester, '/privacy');
        await tapButton(tester, 'Export my data');
        expect(env.privacy.calls, ['export']);
        expect(
          env.sharer.shared.single.keys,
          containsAll(['relife-export.json', 'relife-activity.csv']),
        );
        expect(find.textContaining('Your export is ready'), findsOneWidget);
      },
    );

    testWidgets('a failed export says so', (tester) async {
      final env = await boot(tester, '/privacy');
      env.privacy.failWith = const PrivacyFailure(
        'The export could not be prepared. Try again in a moment.',
      );
      await tapButton(tester, 'Export my data');
      expect(find.textContaining('could not be prepared'), findsOneWidget);
      expect(env.sharer.shared, isEmpty);
    });

    testWidgets('deleting a source asks first, and Cancel deletes nothing', (
      tester,
    ) async {
      final env = await boot(tester, '/privacy');
      await tapText(tester, 'Delete data');
      expect(find.text('Delete Apple Health data?'), findsOneWidget);
      expect(
        find.textContaining('Your Apple Health data itself is not touched'),
        findsOneWidget,
      );
      await tapText(tester, 'Cancel');
      expect(env.privacy.calls, isEmpty);
      await tapText(tester, 'Delete data');
      await tapText(tester, 'Delete');
      expect(env.privacy.calls, ['source:healthkit']);
      expect(
        find.textContaining('Apple Health deleted (14 records)'),
        findsOneWidget,
      );
    });

    testWidgets(
      'the sync cursor is cleared so the next connection re-imports',
      (tester) async {
        final env = await boot(tester, '/privacy');
        final db = env.container.read(appDatabaseProvider);
        await tester.runAsync(
          () =>
              db.setMeta('healthkit.synced_to:user-1', '2026-11-27T00:00:00Z'),
        );
        await tapText(tester, 'Delete data');
        await tapText(tester, 'Delete');
        expect(
          await tester.runAsync(() => db.getMeta('healthkit.synced_to:user-1')),
          isNull,
        );
      },
    );

    testWidgets(
      'export Treasury: empty says nothing to export; with entries it shares the CSV files',
      (tester) async {
        final env = await boot(tester, '/privacy');
        await tapButton(tester, 'Export Treasury (CSV)');
        expect(find.textContaining('nothing to export'), findsOneWidget);
        await tester.runAsync(
          () => env.repo.addTransaction(
            kind: 'expense',
            amount: 1000,
            categoryId: 1,
          ),
        );
        await tester.runAsync(
          () => env.container
              .read(treasuryProvider.notifier)
              .change((r) async {}),
        );
        await tapButton(tester, 'Export Treasury (CSV)');
        expect(
          env.sharer.shared.single.keys,
          contains('relife-treasury-entries.csv'),
        );
        expect(find.textContaining('was not uploaded'), findsOneWidget);
      },
    );

    testWidgets(
      'delete account needs the typed word, then deletes on the server and wipes the phone',
      (tester) async {
        final env = await boot(tester, '/privacy');
        await tapButton(tester, 'Delete my account');
        final del = find.widgetWithText(TextButton, 'Delete everything');
        expect(
          tester.widget<TextButton>(del).onPressed,
          isNull,
          reason: 'locked until DELETE is typed',
        );
        await tester.enterText(find.byType(TextField).last, 'delete');
        await tester.pump();
        expect(
          tester.widget<TextButton>(del).onPressed,
          isNull,
          reason: 'the exact word',
        );
        await tester.enterText(find.byType(TextField).last, 'DELETE');
        await tester.pump();
        expect(tester.widget<TextButton>(del).onPressed, isNotNull);
        await tester.tap(del);
        await settle(tester, rounds: 8);
        expect(env.privacy.calls, ['deleteAccount']);
        expect(env.reminders.cancelled, isTrue);
        expect(env.auth.calls, contains('signOut'));
      },
    );

    Future<void> startDelete(WidgetTester tester) async {
      await tapButton(tester, 'Delete my account');
      await tester.enterText(find.byType(TextField).last, 'DELETE');
      await tester.pump();
      await tester.tap(find.widgetWithText(TextButton, 'Delete everything'));
      await settle(tester, rounds: 6);
    }

    testWidgets(
      'an old sign-in asks for the password, signs in again, then deletes',
      (tester) async {
        final env = await boot(tester, '/privacy');
        env.privacy.reauthFirst = 1;
        await startDelete(tester);
        expect(find.text('Confirm it is you'), findsOneWidget);
        expect(
          env.reminders.cancelled,
          isFalse,
          reason: 'nothing is wiped until the server has deleted',
        );
        await tester.enterText(find.byType(TextField).last, 'correct-horse');
        await tapText(tester, 'Continue');
        await settle(tester, rounds: 8);
        expect(env.auth.calls, contains('signIn:a@b.co'));
        expect(env.privacy.calls, ['deleteAccount', 'deleteAccount']);
        expect(env.reminders.cancelled, isTrue);
      },
    );

    testWidgets('cancelling the password prompt removes nothing', (
      tester,
    ) async {
      final env = await boot(tester, '/privacy');
      env.privacy.reauthFirst = 1;
      await startDelete(tester);
      await tapText(tester, 'Cancel');
      await settle(tester, rounds: 4);
      expect(find.textContaining('Nothing was removed'), findsOneWidget);
      expect(env.privacy.calls, ['deleteAccount']);
      expect(env.auth.calls, isNot(contains('signOut')));
    });

    testWidgets(
      'an Apple or Google account is told to sign in again, and nothing is removed',
      (tester) async {
        final env = await boot(tester, '/privacy');
        env.auth.signedInWith = 'apple';
        env.privacy.reauthFirst = 1;
        await startDelete(tester);
        expect(find.textContaining('sign in again with Apple'), findsOneWidget);
        expect(env.reminders.cancelled, isFalse);
      },
    );

    testWidgets(
      'a server failure on delete leaves the phone alone and does not sign out',
      (tester) async {
        final env = await boot(tester, '/privacy');
        env.privacy.failWith = const PrivacyFailure(
          'The account could not be deleted. Nothing was removed; try again.',
        );
        await tapButton(tester, 'Delete my account');
        await tester.enterText(find.byType(TextField).last, 'DELETE');
        await tester.pump();
        await tester.tap(find.widgetWithText(TextButton, 'Delete everything'));
        await settle(tester, rounds: 8);
        expect(find.textContaining('Nothing was removed'), findsOneWidget);
        expect(env.reminders.cancelled, isFalse);
        expect(env.auth.calls, isNot(contains('signOut')));
      },
    );
  });

  group('The Inn', () {
    testWidgets(
      'shows the allowance and starts a stay of the chosen length today',
      (tester) async {
        final env = await boot(tester, '/inn');
        expect(find.textContaining('30 rest days a year'), findsOneWidget);
        expect(find.text('3 days'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('More days'));
        await tester.pump();
        expect(find.text('4 days'), findsOneWidget);
        await tapText(tester, 'Start the Inn · 4 days');
        expect(env.inn.calls, ['start:2026-11-28:4']);
      },
    );

    testWidgets('cannot go below the minimum stay', (tester) async {
      await boot(tester, '/inn');
      final b = tester.widget<ReIconButton>(
        find
            .ancestor(
              of: find.bySemanticsLabel('Fewer days'),
              matching: find.byType(ReIconButton),
            )
            .first,
      );
      expect(b.onPressed, isNull);
    });

    testWidgets('a stay in progress can be ended, from today', (tester) async {
      final env = await boot(
        tester,
        '/inn',
        tweak: (j) => j['inn_stays'] = [
          {'id': 's1', 'start_date': '2026-11-26', 'end_date': '2026-12-02'},
        ],
      );
      expect(find.text('You are resting at the Inn'), findsOneWidget);
      expect(find.text('Start a stay'), findsNothing);
      await tapText(tester, 'Back to normal days from today');
      expect(env.inn.calls, ['end:s1:2026-11-26:2026-11-28']);
    });

    testWidgets('a refusal from the server is shown', (tester) async {
      final env = await boot(tester, '/inn');
      env.inn.failWith = const ServiceFailure(
        'That would use more rest days than the year allows.',
      );
      await tapText(tester, 'Start the Inn · 3 days');
      expect(
        find.textContaining('more rest days than the year allows'),
        findsOneWidget,
      );
    });

    testWidgets('with the allowance used up, no stay can start', (
      tester,
    ) async {
      await boot(
        tester,
        '/inn',
        tweak: (j) => j['inn_stays'] = [
          {'id': 's1', 'start_date': '2026-10-01', 'end_date': '2026-10-30'},
        ],
      );
      expect(
        find.textContaining('Not enough rest days are left'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<ReButton>(
              find.widgetWithText(ReButton, 'Start the Inn · 3 days'),
            )
            .onPressed,
        isNull,
      );
    });
  });
}
