import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/cache/measure_service.dart' show clockProvider;
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/treasury/add_transaction_screen.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_manage_screens.dart';
import 'package:relife/features/treasury/treasury_repository.dart';
import 'package:relife/features/treasury/treasury_screen.dart';

import '../support/fonts.dart';

final _now = DateTime(2026, 11, 28, 9);

class _Keys implements TreasuryKeyStore {
  _Keys(this._key);
  String _key;
  final forgotten = <String>[];
  @override
  Future<String> keyFor(String userId) async => _key;
  @override
  Future<void> forget(String userId) async {
    forgotten.add(userId);
    _key =
        'c' * 64; // a forgotten key is replaced by a new one on the next open
  }
}

class Env {
  Env(this.repo, this.router);
  final TreasuryRepository repo;
  final GoRouter router;
}

Future<Env> boot(
  WidgetTester tester,
  String start, {
  Future<void> Function(TreasuryRepository)? seed,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390 * 3, 1800 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final db = TreasuryDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final repo = TreasuryRepository(db, now: () => _now);
  if (seed != null) await tester.runAsync(() => seed(repo));
  final c = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue(null),
      treasuryRepositoryProvider.overrideWithValue(repo),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: start,
    routes: [
      GoRoute(path: '/treasury', builder: (_, _) => const TreasuryScreen()),
      GoRoute(
        path: '/treasury/add',
        builder: (_, s) => AddTransactionScreen(
          editId: int.tryParse(s.uri.queryParameters['edit'] ?? ''),
          initialKind: s.uri.queryParameters['kind'] == 'income'
              ? 'income'
              : 'expense',
        ),
      ),
      GoRoute(
        path: '/treasury/transactions',
        builder: (_, _) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/treasury/budgets',
        builder: (_, _) => const BudgetsScreen(),
      ),
      GoRoute(path: '/treasury/goals', builder: (_, _) => const GoalsScreen()),
      GoRoute(path: '/treasury/bills', builder: (_, _) => const BillsScreen()),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(theme: buildReTheme(), routerConfig: router),
    ),
  );
  await settle(tester);
  return Env(repo, router);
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
  await settle(tester, rounds: 3);
}

Future<void> keys(WidgetTester tester, List<String> k) async {
  for (final x in k) {
    await tester.tap(
      find.bySemanticsLabel(x == '<' ? 'Delete last digit' : x).first,
    );
    await tester.pump();
  }
}

Future<int> cat(TreasuryRepository r, String name) async =>
    (await r.load()).categories.firstWhere((c) => c.name == name).id;

