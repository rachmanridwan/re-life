import 'dart:math' as math;

import 'treasury_database.dart';

// Treasury maths. Pure and on-device: nothing here reads the server, and nothing here feeds attributes,
// level or class (GAME_DESIGN §10). Numbers come from rules.treasury with the same defaults.

class TreasuryRules {
  const TreasuryRules({
    this.wSavings = 0.30,
    this.wBudget = 0.25,
    this.wEmergency = 0.20,
    this.wBills = 0.15,
    this.wConsistency = 0.10,
    this.savingsTarget = 0.20,
    this.emergencyMonths = 3,
    this.emergencyStrongMonths = 6,
    this.consistencyMonths = 3,
    this.consistencyCvZero = 0.5,
    this.billGraceDays = 0,
    this.minRated = 2,
    this.verifiedShare = 0.8,
  });

  factory TreasuryRules.fromRules(Map<String, dynamic> rules) {
    final t = rules['treasury'];
    if (t is! Map) return const TreasuryRules();
    num n(String k, num d) => (t[k] as num?) ?? d;
    final w = (t['weights'] as Map?) ?? const {};
    num wt(String k, num d) => (w[k] as num?) ?? d;
    return TreasuryRules(
      wSavings: wt('savings_rate', 0.30).toDouble(),
      wBudget: wt('budget_adherence', 0.25).toDouble(),
      wEmergency: wt('emergency_fund', 0.20).toDouble(),
      wBills: wt('bills_on_time', 0.15).toDouble(),
      wConsistency: wt('consistency', 0.10).toDouble(),
      savingsTarget: n('savings_rate_target', 0.20).toDouble(),
      emergencyMonths: n('emergency_target_months', 3).toDouble(),
      emergencyStrongMonths: n('emergency_strong_months', 6).toDouble(),
      consistencyMonths: n('consistency_months', 3).toInt(),
      consistencyCvZero: n('consistency_cv_zero', 0.5).toDouble(),
      billGraceDays: n('bill_grace_days', 0).toInt(),
      minRated: n('min_rated_components', 2).toInt(),
      verifiedShare: n('verified_share', 0.8).toDouble(),
    );
  }

  final double wSavings, wBudget, wEmergency, wBills, wConsistency;
  final double savingsTarget,
      emergencyMonths,
      emergencyStrongMonths,
      consistencyCvZero,
      verifiedShare;
  final int consistencyMonths, billGraceDays, minRated;
}

// ---------------------------------------------------------------- dates and money

/// YYYY-MM of a YYYY-MM-DD day.
String monthOf(String day) => day.substring(0, 7);

String monthKey(int year, int month) =>
    '$year-${month.toString().padLeft(2, '0')}';

/// The month before or after [month] (YYYY-MM).
String shiftMonth(String month, int by) {
  final y = int.parse(month.substring(0, 4));
  final m = int.parse(month.substring(5, 7)) - 1 + by;
  return monthKey(y + (m / 12).floor(), m % 12 + 1);
}

