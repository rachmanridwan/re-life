import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/cache/projection_providers.dart';
import '../../core/errors.dart';
import '../../core/skills_ui.dart';
import '../../design_system/design_system.dart';
import '../../l10n/tutorial_strings.dart';
import 'prologue_widgets.dart';

/// Prologue step 1. A name, an avatar colour and up to three things to grow. The 3D face scan is
/// v2 and no age or sex is asked for (norms use optional fields set elsewhere).
class CreateCharacterScreen extends ConsumerStatefulWidget {
  const CreateCharacterScreen({super.key});

  @override
  ConsumerState<CreateCharacterScreen> createState() =>
      _CreateCharacterScreenState();
}

class _CreateCharacterScreenState extends ConsumerState<CreateCharacterScreen> {
  static const _colors = [
    Color(0xFF4338CA),
    Color(0xFF0F766E),
    Color(0xFFB45309),
    Color(0xFFBE185D),
    Color(0xFF3F3F46),
    Color(0xFF1D4ED8),
  ];
  static const _goals = [
    ('STR', 'Get stronger'),
    ('AGI', 'Build endurance'),
    ('VIT', 'Sleep & recover'),
    ('INT', 'Learn more'),
    ('DEX', 'Make things'),
    ('WIL', 'Be consistent'),
  ];

  final _name = TextEditingController();
  int _avatar = 0;
  final _selected = <String>[];
  bool _busy = false;
  String? _error;
  bool _prefilled = false;
  bool _touched = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _prefill() {
    // Watching makes the screen rebuild when the cache arrives; once the person has typed or picked
    // anything we never overwrite it.
    final ob = ref.watch(projectionProvider).value?.onboarding;
    if (_prefilled || _touched || ob == null) return;
    _prefilled = true;
    _name.text = ob.displayName ?? '';
    _avatar = ((ob.avatar['color'] as num?)?.toInt() ?? 0).clamp(
      0,
      _colors.length - 1,
    );
    _selected.addAll(ob.focusGoals.take(3));
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(onboardingServiceProvider)
          .saveCharacter(
            name: _name.text,
            avatarColor: _avatar,
            focusGoals: _selected,
          );
      await ref.read(projectionProvider.notifier).refresh();
      if (mounted) context.go('/equip');
    } catch (e) {
      if (mounted)
        setState(
          () => _error = describeError(
            e,
            fallback: 'Could not save your character. Try again.',
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _prefill();
    final initials = _name.text.trim().isEmpty
        ? '?'
        : _name.text
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((w) => w[0].toUpperCase())
              .join();
    return Scaffold(
      backgroundColor: ReColors.darkBase,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            const PrologueProgress(step: 1),
            const SizedBox(height: 22),
            Text(
              TutorialStrings.createTitle,
              style: ReText.heading(
                30,
                color: ReColors.darkText,
              ).copyWith(height: 1.1),
            ),
            const SizedBox(height: 22),
            ExcludeSemantics(
              child: Text(
                TutorialStrings.createNameLabel,
                style: ReText.ui(13, weight: 600, color: ReColors.darkBody),
              ),
            ),
            const SizedBox(height: 8),
            // Spoken as the field's label; the visible label above is hidden from the screen reader.
            Semantics(
              label: TutorialStrings.createNameLabel,
              child: TextField(
                controller: _name,
                onChanged: (_) => setState(() => _touched = true),
                maxLength: 40,
                cursorColor: ReColors.darkText,
                style: ReText.ui(16, color: ReColors.darkText),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: ReColors.darkRaised,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: ReColors.darkBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: ReColors.darkIcon),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              TutorialStrings.createAvatar,
              style: ReText.ui(13, weight: 600, color: ReColors.darkBody),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < _colors.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: _avatar == i,
                      label: 'Avatar colour ${i + 1}',
                      excludeSemantics: true,
                      onTap: () => setState(() {
                        _touched = true;
                        _avatar = i;
                      }),
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _touched = true;
                          _avatar = i;
                        }),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _colors[i],
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _avatar == i
                                    ? ReColors.darkText
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              initials,
                              style: ReText.heading(14, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    TutorialStrings.createGoals,
                    style: ReText.ui(13, weight: 600, color: ReColors.darkBody),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_selected.length} / 3',
                  style: ReText.ui(13, color: ReColors.darkMuted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (code, title) in _goals)
                  _GoalChip(
                    icon: attrMeta[code]!.icon,
                    title: title,
                    code: code,
                    selected: _selected.contains(code),
                    onTap: () => setState(() {
                      _touched = true;
                      if (_selected.contains(code)) {
                        _selected.remove(code);
                      } else if (_selected.length < 3) {
                        _selected.add(code);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              TutorialStrings.createGoalsHint,
              style: ReText.ui(12, color: ReColors.darkMuted),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: ReText.ui(13, color: const Color(0xFFFBBF24)),
                ),
              ),
            ],
            const SizedBox(height: 24),
            DarkPrimaryButton(
              label: _busy ? 'Saving…' : TutorialStrings.createContinue,
              onPressed: _name.text.trim().isNotEmpty && !_busy ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({
    required this.icon,
    required this.title,
    required this.code,
    required this.selected,
    required this.onTap,
  });
  final ReIconId icon;
  final String title;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final w = (MediaQuery.sizeOf(context).width - 48) / 2;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $code',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: w,
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF23233A) : ReColors.darkRaised,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFF818CF8)
                  : ReColors.darkBorderSoft,
            ),
          ),
          child: Row(
            children: [
              ReIcon(
                icon,
                size: 20,
                color: selected ? ReColors.darkIcon : ReColors.darkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: ReText.ui(
                        14,
                        weight: 600,
                        color: ReColors.darkText,
                      ),
                    ),
                    Text(code, style: ReText.ui(11, color: ReColors.darkMuted)),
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
