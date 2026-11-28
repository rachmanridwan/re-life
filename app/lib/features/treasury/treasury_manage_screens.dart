import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/measure_service.dart' show clockProvider;
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../../l10n/treasury_strings.dart';
import '../shared_widgets.dart';
import 'treasury_database.dart';
import 'treasury_logic.dart';
import 'treasury_repository.dart';
import 'treasury_screen.dart' show monthTitle, shortDay;

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/treasury');

String _say(Object e) => e is TreasuryFailure
    ? e.message
    : describeError(e, fallback: 'Could not save. Try again.');

/// Asks for a whole number of rupiah (or a day). Returns null when cancelled.
Future<int?> askNumber(
  BuildContext context, {
  required String title,
  String label = 'Amount (Rp)',
  int? initial,
}) {
  final c = TextEditingController(text: initial == null ? '' : '$initial');
  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: ReTextField(
        label: label,
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(12),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, int.tryParse(c.text)),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children, this.error});
  final String title;
  final List<Widget> children;
  final String? error;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          DetailHeader(title: title, onBack: () => _back(context)),
          const SizedBox(height: 12),
          ...children,
          if (error != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                error!,
                style: ReText.ui(13, color: ReColors.warningText),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- budgets

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  String? _error;

  Future<void> _edit(TrCategory c, TrBudget? b) async {
    final v = await askNumber(
      context,
      title: '${c.name} budget per month',
      initial: b?.limitAmount,
    );
    if (v == null) return;
    await _do(
      () => ref
          .read(treasuryProvider.notifier)
          .change((r) => r.setBudget(c.id, v)),
    );
  }

  Future<void> _do(Future<void> Function() job) async {
    setState(() => _error = null);
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => _error = _say(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(treasuryProvider).value;
    if (d == null) return const _Page(title: 'Budgets', children: []);
    final today = dayString(ref.watch(clockProvider)());
    final s = summarize(d.transactions, monthOf(today));
    return _Page(
      title: 'Budgets',
      error: _error,
      children: [
        Text(
          'A monthly limit per category. ${monthTitle(monthOf(today))} so far is shown against it.',
          style: ReText.ui(13, color: ReColors.muted, height: 1.4),
        ),
        const SizedBox(height: 12),
        for (final c in d.categoriesOf('expense'))
          Builder(
            builder: (context) {
              final b = d.budgets
                  .where((x) => x.categoryId == c.id)
                  .firstOrNull;
              final spent = s.byCategory[c.id] ?? 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                constraints: const BoxConstraints(minHeight: 60),
                decoration: BoxDecoration(
                  color: ReColors.surface,
                  borderRadius: BorderRadius.circular(ReRadius.card),
                  border: Border.all(color: ReColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label:
                            '${c.name} budget: ${b == null ? 'not set' : formatRupiah(b.limitAmount)}. Edit',
                        excludeSemantics: true,
                        onTap: () => _edit(c, b),
                        child: InkWell(
                          onTap: () => _edit(c, b),
                          borderRadius: BorderRadius.circular(ReRadius.card),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: ReText.ui(15, weight: 600)),
                                Text(
                                  b == null
                                      ? 'No budget'
                                      : 'Spent ${formatRupiahShort(spent)} of ${formatRupiah(b.limitAmount)}',
                                  style: ReText.ui(12, color: ReColors.muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (b != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ReIconButton(
                          icon: ReIconId.close,
                          semanticLabel: 'Remove ${c.name} budget',
                          onPressed: () => _do(
                            () => ref
                                .read(treasuryProvider.notifier)
                                .change((r) => r.deleteBudget(c.id)),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- goals

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  String? _error;

  Future<void> _do(Future<void> Function() job) async {
    setState(() => _error = null);
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => _error = _say(e));
    }
  }

  Future<void> _add() async {
    final name = TextEditingController();
    final target = TextEditingController();
    var emergency = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Text('New savings goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReTextField(label: 'Name', controller: name, hint: 'Laptop fund'),
              const SizedBox(height: 12),
              ReTextField(
                label: 'Target (Rp)',
                controller: target,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(12),
                ],
              ),
              const SizedBox(height: 12),
              ReCheckbox(
                label: 'This is my emergency fund',
                value: emergency,
                onChanged: (v) => set(() => emergency = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await _do(
      () => ref
          .read(treasuryProvider.notifier)
          .change(
            (r) => r.addGoal(
              name: name.text,
              target: int.tryParse(target.text) ?? 0,
              emergency: emergency,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(treasuryProvider).value;
    if (d == null) return const _Page(title: 'Savings goals', children: []);
    return _Page(
      title: 'Savings goals',
      error: _error,
      children: [
        ReButton(label: 'New goal', expand: true, onPressed: _add),
        const SizedBox(height: 12),
        if (d.goals.isEmpty)
          Text(
            TreasuryStrings.noGoals,
            style: ReText.ui(13, color: ReColors.muted, height: 1.4),
          ),
        for (final g in d.goals)
          ReCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(g.name, style: ReText.ui(15, weight: 600)),
                    ),
                    if (g.emergency)
                      const ReBadge('Emergency fund', tone: ReBadgeTone.done),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatRupiah(g.savedAmount)} of ${formatRupiah(g.targetAmount)}',
                  style: ReText.mono(13, color: ReColors.muted),
                ),
                const SizedBox(height: 8),
                ReProgressBar(
                  value:
                      (g.targetAmount <= 0 ? 0 : g.savedAmount / g.targetAmount)
                          .clamp(0, 1)
                          .toDouble(),
                  height: 6,
                  color: ReColors.earned,
                  semanticLabel: g.name,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ReButton(
                        label: 'Add savings',
                        variant: ReButtonVariant.tonal,
                        expand: true,
                        onPressed: () async {
                          final v = await askNumber(
                            context,
                            title: 'Add to ${g.name}',
                          );
                          if (v != null)
                            await _do(
                              () => ref
                                  .read(treasuryProvider.notifier)
                                  .change((r) => r.adjustGoal(g.id, v)),
                            );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ReButton(
                        label: 'Take out',
                        variant: ReButtonVariant.secondary,
                        expand: true,
                        onPressed: () async {
                          final v = await askNumber(
                            context,
                            title: 'Take out of ${g.name}',
                          );
                          if (v != null)
                            await _do(
                              () => ref
                                  .read(treasuryProvider.notifier)
                                  .change((r) => r.adjustGoal(g.id, -v)),
                            );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ReIconButton(
                      icon: ReIconId.close,
                      semanticLabel: 'Delete ${g.name}',
                      onPressed: () => _do(
                        () => ref
                            .read(treasuryProvider.notifier)
                            .change((r) => r.deleteGoal(g.id)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- bills

class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  String? _error;

  Future<void> _do(Future<void> Function() job) async {
    setState(() => _error = null);
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => _error = _say(e));
    }
  }

  Future<void> _add(TreasuryData d) async {
    final name = TextEditingController();
    final amount = TextEditingController();
    final day = TextEditingController(text: '1');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New recurring bill'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReTextField(label: 'Name', controller: name, hint: 'Rent'),
              const SizedBox(height: 12),
              ReTextField(
                label: 'Amount (Rp)',
                controller: amount,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(12),
                ],
              ),
              const SizedBox(height: 12),
              ReTextField(
                label: 'Due day of the month (1 to 28)',
                controller: day,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final bills = d.categories.firstWhere(
      (c) => c.name == 'Bills',
      orElse: () => d.categoriesOf('expense').first,
    );
    await _do(
      () => ref
          .read(treasuryProvider.notifier)
          .change(
            (r) => r.addBill(
              name: name.text,
              amount: int.tryParse(amount.text) ?? 0,
              dayOfMonth: int.tryParse(day.text) ?? 0,
              categoryId: bills.id,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(treasuryProvider).value;
    if (d == null) return const _Page(title: 'Recurring bills', children: []);
    return _Page(
      title: 'Recurring bills',
      error: _error,
      children: [
        Text(
          'Paying on or before the due day counts towards your Treasury score.',
          style: ReText.ui(13, color: ReColors.muted, height: 1.4),
        ),
        const SizedBox(height: 12),
        ReButton(label: 'New bill', expand: true, onPressed: () => _add(d)),
        const SizedBox(height: 12),
        if (d.bills.isEmpty)
          Text(
            TreasuryStrings.noBills,
            style: ReText.ui(13, color: ReColors.muted, height: 1.4),
          ),
        for (final b in d.bills)
          ReCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.name, style: ReText.ui(15, weight: 600)),
                      Text(
                        '${formatRupiah(b.amount)} · every month on day ${b.dayOfMonth}',
                        style: ReText.ui(12, color: ReColors.muted),
                      ),
                    ],
                  ),
                ),
                ReIconButton(
                  icon: ReIconId.close,
                  semanticLabel: 'Delete ${b.name}',
                  onPressed: () => _do(
                    () => ref
                        .read(treasuryProvider.notifier)
                        .change((r) => r.deleteBill(b.id)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- all transactions

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String? _month;

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(treasuryProvider).value;
    final today = dayString(ref.watch(clockProvider)());
    final month = _month ?? monthOf(today);
    if (d == null) return const _Page(title: 'All entries', children: []);
    final list = d.transactions
        .where((t) => monthOf(t.occurredOn) == month)
        .toList();
    return _Page(
      title: 'All entries',
      children: [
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
        if (list.isEmpty)
          Text(
            TreasuryStrings.noTransactions,
            style: ReText.ui(13, color: ReColors.muted),
          ),
        for (final t in list)
          Semantics(
            button: true,
            label:
                '${t.kind}, ${d.categoryName(t.categoryId)}, ${formatRupiah(t.amount)}, ${shortDay(t.occurredOn)}. Edit',
            excludeSemantics: true,
            onTap: () => context.push('/treasury/add?edit=${t.id}'),
            child: InkWell(
              onTap: () => context.push('/treasury/add?edit=${t.id}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.note ?? d.categoryName(t.categoryId),
                            style: ReText.ui(14, weight: 500),
                          ),
                          Text(
                            '${d.categoryName(t.categoryId)} · ${shortDay(t.occurredOn)}',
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
    );
  }
}
