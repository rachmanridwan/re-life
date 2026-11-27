import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// Component gallery (dev flavor). Mirrors the sections of the canvas page
/// `design/screens/Components.dc.html` one to one.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  bool _checked = true;
  ReTab _tab = ReTab.quests;

  static const _tokens = <(String, Color)>[
    ('Ink', ReColors.ink),
    ('Paper', ReColors.paper),
    ('Surface', ReColors.surface),
    ('Muted text', ReColors.muted),
    ('Accent', ReColors.accent),
    ('Accent tint', ReColors.accentTint),
    ('Earned', ReColors.earned),
    ('Earned tint', ReColors.earnedTint),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            Text('Component library', style: ReText.heading(30)),
            const SizedBox(height: 6),
            Text(
              'Inter for UI, Space Grotesk for headings, JetBrains Mono for every number. '
              'One indigo accent; teal marks earned stats.',
              style: ReText.ui(15, color: ReColors.muted, height: 1.5),
            ),
            const SizedBox(height: 24),
            _section('Color tokens', _colors()),
            _section('Type', _type()),
            _section('Icons · 24 px grid, 1.8 stroke', _icons()),
            _section('Buttons', _buttons()),
            _section('Inputs', _inputs()),
            _section('Badges and chips', _badges()),
            _section('Progress', _progress()),
            _section('Cards and rows', _cards()),
            _section('Tab bar (shared component)', _tabBar()),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, Widget body) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: ReCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ReText.sectionTitle),
          const SizedBox(height: 16),
          body,
        ],
      ),
    ),
  );

  Widget _colors() => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final (name, color) in _tokens)
        SizedBox(
          width: 70,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 56,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ReColors.border),
                ),
              ),
              const SizedBox(height: 6),
              Text(name, style: ReText.ui(12, weight: 600)),
              Text(
                '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                style: ReText.mono(11, weight: 500, color: ReColors.muted),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _type() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Heading · Space Grotesk 30', style: ReText.h1),
      const SizedBox(height: 14),
      Text('Section title · 18', style: ReText.sectionTitle),
      const SizedBox(height: 14),
      Text('Body · Inter 15 regular, 1.5 line height', style: ReText.body),
      const SizedBox(height: 14),
      Text('Caption · Inter 12 · #5E5E66', style: ReText.caption),
      const SizedBox(height: 14),
      Text('LV 27 · 18,420 XP', style: ReText.display),
    ],
  );

  Widget _icons() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final i in ReIconId.values)
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              decoration: BoxDecoration(
                color: i.isAttribute ? ReColors.accentTintSoft : ReColors.paper,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ReIcon(
                    i,
                    size: 22,
                    color: i.isAttribute ? ReColors.accentText : ReColors.ink,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    i.id,
                    style: ReText.ui(10, color: ReColors.muted),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Highlighted: the six attribute icons. Everything else is a skill or UI icon.',
        style: ReText.caption,
      ),
    ],
  );

  Widget _buttons() => Wrap(
    spacing: 10,
    runSpacing: 10,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ReButton(label: 'Primary', onPressed: () {}),
      ReButton(
        label: 'Secondary',
        variant: ReButtonVariant.secondary,
        onPressed: () {},
      ),
      ReButton(
        label: 'Tonal',
        variant: ReButtonVariant.tonal,
        icon: ReIconId.plus,
        onPressed: () {},
      ),
      ReIconButton(
        icon: ReIconId.settings,
        semanticLabel: 'Settings',
        onPressed: () {},
      ),
      const ReButton(label: 'Disabled', onPressed: null),
    ],
  );

  Widget _inputs() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ReTextField(
        label: 'Email',
        hint: 'you@email.com',
        icon: ReIconId.mail,
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 10),
      ReCheckbox(
        label: 'Checkbox',
        value: _checked,
        onChanged: (v) => setState(() => _checked = v),
      ),
    ],
  );

  Widget _badges() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ReBadge('Sensor'),
          ReBadge('Platform', tone: ReBadgeTone.platform),
          ReBadge('Proof · in review', tone: ReBadgeTone.proofInReview),
          ReBadge('Self', tone: ReBadgeTone.self),
          ReBadge('Done · +XP', tone: ReBadgeTone.done),
        ],
      ),
      const SizedBox(height: 14),
      const Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ReChip('Main class', icon: ReIconId.code),
          ReChip(
            'Second class',
            icon: ReIconId.running,
            style: ReChipStyle.outlined,
          ),
          ReChip('Target', icon: ReIconId.target, style: ReChipStyle.dashed),
        ],
      ),
    ],
  );

  Widget _progress() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ReXpBar(value: 0.62),
      const SizedBox(height: 14),
      const ReSkillBar(verified: 0.52, ghost: 0.70),
      const SizedBox(height: 14),
      Text(
        'XP bar · skill bar (black verified, grey self-logged)',
        style: ReText.caption,
      ),
    ],
  );

  Widget _cards() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          AttributeTile(
            icon: ReIconId.agi,
            code: 'AGI',
            value: 52,
            kind: AttributeKind.measured,
          ),
          AttributeTile(
            icon: ReIconId.dex,
            code: 'DEX',
            value: 66,
            kind: AttributeKind.earned,
          ),
          SkillTile(
            icon: ReIconId.code,
            name: 'Programming',
            level: 49,
            verified: 0.72,
          ),
        ],
      ),
      const SizedBox(height: 16),
      const QuestCard(
        icon: ReIconId.walking,
        title: 'Walk 8,000 steps',
        progress: 1,
        caption: 'Quest card · auto-completes from data',
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ReRadius.row),
          border: Border.all(color: ReColors.border),
        ),
        child: const EventRow(
          icon: ReIconId.running,
          title: 'Morning run',
          subtitle: '45 min · zone 3',
          xp: 59,
        ),
      ),
    ],
  );

  Widget _tabBar() => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: ReColors.border)),
      child: ReTabBar(active: _tab, onSelect: (t) => setState(() => _tab = t)),
    ),
  );
}
