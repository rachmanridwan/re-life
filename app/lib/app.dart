import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/auth/auth_providers.dart';
import 'core/providers.dart';
import 'core/session/session_bootstrap.dart';
import 'design_system/design_system.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/auth/welcome_screen.dart';
import 'features/gallery/gallery_screen.dart';
import 'features/home/home_screen.dart';
import 'features/prologue/equip_gear_screen.dart';
import 'features/prologue/import_history_screen.dart';

const _authRoutes = {'/welcome', '/signup', '/login'};

/// Builds the router. [isSignedIn] is read on every navigation; [refresh] re-runs redirects when
/// the session changes. Without Supabase keys (`hasBackend` false) nothing is gated.
GoRouter buildRouter({
  required bool isDev,
  required bool hasBackend,
  required bool Function() isSignedIn,
  Listenable? refresh,
}) => GoRouter(
  initialLocation: hasBackend ? '/' : '/welcome',
  refreshListenable: refresh,
  redirect: (context, state) {
    if (!hasBackend) return null;
    final loc = state.matchedLocation;
    final signedIn = isSignedIn();
    if (!signedIn &&
        !_authRoutes.contains(loc) &&
        !(isDev && loc == '/gallery')) {
      return '/welcome';
    }
    if (signedIn && _authRoutes.contains(loc)) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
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
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final env = ref.read(appEnvProvider);
    _router = buildRouter(
      isDev: env.isDev,
      hasBackend: env.hasSupabase,
      isSignedIn: () => ref.read(signedInProvider).value ?? false,
      refresh: _refresh,
    );
  }

  @override
  void dispose() {
    _refresh.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(sessionBootstrapProvider);
    ref.listen(signedInProvider, (_, _) => _refresh.ping());
    return MaterialApp.router(
      title: 'ReLife',
      debugShowCheckedModeBanner: false,
      theme: buildReTheme(),
      routerConfig: _router,
    );
  }
}
