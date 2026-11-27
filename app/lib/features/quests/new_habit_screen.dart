import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/design_system.dart';
import 'quests_actions.dart';

/// New habit. Only checks that iOS can verify are offered; coding time appears once a coding source
/// (GitHub or WakaTime) is connected, and screen-time habits are Android-only.
class NewHabitScreen extends ConsumerStatefulWidget {
  const NewHabitScreen({super.key});

  @override
  ConsumerState<NewHabitScreen> createState() => _NewHabitScreenState();
}

class _Option {
  const _Option(
    this.id,
    this.icon,
    this.name,
    this.meta,
    this.defaultName,
    this.values,
    this.format,
    this.build,
  );
  final String id;
  final ReIconId icon;
  final String name;
  final String meta;
  final String defaultName;
  final List<num> values;
  final String Function(num) format;
  final Map<String, dynamic> Function(num)? build;
}

final _options = <_Option>[
  _Option(
    'sleep',
    ReIconId.sleep,
    'Sleep data',
    'Apple Watch or iPhone',
    'Sleep before',
    const [22, 22.5, 23, 23.5, 24],
    (v) => _clock(v),
    (v) => {'type': 'sleep_before', 'time': _clock(v)},
  ),
  _Option(
    'steps',
    ReIconId.walking,
    'Steps',
    'iPhone motion',
    'Walk daily',
    const [5000, 8000, 10000, 12000],
    (v) => '${v.toInt()} steps',
    (v) => {'type': 'steps_min', 'steps': v},
  ),
  _Option(
    'workouts',
    ReIconId.running,
    'Workouts per week',
    'Apple Health workouts',
    'Work out weekly',
    const [2, 3, 4, 5],
    (v) => '${v.toInt()} a week',
    (v) => {'type': 'workouts_per_week', 'count': v},
  ),
  _Option(
    'mindful',
    ReIconId.sparkle,
    'Mindfulness',
    'Mindful minutes in Apple Health',
    'Mindful minutes',
    const [5, 10, 15, 20],
    (v) => '${v.toInt()} min',
    (v) => {'type': 'mindful_min', 'minutes': v},
  ),
  const _Option(
    'manual',
    ReIconId.check,
    "I'll check it myself",
    'Streak only, no WIL',
    'My habit',
    [],
    _none,
    null,
  ),
];

String _none(num _) => '';
String _clock(num v) {
  final h = v.floor() % 24;
  final m = ((v - v.floor()) * 60).round();
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
}

class _NewHabitScreenState extends ConsumerState<NewHabitScreen> {
  final _name = TextEditingController(text: 'Sleep before 23:00');
  String _option = 'sleep';
  num _value = 23;
  final _days = <int>{1, 2, 3, 4, 5, 6, 7};
  bool _busy = false;
  bool _nameEdited = false;

  _Option get _current => _options.firstWhere((o) => o.id == _option);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _suggestedName() {
    final o = _current;
    if (o.id == 'manual') return '';
    return switch (o.id) {
      'sleep' => 'Sleep before ${o.format(_value)}',
      'steps' => 'Walk ${_value.toInt()} steps',
      'workouts' => 'Work out ${_value.toInt()} times a week',
      _ => '${o.defaultName} ${o.format(_value)}',
    };
  }

  void _pick(_Option o) => setState(() {
    _option = o.id;
    if (o.values.isNotEmpty)
      _value =
          o.values[o.values.length ~/ 2 < o.values.length
              ? (o.id == 'sleep' ? 2 : o.values.length ~/ 2)
              : 0];
    if (!_nameEdited) _name.text = _suggestedName();
  });

  void _leave() => context.canPop() ? context.pop() : context.go('/quests');

  Future<void> _save() async {
    setState(() => _busy = true);
    final o = _current;
    final ok = await runQuestsAction(
      context,
      ref,
      (s) => s.createHabit(
        name: _name.text,
        rule: o.build?.call(_value),
        weekdays: (_days.toList()..sort()),
      ),
    );
    if (mounted) {
      setState(() => _busy = false);
      if (ok) _leave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _current;
    final manual = o.id == 'manual';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                ReIconButton(
                  icon: ReIconId.close,
                  semanticLabel: 'Close',
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 8),
                Text('New habit', style: ReText.heading(18)),
              ],
            ),
            const SizedBox(height: 18),
            ReTextField(
              label: 'Habit',
              controller: _name,
              onChanged: (_) => setState(() => _nameEdited = true),
            ),
            const SizedBox(height: 18),
            Text('How should we check it?', style: ReText.ui(13, weight: 600)),
            const SizedBox(height: 8),
            for (final opt in _options)
              _OptionTile(
                option: opt,
                selected: opt.id == _option,
                onTap: () => _pick(opt),
              ),
            if (!manual) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final v in o.values)
                    _Pill(
                      label: o.format(v),
                      selected: _value == v,
                      onTap: () => setState(() {
                        _value = v;
                        if (!_nameEdited) _name.text = _suggestedName();
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text('Days', style: ReText.ui(13, weight: 600)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= 7; i++) ...[
                  if (i > 1) const SizedBox(width: 6),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: _days.contains(i),
                      label: const [
                        'Monday',
                        'Tuesday',
                        'Wednesday',
                        'Thursday',
                        'Friday',
                        'Saturday',
                        'Sunday',
                      ][i - 1],
                      excludeSemantics: true,
                      onTap: () => setState(
                        () => _days.contains(i)
                            ? (_days.length > 1 ? _days.remove(i) : null)
                            : _days.add(i),
                      ),
                      child: GestureDetector(
                        onTap: () => setState(
                          () => _days.contains(i)
                              ? (_days.length > 1 ? _days.remove(i) : null)
                              : _days.add(i),
                        ),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: ReSpace.touch,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _days.contains(i)
                                ? ReColors.ink
                                : ReColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _days.contains(i)
                                  ? ReColors.ink
                                  : ReColors.border,
                            ),
                          ),
                          child: Text(
                            const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i - 1],
                            style: ReText.ui(
                              13,
                              weight: 600,
                              color: _days.contains(i)
                                  ? ReColors.surface
                                  : ReColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (o.id == 'workouts') ...[
              const SizedBox(height: 8),
              Text(
                'A weekly habit is checked once, on Sunday.',
                style: ReText.caption,
              ),
            ],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: manual ? ReColors.track : ReColors.accentTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  ReIcon(
                    manual ? ReIconId.eye : ReIconId.shield,
                    size: 18,
                    color: manual ? ReColors.muted : ReColors.accentText,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      manual
                          ? 'Manual habits show a streak but never affect WIL.'
                          : 'Verified: checks itself from your data and counts toward WIL.',
                      style: ReText.ui(
                        13,
                        color: manual ? ReColors.muted : ReColors.accentText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ReButton(
              label: _busy ? 'Saving…' : 'Save habit',
              expand: true,
              onPressed: _name.text.trim().isNotEmpty && !_busy ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });
  final _Option option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      button: true,
      selected: selected,
      label: '${option.name}. ${option.meta}',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: ReColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? ReColors.accent : ReColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              ReIcon(option.icon, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.name, style: ReText.ui(14, weight: 600)),
                    Text(option.meta, style: ReText.caption),
                  ],
                ),
              ),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? ReColors.accent : ReColors.borderDashed,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: ReColors.accent,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({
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
        constraints: const BoxConstraints(
          minHeight: ReSpace.touch,
          minWidth: ReSpace.touch,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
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
