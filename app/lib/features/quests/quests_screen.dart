import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../shared_widgets.dart';
import 'add_todo_sheet.dart';
import 'quests_actions.dart';

enum _Tab { quests, habits, todo }

/// Quests, habits and to-dos. Quests and verified habits complete themselves from synced data; the
/// only things a person ticks are plain to-dos and manual habits (a streak, never WIL).
class QuestsScreen extends ConsumerStatefulWidget {
  const QuestsScreen({super.key, DateTime? now}) : _now = now;
  final DateTime? _now;

  @override
  ConsumerState<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends ConsumerState<QuestsScreen> {
  _Tab _tab = _Tab.quests;
  DateTime get _now => widget._now ?? DateTime.now();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectionProvider);
    final sync = ref.watch(syncStatusProvider);
    final data = state.value;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Quests', style: ReText.heading(20)),
                      ),
                      ReButton(
                        label: 'Trials',
                        variant: ReButtonVariant.tonal,
                        onPressed: () => context.push('/trials'),
                      ),
                      const SizedBox(width: 8),
                      ReButton(
                        label: 'Focus',
                        variant: ReButtonVariant.tonal,
                        onPressed: () => context.push('/focus'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Segments(
                    current: _tab,
                    onPick: (t) => setState(() => _tab = t),
                  ),
                ],
              ),
            ),
            SyncStrip(
              status: sync,
              syncedAt: data?.syncedAt,
              onRetry: () => ref.read(projectionProvider.notifier).refresh(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(projectionProvider.notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                            'Open the Status tab while online to load your quests.',
                      )
                    else
                      switch (_tab) {
                        _Tab.quests => _questsTab(data),
                        _Tab.habits => _habitsTab(data),
                        _Tab.todo => _todoTab(data),
                      },
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ quests

  String _today() => _key(_now);
  static String _key(DateTime d) =>
      '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)}';

  Widget _questsTab(ProjectionData d) {
    final today = _today();
    final daily = d.quests
        .where((q) => q.scope == 'daily' && q.periodStart == today)
        .toList();
    final weekly = d.quests
        .where(
          (q) =>
              q.scope == 'weekly' &&
              q.periodStart.compareTo(today) <= 0 &&
              q.periodEnd.compareTo(today) >= 0,
        )
        .toList();
    if (daily.isEmpty && weekly.isEmpty) {
      return const StatePanel(
        icon: ReIconId.quests,
        title: 'No quests yet',
        body:
            'Your daily quests are chosen from your recent activity. They appear after your first sync.',
      );
    }
    final midnight = DateTime(_now.year, _now.month, _now.day + 1);
    final left = midnight.difference(_now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Daily · resets in ${left.inHours}h ${left.inMinutes % 60}m',
          '${daily.where((q) => q.done).length} / ${daily.length} done',
        ),
        for (final q in daily) _QuestCard(quest: q, data: d),
        if (weekly.isNotEmpty) ...[
          const SizedBox(height: 8),
          _sectionHeader(
            'Weekly · ends ${formatDate(DateTime.parse(weekly.first.periodEnd))}',
            '${weekly.where((q) => q.done).length} / ${weekly.length} done',
          ),
          for (final q in weekly) _QuestCard(quest: q, data: d),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              'Quests complete themselves from synced data, no checkboxes. They grant Rested XP, never stats.',
              style: ReText.caption,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String left, String right) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(left, style: ReText.caption)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(right, style: ReText.caption, textAlign: TextAlign.right),
        ),
      ],
    ),
  );

  // ------------------------------------------------------------------ habits

  Widget _habitsTab(ProjectionData d) {
    final habits = d.habits.where((h) => !h.archived).toList();
    final wil = d.latest('WIL');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          'Verified habits feed WIL',
          wil == null ? '' : 'WIL ${displayAttr(wil.shown)}',
        ),
        if (habits.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: StatePanel(
              icon: ReIconId.check,
              title: 'No habits yet',
              body:
                  'A verified habit checks itself from your data and counts toward Willpower.',
            ),
          ),
        for (final h in habits) _HabitCard(habit: h, data: d, now: _now),
        InkWell(
          onTap: () => context.push('/habit/new'),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ReColors.borderDashed),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ReIcon(ReIconId.plus, size: 16),
                const SizedBox(width: 6),
                Text('New habit', style: ReText.ui(14, weight: 600)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ to-dos

  Widget _todoTab(ProjectionData d) {
    final open = d.todos.where((t) => !t.done).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final cutoff = _now.subtract(const Duration(days: 14));
    final done =
        d.todos.where((t) => t.done && t.doneAt!.isAfter(cutoff)).toList()
          ..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));
    final cap = d.rule(['task_xp', 'daily_cap'], 100).toDouble();
    final used = d.character?.taskXpToday ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Task XP today', style: ReText.ui(13, weight: 600)),
                  Text(
                    '${formatInt(used)} / ${formatInt(cap)}',
                    style: ReText.mono(12, weight: 500, color: ReColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ReProgressBar(
                value: cap == 0 ? 0 : used / cap,
                height: 6,
                color: ReColors.ink,
                semanticLabel: 'Task XP today',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (open.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: StatePanel(
              icon: ReIconId.log,
              title: 'Nothing to do',
              body:
                  'Add a to-do. Plain ones earn task XP when you tick them; linked ones close themselves.',
            ),
          ),
        for (final t in open) _TodoRow(todo: t, data: d),
        const SizedBox(height: 4),
        InkWell(
          onTap: () => showAddTodo(context),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ReColors.borderDashed),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ReIcon(ReIconId.plus, size: 16),
                const SizedBox(width: 6),
                Text('Add to-do', style: ReText.ui(14, weight: 600)),
              ],
            ),
          ),
        ),
        if (done.isNotEmpty) ...[
          const SizedBox(height: 16),
          _sectionHeader('Done · last 14 days', '${done.length}'),
          for (final t in done) _TodoRow(todo: t, data: d),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              'Plain to-dos earn task XP (capped each day) and never change your stats. Linked tasks close themselves from verified outcomes.',
              style: ReText.caption,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.current, required this.onPick});
  final _Tab current;
  final ValueChanged<_Tab> onPick;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: ReColors.track,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        for (final (tab, label) in [
          (_Tab.quests, 'Quests'),
          (_Tab.habits, 'Habits'),
          (_Tab.todo, 'To-do'),
        ])
          Expanded(
            child: Semantics(
              button: true,
              selected: current == tab,
              label: label,
              onTap: () => onPick(tab),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => onPick(tab),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  decoration: BoxDecoration(
                    color: current == tab
                        ? ReColors.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: ReText.ui(
                      13,
                      weight: 600,
                      color: current == tab ? ReColors.ink : ReColors.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

ReIconId _questIcon(QuestInfo q) => switch (q.type) {
  'steps' => ReIconId.walking,
  'skill_minutes' => skillIcon(q.params['skill'] as String?),
  'sleep_hours' => ReIconId.sleep,
  'workouts' => ReIconId.running,
  'habit' => ReIconId.check,
  'active_days' => ReIconId.calendar,
  _ => ReIconId.timer,
};

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.quest, required this.data});
  final QuestInfo quest;
  final ProjectionData data;

  String _num(double v) =>
      v == v.roundToDouble() ? formatInt(v) : v.toStringAsFixed(1);

  String get _progress => switch (quest.type) {
    'habit' => quest.done ? 'Checked' : 'Checks itself from your data',
    'sleep_hours' => '${_num(quest.progress)} / ${_num(quest.target)} h',
    'skill_minutes' ||
    'active_minutes' => '${_num(quest.progress)} / ${_num(quest.target)} min',
    'active_days' => '${_num(quest.progress)} / ${_num(quest.target)} days',
    _ => '${_num(quest.progress)} / ${_num(quest.target)}',
  };

  String get _source {
    final attr = quest.params['attr'] as String?;
    return switch (quest.type) {
      'steps' => 'Steps · AGI VIT',
      'skill_minutes' => 'Verified activity${attr == null ? '' : ' · $attr'}',
      'sleep_hours' => 'Sleep data · VIT',
      'habit' => 'Habit · WIL',
      'workouts' => 'Verified workout',
      _ => 'Verified activity',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ReColors.surface,
        borderRadius: BorderRadius.circular(ReRadius.row),
        border: Border.all(color: ReColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ReColors.paper,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: ReIcon(_questIcon(quest), size: 18)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(quest.title, style: ReText.ui(15, weight: 600)),
              ),
              ReBadge(
                quest.done ? 'Done' : 'Open',
                tone: quest.done ? ReBadgeTone.done : ReBadgeTone.sensor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ReProgressBar(
            value: quest.fraction,
            height: 6,
            color: quest.done ? ReColors.success : ReColors.accent,
            semanticLabel: quest.title,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(_progress, style: ReText.caption)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _source,
                  style: ReText.caption,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  const _HabitCard({
    required this.habit,
    required this.data,
    required this.now,
  });
  final HabitInfo habit;
  final ProjectionData data;
  final DateTime now;

  static String _key(DateTime d) =>
      '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i),
    ];
    final checks = {
      for (final c in data.habitChecks.where((c) => c.habitId == habit.id))
        c.date: c,
    };
    final passed7 = days.where((d) => checks[_key(d)]?.passed == true).length;
    final streak = _streak(checks);
    final meta = habit.verified
        ? '${habit.sourceLabel} · $passed7/7 this week'
        : 'Self-logged · streak $streak, no WIL';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ReColors.surface,
        borderRadius: BorderRadius.circular(ReRadius.row),
        border: Border.all(color: ReColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    habit.verified ? ReIconId.shield : ReIconId.check,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(habit.name, style: ReText.ui(15, weight: 600)),
              ),
              ReBadge(
                habit.verified ? 'Verified' : 'Manual',
                tone: habit.verified ? ReBadgeTone.sensor : ReBadgeTone.self,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final d in days) ...[
                Expanded(
                  child: Semantics(
                    container: true,
                    button: !habit.verified,
                    label:
                        '${habit.name}, ${formatDate(d)}: ${checks[_key(d)]?.passed == true ? 'done' : 'not done'}',
                    onTap: habit.verified
                        ? null
                        : () => _toggle(
                            context,
                            ref,
                            d,
                            checks[_key(d)]?.passed == true,
                          ),
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: habit.verified
                          ? null
                          : () => _toggle(
                              context,
                              ref,
                              d,
                              checks[_key(d)]?.passed == true,
                            ),
                      child: Container(
                        height: habit.verified ? 22 : 44,
                        alignment: Alignment.center,
                        child: Container(
                          height: 22,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: checks[_key(d)]?.passed == true
                                ? (habit.verified
                                      ? ReColors.ink
                                      : ReColors.borderStrong)
                                : ReColors.track,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text(meta, style: ReText.caption)),
              TextButton(
                onPressed: () => runQuestsAction(
                  context,
                  ref,
                  (s) => s.archiveHabit(habit.id),
                ),
                child: Text(
                  'Archive',
                  style: ReText.ui(12, weight: 600, color: ReColors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _streak(Map<String, HabitCheckInfo> checks) {
    var n = 0;
    var d = DateTime(now.year, now.month, now.day);
    if (checks[_key(d)]?.passed != true)
      d = d.subtract(const Duration(days: 1)); // today may not be done yet
    while (checks[_key(d)]?.passed == true) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    DateTime d,
    bool passed,
  ) => runQuestsAction(
    context,
    ref,
    (s) => s.setManualCheck(habitId: habit.id, date: _key(d), passed: !passed),
  );
}

class _TodoRow extends ConsumerWidget {
  const _TodoRow({required this.todo, required this.data});
  final TodoInfo todo;
  final ProjectionData data;

  static const _cats = {
    'body': 'Body',
    'study': 'Study',
    'build': 'Build',
    'money': 'Money',
    'life': 'Life admin',
    'people': 'People',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xp = data.rule(['task_xp', 'size', todo.size], 0).toInt();
    final meta = todo.isPlain
        ? '${_cats[todo.category] ?? todo.category} · +$xp task XP${todo.dueOn == null ? '' : ' · due ${formatDate(DateTime.parse(todo.dueOn!))}'}'
        : 'Linked · closes on ${_outcome(todo.linkRule)} · ${_cats[todo.category] ?? todo.category} · +$xp XP';
    final row = Container(
      margin: const EdgeInsets.only(bottom: 8),
      constraints: const BoxConstraints(minHeight: ReSpace.touch),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: ReColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ReColors.border),
      ),
      child: Row(
        children: [
          if (todo.isPlain)
            ReCheckbox(
              label: 'Done: ${todo.title}',
              value: todo.done,
              onChanged: (v) => runQuestsAction(
                context,
                ref,
                (s) => s.setTodoDone(todo.id, v),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: ReIcon(
                todo.done ? ReIconId.check : ReIconId.git,
                size: 20,
                color: todo.done ? ReColors.success : ReColors.muted,
              ),
            ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: ReText.ui(
                    14,
                    weight: 500,
                    color: todo.done ? ReColors.muted : ReColors.ink,
                  ),
                ),
                Text(meta, style: ReText.caption),
              ],
            ),
          ),
        ],
      ),
    );
    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: ReColors.proofTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const ReIcon(ReIconId.trash, color: ReColors.proofText),
      ),
      confirmDismiss: (_) => runQuestsAction(
        context,
        ref,
        (s) => s.deleteTodo(todo.id),
      ).then((_) => false),
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: 'Delete'): () =>
              runQuestsAction(context, ref, (s) => s.deleteTodo(todo.id)),
        },
        child: row,
      ),
    );
  }

  String _outcome(Map<String, dynamic>? rule) => switch (rule?['kind']) {
    'pr_merged' => 'a merged PR',
    'review' => 'a code review',
    'workout' => 'a workout',
    'mindful' => 'a mindful session',
    _ => 'a verified outcome',
  };
}
