import 'package:flutter_test/flutter_test.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_logic.dart';

var _id = 0;
TrTransaction tx(
  String kind,
  int amount,
  String day, {
  int cat = 1,
  String source = 'manual',
}) => TrTransaction(
  id: ++_id,
  kind: kind,
  amount: amount,
  categoryId: cat,
  methodId: null,
  note: null,
  occurredOn: day,
  source: source,
  recurringId: null,
  createdAt: day,
);
TrBudget budget(int cat, int limit) =>
    TrBudget(id: ++_id, categoryId: cat, limitAmount: limit);
TrGoal goal(int target, int saved, {bool emergency = false}) => TrGoal(
  id: ++_id,
  name: 'g',
  targetAmount: target,
  savedAmount: saved,
  emergency: emergency,
  createdAt: '',
);
TrRecurringData bill(int day, {String created = '2000-01-01'}) =>
    TrRecurringData(
      id: ++_id,
      name: 'Rent',
      amount: 1000000,
      dayOfMonth: day,
      categoryId: 3,
      methodId: null,
      active: true,
      createdOn: created,
    );
TrBillPayment paid(int billId, String month, String on) => TrBillPayment(
  recurringId: billId,
  month: month,
  paidOn: on,
  transactionId: null,
);

void main() {
  group('money and months', () {
    test('rupiah format', () {
      expect(formatRupiah(4280000), 'Rp 4.280.000');
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(999), 'Rp 999');
      expect(formatRupiah(1234567890), 'Rp 1.234.567.890');
      expect(formatRupiah(-15000), '-Rp 15.000');
    });
    test('short form', () {
      expect(formatRupiahShort(720000), 'Rp 720k');
      expect(formatRupiahShort(1200000), 'Rp 1,2jt');
      expect(formatRupiahShort(25000000), 'Rp 25jt');
      expect(formatRupiahShort(3000000), 'Rp 3jt');
      expect(formatRupiahShort(850), 'Rp 850');
      expect(formatRupiahShort(-720000), '-Rp 720k');
    });
    test('shifting months crosses years', () {
      expect(shiftMonth('2026-01', -1), '2025-12');
      expect(shiftMonth('2026-12', 1), '2027-01');
      expect(shiftMonth('2026-11', -12), '2025-11');
      expect(shiftMonth('2026-03', 0), '2026-03');
    });
  });

  group('month summary', () {
    final txs = [
      tx('expense', 100000, '2026-11-02'),
      tx('expense', 50000, '2026-11-20', cat: 2),
      tx('income', 1000000, '2026-11-01', cat: 9),
      tx('expense', 999999, '2026-10-31'),
    ];
    test('spent, income and savings rate for one month only', () {
      final s = summarize(txs, '2026-11');
      expect(s.spent, 150000);
      expect(s.income, 1000000);
      expect(s.net, 850000);
      expect(s.savingsRate, closeTo(0.85, 1e-9));
      expect(s.byCategory, {1: 100000, 2: 50000});
      expect(s.count, 3);
    });
    test('no income means no savings rate', () {
      expect(
        summarize([tx('expense', 5, '2026-11-02')], '2026-11').savingsRate,
        isNull,
      );
    });
    test('spending more than income is a negative rate', () {
      final s = summarize([
        tx('income', 100, '2026-11-01'),
        tx('expense', 150, '2026-11-02'),
      ], '2026-11');
      expect(s.savingsRate, closeTo(-0.5, 1e-9));
    });
    test('Self-tracked until 80% came from auto-logging', () {
      const r = TreasuryRules();
      expect(trustLabel(summarize(txs, '2026-11'), r), 'Self-tracked');
      final mostlyAuto = [
        for (var i = 0; i < 8; i++)
          tx('expense', 1, '2026-11-0${i + 1}', source: 'auto'),
        tx('expense', 1, '2026-11-09'),
        tx('expense', 1, '2026-11-10'),
      ];
      expect(trustLabel(summarize(mostlyAuto, '2026-11'), r), 'Verified');
      expect(
        trustLabel(summarize([], '2026-11'), r),
        'Self-tracked',
        reason: 'nothing logged is not verified',
      );
    });
  });

  group('budgets', () {
    test('left and over, per category and in total', () {
      final s = summarize([
        tx('expense', 300000, '2026-11-02'),
        tx('expense', 600000, '2026-11-03', cat: 2),
      ], '2026-11');
      final st = budgetStatuses([
        budget(1, 500000),
        budget(2, 400000),
        budget(3, 100000),
      ], s);
      expect(st.map((b) => b.left), [200000, -200000, 100000]);
      expect(st.map((b) => b.over), [false, true, false]);
      expect(budgetLeft(st), 100000);
      expect(st[0].ratio, closeTo(0.6, 1e-9));
    });
  });

  group('Treasury score', () {
    TreasuryScore score({
      List<TrTransaction> txs = const [],
      List<TrBudget> budgets = const [],
      List<TrGoal> goals = const [],
      List<TrRecurringData> bills = const [],
      List<TrBillPayment> pays = const [],
      String today = '2026-11-28',
    }) => treasuryScore(
      txs: txs,
      budgets: budgets,
      goals: goals,
      bills: bills,
      payments: pays,
      month: '2026-11',
      today: today,
    );

    test('with no data nothing is rated and there is no score', () {
      final s = score();
      expect(s.value, isNull);
      expect(s.components.every((c) => !c.rated), isTrue);
      expect(
        s.components.map((c) => c.weight).reduce((a, b) => a + b),
        closeTo(1, 1e-9),
      );
    });

    test('one rated part is not enough for a score', () {
      expect(
        score(
          txs: [
            tx('income', 1000, '2026-11-01'),
            tx('expense', 100, '2026-11-02'),
          ],
        ).value,
        isNull,
      );
    });

    test('savings at the target rates 100; half of it rates 50', () {
      final full = score(
        txs: [
          tx('income', 1000, '2026-11-01'),
          tx('expense', 800, '2026-11-02'),
        ],
        budgets: [budget(1, 800)],
      );
      expect(
        full.components.firstWhere((c) => c.id == 'savings_rate').score,
        100,
      );
      final half = score(
        txs: [
          tx('income', 1000, '2026-11-01'),
          tx('expense', 900, '2026-11-02'),
        ],
        budgets: [budget(1, 900)],
      );
      expect(
        half.components.firstWhere((c) => c.id == 'savings_rate').score,
        50,
      );
      final broke = score(
        txs: [
          tx('income', 1000, '2026-11-01'),
          tx('expense', 1200, '2026-11-02'),
        ],
        budgets: [budget(1, 1200)],
      );
      expect(
        broke.components.firstWhere((c) => c.id == 'savings_rate').score,
        0,
      );
    });

    test(
      'budget adherence: within limit is 100, overspending eases down, double the limit is 0',
      () {
        double b(int spent) => score(
          txs: [tx('expense', spent, '2026-11-02')],
          budgets: [budget(1, 100)],
          goals: [goal(1, 1, emergency: true)],
        ).components.firstWhere((c) => c.id == 'budget_adherence').score!;
        expect(b(100), 100);
        expect(b(150), 50);
        expect(b(200), 0);
        expect(b(500), 0);
      },
    );

    test('emergency fund: months of average spending, full at 3 months', () {
      final txs = [
        tx('expense', 1000, '2026-10-05'),
        tx('expense', 1000, '2026-09-05'),
        tx('expense', 1000, '2026-08-05'),
      ];
      double e(int saved) => score(
        txs: txs,
        goals: [goal(9000, saved, emergency: true)],
        budgets: [budget(1, 1)],
      ).components.firstWhere((c) => c.id == 'emergency_fund').score!;
      expect(e(1500), 50, reason: '1.5 months of 3');
      expect(e(3000), 100);
      expect(e(9000), 100);
      expect(emergencyMonths([goal(1, 6000, emergency: true)], 1000), 6);
      expect(
        emergencyMonths([goal(1, 6000)], 1000),
        isNull,
        reason: 'a plain goal is not an emergency fund',
      );
    });

    test(
      'the average spend ignores empty months and waits for one full month',
      () {
        expect(
          averageMonthlySpend(
            [
              tx('expense', 600, '2026-10-05'),
              tx('expense', 300, '2026-08-05'),
            ],
            '2026-11',
            3,
          ),
          450,
        );
        expect(
          averageMonthlySpend([tx('expense', 700, '2026-11-05')], '2026-11', 3),
          isNull,
          reason:
              'a partial first month would make any fund look like a year of cover',
        );
        expect(averageMonthlySpend([], '2026-11', 3), isNull);
      },
    );

    test(
      'bills: paid on time, paid late and unpaid after the due day; future bills are not counted',
      () {
        final b1 = bill(5), b2 = bill(10), b3 = bill(15), b4 = bill(25);
        final pays = [
          paid(b1.id, '2026-11', '2026-11-05'),
          paid(b2.id, '2026-11', '2026-11-12'),
        ];
        final due = billsOf([b1, b2, b3, b4], pays, '2026-11');
        expect(
          billsOnTime(due, '2026-11-20', 0),
          closeTo(1 / 3, 1e-9),
          reason: 'b1 on time, b2 late, b3 unpaid; b4 is not due yet',
        );
        expect(
          billsOnTime(due, '2026-11-20', 2),
          closeTo(2 / 3, 1e-9),
          reason: 'a 2-day grace makes b2 on time',
        );
        expect(
          billsOnTime(billsOf([b4], [], '2026-11'), '2026-11-20', 0),
          isNull,
        );
        expect(
          billsOnTime(
            billsOf([b4], [paid(b4.id, '2026-11', '2026-11-18')], '2026-11'),
            '2026-11-20',
            0,
          ),
          1,
          reason: 'paid early counts',
        );
      },
    );

    test(
      'consistency: steady months score high, wild months low, one month is not rated',
      () {
        double? c(List<int> m) => spendingConsistency(
          [
            for (var i = 0; i < m.length; i++)
              tx(
                'expense',
                m[i],
                '2026-${(10 - i).toString().padLeft(2, '0')}-05',
              ),
          ],
          '2026-11',
          const TreasuryRules(),
        );
        expect(c([1000, 1000, 1000]), 1);
        expect(c([1000, 1100, 900])!, greaterThan(0.7));
        expect(c([1000, 4000, 200])!, lessThan(0.1));
        expect(c([1000]), isNull);
      },
    );

    test('the score is the weighted mean of the rated parts only', () {
      // savings 100 (weight .30) and budgets 50 (weight .25): (100*.30 + 50*.25) / .55
      final s = score(
        txs: [
          tx('income', 1000, '2026-11-01'),
          tx('expense', 800, '2026-11-02'),
        ],
        budgets: [budget(1, 533)],
      );
      final sv = s.components.firstWhere((c) => c.id == 'savings_rate').score!;
      final bg = s.components
          .firstWhere((c) => c.id == 'budget_adherence')
          .score!;
      expect(s.value, ((sv * 0.30 + bg * 0.25) / 0.55).round());
      expect(s.value, isNotNull);
    });

    test('rules come from the rules map with sane defaults', () {
      expect(TreasuryRules.fromRules({}).wSavings, 0.30);
      final r = TreasuryRules.fromRules({
        'treasury': {
          'weights': {'savings_rate': 0.5},
          'savings_rate_target': 0.1,
          'verified_share': 0.5,
        },
      });
      expect(r.wSavings, 0.5);
      expect(r.savingsTarget, 0.1);
      expect(r.verifiedShare, 0.5);
      expect(r.wBudget, 0.25, reason: 'what is missing keeps its default');
    });
  });
}