String dayString(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// "Rp 4.280.000"
String formatRupiah(int amount) {
  final s = amount.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${amount < 0 ? '-' : ''}Rp $b';
}

/// "Rp 720k", "Rp 1,2jt"
String formatRupiahShort(int amount) {
  final a = amount.abs();
  final sign = amount < 0 ? '-' : '';
  if (a >= 1000000) {
    final v = a / 1000000;
    return '${sign}Rp ${v >= 10 || v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1).replaceAll('.', ',')}jt';
  }
  if (a >= 1000) return '${sign}Rp ${(a / 1000).round()}k';
  return '${sign}Rp $a';
}

// ---------------------------------------------------------------- month summary

class MonthSummary {
  const MonthSummary({
    required this.month,
    required this.spent,
    required this.income,
    required this.count,
    required this.autoCount,
    required this.byCategory,
  });
  final String month;
  final int spent;
  final int income;
  final int count;
  final int autoCount;
  final Map<int, int> byCategory;

  int get net => income - spent;

  /// (income - spent) / income, or null with no income (nothing to save from).
  double? get savingsRate => income <= 0 ? null : net / income;
}

MonthSummary summarize(Iterable<TrTransaction> txs, String month) {
  var spent = 0;
  var income = 0;
  var count = 0;
  var auto = 0;
  final byCat = <int, int>{};
  for (final t in txs) {
    if (monthOf(t.occurredOn) != month) continue;
    count++;
    if (t.source == 'auto') auto++;
    if (t.kind == 'expense') {
      spent += t.amount;
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
    } else {
      income += t.amount;
    }
  }
  return MonthSummary(
    month: month,
    spent: spent,
    income: income,
    count: count,
    autoCount: auto,
    byCategory: byCat,
  );
}

/// "Verified" when at least `verifiedShare` of the month's transactions came from auto-logging.
String trustLabel(MonthSummary s, TreasuryRules r) =>
    s.count > 0 && s.autoCount / s.count >= r.verifiedShare
    ? 'Verified'
    : 'Self-tracked';

// ---------------------------------------------------------------- budgets

class BudgetStatus {
  const BudgetStatus({
    required this.categoryId,
    required this.limit,
    required this.spent,
  });
  final int categoryId;
  final int limit;
  final int spent;
  int get left => limit - spent;
  bool get over => spent > limit;
  double get ratio => limit <= 0 ? 0 : spent / limit;
}

List<BudgetStatus> budgetStatuses(Iterable<TrBudget> budgets, MonthSummary s) =>
    [
      for (final b in budgets)
        BudgetStatus(
          categoryId: b.categoryId,
          limit: b.limitAmount,
          spent: s.byCategory[b.categoryId] ?? 0,
        ),
    ];

/// Total budget minus what has been spent in the budgeted categories (can be negative).
int budgetLeft(List<BudgetStatus> st) => st.fold(0, (a, b) => a + b.left);

// ---------------------------------------------------------------- score

class ScoreComponent {
  const ScoreComponent(
    this.id,
    this.label,
    this.weight,
    this.score,
    this.detail,
  );
  final String id;
  final String label;
  final double weight;

  /// 0..100, or null when there is no data for it yet.
  final double? score;
  final String detail;
  bool get rated => score != null;
}

class TreasuryScore {
  const TreasuryScore(this.value, this.components);

  /// 0..100, or null while fewer than `minRated` components have data.
  final int? value;
  final List<ScoreComponent> components;
}

double _clamp01(double x) => x < 0 ? 0 : (x > 1 ? 1 : x);

/// Months of spending the emergency fund covers, or null without an emergency fund or any spending.
double? emergencyMonths(Iterable<TrGoal> goals, double? avgMonthlySpend) {
  final g = goals.where((g) => g.emergency).firstOrNull;
  if (g == null || avgMonthlySpend == null || avgMonthlySpend <= 0) return null;
  return g.savedAmount / avgMonthlySpend;
}

/// Average monthly spending over the last [months] complete months that have any. Null until one full month
/// of spending exists: a few days of a first month would make any fund look like a year of cover.
double? averageMonthlySpend(
  Iterable<TrTransaction> txs,
  String thisMonth,
  int months,
) {
  final totals = <double>[];
  for (var i = 1; i <= months; i++) {
    final m = shiftMonth(thisMonth, -i);
    final s = summarize(txs, m).spent;
    if (s > 0) totals.add(s.toDouble());
  }
  return totals.isEmpty ? null : totals.reduce((a, b) => a + b) / totals.length;
}

/// Share of consistency 0..1 from the steadiness of monthly spending over the last complete months.
double? spendingConsistency(
  Iterable<TrTransaction> txs,
  String thisMonth,
  TreasuryRules r,
) {
  final totals = <double>[];
  for (var i = 1; i <= r.consistencyMonths; i++) {
    final s = summarize(txs, shiftMonth(thisMonth, -i)).spent;
    if (s > 0) totals.add(s.toDouble());
  }
  if (totals.length < 2) return null;
  final mean = totals.reduce((a, b) => a + b) / totals.length;
  final variance =
      totals.fold<double>(0, (a, x) => a + (x - mean) * (x - mean)) /
      totals.length;
  final cv = math.sqrt(variance) / mean;
  return _clamp01(1 - cv / r.consistencyCvZero);
}

class BillDue {
  const BillDue(this.bill, this.dueOn, this.paidOn);
  final TrRecurringData bill;
  final String dueOn;
  final String? paidOn;
  bool get paid => paidOn != null;

  /// A bill counts from its first due date on or after the day it was added: adding rent on the 28th does
  /// not turn this month's 5th into a missed payment.
  bool get counts => dueOn.compareTo(bill.createdOn) >= 0;
}

/// The bills of [month] with their due day and whether they were paid.
List<BillDue> billsOf(
  Iterable<TrRecurringData> bills,
  Iterable<TrBillPayment> payments,
  String month,
) => [
  for (final b in bills.where((b) => b.active))
    BillDue(
      b,
      '$month-${b.dayOfMonth.toString().padLeft(2, '0')}',
      payments
          .where((p) => p.recurringId == b.id && p.month == month)
          .firstOrNull
          ?.paidOn,
    ),
];

/// Of the bills whose due day has passed (or that are paid), the share paid on or before the due day.
double? billsOnTime(List<BillDue> due, String today, int graceDays) {
  final counted = due
      .where((d) => d.paid || d.dueOn.compareTo(today) <= 0)
      .toList();
  if (counted.isEmpty) return null;
  bool onTime(BillDue d) {
    if (d.paidOn == null) return false;
    final lastOk = dayString(
      DateTime.parse(d.dueOn).add(Duration(days: graceDays)),
    );
    return d.paidOn!.compareTo(lastOk) <= 0;
  }

  return counted.where(onTime).length / counted.length;
}

TreasuryScore treasuryScore({
  required Iterable<TrTransaction> txs,
  required Iterable<TrBudget> budgets,
  required Iterable<TrGoal> goals,
  required Iterable<TrRecurringData> bills,
  required Iterable<TrBillPayment> payments,
  required String month,
  required String today,
  TreasuryRules rules = const TreasuryRules(),
}) {
  final s = summarize(txs, month);
  final rate = s.savingsRate;
  final st = budgetStatuses(budgets, s);
  final budgetScore = st.isEmpty
      ? null
      : st
                .map(
                  (b) => b.limit <= 0
                      ? 0.0
                      : (b.spent <= b.limit
                            ? 1.0
                            : _clamp01(1 - (b.spent - b.limit) / b.limit)),
                )
                .reduce((a, b) => a + b) /
            st.length;
  final months = emergencyMonths(goals, averageMonthlySpend(txs, month, 3));
  final onTime = billsOnTime(
    billsOf(bills, payments, month),
    today,
    rules.billGraceDays,
  );
  final steady = spendingConsistency(txs, month, rules);

  final comps = [
    ScoreComponent(
      'savings_rate',
      'Savings rate',
      rules.wSavings,
      rate == null ? null : _clamp01(rate / rules.savingsTarget) * 100,
      rate == null
          ? 'Log some income to rate this.'
          : '${(rate * 100).round()}% saved',
    ),
    ScoreComponent(
      'budget_adherence',
      'Budget adherence',
      rules.wBudget,
      budgetScore == null ? null : budgetScore * 100,
      budgetScore == null
          ? 'Set a budget to rate this.'
          : '${st.where((b) => !b.over).length} of ${st.length} budgets within limit',
    ),
    ScoreComponent(
      'emergency_fund',
      'Emergency fund',
      rules.wEmergency,
      months == null ? null : _clamp01(months / rules.emergencyMonths) * 100,
      months == null
          ? 'Add an emergency fund goal to rate this.'
          : '${months.toStringAsFixed(1)} months covered',
    ),
    ScoreComponent(
      'bills_on_time',
      'Bills paid on time',
      rules.wBills,
      onTime == null ? null : onTime * 100,
      onTime == null
          ? 'Add a recurring bill to rate this.'
          : '${(onTime * 100).round()}% on time',
    ),
    ScoreComponent(
      'consistency',
      'Month-to-month consistency',
      rules.wConsistency,
      steady == null ? null : steady * 100,
      steady == null
          ? 'Needs two full months of spending.'
          : 'Spending is ${(steady * 100).round()}% steady',
    ),
  ];
  final rated = comps.where((c) => c.rated).toList();
  if (rated.length < rules.minRated) return TreasuryScore(null, comps);
  final w = rated.fold<double>(0, (a, c) => a + c.weight);
  final v = rated.fold<double>(0, (a, c) => a + c.score! * c.weight) / w;
  return TreasuryScore(v.round(), comps);
}
