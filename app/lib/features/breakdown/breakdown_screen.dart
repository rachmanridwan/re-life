import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../log/log_models.dart';
import '../shared_widgets.dart';

/// Attribute breakdown (M3): every number here is traceable. The big value is what is shown; the
/// parts add up to today's raw reading; the events listed are the ones inside the 90-day effort
/// window, with their share of it.
class BreakdownScreen extends ConsumerWidget {
  const BreakdownScreen({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = attrMeta[code];
    final data = ref.watch(projectionProvider).value;
    final loading = ref.watch(projectionProvider).isLoading;
    final measured = meta?.kind == AttributeKind.measured;

    Widget body;
    if (meta == null) {
      body = const StatePanel(
        icon: ReIconId.close,
        title: 'Unknown attribute',
        body: 'This attribute does not exist.',
      );
    } else if (data == null) {
      body = loading
          ? const SkeletonCards()
          : const StatePanel(
              icon: ReIconId.cloud,
              title: 'No data on this device',
              body: 'Open the Status tab while online to load your attributes.',
            );
    } else if (data.latest(code) == null) {
      body = const StatePanel(
        icon: ReIconId.chart,
        title: 'No reading yet',
        body: 'This attribute appears after your first verified activity.',
      );
    } else {
      body = _Content(data: data, meta: meta);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(
              title: meta?.name ?? 'Attribute',
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
              leading: meta == null
                  ? null
                  : Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: measured
                            ? ReColors.accentTint
                            : ReColors.earnedTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: ReIcon(
                          meta.icon,
                          size: 18,
                          color: measured
                              ? ReColors.accentText
                              : ReColors.earnedText,
                        ),
                      ),
                    ),
              trailing: meta == null
                  ? null
                  : ReBadge(
                      measured ? 'MEASURED' : 'EARNED',
                      tone: measured ? ReBadgeTone.sensor : ReBadgeTone.done,
                    ),
            ),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.data, required this.meta});
  final ProjectionData data;
  final AttrMeta meta;

  @override
  Widget build(BuildContext context) {
    final s = data.latest(meta.code)!;
    final measured = meta.kind == AttributeKind.measured;
    return Column(
      children: [
        _valueCard(s, measured),
        if (s.atRisk) ...[const SizedBox(height: 12), _atRisk(s)],
        if (measured) ...[const SizedBox(height: 12), _signals(s)],
        const SizedBox(height: 12),
        _events(context, s),
        const SizedBox(height: 12),
        _lastChange(s),
      ],
    );
  }

  // -------------------------------------------------------------- value + parts

  Widget _valueCard(AttrSnapshot s, bool measured) {
    final past = data.earlier(meta.code, 30);
    final delta = past == null
        ? null
        : displayAttr(s.shown) - displayAttr(past.shown);
    final parts = s.parts;
    final adj = s.adjustments;
    final shownDiffers = (s.shown - s.raw).abs() >= 0.5;
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Semantics(
                label: '${meta.name} ${displayAttr(s.shown)} out of 99',
                excludeSemantics: true,
                child: Text(
                  '${displayAttr(s.shown)}',
                  style: ReText.mono(56).copyWith(height: 1),
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '/ 99',
                  style: ReText.mono(16, weight: 500, color: ReColors.muted),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: delta == null
                      ? const SizedBox.shrink()
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _DeltaChip(delta),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (parts.isEmpty)
            Text(
              'The parts of this reading load with your next sync.',
              style: ReText.caption,
            )
          else ...[
            for (final p in parts) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${p.label} · ${(p.weight * 100).round()}%${p.key == 'capability' && s.unrated ? ' · Unrated' : ''}',
                    style: ReText.ui(12),
                  ),
                  Text(
                    '${displayAttr(p.value)}',
                    style: ReText.mono(12, weight: 500),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ReProgressBar(
                value: p.value / 99,
                height: 6,
                color: p.key == 'capability' ? ReColors.accent : ReColors.ink,
                semanticLabel: p.label,
              ),
              const SizedBox(height: 8),
            ],
            for (final a in adj)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(a.label, style: ReText.ui(12)),
                    Text(
                      signed(double.parse(a.delta.toStringAsFixed(1))),
                      style: ReText.mono(12, weight: 500),
                    ),
                  ],
                ),
              ),
            Text(
              _sum(parts, adj, s.raw),
              style: ReText.mono(11, weight: 500, color: ReColors.muted),
            ),
          ],
          if (shownDiffers) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ReColors.paper,
                borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              ),
              child: Text(
                'Today\'s raw reading is ${s.raw.toStringAsFixed(1)}. You see ${displayAttr(s.shown)} because ${_whyShown(s)}',
                style: ReText.ui(12, color: ReColors.bodyOnLight, height: 1.45),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _sum(List<PartLine> parts, List<AdjustLine> adj, double raw) {
    final terms = [
      for (final p in parts) '${_w(p.weight)}×${displayAttr(p.value)}',
      for (final a in adj) signed(double.parse(a.delta.toStringAsFixed(1))),
    ];
    return '${terms.join(' + ').replaceAll('+ -', '− ')} = ${raw.toStringAsFixed(1)}';
  }

  String _w(double w) => w
      .toStringAsFixed(2)
      .replaceAll(RegExp(r'0+$'), '')
      .replaceAll(RegExp(r'\.$'), '');

  String _whyShown(AttrSnapshot s) => switch (s.kind) {
    'held_grace' =>
      'it holds steady during the ${data.rule(['decline', 'grace_days'], 7).toInt()}-day grace period after your last activity.',
    'held_inn' => 'you are resting at the Inn, which pauses decline.',
    'at_floor' =>
      'it will not fall below the soft floor (${(data.rule(['decline', 'floor_ratio_of_peak'], 0.6) * 100).round()}% of your peak) from inactivity alone.',
    'declined' =>
      'it falls at most ${data.rule(['decline', 'max_drop_per_7_days'], 2).toInt()} points per week, so it eases down to the raw reading.',
    _ => 'it follows the raw reading.',
  };

  // -------------------------------------------------------------- at risk

  Widget _atRisk(AttrSnapshot s) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: ReColors.proofTint,
      borderRadius: BorderRadius.circular(ReRadius.row),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReIcon(ReIconId.bell, size: 18, color: ReColors.proofText),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '${meta.code} may drop soon. A verified session in one of the skills below keeps it from falling.',
            style: ReText.ui(
              13,
              weight: 600,
              color: ReColors.proofText,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );

  // -------------------------------------------------------------- capability signals

  Widget _signals(AttrSnapshot s) {
    final list = data.signals
        .where((x) => x.attr == meta.code)
        .toList()
        .reversed
        .toList();
    final cap = s.capabilityInfo;
    // A reading derived from the watch (VO2max) rates the attribute without being a stored row, so the
    // snapshot is the only place that knows about it.
    final derived = cap != null && !list.any((x) => x.id == cap['signal_id']);
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Capability signals', style: ReText.heading(16)),
          const SizedBox(height: 12),
          if (list.isEmpty && !derived)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ReColors.paper,
                borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              ),
              child: Text(
                'Unrated. This half of ${meta.code} needs a measurement: a Trial or a wearable reading. Until then it counts as 0 and your effort carries the number.',
                style: ReText.ui(12, color: ReColors.muted, height: 1.45),
              ),
            ),
          if (derived)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ReColors.paper,
                borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Watch reading', style: ReText.ui(14, weight: 600)),
                  const SizedBox(height: 4),
                  Text(
                    '${(cap['percentile'] as num).round()}th percentile · ${cap['age_days']} days ago from Apple Health${(cap['age_weight'] as num) < 1 ? ' · counts at ${(((cap['age_weight'] as num) * 100)).round()}% (older readings fade)' : ''}',
                    style: ReText.caption,
                  ),
                ],
              ),
            ),
          for (final x in list)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ReColors.paper,
                borderRadius: BorderRadius.circular(ReRadius.buttonSmall),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _signalName(x.kind),
                        style: ReText.ui(14, weight: 600),
                      ),
                      Text(_num(x.value), style: ReText.mono(14)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${x.percentile.round()}th percentile · measured ${formatDate(x.measuredAt.toLocal())}${cap != null && cap['signal_id'] == x.id && (cap['age_weight'] as num) < 1 ? ' · counts at ${(((cap['age_weight'] as num) * 100)).round()}% (older readings fade)' : ''}',
                    style: ReText.caption,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _signalName(String kind) => switch (kind) {
    'vo2max' => 'VO₂ max',
    'pushup_trial' => 'Push-up Trial',
    'plank_trial' => 'Plank Trial',
    'cooper_trial' => 'Cooper run',
    'resting_hr' => 'Resting heart rate',
    'hrv' => 'Heart-rate variability',
    _ => kind.replaceAll('_', ' '),
  };

  String _num(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  // -------------------------------------------------------------- events

  Widget _events(BuildContext context, AttrSnapshot s) {
    final contrib = s.contributing;
    final rows = <({String id, double e90, String skill})>[];
    for (final c in contrib) {
      for (final e in c.events) {
        rows.add((id: e.id, e90: e.e90, skill: c.skill));
      }
    }
    rows.sort((a, b) => b.e90.compareTo(a.e90));
    final total = s.e90 ?? contrib.fold<double>(0, (a, c) => a + c.e90);
    final shown = rows.take(8).toList();
    final skills = contrib.map((c) => c.skill).toList();
    final windowDays = data.rule(['attributes', 'window_days'], 90).toInt();
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Where the XP came from', style: ReText.heading(16)),
          const SizedBox(height: 2),
          Text(
            s.e90 == null
                ? 'Verified activity in the last $windowDays days feeds this attribute.'
                : 'Effort ${displayAttr((s.effort ?? 0) * 100)}% = √(${_num(double.parse(total.toStringAsFixed(1)))} ÷ ${formatInt(s.eRef ?? 0)}). Shares are of the last $windowDays days, recent days count more.',
            style: ReText.caption,
          ),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No verified activity in the last $windowDays days.',
                style: ReText.ui(13, color: ReColors.muted),
              ),
            ),
          for (final r in shown) _eventRow(r.id, r.e90, total, r.skill),
          if (contrib.length > 1 || rows.length > shown.length) ...[
            const SizedBox(height: 4),
            for (final c in contrib)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${data.skillInfo(c.skill).name} · weight ${(data.weightsOf(c.skill)[meta.code] ?? 0).toStringAsFixed(1)}',
                        style: ReText.ui(12, color: ReColors.muted),
                      ),
                    ),
                    Text(
                      total > 0 ? '${(c.e90 / total * 100).round()}%' : '–',
                      style: ReText.mono(
                        12,
                        weight: 500,
                        color: ReColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 8),
            ReButton(
              label: 'See all in the log',
              variant: ReButtonVariant.tonal,
              icon: ReIconId.log,
              onPressed: () => context.go('/log?skills=${skills.join(',')}'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _eventRow(String id, double e90, double total, String skill) {
    final e = data.event(id);
    final tier = e?.tier ?? 'S';
    final label = switch (tier) {
      'B' => 'Proof',
      'A' => 'Platform',
      _ => 'Sensor',
    };
    final when = e == null
        ? ''
        : '${dayLabel(e.start.toLocal(), DateTime.now())} · ${e.kind == 'steps' ? '${formatInt((e.quantity['steps'] as num?) ?? 0)} steps' : formatDuration(e.minutes)}';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0EC))),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: ReColors.paper,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: ReIcon(
                e?.kind == 'steps' ? ReIconId.walking : skillIcon(skill),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e?.kind == 'steps' ? 'Steps' : data.skillInfo(skill).name,
                  style: ReText.ui(14, weight: 500),
                ),
                Text(
                  '$when · weight ${(data.weightsOf(skill)[meta.code] ?? 0).toStringAsFixed(1)}',
                  style: ReText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ReBadge(
            label,
            tone: tier == 'B' ? ReBadgeTone.proofInReview : ReBadgeTone.sensor,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 40,
            child: Text(
              total > 0 ? '${(e90 / total * 100).round()}%' : '–',
              textAlign: TextAlign.right,
              style: ReText.mono(13),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- last change

  Widget _lastChange(AttrSnapshot today) {
    final move = data.lastMove(meta.code);
    final String text;
    if (move == null) {
      text =
          'No change in the last ${data.rule(['attributes', 'window_days'], 90).toInt() ~/ 3} days.';
    } else {
      final i = data.snapshots.indexOf(move);
      final before = data.snapshots
          .sublist(0, i)
          .lastWhere((x) => x.attr == meta.code);
      final up = move.shown > before.shown;
      final why = switch (move.kind) {
        'raised' => 'your recent effort or measurements went up',
        'declined' =>
          'activity and older measurements faded (it eases down, never more than ${data.rule(['decline', 'max_drop_per_7_days'], 2).toInt()} points a week)',
        'at_floor' => 'it reached its soft floor',
        'initial' => 'this was your first reading',
        _ => 'the underlying numbers moved',
      };
      text =
          '${formatDate(DateTime.parse(move.date))}: ${displayAttr(before.shown)} → ${displayAttr(move.shown)} (${up ? 'up' : 'down'}) because $why.';
    }
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Last change', style: ReText.heading(16)),
          const SizedBox(height: 6),
          Text(
            text,
            style: ReText.ui(13, color: ReColors.bodyOnLight, height: 1.5),
          ),
          if (today.inn) ...[
            const SizedBox(height: 6),
            Text(
              'You are at the Inn: decline is paused.',
              style: ReText.caption,
            ),
          ],
        ],
      ),
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip(this.delta);
  final int delta;

  @override
  Widget build(BuildContext context) {
    final up = delta > 0;
    final flat = delta == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: flat
            ? ReColors.paper
            : (up ? ReColors.successTint : ReColors.proofTint),
        borderRadius: BorderRadius.circular(ReRadius.pill),
      ),
      child: Text(
        flat ? 'No change this month' : '${signed(delta)} this month',
        style: ReText.ui(
          12,
          weight: 600,
          color: flat
              ? ReColors.muted
              : (up ? ReColors.successText : ReColors.proofText),
        ),
      ),
    );
  }
}
