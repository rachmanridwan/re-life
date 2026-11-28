import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/measure_service.dart' show clockProvider;
import '../../core/errors.dart';
import '../../design_system/design_system.dart';
import '../../l10n/treasury_strings.dart';
import '../shared_widgets.dart';
import 'treasury_logic.dart';
import 'treasury_repository.dart';
import 'treasury_screen.dart' show shortDay;

/// Add (or edit) an expense or income with a keypad: amount, category, payment method, day. Saved on this
/// phone only.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.editId,
    this.initialKind = 'expense',
  });
  final int? editId;
  final String initialKind;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late String _kind = widget.initialKind;
  String _digits = '';
  int? _categoryId;
  int? _methodId;
  String _day = '';
  final _note = TextEditingController();
  bool _busy = false;
  bool _loaded = false;
  String? _error;

  int get _amount => _digits.isEmpty ? 0 : int.parse(_digits);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _key(String k) {
    setState(() {
      _error = null;
      if (k == '<') {
        _digits = _digits.isEmpty
            ? ''
            : _digits.substring(0, _digits.length - 1);
      } else {
        final next = _digits + k;
        final trimmed = next.replaceFirst(RegExp(r'^0+'), '');
        if (trimmed.length > 12) {
          _error = TreasuryStrings.keypadMax;
        } else {
          _digits = trimmed;
        }
      }
    });
  }

  void _loadOnce(TreasuryData d, String today) {
    if (_loaded) return;
    _loaded = true;
    _day = today;
    final id = widget.editId;
    if (id == null) return;
    final t = d.transactions.where((x) => x.id == id).firstOrNull;
    if (t == null) return;
    _kind = t.kind;
    _digits = '${t.amount}';
    _categoryId = t.categoryId;
    _methodId = t.methodId;
    _day = t.occurredOn;
    _note.text = t.note ?? '';
  }

  Future<void> _save(TreasuryData d) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final cat =
          _categoryId ??
          d
              .categoriesOf(_kind)
              .firstWhere(
                (c) => c.name == 'Other' || c.name == 'Other income',
                orElse: () => d.categoriesOf(_kind).first,
              )
              .id;
      await ref
          .read(treasuryProvider.notifier)
          .change(
            (r) => widget.editId == null
                ? r.addTransaction(
                    kind: _kind,
                    amount: _amount,
                    categoryId: cat,
                    methodId: _methodId,
                    note: _note.text,
                    day: _day,
                  )
                : r.updateTransaction(
                    widget.editId!,
                    kind: _kind,
                    amount: _amount,
                    categoryId: cat,
                    methodId: _methodId,
                    note: _note.text,
                    day: _day,
                  ),
          );
      if (mounted) context.canPop() ? context.pop() : context.go('/treasury');
    } catch (e) {
      if (mounted)
        setState(
          () => _error = e is TreasuryFailure
              ? e.message
              : describeError(e, fallback: 'Could not save. Try again.'),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(treasuryProvider.notifier)
          .change((r) => r.deleteTransaction(widget.editId!));
      if (mounted) context.canPop() ? context.pop() : context.go('/treasury');
    } catch (e) {
      if (mounted)
        setState(
          () => _error = describeError(
            e,
            fallback: 'Could not delete. Try again.',
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _shiftDay(int by, String today) {
    final d = DateTime.parse(_day).add(Duration(days: by));
    final s = dayString(d);
    if (s.compareTo(today) > 0) return;
    setState(() => _day = s);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(treasuryProvider).value;
    final today = dayString(ref.watch(clockProvider)());
    if (data == null) {
      return Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DetailHeader(
                title: 'Add',
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/treasury'),
              ),
            ],
          ),
        ),
      );
    }
    _loadOnce(data, today);
    final cats = data.categoriesOf(_kind);
    final editing = widget.editId != null;
    final dayLabel = _day == today ? 'today' : shortDay(_day);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: DetailHeader(
                title: editing
                    ? 'Edit entry'
                    : (_kind == 'expense' ? 'Add expense' : 'Add income'),
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/treasury'),
                trailing: editing
                    ? ReIconButton(
                        icon: ReIconId.close,
                        semanticLabel: 'Delete this entry',
                        onPressed: _busy ? null : _delete,
                      )
                    : null,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  if (!editing)
                    Row(
                      children: [
                        for (final k in const ['expense', 'income'])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: k == 'expense' ? 8 : 0,
                              ),
                              child: ReButton(
                                label: k == 'expense' ? 'Expense' : 'Income',
                                variant: _kind == k
                                    ? ReButtonVariant.primary
                                    : ReButtonVariant.secondary,
                                expand: true,
                                onPressed: () => setState(() {
                                  _kind = k;
                                  _categoryId = null;
                                }),
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    label: 'Amount: ${formatRupiah(_amount)}',
                    excludeSemantics: true,
                    child: Center(
                      child: Text(
                        formatRupiah(_amount),
                        style: ReText.mono(
                          36,
                          weight: 500,
                          color: _amount == 0 ? ReColors.subtle : ReColors.ink,
                        ),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 6),
                    Semantics(
                      liveRegion: true,
                      child: Center(
                        child: Text(
                          _error!,
                          style: ReText.ui(13, color: ReColors.warningText),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text('Category', style: ReText.ui(13, weight: 600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in cats)
                        _Pick(
                          label: c.name,
                          selected: _categoryId == c.id,
                          onTap: () => setState(() => _categoryId = c.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Paid with', style: ReText.ui(13, weight: 600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in data.methods.where((m) => !m.archived))
                        _Pick(
                          label: m.name,
                          selected: _methodId == m.id,
                          onTap: () => setState(
                            () => _methodId = _methodId == m.id ? null : m.id,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ReTextField(
                    label: 'Note (optional)',
                    controller: _note,
                    hint: 'e.g. lunch with Dina',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ReIconButton(
                        icon: ReIconId.back,
                        semanticLabel: 'Earlier day',
                        onPressed: () => _shiftDay(-1, today),
                      ),
                      Text(
                        _day == today ? 'Today' : shortDay(_day),
                        style: ReText.ui(14, weight: 600),
                      ),
                      Transform.flip(
                        flipX: true,
                        child: ReIconButton(
                          icon: ReIconId.back,
                          semanticLabel: 'Later day',
                          onPressed: _day == today
                              ? null
                              : () => _shiftDay(1, today),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _Keypad(onKey: _key),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ReButton(
                label: _busy ? 'Saving…' : 'Save · $dayLabel',
                expand: true,
                onPressed: _amount == 0 || _busy ? null : () => _save(data),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? ReColors.ink : ReColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? ReColors.ink : ReColors.borderStrong,
          ),
        ),
        child: Text(
          label,
          style: ReText.ui(
            13,
            weight: 500,
            color: selected ? Colors.white : ReColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});
  final void Function(String) onKey;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['000', '0', '<'],
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (final row in rows)
            Row(
              children: [
                for (final k in row)
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: k == '<' ? 'Delete last digit' : k,
                      excludeSemantics: true,
                      onTap: () => onKey(k),
                      child: InkWell(
                        onTap: () => onKey(k),
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 52,
                          child: Center(
                            child: k == '<'
                                ? const ReIcon(
                                    ReIconId.back,
                                    size: 22,
                                    color: ReColors.ink,
                                  )
                                : Text(k, style: ReText.mono(22, weight: 500)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
