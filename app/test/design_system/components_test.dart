import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/design_system/design_system.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildReTheme(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('ReButton', () {
    testWidgets('fires onPressed and meets the 52/44 pt heights', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReButton(label: 'Primary', onPressed: () => taps++),
              ReButton(
                label: 'Tonal',
                variant: ReButtonVariant.tonal,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Primary'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(ReButton).first).height,
        greaterThanOrEqualTo(52),
      );
      expect(
        tester.getSize(find.byType(ReButton).last).height,
        greaterThanOrEqualTo(ReSpace.touch),
      );
    });

    testWidgets('disabled button ignores taps and reports disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const ReButton(label: 'Disabled', onPressed: null)),
      );
      await tester.tap(find.text('Disabled'), warnIfMissed: false);
      expect(
        tester.getSemantics(find.byType(ReButton)),
        isSemantics(
          label: 'Disabled',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('icon button is a 44 pt target', (tester) async {
      await tester.pumpWidget(
        host(
          ReIconButton(
            icon: ReIconId.settings,
            semanticLabel: 'Settings',
            onPressed: () {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(ReIconButton)), const Size(44, 44));
    });
  });

  group('inputs', () {
    testWidgets('text field shows label and reports changes', (tester) async {
      String? last;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: ReTextField(
              label: 'Email',
              hint: 'you@email.com',
              icon: ReIconId.mail,
              onChanged: (v) => last = v,
            ),
          ),
        ),
      );
      expect(find.text('Email'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'a@b.co');
      expect(last, 'a@b.co');
    });

    testWidgets('checkbox toggles and is at least 44 pt tall', (tester) async {
      var value = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => ReCheckbox(
              label: 'Check',
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSize(find.byType(ReCheckbox)).height,
        greaterThanOrEqualTo(ReSpace.touch),
      );
    });
  });

  group('badges and chips', () {
    testWidgets('render every tone and chip style', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final tone in ReBadgeTone.values)
                ReBadge(tone.name, tone: tone),
              for (final s in ReChipStyle.values)
                ReChip(s.name, icon: ReIconId.target, style: s),
            ],
          ),
        ),
      );
      for (final tone in ReBadgeTone.values) {
        expect(find.text(tone.name), findsOneWidget);
      }
      expect(find.text('dashed'), findsOneWidget);
    });

    test('tier C (self) badge is the neutral grey tone, never the accent', () {
      expect(ReBadgeTone.self.bg, ReColors.paper);
      expect(ReBadgeTone.self.fg, ReColors.muted);
    });
  });

  group('progress', () {
    testWidgets('clamps out-of-range values', (tester) async {
      await tester.pumpWidget(
        host(const SizedBox(width: 200, child: ReXpBar(value: 3))),
      );
      final f = tester.widget<FractionallySizedBox>(
        find.byType(FractionallySizedBox),
      );
      expect(f.widthFactor, 1.0);
    });

    testWidgets('skill bar never draws ghost below verified', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: ReSkillBar(verified: 0.6, ghost: 0.2),
          ),
        ),
      );
      final factors = tester
          .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .map((w) => w.widthFactor)
          .toList();
      expect(factors, [0.6, 0.6]);
    });
  });

  group('cards', () {
    testWidgets('attribute tile shows value or Unrated dash and its kind', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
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
                value: null,
                kind: AttributeKind.earned,
              ),
            ],
          ),
        ),
      );
      expect(find.text('52'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text('Measured'), findsOneWidget);
      expect(find.text('Earned'), findsOneWidget);
    });

    testWidgets('quest card shows Done badge only at 100%', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 330,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QuestCard(
                  icon: ReIconId.walking,
                  title: 'Done quest',
                  progress: 1,
                ),
                QuestCard(
                  icon: ReIconId.walking,
                  title: 'Open quest',
                  progress: 0.4,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Done · +XP'), findsOneWidget);
    });

    testWidgets('event row signs the XP', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 330,
            child: EventRow(
              icon: ReIconId.running,
              title: 'Run',
              subtitle: '45 min',
              xp: 59,
            ),
          ),
        ),
      );
      expect(find.text('+59'), findsOneWidget);
    });
  });

  group('tab bar', () {
    testWidgets('is 84 pt tall, selects tabs, marks the active one', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      ReTab? picked;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 390,
            child: ReTabBar(active: ReTab.quests, onSelect: (t) => picked = t),
          ),
        ),
      );
      expect(tester.getSize(find.byType(ReTabBar)).height, 84);
      await tester.tap(find.text('Treasury'));
      expect(picked, ReTab.treasury);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Quests')),
        isSemantics(
          label: 'Quests',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });
}
