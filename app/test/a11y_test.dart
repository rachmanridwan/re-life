import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/core/auth/auth_providers.dart';
import 'package:relife/core/cache/measure_service.dart' show clockProvider;
import 'package:relife/core/cache/projection_providers.dart';
import 'package:relife/core/providers.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/achievements/achievements_screen.dart';
import 'package:relife/features/auth/login_screen.dart';
import 'package:relife/features/auth/sign_up_screen.dart';
import 'package:relife/features/auth/welcome_screen.dart';
import 'package:relife/features/breakdown/breakdown_screen.dart';
import 'package:relife/features/classes/classes_screens.dart';
import 'package:relife/features/focus/focus_screen.dart';
import 'package:relife/features/inn/inn_screen.dart';
import 'package:relife/features/legal/legal_screens.dart';
import 'package:relife/features/log/log_screen.dart';
import 'package:relife/features/patch_notes/patch_notes_screens.dart';
import 'package:relife/features/privacy/privacy_center_screen.dart';
import 'package:relife/features/prologue/create_character_screen.dart';
import 'package:relife/features/prologue/prologue_complete_screen.dart';
import 'package:relife/features/prologue/reveal_screen.dart';
import 'package:relife/features/quests/new_habit_screen.dart';
import 'package:relife/features/quests/quests_screen.dart';
import 'package:relife/features/settings/settings_screen.dart';
import 'package:relife/features/skill/skill_detail_screen.dart';
import 'package:relife/features/status/status_screen.dart';
import 'package:relife/features/training/chapter_screens.dart';
import 'package:relife/features/training/finale_screen.dart';
import 'package:relife/features/training/training_hub_screen.dart';
import 'package:relife/features/trials/trial_run_screen.dart';
import 'package:relife/features/trials/trials_screen.dart';
import 'package:relife/features/treasury/add_transaction_screen.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:relife/features/treasury/treasury_manage_screens.dart';
import 'package:relife/features/treasury/treasury_repository.dart';
import 'package:relife/features/treasury/treasury_screen.dart';
import 'package:relife/l10n/legal_strings.dart';

import 'support/fakes.dart';
import 'support/fonts.dart';
import 'support/projection_fixture.dart';

// Accessibility pass (ROADMAP M10): every main screen is checked against Flutter's own guidelines (a label on
// everything tappable, 44 pt targets, text contrast) and rendered at the largest Dynamic Type size, where an
// overflow fails the test. The Prologue is also driven through the semantics tree, the way VoiceOver does.

final _now = DateTime(2026, 11, 28, 9);

final screens = <String, Widget Function()>{
  'Welcome': () => const WelcomeScreen(),
  'Log in': () => const LoginScreen(),
  'Sign up': () => const SignUpScreen(),
  'Create character': () => const CreateCharacterScreen(),
  'Reveal': () => const RevealScreen(),
  'Prologue complete': () => const PrologueCompleteScreen(),
  'Status': () => const StatusScreen(),
  'Attribute breakdown': () => const BreakdownScreen(code: 'AGI'),
  'Skill detail': () => const SkillDetailScreen(skillId: 'running'),
  'Log': () => const LogScreen(),
  'Quests': () => const QuestsScreen(),
  'New habit': () => const NewHabitScreen(),
  'Treasury': () => const TreasuryScreen(),
  'Add expense': () => const AddTransactionScreen(),
  'Treasury budgets': () => const BudgetsScreen(),
  'Treasury goals': () => const GoalsScreen(),
  'Treasury bills': () => const BillsScreen(),
  'Treasury entries': () => const TransactionsScreen(),
  'Trials': () => const TrialsScreen(),
  'Push-up Trial': () => const TrialRunScreen(trial: 'pushups'),
  'Focus session': () => const FocusScreen(),
  'Classes': () => const ClassesScreen(),
  'Class detail': () => const ClassDetailScreen(classId: 'runner'),
  'Achievements': () => const AchievementsScreen(),
  'Patch notes': () => const PatchNotesScreen(),
  'Inn': () => const InnScreen(),
  'Settings': () => const SettingsScreen(),
  'Privacy center': () => const PrivacyCenterScreen(),
  'Terms': () => LegalScreen(doc: LegalStrings.terms),
  'Training hub': () => const TrainingHubScreen(),
  'Training intro': () => const ChapterIntroScreen(chapter: 2),
  'Training checklist': () => const ChapterChecklistScreen(chapter: 4),
  'Training finale': () => const FinaleScreen(),
};

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  double textScale = 1,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final t = newRepo(
    now: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
  );
  await tester.runAsync(() => t.repo.refresh());
  t.remote.failWith = Exception('offline');
  final trDb = TreasuryDatabase(NativeDatabase.memory());
  addTearDown(trDb.close);
  final tr = TreasuryRepository(trDb, now: () => _now);
  await tester.runAsync(() async {
    await tr.addTransaction(
      kind: 'expense',
      amount: 25000,
      categoryId: 1,
      note: 'lunch',
    );
    await tr.setBudget(1, 500000);
    await tr.addGoal(
      name: 'Emergency fund',
      target: 9000000,
      emergency: true,
      saved: 1000000,
    );
  });
  final c = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u-sample'),
      projectionRepositoryProvider.overrideWithValue(t.repo),
      appDatabaseProvider.overrideWithValue(t.db),
      treasuryRepositoryProvider.overrideWithValue(tr),
      authRepositoryProvider.overrideWithValue(FakeAuth()),
      clockProvider.overrideWithValue(() => _now),
    ],
  );
  addTearDown(c.dispose);
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => screen)],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: buildReTheme(),
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('Dynamic Type: nothing overflows at the largest text size', () {
    for (final e in screens.entries) {
      testWidgets(e.key, (tester) async {
        // Collect the errors instead of failing on the first, so the report names every widget that overflows.
        final seen = <FlutterErrorDetails>[];
        final previous = FlutterError.onError;
        FlutterError.onError = seen.add;
        try {
          await pumpScreen(tester, e.value(), textScale: 2.0);
        } finally {
          FlutterError.onError = previous;
        }
        expect(
          seen,
          isEmpty,
          reason: seen.map((d) => d.toString()).join('\n---\n'),
        );
      });
    }
  });

  group('VoiceOver: labels, touch targets and contrast', () {
    for (final e in screens.entries) {
      testWidgets(e.key, (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScreen(tester, e.value());
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });
}
