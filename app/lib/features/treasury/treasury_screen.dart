import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/measure_service.dart' show clockProvider;
import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../../l10n/treasury_strings.dart';
import '../shared_widgets.dart';
import 'treasury_database.dart' show TrGoal, TreasuryLocked;
import 'treasury_logic.dart';
import 'treasury_repository.dart';

TreasuryRules treasuryRulesOf(WidgetRef ref) => TreasuryRules.fromRules(
  ref.watch(projectionProvider).value?.rules ?? const {},
);

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
String monthTitle(String month) =>
    '${_monthNames[int.parse(month.substring(5, 7)) - 1]} ${month.substring(0, 4)}';
String shortDay(String day) =>
    '${int.parse(day.substring(8, 10))} ${_monthNames[int.parse(day.substring(5, 7)) - 1].substring(0, 3)}';

/// The Treasury tab: this month's spending, budgets, goals, bills and recent entries. Everything is read
/// from the encrypted file on this phone.
class TreasuryScreen extends ConsumerStatefulWidget {
  const TreasuryScreen({super.key});

  @override
  ConsumerState<TreasuryScreen> createState() => _TreasuryScreenState();
}

class _TreasuryScreenState extends ConsumerState<TreasuryScreen> {
  String? _month;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(treasuryProvider);
    final today = dayString(ref.watch(clockProvider)());
    final month = _month ?? monthOf(today);
    final rules = treasuryRulesOf(ref);
    final data = async.value;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(TreasuryStrings.title, style: ReText.heading(20)),
                ),
                const ReBadge(
                  TreasuryStrings.privateTag,
                  tone: ReBadgeTone.self,
                ),
                const SizedBox(width: 8),
                ReButton(
                  label: 'Add',
                  onPressed: () => context.push('/treasury/add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (async.isLoading && data == null)
              const SkeletonCards()
            else if (async.hasError && async.error is TreasuryLocked)
              _LockedPanel(onStartOver: _confirmStartOver)
            else if (async.hasError && data == null)
              StatePanel(
                icon: ReIconId.treasury,
                title: 'Treasury could not open',
                body: describeError(
                  async.error!,
                  fallback:
                      'The encrypted file could not be read on this phone.',
                ),
                actionLabel: 'Try again',
                onAction: () => ref.invalidate(treasuryProvider),
              )
            else if (data == null || data.isEmpty)
              StatePanel(
                icon: ReIconId.treasury,
                title: TreasuryStrings.emptyTitle,
                body: TreasuryStrings.emptyBody,
                actionLabel: TreasuryStrings.addFirst,
                onAction: () => context.push('/treasury/add'),
              )
            else
              ..._content(data, month, today, rules),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: ReText.ui(13, color: ReColors.warningText),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              TreasuryStrings.never,
              style: ReText.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmStartOver() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start a new Treasury?'),
        content: const Text(
          'This deletes the locked file on this phone for good. It cannot be recovered, because its key stayed on the other phone. You will start with an empty Treasury.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete and start new'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(() => ref.read(treasuryProvider.notifier).startOver());
  }

  List<Widget> _content(
    TreasuryData d,
    String month,
    String today,
    TreasuryRules rules,
  ) {
    final s = summarize(d.transactions, month);
    final st = budgetStatuses(d.budgets, s);
    final score = treasuryScore(
      txs: d.transactions,
      budgets: d.budgets,
      goals: d.goals,
      bills: d.bills,
      payments: d.payments,
      month: month,
      today: today,
      rules: rules,
    );
    final rate = s.savingsRate;
    final recent = d.transactions
        .where((t) => monthOf(t.occurredOn) == month)
        .take(5)
        .toList();
    final bills = billsOf(d.bills, d.payments, month);
    final avg = averageMonthlySpend(d.transactions, month, 3);
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ReIconButton(
            icon: ReIconId.back,
            semanticLabel: 'Previous month',
            onPressed: () => setState(() => _month = shiftMonth(month, -1)),
          ),
          Text(monthTitle(month), style: ReText.heading(16)),
          Transform.flip(
            flipX: true,
            child: ReIconButton(
              icon: ReIconId.back,
              semanticLabel: 'Next month',
              onPressed: month.compareTo(monthOf(today)) >= 0
                  ? null
                  : () => setState(() => _month = shiftMonth(month, 1)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Stat(
              label: 'Spent',
              value: formatRupiah(s.spent),
              tag: trustLabel(s, rules),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Stat(
              label: 'Budget left',
              value: st.isEmpty
                  ? 'No budget'
                  : formatRupiahShort(budgetLeft(st)),
              warn: st.isNotEmpty && budgetLeft(st) < 0,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Stat(
              label: 'Savings rate',
              value: rate == null ? 'No income' : '${(rate * 100).round()}%',
              warn: rate != null && rate < 0,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Stat(
              label: 'Treasury score',
              value: score.value == null ? '--' : '${score.value}',
              tag: score.value == null ? TreasuryStrings.scoreNeedsData : null,
              onTap: () => _scoreSheet(score),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _section(
        'Budgets',
        'Manage',
        '/treasury/budgets',
        st.isEmpty
            ? [
                Text(
                  TreasuryStrings.noBudgets,
                  style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                ),
              ]
            : [
                for (final b in st)
                  _BudgetRow(name: d.categoryName(b.categoryId), status: b),
              ],
      ),
      const SizedBox(height: 12),
      _section(
        'Savings goals',
        'Manage',
        '/treasury/goals',
        d.goals.isEmpty
            ? [
                Text(
                  TreasuryStrings.noGoals,
                  style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                ),
              ]
            : [
                for (final g in d.goals)
                  _GoalRow(
                    goal: g,
                    detail: g.emergency && avg != null && avg > 0
                        ? '${(g.savedAmount / avg).toStringAsFixed(1)} of ${rules.emergencyMonths.round()} months'
                        : '${(g.targetAmount <= 0 ? 0 : (g.savedAmount * 100 / g.targetAmount)).round()}% reached',
                    progress: g.emergency && avg != null && avg > 0
                        ? (g.savedAmount / avg) / rules.emergencyMonths
                        : (g.targetAmount <= 0
                              ? 0
                              : g.savedAmount / g.targetAmount),
                  ),
              ],
      ),
      const SizedBox(height: 12),
      _section(
        'Bills this month',
        'Manage',
        '/treasury/bills',
        bills.isEmpty
            ? [
                Text(
                  TreasuryStrings.noBills,
                  style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                ),
              ]
            : [
                for (final b in bills)
                  _BillRow(
                    bill: b,
                    today: today,
                    onPay: () => _run(
                      () => ref
                          .read(treasuryProvider.notifier)
                          .change((r) => r.payBill(b.bill.id)),
                    ),
                  ),
              ],
      ),
      const SizedBox(height: 12),
      _section(
        'Recent',
        'See all',
        '/treasury/transactions',
        recent.isEmpty
            ? [
                Text(
                  TreasuryStrings.noTransactions,
                  style: ReText.ui(13, color: ReColors.muted),
                ),
              ]
            : [
                for (final t in recent)
                  Semantics(
                    button: true,
                    label:
                        '${d.categoryName(t.categoryId)}, ${formatRupiah(t.amount)}, ${shortDay(t.occurredOn)}. Edit',
                    excludeSemantics: true,
                    onTap: () => context.push('/treasury/add?edit=${t.id}'),
                    child: InkWell(
                      onTap: () => context.push('/treasury/add?edit=${t.id}'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.note ?? d.categoryName(t.categoryId),
                                    style: ReText.ui(14, weight: 500),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${d.categoryName(t.categoryId)}${d.methodName(t.methodId) == null ? '' : ' · ${d.methodName(t.methodId)}'} · ${shortDay(t.occurredOn)}',
                                    style: ReText.ui(12, color: ReColors.muted),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${t.kind == 'income' ? '+' : '-'}${formatRupiah(t.amount)}',
                              style: ReText.mono(
                                13,
                                color: t.kind == 'income'
                                    ? ReColors.successText
                                    : ReColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
      ),
    ];
  }

  Future<void> _run(Future<void> Function() job) async {
    setState(() => _error = null);
    try {
      await job();
    } catch (e) {
      if (mounted)
        setState(
          () => _error = e is TreasuryFailure
              ? e.message
              : describeError(e, fallback: 'Could not save. Try again.'),
        );
    }
  }

  Widget _section(
    String title,
    String action,
    String route,
    List<Widget> kids,
  ) => ReCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: ReText.heading(16))),
            TextButton(
              onPressed: () => context.push(route),
              child: Text(
                action,
                style: ReText.ui(13, weight: 600, color: ReColors.accentText),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ...kids,
      ],
    ),
  );

  void _scoreSheet(TreasuryScore score) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ReColors.surface,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                score.value == null
                    ? TreasuryStrings.scoreNeedsData
                    : 'Treasury score ${score.value}',
                style: ReText.heading(20),
              ),
              const SizedBox(height: 4),
              Text(
                TreasuryStrings.scoreNote,
                style: ReText.ui(13, color: ReColors.muted, height: 1.4),
              ),
              const SizedBox(height: 12),
              for (final c in score.components)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${c.label} · ${(c.weight * 100).round()}%',
                              style: ReText.ui(14, weight: 600),
                            ),
                          ),
                          Text(
                            c.score == null ? 'No data' : '${c.score!.round()}',
                            style: ReText.mono(13, color: ReColors.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ReProgressBar(
                        value: (c.score ?? 0) / 100,
                        height: 6,
                        color: c.rated ? ReColors.accent : ReColors.track,
                        semanticLabel: c.label,
                      ),
                      const SizedBox(height: 2),
                      Text(c.detail, style: ReText.caption),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.tag,
    this.warn = false,
    this.onTap,
  });
  final String label;
  final String value;
  final String? tag;
  final bool warn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    label: '$label: $value${tag == null ? '' : ', $tag'}',
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ReRadius.card),
      child: ReCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: ReText.ui(12, color: ReColors.muted)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: ReText.mono(
                  20,
                  weight: 500,
                  color: warn ? ReColors.warningText : ReColors.ink,
                ),
              ),
            ),
            if (tag != null) ...[
              const SizedBox(height: 6),
              ReBadge(
                tag!,
                tone: tag == 'Verified' ? ReBadgeTone.done : ReBadgeTone.self,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.name, required this.status});
  final String name;
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Semantics(
      container: true,
      label:
          '$name: ${formatRupiah(status.spent)} of ${formatRupiah(status.limit)}${status.over ? ', over budget' : ''}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: ReText.ui(14, weight: 500))),
              Text(
                '${formatRupiahShort(status.spent)} / ${formatRupiahShort(status.limit)}',
                style: ReText.mono(
                  12,
                  color: status.over ? ReColors.warningText : ReColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ReProgressBar(
            value: status.ratio.clamp(0, 1).toDouble(),
            height: 6,
            color: status.over ? ReColors.warning : ReColors.accent,
            semanticLabel: name,
          ),
        ],
      ),
    ),
  );
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.goal,
    required this.detail,
    required this.progress,
  });
  final TrGoal goal;
  final String detail;
  final double progress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(goal.name, style: ReText.ui(14, weight: 500))),
            Text(detail, style: ReText.mono(12, color: ReColors.muted)),
          ],
        ),
        const SizedBox(height: 4),
        ReProgressBar(
          value: progress.clamp(0, 1).toDouble(),
          height: 6,
          color: ReColors.earned,
          semanticLabel: goal.name,
        ),
      ],
    ),
  );
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.today,
    required this.onPay,
  });
  final BillDue bill;
  final String today;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final late = bill.counts && !bill.paid && bill.dueOn.compareTo(today) < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bill.bill.name, style: ReText.ui(14, weight: 500)),
                Text(
                  '${formatRupiah(bill.bill.amount)} · due ${shortDay(bill.dueOn)}',
                  style: ReText.ui(
                    12,
                    color: late ? ReColors.warningText : ReColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (bill.paid)
            ReBadge('Paid ${shortDay(bill.paidOn!)}', tone: ReBadgeTone.done)
          else
            ReButton(
              label: late ? 'Pay now' : 'Mark paid',
              variant: ReButtonVariant.tonal,
              onPressed: onPay,
            ),
        ],
      ),
    );
  }
}

class _LockedPanel extends StatelessWidget {
  const _LockedPanel({required this.onStartOver});
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) => StatePanel(
    icon: ReIconId.treasury,
    title: 'This Treasury is locked',
    body: TreasuryStrings.locked,
    actionLabel: 'Start a new Treasury',
    onAction: onStartOver,
  );
}
