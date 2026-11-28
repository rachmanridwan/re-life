import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/cache/proof_service.dart';
import '../../core/errors.dart';
import '../../core/format.dart';
import '../../design_system/design_system.dart';
import '../shared_widgets.dart';
import 'log_models.dart';

/// Activity log: every event grouped by day, with filters and "Upgrade with proof" on self-reported
/// entries. [skills] limits it to those skills (the Breakdown's "See all").
class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key, this.skills});
  final Set<String>? skills;

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  LogFilter _filter = LogFilter.all;
  late Set<String>? _skills = widget.skills;

  @override
  void didUpdateWidget(LogScreen old) {
    super.didUpdateWidget(old);
    if (old.skills != widget.skills) _skills = widget.skills;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectionProvider);
    final sync = ref.watch(syncStatusProvider);
    final data = state.value;
    final days = data == null
        ? const <LogDayData>[]
        : buildLog(data, filter: _filter, skills: _skills);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Expanded(child: Text('Log', style: ReText.heading(20))),
                ],
              ),
            ),
            SyncStrip(
              status: sync,
              syncedAt: data?.syncedAt,
              onRetry: () => ref.read(projectionProvider.notifier).refresh(),
            ),
            SizedBox(
              // 44 pt chips, taller when the text is larger.
              height: math.max(
                60,
                MediaQuery.textScalerOf(context).scale(14) * 1.6 + 32,
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  for (final f in LogFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterChip(
                        label: f.label,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      ),
                    ),
                ],
              ),
            ),
            if (_skills != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Showing ${_skills!.map((s) => data?.skillInfo(s).name ?? s).join(', ')} · last $cacheDays days',
                        style: ReText.caption,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _skills = null),
                      child: Text(
                        'Clear',
                        style: ReText.ui(
                          12,
                          weight: 600,
                          color: ReColors.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(projectionProvider.notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    if (state.isLoading && data == null)
                      const SkeletonCards(count: 2)
                    else if (data == null)
                      StatePanel(
                        icon: ReIconId.cloud,
                        title: 'No data on this device yet',
                        body:
                            sync.error ??
                            'Connect Apple Health to fill your log.',
                        actionLabel: 'Connect Apple Health',
                        onAction: () => context.push('/equip'),
                      )
                    else if (days.isEmpty)
                      StatePanel(
                        icon: ReIconId.log,
                        title: _filter == LogFilter.all && _skills == null
                            ? 'Nothing logged yet'
                            : 'Nothing matches this filter',
                        body: _filter == LogFilter.all && _skills == null
                            ? 'Workouts, steps and sleep from Apple Health show up here.'
                            : 'Try another filter.',
                      )
                    else
                      for (final day in days)
                        _DaySection(day: day, onUpgrade: (r) => _upgrade(r)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _upgrade(LogRowData row) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ReColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProofSheet(row: row),
    );
    if (done == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Proof attached. It counts for half XP until it is reviewed.',
          ),
        ),
      );
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(ReRadius.pill),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? ReColors.ink : ReColors.surface,
          borderRadius: BorderRadius.circular(ReRadius.pill),
          border: Border.all(color: selected ? ReColors.ink : ReColors.border),
        ),
        child: Text(
          label,
          style: ReText.ui(
            13,
            weight: 600,
            color: selected ? ReColors.surface : ReColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.day, required this.onUpgrade});
  final LogDayData day;
  final void Function(LogRowData) onUpgrade;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                day.label,
                style: ReText.ui(12, weight: 600, color: ReColors.muted),
              ),
              Text(
                '${day.rows.length} ${day.rows.length == 1 ? 'event' : 'events'}',
                style: ReText.mono(12, weight: 500, color: ReColors.muted),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: ReColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ReColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < day.rows.length; i++)
                _LogRow(
                  row: day.rows[i],
                  last: i == day.rows.length - 1,
                  onUpgrade: () => onUpgrade(day.rows[i]),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LogRow extends StatelessWidget {
  const _LogRow({
    required this.row,
    required this.onUpgrade,
    this.last = false,
  });
  final LogRowData row;
  final bool last;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final tone = switch (row.tier) {
      'B' => ReBadgeTone.proofInReview,
      'C' => ReBadgeTone.self,
      _ => ReBadgeTone.sensor,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFF0F0EC))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: ReColors.paper,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: ReIcon(row.icon, size: 18)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.title, style: ReText.ui(14, weight: 500)),
                const SizedBox(height: 2),
                Text(row.meta, style: ReText.caption),
                if (row.held) ...[
                  const SizedBox(height: 4),
                  const ReBadge(
                    'Needs a check',
                    tone: ReBadgeTone.proofInReview,
                  ),
                ],
                if (row.canUpgrade) ...[
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    label: 'Upgrade ${row.title} with proof',
                    onTap: onUpgrade,
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onUpgrade,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: ReColors.borderStrong),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const ReIcon(ReIconId.camera, size: 14),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Upgrade with proof',
                                  style: ReText.ui(12, weight: 600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                row.held ? '—' : '+${formatInt(row.xp)}',
                style: ReText.mono(
                  13,
                  color: row.isSelf || row.held
                      ? const Color(0xFF8A8A92)
                      : ReColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              ReBadge(row.tierLabel, tone: tone),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet that asks for a proof link and sends it to the server.
class ProofSheet extends ConsumerStatefulWidget {
  const ProofSheet({super.key, required this.row});
  final LogRowData row;

  @override
  ConsumerState<ProofSheet> createState() => _ProofSheetState();
}

class _ProofSheetState extends ConsumerState<ProofSheet> {
  final _url = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  bool get _plausible =>
      _url.text.trim().startsWith('https://') && _url.text.trim().length > 12;

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(proofServiceProvider)
          .attach(eventId: widget.row.eventIds.single, url: _url.text.trim());
      await ref.read(projectionProvider.notifier).refresh();
      if (mounted) Navigator.of(context).pop(true);
    } on ProofFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted)
        setState(
          () => _error = describeError(
            e,
            fallback: 'Could not attach the proof. Check your connection.',
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Upgrade with proof', style: ReText.heading(20)),
          const SizedBox(height: 6),
          Text(
            '${widget.row.title} · ${widget.row.meta}',
            style: ReText.caption,
          ),
          const SizedBox(height: 12),
          Text(
            'Link to evidence, such as a Strava or GitHub page or a certificate. Proof counts for half XP until it is reviewed. Photos and files are not supported yet.',
            style: ReText.ui(13, color: ReColors.bodyOnLight, height: 1.5),
          ),
          const SizedBox(height: 14),
          ReTextField(
            label: 'Proof link',
            hint: 'https://…',
            icon: ReIconId.git,
            controller: _url,
            keyboardType: TextInputType.url,
            onChanged: (_) => setState(() {}),
            errorText: _error,
          ),
          const SizedBox(height: 16),
          ReButton(
            label: _busy ? 'Attaching…' : 'Attach proof',
            expand: true,
            onPressed: _plausible && !_busy ? _send : null,
          ),
        ],
      ),
    );
  }
}
