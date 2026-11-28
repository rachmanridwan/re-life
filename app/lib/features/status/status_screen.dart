import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../achievements/achievements_screen.dart' show titleName;
import '../classes/class_logic.dart';
import '../inn/inn_logic.dart';

import '../../core/cache/projection_models.dart';
import '../../core/cache/projection_providers.dart';
import '../../core/format.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../level_up/level_up_dialog.dart';
import '../../l10n/tutorial_strings.dart';
import '../shared_widgets.dart';
import '../training/coach_overlay.dart';
import '../training/training_common.dart';
import 'radar_chart.dart';

/// The status window (M3). Paints from the on-device cache, then refreshes in the background.
class StatusScreen extends ConsumerStatefulWidget {
  const StatusScreen({super.key, this.tour = false});

  /// Training chapter 1: coach marks on this real screen.
  final bool tour;

  @override
  ConsumerState<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends ConsumerState<StatusScreen>
    with WidgetsBindingObserver {
  static const _staleAfter = Duration(seconds: 60);
  final _cardKey = GlobalKey();
  final _attrKey = GlobalKey();
  final _skillsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshIfStale());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshIfStale();
  }

  Future<void> _refreshIfStale() async {
    if (!mounted || ref.read(currentUserIdProvider) == null) return;
    // Wait for the cache read so "stale" is judged on what is on disk.
    final cached = await ref.read(projectionProvider.future);
    if (!mounted) return;
    if (cached == null ||
        DateTime.now().difference(cached.syncedAt) > _staleAfter) {
      await ref.read(projectionProvider.notifier).refresh();
    }
  }

  Future<void> _showPendingLevelUp() async {
    final up = await ref.read(pendingLevelUpProvider.future);
    if (up == null || !mounted) return;
    final data = ref.read(projectionProvider).value;
    await showLevelUp(context, up, data);
    await ref.read(projectionRepositoryProvider).acknowledgeLevelUp();
    ref.invalidate(pendingLevelUpProvider);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectionProvider);
    final sync = ref.watch(syncStatusProvider);
    ref.listen(pendingLevelUpProvider, (_, next) {
      if (next.value != null) _showPendingLevelUp();
    });

    final scaffold = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Expanded(child: Text('Status', style: ReText.heading(20))),
                  ReIconButton(
                    icon: ReIconId.settings,
                    semanticLabel: 'Settings',
                    onPressed: () => context.push('/settings'),
                  ),
                ],
              ),
            ),
            SyncStrip(
              status: sync,
              syncedAt: state.value?.syncedAt,
              onRetry: () => ref.read(projectionProvider.notifier).refresh(),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(projectionProvider.notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [_body(state, sync)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!widget.tour || state.value == null || state.value!.isEmpty)
      return scaffold;
    return Stack(
      children: [
        scaffold,
        Positioned.fill(
          child: CoachOverlay(
            steps: TutorialStrings.tourSteps,
            targets: [_cardKey, _attrKey, _skillsKey],
            onFinish: _finishTour,
            onSkip: () => context.go('/training'),
          ),
        ),
      ],
    );
  }

  Widget _body(AsyncValue<ProjectionData?> state, SyncStatus sync) {
    final data = state.value;
    if (state.isLoading && data == null) return const SkeletonCards();
    if (data == null) {
      // Never synced. Either we are fetching for the first time, it failed, or there is no backend.
      if (sync.refreshing) return const SkeletonCards();
      if (sync.error != null) {
        return StatePanel(
          icon: ReIconId.cloud,
          title: 'Could not load your status',
          body: '${sync.error} Your data is safe; try again.',
          actionLabel: 'Try again',
          onAction: () => ref.read(projectionProvider.notifier).refresh(),
        );
      }
      return StatePanel(
        icon: ReIconId.heart,
        title: 'Nothing here yet',
        body: 'Connect Apple Health to turn your history into XP.',
        actionLabel: 'Connect Apple Health',
        onAction: () => context.push('/equip'),
      );
    }
    if (data.isEmpty) {
      return Column(
        children: [
          StatePanel(
            icon: ReIconId.heart,
            title: 'No verified activity yet',
            body:
                'Connect Apple Health, or sync again if you already did. Your first level arrives with your first verified workout.',
            actionLabel: 'Connect Apple Health',
            onAction: () => context.push('/equip'),
          ),
          const SizedBox(height: 12),
          _gear(data),
        ],
      );
    }
    return Column(
      children: [
        _innBanner(data),
        _trainingChip(data),
        KeyedSubtree(key: _cardKey, child: _characterCard(data)),
        const SizedBox(height: 12),
        _shortcuts(data),
        const SizedBox(height: 12),
        KeyedSubtree(key: _attrKey, child: _attributes(data)),
        const SizedBox(height: 12),
        KeyedSubtree(key: _skillsKey, child: _skills(data)),
        const SizedBox(height: 12),
        _gear(data),
      ],
    );
  }

  /// "Resting at the Inn until ..." while a rest stay is on, so a person who forgot is reminded how to leave.
  Widget _innBanner(ProjectionData d) {
    final today = isoDay(DateTime.now());
    final stay = activeStay(d.innStays, today);
    if (stay == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label: 'Resting at the Inn until ${stay.end}. Open the Inn',
        excludeSemantics: true,
        onTap: () => context.push('/inn'),
        child: InkWell(
          onTap: () => context.push('/inn'),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: ReColors.earnedTint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ReColors.earned),
            ),
            child: Row(
              children: [
                const ReIcon(
                  ReIconId.sleep,
                  size: 18,
                  color: ReColors.earnedText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Resting at the Inn until ${stay.end}',
                    style: ReText.ui(
                      13,
                      weight: 600,
                      color: ReColors.earnedText,
                    ),
                  ),
                ),
                Text(
                  'Manage',
                  style: ReText.ui(11, color: ReColors.earnedText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "Training 3/4 · Continue" until Training is finished or dismissed; reachable again from Settings.
  Widget _trainingChip(ProjectionData d) {
    final ob = d.onboarding;
    if (ob == null || !ob.prologueDone || ob.trainingDone)
      return const SizedBox.shrink();
    final playable = d.chapters.where((c) => c.available).toList();
    final n = playable.where((c) => c.resolved).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label: 'Training $n of ${playable.length}. Continue',
        excludeSemantics: true,
        onTap: () => context.push('/training'),
        child: InkWell(
          onTap: () => context.push('/training'),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: ReColors.ink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const ReIcon(ReIconId.quests, size: 18, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Training $n/${playable.length}',
                    style: ReText.ui(13, weight: 600, color: Colors.white),
                  ),
                ),
                Text(
                  'Continue',
                  style: ReText.ui(11, color: ReColors.darkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Classes, achievements and the weekly patch notes (a dot when one has not been opened).
  Widget _shortcuts(ProjectionData d) {
    final unread = d.unreadPatchNotes;
    Widget tile(String label, ReIconId icon, String route, {String? badge}) =>
        Expanded(
          child: Semantics(
            button: true,
            label: badge == null ? label : '$label, $badge',
            excludeSemantics: true,
            onTap: () => context.push(route),
            child: InkWell(
              onTap: () => context.push(route),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: ReColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ReColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ReIcon(icon, size: 18, color: ReColors.ink),
                    const SizedBox(height: 4),
                    Text(
                      badge == null ? label : '$label · $badge',
                      style: ReText.ui(11, weight: 600),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Row(
      children: [
        tile('Classes', ReIconId.target, '/classes'),
        const SizedBox(width: 8),
        tile('Achievements', ReIconId.sparkle, '/achievements'),
        const SizedBox(width: 8),
        tile(
          'Patch notes',
          ReIconId.log,
          '/patch-notes',
          badge: unread > 0 ? '$unread new' : null,
        ),
      ],
    );
  }

  Future<void> _finishTour() async {
    await runTraining(ref, 'clear', chapter: 1);
    if (mounted) context.go('/training/1/reward');
  }

  // ------------------------------------------------------------------ character

  /// "Title · Main class rank", from what the person chose and what the server says is awake.
  String? _titleLine(ProjectionData d) {
    final t = d.onboarding?.displayedTitle;
    final id = mainClassId(d);
    final cls = id == null
        ? null
        : classCatalog(d).where((c) => c.id == id).firstOrNull;
    final state = id == null ? null : stateOf(d, id);
    final parts = [
      if (t != null) titleName(d, t),
      if (cls != null && state != null) '${cls.name} ${rankName(d, state)}',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _characterCard(ProjectionData d) {
    final c = d.character!;
    final name = (d.displayName == null || d.displayName!.trim().isEmpty)
        ? 'Adventurer'
        : d.displayName!.trim();
    final initials = name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase())
        .join();
    final restedOn =
        c.restedPool > 0 && d.rule(['rested_xp', 'multiplier'], 1) > 1;
    final mult = d.rule(['rested_xp', 'multiplier'], 1);
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: ReColors.ink,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: ReText.heading(24, color: ReColors.paper),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: ReText.heading(22),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (_titleLine(d) != null)
                      Text(
                        _titleLine(d)!,
                        style: ReText.ui(
                          13,
                          weight: 600,
                          color: ReColors.accentText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Text(
                      'Total skill level ${d.totalSkillLevel}',
                      style: ReText.ui(13, color: ReColors.muted),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: 'Character level ${c.level}',
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: ReColors.accentTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'LV',
                        style: ReText.ui(
                          11,
                          weight: 600,
                          color: ReColors.accentText,
                        ),
                      ),
                      Text(
                        '${c.level}',
                        style: ReText.mono(22, color: ReColors.accentText),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  c.nextXp == null
                      ? 'Level ${c.level} · max'
                      : 'Level ${c.level} → ${c.level + 1}',
                  style: ReText.caption,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  c.nextXp == null
                      ? '${formatInt(c.totalXp)} XP'
                      : '${formatInt(c.totalXp)} / ${formatInt(c.nextXp!)} XP',
                  style: ReText.mono(12, weight: 500, color: ReColors.muted),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ReProgressBar(
            value: c.progress,
            semanticLabel: 'Experience to next level',
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Task XP today', style: ReText.caption),
              Text(
                '${formatInt(c.taskXpToday)} / ${formatInt(d.rule(['task_xp', 'daily_cap'], 100))}',
                style: ReText.mono(12, weight: 500, color: ReColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ReProgressBar(
            value:
                c.taskXpToday /
                d.rule(['task_xp', 'daily_cap'], 100).toDouble(),
            height: 4,
            color: ReColors.ink,
            semanticLabel: 'Task XP today',
          ),
          if (restedOn) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const ReIcon(ReIconId.sparkle, size: 14, color: ReColors.muted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Rested bonus: ${mult.toStringAsFixed(1)}× on next ${formatInt(c.restedPool / (mult - 1))} verified XP',
                    style: ReText.caption,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ attributes

  Widget _attributes(ProjectionData d) {
    final values = [for (final a in attrOrder) d.latest(a)?.shown ?? 0];
    final hi = [...attrOrder]
      ..sort(
        (a, b) => (d.latest(b)?.shown ?? 0).compareTo(d.latest(a)?.shown ?? 0),
      );
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text('Attributes', style: ReText.heading(17))),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Current form · max 99',
                  style: ReText.caption,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: RadarChart(
              values: values,
              semanticLabel:
                  'Attribute radar: ${hi.first} highest, ${hi.last} lowest',
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 16) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in attrOrder)
                    _attrTile(d, attrMeta[code]!, w),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _attrTile(ProjectionData d, AttrMeta m, double width) {
    final s = d.latest(m.code);
    String? note;
    var warn = false;
    if (s != null && s.atRisk) {
      note = 'At risk';
      warn = true;
    } else if (s != null && s.unrated && m.kind == AttributeKind.measured) {
      note = 'Unrated';
    }
    return AttributeTile(
      icon: m.icon,
      code: m.code,
      value: s == null ? null : displayAttr(s.shown),
      kind: m.kind,
      width: width,
      note: note,
      noteIsWarning: warn,
      onTap: () => context.push('/attribute/${m.code}'),
    );
  }

  // ------------------------------------------------------------------ skills

  Widget _skills(ProjectionData d) {
    final list =
        d.skills.values.where((s) => s.totalXp > 0 || s.ghostXp > 0).toList()
          ..sort((a, b) => b.totalXp.compareTo(a.totalXp));
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('Skills', style: ReText.heading(17)),
              Text('Total level ${d.totalSkillLevel}', style: ReText.caption),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 16) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in list)
                    SkillTile(
                      icon: skillIcon(s.skillId),
                      name: d.skillInfo(s.skillId).name,
                      level: s.level,
                      verified: s.progress,
                      ghost: s.ghostProgress,
                      width: w,
                      onTap: () => context.push('/skill/${s.skillId}'),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            "Black = verified XP · grey = self-logged (doesn't count)",
            style: ReText.caption,
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ gear

  static const _sourceNames = {
    'healthkit': 'Apple Health',
    'github': 'GitHub',
    'wakatime': 'WakaTime',
    'strava': 'Strava',
  };
  static const _sourceIcons = {
    'healthkit': ReIconId.heart,
    'github': ReIconId.git,
    'wakatime': ReIconId.timer,
    'strava': ReIconId.cycling,
  };

  Widget _gear(ProjectionData d) {
    return ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gear', style: ReText.heading(17)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in d.sources)
                    Container(
                      width: w,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ReColors.paper,
                        borderRadius: BorderRadius.circular(ReRadius.tile),
                      ),
                      child: Row(
                        children: [
                          ReIcon(
                            _sourceIcons[s.kind] ?? ReIconId.star,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _sourceNames[s.kind] ?? s.kind,
                                  style: ReText.ui(13, weight: 600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  s.status != 'connected'
                                      ? 'Paused'
                                      : (s.lastSyncAt == null
                                            ? 'Not synced yet'
                                            : '${s.kind == 'healthkit' ? 'Sensor' : 'Platform'} · ${ago(s.lastSyncAt!.toLocal(), DateTime.now())}'),
                                  style: ReText.ui(11, color: ReColors.muted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  InkWell(
                    onTap: () => context.push('/equip'),
                    borderRadius: BorderRadius.circular(ReRadius.tile),
                    child: Container(
                      width: w,
                      constraints: const BoxConstraints(
                        minHeight: ReSpace.touch,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const ReIcon(
                            ReIconId.plus,
                            size: 16,
                            color: ReColors.muted,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Equip source',
                              style: ReText.ui(
                                13,
                                weight: 600,
                                color: ReColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
