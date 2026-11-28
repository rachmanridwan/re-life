import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/analytics/analytics.dart';
import 'core/analytics/analytics_providers.dart';
import 'core/auth/auth_providers.dart';
import 'core/cache/projection_providers.dart';
import 'core/onboarding_gate.dart';
import 'core/providers.dart';
import 'core/session/session_bootstrap.dart';
import 'design_system/design_system.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/gallery/gallery_screen.dart';
import 'features/breakdown/breakdown_screen.dart';
import 'features/log/log_screen.dart';
import 'features/quests/new_habit_screen.dart';
import 'features/quests/quests_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/app_shell.dart';
import 'features/skill/skill_detail_screen.dart';
import 'features/status/status_screen.dart';
import 'features/prologue/equip_gear_screen.dart';
import 'features/prologue/import_history_screen.dart';
import 'features/prologue/create_character_screen.dart';
import 'features/prologue/prologue_complete_screen.dart';
import 'features/prologue/reveal_screen.dart';
import 'features/prologue/splash_screen.dart';
import 'features/achievements/achievements_screen.dart';
import 'features/classes/classes_screens.dart';
import 'features/focus/focus_screen.dart';
import 'features/inn/inn_screen.dart';
import 'features/legal/legal_screens.dart';
import 'features/privacy/privacy_center_screen.dart';
import 'features/patch_notes/patch_notes_screens.dart';
import 'features/treasury/add_transaction_screen.dart';
import 'features/treasury/treasury_manage_screens.dart';
import 'features/treasury/treasury_screen.dart';
import 'features/trials/trial_run_screen.dart';
import 'features/trials/trials_screen.dart';
import 'features/training/chapter_screens.dart';
import 'features/training/finale_screen.dart';
import 'features/training/training_hub_screen.dart';

const _authRoutes = {'/welcome', '/signup', '/login'};

/// Screens a signed-in user may use before the Prologue is complete.
const _prologueRoutes = {
  '/create',
  '/equip',
  '/import',
  '/reveal',
  '/prologue-complete',
};

/// Where a navigation to [location] should really go. Pure, so the routing rules are testable.
String? computeRedirect({
  required bool hasBackend,
  required bool isDev,
  required bool signedIn,
  required GateState gate,
  required String location,
}) {
  if (!hasBackend) return null;
  // The legal texts are readable at any point: before signing up, and in the middle of the Prologue.
  if (location.startsWith('/legal/')) return null;
  if (!signedIn) {
    return _authRoutes.contains(location) || (isDev && location == '/gallery')
        ? null
        : '/welcome';
  }
  switch (gate) {
    case GateState.loading:
    case GateState.unreachable:
      return location == '/splash' ? null : '/splash';
    case GateState.needsCharacter:
      return location == '/create' ? null : '/create';
    case GateState.inPrologue:
      // Back into the Prologue, including after a relaunch; sign-in and auth screens bounce too.
      return _prologueRoutes.contains(location) ? null : '/equip';
    case GateState.ready:
      if (_authRoutes.contains(location) ||
          location == '/splash' ||
          location == '/create')
        return '/';
      return null;
  }
}

