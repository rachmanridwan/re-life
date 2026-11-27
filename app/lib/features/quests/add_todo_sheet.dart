import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import 'quests_actions.dart';

Future<void> showAddTodo(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: ReColors.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (_) => const AddTodoSheet(),
);

/// Creates a to-do. Plain tasks earn task XP when ticked; linked tasks close themselves when a
/// verified outcome (a merged PR, a workout) happens after the task was created.
class AddTodoSheet extends ConsumerStatefulWidget {
  const AddTodoSheet({super.key});

  @override
  ConsumerState<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends ConsumerState<AddTodoSheet> {
  static const _cats = [
    ('body', 'Body'),
    ('study', 'Study'),
    ('build', 'Build'),
    ('money', 'Money'),
    ('life', 'Life admin'),
    ('people', 'People'),
  ];
  static const _outcomes = [
    ('pr_merged', 'A PR is merged'),
    ('review', 'A code review'),
    ('workout', 'A workout'),
    ('mindful', 'A mindful session'),
  ];

  final _title = TextEditingController();
  String _category = 'life';
  String _size = 'M';
  bool _linked = false;
  String _outcome = 'pr_merged';
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final data = ref.read(projectionProvider).value;
    final pool =
        ((data?.rules['todo_categories'] as Map?)?[_category] as List?)
            ?.cast<String>() ??
        const [];
    final ok = await runQuestsAction(
      context,
      ref,
      (s) => s.createTodo(
        title: _title.text,
        category: _category,
        size: _size,
        kind: _linked ? 'linked' : 'plain',
        skillId: _linked && pool.isNotEmpty ? pool.first : null,
        linkRule: _linked ? {'kind': _outcome} : null,
      ),
    );
    if (mounted) {
      setState(() => _busy = false);
      if (ok) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(projectionProvider).value;
    int xp(String size) =>
        data?.rule(['task_xp', 'size', size], 0).toInt() ?? 0;
    return SingleChildScrollView(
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
          Text('Add to-do', style: ReText.heading(20)),
          const SizedBox(height: 14),
          ReTextField(
            label: 'What needs doing?',
            hint: 'Call landlord',
            controller: _title,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          Text('Category', style: ReText.ui(13, weight: 600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (id, label) in _cats)
                _Choice(
                  label: label,
                  selected: _category == id,
                  onTap: () => setState(() => _category = id),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Size', style: ReText.ui(13, weight: 600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final s in const ['S', 'M', 'L'])
                _Choice(
                  label: '$s · ${xp(s)} XP',
                  selected: _size == s,
                  onTap: () => setState(() => _size = s),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('How does it finish?', style: ReText.ui(13, weight: 600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _Choice(
                label: 'I tick it',
                selected: !_linked,
                onTap: () => setState(() => _linked = false),
              ),
              _Choice(
                label: 'It closes itself',
                selected: _linked,
                onTap: () => setState(() => _linked = true),
              ),
            ],
          ),
          if (_linked) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (id, label) in _outcomes)
                  _Choice(
                    label: label,
                    selected: _outcome == id,
                    onTap: () => setState(() => _outcome = id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(
            _linked
                ? 'Closes when a verified outcome happens after you create it. Self-logged entries never close it.'
                : 'Ticking it earns task XP (capped each day). It never changes your skills or attributes.',
            style: ReText.caption,
          ),
          const SizedBox(height: 16),
          ReButton(
            label: _busy ? 'Saving…' : 'Add to-do',
            expand: true,
            onPressed: _title.text.trim().isNotEmpty && !_busy ? _save : null,
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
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

// Keep the skill icon map referenced so category pools can show icons later without a new import.
// ignore: unused_element
ReIconId _poolIcon(String skill) => skillIcon(skill);
