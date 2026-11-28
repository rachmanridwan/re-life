import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../design_system/design_system.dart';
import '../../l10n/progress_strings.dart';
import '../shared_widgets.dart';

void _back(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/');

/// The weekly recaps, newest first. A dot marks the ones not opened yet.
class PatchNotesScreen extends ConsumerWidget {
  const PatchNotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(projectionProvider).value;
    final notes = d?.patchNotes ?? const <PatchNoteInfo>[];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(
              title: ProgressStrings.patchTitle,
              onBack: () => _back(context),
            ),
            const SizedBox(height: 12),
            if (notes.isEmpty)
              const StatePanel(
                icon: ReIconId.log,
                title: 'No patch notes yet',
                body: ProgressStrings.patchEmpty,
              ),
            for (final n in notes)
              Semantics(
                button: true,
                label:
                    'Patch notes, ${ProgressStrings.week(n.weekStart, n.weekEnd)}${n.openedAt == null ? ', new' : ''}',
                excludeSemantics: true,
                onTap: () => context.push('/patch-notes/${n.weekStart}'),
                child: InkWell(
                  onTap: () => context.push('/patch-notes/${n.weekStart}'),
                  borderRadius: BorderRadius.circular(ReRadius.card),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    constraints: const BoxConstraints(minHeight: 64),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: ReColors.surface,
                      borderRadius: BorderRadius.circular(ReRadius.card),
                      border: Border.all(color: ReColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ProgressStrings.week(n.weekStart, n.weekEnd),
                                style: ReText.ui(15, weight: 600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _summary(n),
                                style: ReText.ui(12, color: ReColors.muted),
                              ),
                            ],
                          ),
                        ),
                        if (n.openedAt == null)
                          const ReBadge('New', tone: ReBadgeTone.sensor),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _summary(PatchNoteInfo n) {
    if (n.quiet) return ProgressStrings.quietWeek;
    final b = n.list('buffs').length;
    final r = n.list('nerfs').length;
    return [
      if (b > 0) '$b ${b == 1 ? 'buff' : 'buffs'}',
      if (r > 0) '$r ${r == 1 ? 'nerf' : 'nerfs'}',
      if (n.list('level_ups').isNotEmpty)
        '${n.list('level_ups').length} level-up${n.list('level_ups').length == 1 ? '' : 's'}',
    ].join(' · ');
  }
}

/// One week's note. Opening it marks it as read.
class PatchNoteScreen extends ConsumerStatefulWidget {
  const PatchNoteScreen({super.key, required this.weekStart});
  final String weekStart;

  @override
  ConsumerState<PatchNoteScreen> createState() => _PatchNoteScreenState();
}

class _PatchNoteScreenState extends ConsumerState<PatchNoteScreen> {
  bool _marked = false;

  void _markOpened(PatchNoteInfo n) {
    if (_marked || n.openedAt != null) return;
    _marked = true;
    Future(() async {
      try {
        await ref.read(characterServiceProvider).openPatchNote(n.weekStart);
        await ref.read(projectionProvider.notifier).refresh();
      } catch (_) {
        // Reading still works offline; it is marked the next time.
        _marked = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(projectionProvider).value;
    final n = d?.patchNotes
        .where((x) => x.weekStart == widget.weekStart)
        .firstOrNull;
    if (n == null) {
      return Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DetailHeader(
                title: ProgressStrings.patchTitle,
                onBack: () => _back(context),
              ),
            ],
          ),
        ),
      );
    }
    _markOpened(n);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            DetailHeader(
              title: ProgressStrings.week(n.weekStart, n.weekEnd),
              onBack: () => _back(context),
            ),
            const SizedBox(height: 12),
            if (n.quiet)
              ReCard(
                child: Text(ProgressStrings.quietWeek, style: ReText.body),
              ),
            _changes('Buffs', n.list('buffs'), ReColors.successText),
            _changes('Nerfs', n.list('nerfs'), ReColors.warningText),
            if (n.strings('at_risk').isNotEmpty)
              _section('May drop soon', [
                for (final a in n.strings('at_risk'))
                  Text(
                    '$a has had no verified activity for a while. A verified session keeps it from falling.',
                    style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                  ),
              ]),
            if (n.list('level_ups').isNotEmpty)
              _section('Level-ups', [
                for (final l in n.list('level_ups'))
                  Text(
                    '${l['name']}: level ${l['from']} to ${l['to']}',
                    style: ReText.ui(14),
                  ),
              ]),
            if (n.list('classes').isNotEmpty)
              _section('Classes', [
                for (final c in n.list('classes'))
                  Text(
                    '${c['name']}: ${ProgressStrings.classEvent('${c['event']}')}${c['rank'] == null ? '' : ' (${c['rank']})'}',
                    style: ReText.ui(14),
                  ),
              ]),
            if (n.list('achievements').isNotEmpty)
              _section('Achievements', [
                for (final a in n.list('achievements'))
                  Text('${a['name']}', style: ReText.ui(14)),
              ]),
            if (n.strings('new_content').isNotEmpty)
              _section('New content', [
                for (final s in n.strings('new_content'))
                  Text(s, style: ReText.ui(14, height: 1.4)),
              ]),
            if (n.strings('known_issues').isNotEmpty)
              _section('Known issues', [
                for (final s in n.strings('known_issues'))
                  Text(
                    s,
                    style: ReText.ui(13, color: ReColors.muted, height: 1.4),
                  ),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> kids) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ReText.heading(16)),
          const SizedBox(height: 8),
          for (final k in kids)
            Padding(padding: const EdgeInsets.only(bottom: 6), child: k),
        ],
      ),
    ),
  );

  Widget _changes(String title, List<Map<String, dynamic>> list, Color tone) {
    if (list.isEmpty) return const SizedBox.shrink();
    return _section(title, [
      for (final c in list)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${c['name']}',
                    style: ReText.ui(14, weight: 600),
                  ),
                ),
                Text(
                  '${c['from']} to ${c['to']} (${(c['delta'] as num) > 0 ? '+' : ''}${c['delta']})',
                  style: ReText.mono(13, color: tone),
                ),
              ],
            ),
            for (final r in (c['reasons'] as List).cast<String>())
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  r,
                  style: ReText.ui(12, color: ReColors.muted, height: 1.4),
                ),
              ),
            const SizedBox(height: 4),
          ],
        ),
    ]);
  }
}