/// Builds the router. [isSignedIn] is read on every navigation; [refresh] re-runs redirects when
/// the session changes. Without Supabase keys (`hasBackend` false) nothing is gated.
GoRouter buildRouter({
  required bool isDev,
  required bool hasBackend,
  required bool Function() isSignedIn,
  GateState Function()? gate,
  Listenable? refresh,
}) => GoRouter(
  initialLocation: hasBackend ? '/' : '/welcome',
  refreshListenable: refresh,
  redirect: (context, state) => computeRedirect(
    hasBackend: hasBackend,
    isDev: isDev,
    signedIn: isSignedIn(),
    gate: gate?.call() ?? GateState.ready,
    location: state.matchedLocation,
  ),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, state) =>
                  StatusScreen(tour: state.uri.queryParameters['tour'] == '1'),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/log',
              builder: (_, state) {
                final raw = state.uri.queryParameters['skills'];
                return LogScreen(
                  skills: raw == null || raw.isEmpty
                      ? null
                      : raw.split(',').toSet(),
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/quests', builder: (_, _) => const QuestsScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/treasury',
              builder: (_, _) => const TreasuryScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/attribute/:code',
      builder: (_, state) =>
          BreakdownScreen(code: state.pathParameters['code']!),
    ),
    GoRoute(
      path: '/skill/:id',
      builder: (_, state) =>
          SkillDetailScreen(skillId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(path: '/habit/new', builder: (_, _) => const NewHabitScreen()),
    GoRoute(
      path: '/treasury/add',
      builder: (_, s) => AddTransactionScreen(
        editId: int.tryParse(s.uri.queryParameters['edit'] ?? ''),
        initialKind: s.uri.queryParameters['kind'] == 'income'
            ? 'income'
            : 'expense',
      ),
    ),
    GoRoute(
      path: '/treasury/transactions',
      builder: (_, _) => const TransactionsScreen(),
    ),
    GoRoute(
      path: '/treasury/budgets',
      builder: (_, _) => const BudgetsScreen(),
    ),
    GoRoute(path: '/treasury/goals', builder: (_, _) => const GoalsScreen()),
    GoRoute(path: '/treasury/bills', builder: (_, _) => const BillsScreen()),
    GoRoute(path: '/classes', builder: (_, _) => const ClassesScreen()),
    GoRoute(
      path: '/class/:id',
      builder: (_, s) => ClassDetailScreen(classId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/achievements',
      builder: (_, _) => const AchievementsScreen(),
    ),
    GoRoute(path: '/patch-notes', builder: (_, _) => const PatchNotesScreen()),
    GoRoute(
      path: '/patch-notes/:week',
      builder: (_, s) => PatchNoteScreen(weekStart: s.pathParameters['week']!),
    ),
    GoRoute(path: '/inn', builder: (_, _) => const InnScreen()),
    GoRoute(path: '/privacy', builder: (_, _) => const PrivacyCenterScreen()),
    GoRoute(
      path: '/legal/:doc',
      redirect: (_, s) =>
          LegalScreen.byId(s.pathParameters['doc']!) == null ? '/' : null,
      builder: (_, s) =>
          LegalScreen(doc: LegalScreen.byId(s.pathParameters['doc']!)!),
    ),
    GoRoute(path: '/trials', builder: (_, _) => const TrialsScreen()),
    GoRoute(
      path: '/trials/:trial',
      redirect: (_, s) =>
          const {
            'pushups',
            'plank',
            'cooper',
          }.contains(s.pathParameters['trial'])
          ? null
          : '/trials',
      builder: (_, s) => TrialRunScreen(trial: s.pathParameters['trial']!),
    ),
    GoRoute(
      path: '/focus',
      builder: (_, s) => FocusScreen(
        initialTag: s.uri.queryParameters['tag'],
        initialMinutes: int.tryParse(s.uri.queryParameters['minutes'] ?? ''),
      ),
    ),
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/create', builder: (_, _) => const CreateCharacterScreen()),
    GoRoute(path: '/reveal', builder: (_, _) => const RevealScreen()),
    GoRoute(
      path: '/prologue-complete',
      builder: (_, _) => const PrologueCompleteScreen(),
    ),
    GoRoute(path: '/training', builder: (_, _) => const TrainingHubScreen()),
    GoRoute(path: '/training/finale', builder: (_, _) => const FinaleScreen()),
    GoRoute(
      path: '/training/:n',
      builder: (_, s) =>
          ChapterIntroScreen(chapter: int.parse(s.pathParameters['n']!)),
    ),
    GoRoute(
      path: '/training/:n/checklist',
      builder: (_, s) =>
          ChapterChecklistScreen(chapter: int.parse(s.pathParameters['n']!)),
    ),
    GoRoute(
      path: '/training/:n/reward',
      builder: (_, s) =>
          ChapterRewardScreen(chapter: int.parse(s.pathParameters['n']!)),
    ),
    GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
    GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/equip', builder: (_, _) => const EquipGearScreen()),
    GoRoute(path: '/import', builder: (_, _) => const ImportHistoryScreen()),
    if (isDev)
      GoRoute(path: '/gallery', builder: (_, _) => const GalleryScreen()),
  ],
);

class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

class ReLifeApp extends ConsumerStatefulWidget {
  const ReLifeApp({super.key});

  @override
  ConsumerState<ReLifeApp> createState() => _ReLifeAppState();
}

class _ReLifeAppState extends ConsumerState<ReLifeApp> {
  final _refresh = _RouterRefresh();
  bool _askedServer = false;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final env = ref.read(appEnvProvider);
    _router = buildRouter(
      isDev: env.isDev,
      hasBackend: env.hasSupabase,
      isSignedIn: () => ref.read(signedInProvider).value ?? false,
      gate: () => ref.read(onboardingGateProvider),
      refresh: _refresh,
    );
    // One event per screen the person opens (a name from a fixed list, never the path or any id).
    _router.routerDelegate.addListener(_trackScreen);
    ref.read(analyticsProvider).track(AnalyticsEvent.appOpened);
  }

  String? _lastScreen;
  void _trackScreen() {
    final screen = screenFor(
      _router.routerDelegate.currentConfiguration.uri.path,
    );
    if (screen == _lastScreen) return;
    _lastScreen = screen;
    ref.read(analyticsProvider).track(AnalyticsEvent.screenViewed, {
      'screen': screen,
    });
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_trackScreen);
    _refresh.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionBootstrapProvider);
    ref.listen(signedInProvider, (_, _) => _refresh.ping());
    ref.listen(onboardingGateProvider, (_, _) => _refresh.ping());
    // Nothing cached, or the cache says the Prologue is open: ask the server once (another device may have finished it).
    ref.listen(projectionProvider, (prev, next) {
      final d = next.value;
      final needs =
          next is AsyncData &&
          ref.read(currentUserIdProvider) != null &&
          (d == null || !(d.onboarding?.prologueDone ?? false));
      if (needs && !_askedServer) {
        _askedServer = true;
        ref.read(projectionProvider.notifier).refresh();
      }
      if (ref.read(currentUserIdProvider) == null) _askedServer = false;
    });
    return MaterialApp.router(
      title: 'ReLife',
      debugShowCheckedModeBanner: false,
      theme: buildReTheme(),
      routerConfig: _router,
    );
  }
}