void main() {
  group('empty Treasury', () {
    testWidgets('invites the first entry and says it stays on the phone', (
      tester,
    ) async {
      await boot(tester, '/treasury');
      expect(find.text('Your private money tracker'), findsOneWidget);
      expect(find.text('Private · on device'), findsOneWidget);
      expect(find.textContaining('never changes your stats'), findsOneWidget);
      expect(
        find.textContaining('Nothing here leaves your phone'),
        findsOneWidget,
      );
      await tapText(tester, 'Log your first expense');
      expect(find.text('Add expense'), findsOneWidget);
    });
  });

  group('add an expense with the keypad', () {
    testWidgets(
      'digits build the amount, 000 and delete work, and it saves for today',
      (tester) async {
        final env = await boot(tester, '/treasury/add');
        expect(find.text('Rp 0'), findsOneWidget);
        expect(
          tester
              .widget<ReButton>(find.widgetWithText(ReButton, 'Save · today'))
              .onPressed,
          isNull,
          reason: 'nothing to save yet',
        );
        await keys(tester, ['1', '2', '5', '000']);
        expect(find.text('Rp 125.000'), findsOneWidget);
        await keys(tester, ['<']);
        expect(find.text('Rp 12.500'), findsOneWidget);
        await keys(tester, ['0']);
        await tapText(tester, 'Food');
        await tapText(tester, 'Cash');
        await tester.enterText(find.byType(TextField).first, 'lunch');
        await tester.tap(find.text('Save · today'));
        await settle(tester);
        final t = (await tester.runAsync(env.repo.load))!.transactions.single;
        expect(
          [t.amount, t.kind, t.occurredOn, t.note, t.source],
          [125000, 'expense', '2026-11-28', 'lunch', 'manual'],
        );
        expect(t.methodId, isNotNull);
      },
    );

    testWidgets(
      'leading zeros do not pile up and 000 on an empty amount stays zero',
      (tester) async {
        await boot(tester, '/treasury/add');
        await keys(tester, ['0', '0', '000']);
        expect(find.text('Rp 0'), findsOneWidget);
        expect(
          tester
              .widget<ReButton>(find.widgetWithText(ReButton, 'Save · today'))
              .onPressed,
          isNull,
        );
      },
    );

    testWidgets('the amount stops at 12 digits and says so', (tester) async {
      await boot(tester, '/treasury/add');
      await keys(tester, [
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
        '9',
      ]);
      expect(find.textContaining('largest amount'), findsOneWidget);
      expect(find.text('Rp 999.999.999.999'), findsOneWidget);
    });

    testWidgets(
      'without a category it files under Other; income uses income categories',
      (tester) async {
        final env = await boot(tester, '/treasury/add');
        await keys(tester, ['5', '0', '000']);
        await tester.tap(find.text('Save · today'));
        await settle(tester);
        var d = (await tester.runAsync(env.repo.load))!;
        expect(d.categoryName(d.transactions.single.categoryId), 'Other');

        final env2 = await boot(tester, '/treasury/add');
        await tapText(tester, 'Income');
        expect(find.text('Salary'), findsOneWidget);
        expect(find.text('Food'), findsNothing);
        await keys(tester, ['3', '000', '000']);
        await tapText(tester, 'Salary');
        await tester.tap(find.text('Save · today'));
        await settle(tester);
        d = (await tester.runAsync(env2.repo.load))!;
        expect(
          [
            d.transactions.single.kind,
            d.transactions.single.amount,
            d.categoryName(d.transactions.single.categoryId),
          ],
          ['income', 3000000, 'Salary'],
        );
      },
    );

    testWidgets('the day can go back but never into the future', (
      tester,
    ) async {
      final env = await boot(tester, '/treasury/add');
      await keys(tester, ['7', '000']);
      await tester.tap(find.bySemanticsLabel('Earlier day'));
      await tester.pump();
      expect(find.text('27 Nov'), findsOneWidget);
      await tester.tap(find.text('Save · 27 Nov'));
      await settle(tester);
      expect(
        (await tester.runAsync(env.repo.load))!.transactions.single.occurredOn,
        '2026-11-27',
      );
    });
  });

  group('the Treasury tab', () {
    Future<void> seed(TreasuryRepository r) async {
      final food = await cat(r, 'Food');
      final salary = await cat(r, 'Salary');
      await r.addTransaction(
        kind: 'income',
        amount: 5000000,
        categoryId: salary,
        day: '2026-11-01',
      );
      await r.addTransaction(
        kind: 'expense',
        amount: 280000,
        categoryId: food,
        note: 'groceries',
        day: '2026-11-20',
      );
      await r.addTransaction(
        kind: 'expense',
        amount: 900000,
        categoryId: food,
        day: '2026-10-15',
      );
      await r.setBudget(food, 1000000);
      await r.addGoal(
        name: 'Emergency fund',
        target: 9000000,
        emergency: true,
        saved: 1500000,
      );
      await r.addGoal(name: 'Laptop fund', target: 20000000, saved: 7000000);
      await r.addBill(
        name: 'Rent',
        amount: 1500000,
        dayOfMonth: 5,
        categoryId: await cat(r, 'Bills'),
      );
    }

    testWidgets(
      'shows this month: spent, budget left, savings rate, goals, bills and recent entries',
      (tester) async {
        await boot(tester, '/treasury', seed: seed);
        expect(find.text('November 2026'), findsOneWidget);
        expect(find.text('Rp 280.000'), findsWidgets);
        expect(find.text('Self-tracked'), findsOneWidget);
        expect(
          find.text('Rp 720k'),
          findsOneWidget,
          reason: '1.000.000 budget minus 280.000 spent',
        );
        expect(
          find.text('94%'),
          findsOneWidget,
          reason: '(5.000.000 - 280.000) / 5.000.000',
        );
        expect(find.text('Emergency fund'), findsOneWidget);
        expect(find.textContaining('months'), findsWidgets);
        expect(find.text('35% reached'), findsOneWidget);
        expect(find.text('groceries'), findsOneWidget);
        expect(find.text('+Rp 5.000.000'), findsOneWidget);
        expect(find.textContaining('Rent'), findsOneWidget);
      },
    );

    testWidgets(
      'the score opens a breakdown that leaves out parts without data',
      (tester) async {
        await boot(tester, '/treasury', seed: seed);
        await tester.tap(find.bySemanticsLabel(RegExp('^Treasury score')));
        await settle(tester);
        expect(find.textContaining('Savings rate · 30%'), findsOneWidget);
        expect(
          find.textContaining('Month-to-month consistency'),
          findsOneWidget,
        );
        expect(
          find.text('No data'),
          findsWidgets,
          reason: 'consistency needs two full months',
        );
        expect(
          find.textContaining('Parts without data are left out'),
          findsOneWidget,
        );
      },
    );

    testWidgets('paying a bill logs it once and shows it as paid', (
      tester,
    ) async {
      final env = await boot(tester, '/treasury', seed: seed);
      await tapText(tester, 'Mark paid');
      expect(find.textContaining('Paid 28 Nov'), findsOneWidget);
      final d = (await tester.runAsync(env.repo.load))!;
      expect(d.transactions.where((t) => t.recurringId != null).length, 1);
    });

    testWidgets('an overspent budget shows a negative amount left', (
      tester,
    ) async {
      await boot(
        tester,
        '/treasury',
        seed: (r) async {
          final food = await cat(r, 'Food');
          await r.addTransaction(
            kind: 'expense',
            amount: 800000,
            categoryId: food,
            day: '2026-11-02',
          );
          await r.setBudget(food, 500000);
        },
      );
      expect(find.text('-Rp 300k'), findsOneWidget);
    });

    testWidgets('months can be browsed back, not forward', (tester) async {
      await boot(tester, '/treasury', seed: seed);
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await settle(tester, rounds: 3);
      expect(find.text('October 2026'), findsOneWidget);
      expect(find.text('Rp 900.000'), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Next month'));
      await settle(tester, rounds: 3);
      expect(find.text('November 2026'), findsOneWidget);
    });

    testWidgets('a recent entry opens for editing, and can be deleted', (
      tester,
    ) async {
      final env = await boot(tester, '/treasury', seed: seed);
      await tapText(tester, 'groceries');
      expect(find.text('Edit entry'), findsOneWidget);
      expect(find.text('Rp 280.000'), findsWidgets);
      await keys(tester, ['<']);
      await keys(tester, ['5']);
      await tester.tap(find.textContaining('Save ·'));
      await settle(tester);
      var d = (await tester.runAsync(env.repo.load))!;
      expect(
        d.transactions.where((t) => t.note == 'groceries').single.amount,
        280005,
        reason: 'the last digit was replaced',
      );
      await tapText(tester, 'groceries');
      await tester.tap(find.bySemanticsLabel('Delete this entry'));
      await settle(tester);
      d = (await tester.runAsync(env.repo.load))!;
      expect(d.transactions.where((t) => t.note == 'groceries'), isEmpty);
    });
  });

  group('budgets, goals and bills screens', () {
    testWidgets('setting and removing a budget', (tester) async {
      final env = await boot(tester, '/treasury/budgets');
      expect(find.text('No budget'), findsWidgets);
      await tapText(tester, 'Food');
      await tester.enterText(find.byType(TextField).last, '450000');
      await tapText(tester, 'Save');
      expect(
        (await tester.runAsync(env.repo.load))!.budgets.single.limitAmount,
        450000,
      );
      expect(find.textContaining('Rp 450.000'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Remove Food budget'));
      await settle(tester);
      expect((await tester.runAsync(env.repo.load))!.budgets, isEmpty);
    });

    testWidgets(
      'a savings goal: create it as the emergency fund, add and take out',
      (tester) async {
        final env = await boot(tester, '/treasury/goals');
        await tapText(tester, 'New goal');
        await tester.enterText(find.byType(TextField).at(0), 'Safety net');
        await tester.enterText(find.byType(TextField).at(1), '6000000');
        await tester.tap(find.text('This is my emergency fund'));
        await tester.pump();
        await tapText(tester, 'Add');
        var g = (await tester.runAsync(env.repo.load))!.goals.single;
        expect(
          [g.name, g.targetAmount, g.emergency],
          ['Safety net', 6000000, true],
        );
        expect(find.text('Emergency fund'), findsOneWidget);
        await tapText(tester, 'Add savings');
        await tester.enterText(find.byType(TextField).last, '1000000');
        await tapText(tester, 'Save');
        await tapText(tester, 'Take out');
        await tester.enterText(find.byType(TextField).last, '400000');
        await tapText(tester, 'Save');
        g = (await tester.runAsync(env.repo.load))!.goals.single;
        expect(g.savedAmount, 600000);
      },
    );

    testWidgets('a refused goal shows why', (tester) async {
      await boot(tester, '/treasury/goals');
      await tapText(tester, 'New goal');
      await tester.enterText(find.byType(TextField).at(0), 'Laptop');
      await tapText(tester, 'Add');
      expect(find.textContaining('above zero'), findsOneWidget);
    });

    testWidgets('a recurring bill is added and a bad due day is refused', (
      tester,
    ) async {
      final env = await boot(tester, '/treasury/bills');
      await tapText(tester, 'New bill');
      await tester.enterText(find.byType(TextField).at(0), 'Internet');
      await tester.enterText(find.byType(TextField).at(1), '350000');
      await tester.enterText(find.byType(TextField).at(2), '31');
      await tapText(tester, 'Add');
      expect(find.textContaining('1 to 28'), findsOneWidget);
      await tapText(tester, 'New bill');
      await tester.enterText(find.byType(TextField).at(0), 'Internet');
      await tester.enterText(find.byType(TextField).at(1), '350000');
      await tester.enterText(find.byType(TextField).at(2), '15');
      await tapText(tester, 'Add');
      expect(
        (await tester.runAsync(env.repo.load))!.bills.single.dayOfMonth,
        15,
      );
    });
  });

  group('bills and the day they were added', () {
    testWidgets(
      'a bill added after its due day is not shown as late; one added earlier is',
      (tester) async {
        await boot(
          tester,
          '/treasury',
          seed: (r) async {
            final bills = await cat(r, 'Bills');
            await r.addBill(
              name: 'New rent',
              amount: 100000,
              dayOfMonth: 5,
              categoryId: bills,
            );
            await r.addBill(
              name: 'Old internet',
              amount: 300000,
              dayOfMonth: 7,
              categoryId: bills,
              createdOn: '2026-09-01',
            );
            await r.addTransaction(
              kind: 'expense',
              amount: 1,
              categoryId: await cat(r, 'Food'),
            );
          },
        );
        expect(
          find.text('Pay now'),
          findsOneWidget,
          reason: 'only the bill that existed on its due day is late',
        );
        expect(find.text('Mark paid'), findsOneWidget);
      },
    );
  });

  group('a Treasury this phone cannot unlock', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('treasury_locked'));
    tearDown(() => dir.deleteSync(recursive: true));

    Future<void> writeWith(String key) async {
      final db = TreasuryStorage(
        keys: _Keys(key),
        directory: () async => dir,
        background: false,
      ).open('u1');
      final c = await db.select(db.trCategories).get();
      await db
          .into(db.trTransactions)
          .insert(
            TrTransactionsCompanion.insert(
              kind: 'expense',
              amount: 5000,
              categoryId: c.first.id,
              occurredOn: '2026-11-20',
              createdAt: 'x',
            ),
          );
      await db.close();
    }

    Future<ProviderContainer> bootLocked(
      WidgetTester tester,
      _Keys keys,
    ) async {
      await loadAppFonts();
      tester.view.physicalSize = const Size(390 * 3, 1800 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          treasuryStorageProvider.overrideWithValue(
            TreasuryStorage(
              keys: keys,
              directory: () async => dir,
              background: false,
            ),
          ),
          clockProvider.overrideWithValue(() => _now),
        ],
      );
      addTearDown(c.dispose);
      final router = GoRouter(
        initialLocation: '/treasury',
        routes: [
          GoRoute(path: '/treasury', builder: (_, _) => const TreasuryScreen()),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp.router(
            theme: buildReTheme(),
            routerConfig: router,
          ),
        ),
      );
      await settle(tester, rounds: 12);
      return c;
    }

    testWidgets(
      'a file with the wrong key says it is locked, and starting over gives an empty working Treasury',
      (tester) async {
        await tester.runAsync(() => writeWith('a' * 64));
        final keys = _Keys('b' * 64); // the new phone's key
        await bootLocked(tester, keys);
        expect(find.text('This Treasury is locked'), findsOneWidget);
        expect(find.textContaining('cannot be recovered'), findsOneWidget);
        expect(
          find.text('Try again'),
          findsNothing,
          reason: 'retrying can never help',
        );
        await tapText(tester, 'Start a new Treasury');
        expect(find.text('Start a new Treasury?'), findsOneWidget);
        await tapText(tester, 'Delete and start new');
        await settle(tester, rounds: 12);
        expect(find.text('Your private money tracker'), findsOneWidget);
        expect(keys.forgotten, ['u1']);
      },
    );

    testWidgets('keeping the locked file leaves it alone', (tester) async {
      await tester.runAsync(() => writeWith('a' * 64));
      await bootLocked(tester, _Keys('b' * 64));
      await tapText(tester, 'Start a new Treasury');
      await tapText(tester, 'Keep it');
      expect(find.text('This Treasury is locked'), findsOneWidget);
      expect(File('${dir.path}/treasury-u1.sqlite').existsSync(), isTrue);
    });

    testWidgets('a file with the right key opens normally', (tester) async {
      await tester.runAsync(() => writeWith('a' * 64));
      await bootLocked(tester, _Keys('a' * 64));
      expect(find.text('This Treasury is locked'), findsNothing);
      expect(find.text('Rp 5.000'), findsWidgets);
    });
  });

  group('Treasury stays on the phone (AGENTS rule 5)', () {
    test(
      'nothing in the sync, cache, auth or health code mentions Treasury',
      () {
        final offenders = <String>[];
        for (final dirName in ['lib/core']) {
          for (final f
              in Directory(dirName)
                  .listSync(recursive: true)
                  .whereType<File>()
                  .where((f) => f.path.endsWith('.dart'))) {
            final code = f
                .readAsLinesSync()
                .where((l) => !l.trimLeft().startsWith('//'))
                .join('\n')
                .toLowerCase();
            if (code.contains('treasury')) offenders.add(f.path);
          }
        }
        expect(
          offenders,
          isEmpty,
          reason: 'the sync and cache layers must never touch Treasury data',
        );
      },
    );

    test('no server function, migration or config handles Treasury data', () {
      final root = Directory('../supabase');
      final offenders = <String>[];
      for (final f
          in root
              .listSync(recursive: true)
              .whereType<File>()
              .where(
                (f) =>
                    RegExp(r'\.(ts|sql)$').hasMatch(f.path) &&
                    !f.path.contains('/tests/') &&
                    !f.path.endsWith('seed.sql'),
              )) {
        // Comments may say where Treasury lives; code may not touch it.
        var text = f
            .readAsLinesSync()
            .where(
              (l) =>
                  !l.trimLeft().startsWith('//') &&
                  !l.trimLeft().startsWith('--'),
            )
            .join('\n')
            .toLowerCase();
        // The export function says, in a comment and in its output note, that Treasury is exported on the
        // phone. It may mention it, but it must never read it: only code that touches the database counts.
        if (f.path.endsWith('functions/export/index.ts')) {
          text = text
              .split('\n')
              .where((l) => l.contains('.from(') || l.contains('.rpc('))
              .join('\n');
        }
        if (text.contains('treasury') || text.contains('expense'))
          offenders.add(f.path);
      }
      expect(offenders, isEmpty);
    });
  });
}
