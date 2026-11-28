import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_repository.dart';

void main() {
  late TreasuryDatabase db;
  late TreasuryRepository repo;
  setUp(() {
    db = TreasuryDatabase(NativeDatabase.memory());
    repo = TreasuryRepository(db, now: () => DateTime(2026, 11, 28, 9));
  });
  tearDown(() => db.close());

  Future<int> cat(String kind, [int index = 0]) async =>
      (await repo.load()).categoriesOf(kind)[index].id;

  group('transactions', () {
    test(
      'an expense is stored with its category, method, note and day',
      () async {
        final id = await repo.addTransaction(
          kind: 'expense',
          amount: 25000,
          categoryId: await cat('expense'),
          methodId: 1,
          note: '  lunch  ',
        );
        final t = (await repo.load()).transactions.single;
        expect(
          [t.id, t.kind, t.amount, t.occurredOn, t.note, t.source],
          [id, 'expense', 25000, '2026-11-28', 'lunch', 'manual'],
        );
      },
    );

    test('refuses a zero, negative or absurd amount', () async {
      final c = await cat('expense');
      for (final a in [0, -5, maxAmount + 1]) {
        await expectLater(
          repo.addTransaction(kind: 'expense', amount: a, categoryId: c),
          throwsA(isA<TreasuryFailure>()),
        );
      }
      expect((await repo.load()).transactions, isEmpty);
    });

    test(
      'an income cannot use an expense category and the other way round',
      () async {
        await expectLater(
          repo.addTransaction(
            kind: 'income',
            amount: 10,
            categoryId: await cat('expense'),
          ),
          throwsA(isA<TreasuryFailure>()),
        );
        await expectLater(
          repo.addTransaction(
            kind: 'expense',
            amount: 10,
            categoryId: await cat('income'),
          ),
          throwsA(isA<TreasuryFailure>()),
        );
        await expectLater(
          repo.addTransaction(kind: 'expense', amount: 10, categoryId: 9999),
          throwsA(isA<TreasuryFailure>()),
        );
      },
    );

    test(
      'the future and nonsense dates are refused; a past day is fine',
      () async {
        final c = await cat('expense');
        await expectLater(
          repo.addTransaction(
            kind: 'expense',
            amount: 10,
            categoryId: c,
            day: '2026-11-29',
          ),
          throwsA(isA<TreasuryFailure>()),
        );
        await expectLater(
          repo.addTransaction(
            kind: 'expense',
            amount: 10,
            categoryId: c,
            day: '2026-02-30',
          ),
          throwsA(isA<TreasuryFailure>()),
        );
        await expectLater(
          repo.addTransaction(
            kind: 'expense',
            amount: 10,
            categoryId: c,
            day: 'yesterday',
          ),
          throwsA(isA<TreasuryFailure>()),
        );
        await repo.addTransaction(
          kind: 'expense',
          amount: 10,
          categoryId: c,
          day: '2026-11-01',
        );
        expect(
          (await repo.load()).transactions.single.occurredOn,
          '2026-11-01',
        );
      },
    );

    test('a very long note is refused', () async {
      await expectLater(
        repo.addTransaction(
          kind: 'expense',
          amount: 10,
          categoryId: await cat('expense'),
          note: 'x' * 201,
        ),
        throwsA(isA<TreasuryFailure>()),
      );
    });

    test('edit and delete', () async {
      final c = await cat('expense');
      final id = await repo.addTransaction(
        kind: 'expense',
        amount: 100,
        categoryId: c,
      );
      await repo.updateTransaction(
        id,
        kind: 'expense',
        amount: 250,
        categoryId: await cat('expense', 1),
        note: 'fix',
        day: '2026-11-27',
      );
      var t = (await repo.load()).transactions.single;
      expect([t.amount, t.occurredOn, t.note], [250, '2026-11-27', 'fix']);
      await repo.deleteTransaction(id);
      expect((await repo.load()).transactions, isEmpty);
    });

    test('newest first', () async {
      final c = await cat('expense');
      await repo.addTransaction(
        kind: 'expense',
        amount: 1,
        categoryId: c,
        day: '2026-11-01',
      );
      await repo.addTransaction(
        kind: 'expense',
        amount: 2,
        categoryId: c,
        day: '2026-11-20',
      );
      expect((await repo.load()).transactions.map((t) => t.amount), [2, 1]);
    });
  });

  group('budgets and goals', () {
    test(
      'a budget is one per category and setting it again replaces it',
      () async {
        final c = await cat('expense');
        await repo.setBudget(c, 500000);
        await repo.setBudget(c, 700000);
        expect((await repo.load()).budgets.map((b) => b.limitAmount), [700000]);
        await repo.deleteBudget(c);
        expect((await repo.load()).budgets, isEmpty);
      },
    );

    test('a budget needs an expense category and a positive limit', () async {
      await expectLater(
        repo.setBudget(await cat('income'), 1000),
        throwsA(isA<TreasuryFailure>()),
      );
      await expectLater(
        repo.setBudget(await cat('expense'), 0),
        throwsA(isA<TreasuryFailure>()),
      );
    });

    test('there is only ever one emergency fund', () async {
      await repo.addGoal(name: 'Emergency', target: 9000000, emergency: true);
      await repo.addGoal(name: 'Rainy day', target: 5000000, emergency: true);
      await repo.addGoal(name: 'Laptop', target: 15000000);
      final g = (await repo.load()).goals;
      expect(g.where((x) => x.emergency).map((x) => x.name), ['Rainy day']);
      expect(g.length, 3);
    });

    test('saving into a goal and taking out never goes below zero', () async {
      await repo.addGoal(name: 'Laptop', target: 100);
      final id = (await repo.load()).goals.single.id;
      await repo.adjustGoal(id, 60);
      await repo.adjustGoal(id, -20);
      expect((await repo.load()).goals.single.savedAmount, 40);
      await repo.adjustGoal(id, -500);
      expect((await repo.load()).goals.single.savedAmount, 0);
      await repo.adjustGoal(9999, 5); // unknown goal: nothing happens
    });

    test('goal names and targets are checked', () async {
      await expectLater(
        repo.addGoal(name: '   ', target: 10),
        throwsA(isA<TreasuryFailure>()),
      );
      await expectLater(
        repo.addGoal(name: 'x' * 41, target: 10),
        throwsA(isA<TreasuryFailure>()),
      );
      await expectLater(
        repo.addGoal(name: 'ok', target: 0),
        throwsA(isA<TreasuryFailure>()),
      );
    });
  });

  group('bills', () {
    test('paying a bill logs the expense once and records when', () async {
      await repo.addBill(
        name: 'Rent',
        amount: 1500000,
        dayOfMonth: 5,
        categoryId: (await repo.load()).categories
            .firstWhere((c) => c.name == 'Bills')
            .id,
      );
      final id = (await repo.load()).bills.single.id;
      await repo.payBill(id);
      await repo.payBill(id); // a double tap
      final d = await repo.load();
      expect(d.transactions.length, 1);
      expect(d.transactions.single.amount, 1500000);
      expect(d.transactions.single.recurringId, id);
      expect(d.payments.single.paidOn, '2026-11-28');
      expect(d.payments.single.month, '2026-11');
    });

    test(
      'deleting the expense frees the bill to be paid again, and deleting the bill removes its payments',
      () async {
        await repo.addBill(
          name: 'Rent',
          amount: 100,
          dayOfMonth: 5,
          categoryId: 3,
        );
        final id = (await repo.load()).bills.single.id;
        await repo.payBill(id);
        await repo.deleteTransaction(
          (await repo.load()).transactions.single.id,
        );
        expect((await repo.load()).payments, isEmpty);
        await repo.payBill(id);
        await repo.deleteBill(id);
        final d = await repo.load();
        expect(d.bills, isEmpty);
        expect(d.payments, isEmpty);
      },
    );

    test('the due day must be 1 to 28', () async {
      for (final day in [0, 29, 31]) {
        await expectLater(
          repo.addBill(name: 'x', amount: 1, dayOfMonth: day, categoryId: 3),
          throwsA(isA<TreasuryFailure>()),
        );
      }
    });
  });
}
