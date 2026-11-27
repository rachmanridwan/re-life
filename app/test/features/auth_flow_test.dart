import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relife/app.dart';
import 'package:relife/core/auth/auth_providers.dart';
import 'package:relife/core/auth/auth_repository.dart';
import 'package:relife/core/legal/consent_repository.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/auth/login_screen.dart';
import 'package:relife/features/auth/sign_up_screen.dart';
import 'package:relife/features/auth/welcome_screen.dart';
import 'package:relife/features/status/status_screen.dart';

import '../support/fakes.dart';
import '../support/fonts.dart';

Future<ProviderContainer> pumpScreen(
  WidgetTester tester,
  Widget screen,
  FakeAuth auth, {
  GoRouter? router,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(auth)],
  );
  addTearDown(container.dispose);
  final r =
      router ??
      GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => screen),
          GoRoute(
            path: '/equip',
            builder: (_, _) => const Scaffold(body: Text('EQUIP')),
          ),
          GoRoute(
            path: '/create',
            builder: (_, _) => const Scaffold(body: Text('CREATE')),
          ),
          GoRoute(
            path: '/login',
            builder: (_, _) => const Scaffold(body: Text('LOGIN')),
          ),
          GoRoute(
            path: '/signup',
            builder: (_, _) => const Scaffold(body: Text('SIGNUP')),
          ),
          GoRoute(
            path: '/welcome',
            builder: (_, _) => const Scaffold(body: Text('WELCOME')),
          ),
        ],
      );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: buildReTheme(), routerConfig: r),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Finder field(String label) => find.descendant(
  of: find.widgetWithText(Column, label).first,
  matching: find.byType(TextField),
);

void main() {
  group('sign up', () {
    testWidgets(
      'Create account stays disabled until email, 8+ char password and agreement',
      (tester) async {
        await pumpScreen(tester, const SignUpScreen(), FakeAuth());
        ReButton button() => tester.widget<ReButton>(find.byType(ReButton));
        expect(button().onPressed, isNull);

        await tester.enterText(find.byType(TextField).at(0), 'a@b.co');
        await tester.enterText(find.byType(TextField).at(1), 'short');
        await tester.pump();
        expect(
          button().onPressed,
          isNull,
          reason: 'password too short, terms not ticked',
        );

        await tester.enterText(find.byType(TextField).at(1), 'long-enough-1');
        await tester.pump();
        expect(button().onPressed, isNull, reason: 'terms not ticked');

        await tester.tap(
          find.bySemanticsLabel('I agree to the Terms and Privacy Policy'),
        );
        await tester.pump();
        expect(button().onPressed, isNotNull);
      },
    );

    testWidgets(
      'creating an account with a session flags consent and continues to Create character',
      (tester) async {
        final auth = FakeAuth();
        final container = await pumpScreen(tester, const SignUpScreen(), auth);
        await tester.enterText(find.byType(TextField).at(0), ' a@b.co ');
        await tester.enterText(find.byType(TextField).at(1), 'long-enough-1');
        await tester.tap(
          find.bySemanticsLabel('I agree to the Terms and Privacy Policy'),
        );
        await tester.pump();
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();
        expect(auth.calls, ['signUp:a@b.co']);
        expect(container.read(coreConsentPendingProvider), isTrue);
        expect(
          find.text('CREATE'),
          findsOneWidget,
          reason: 'sign-up leads into the Prologue: Create character',
        );
      },
    );

    testWidgets(
      'email confirmation required: tells the user, does not navigate, no consent flag',
      (tester) async {
        final auth = FakeAuth()..hasSession = false;
        final container = await pumpScreen(tester, const SignUpScreen(), auth);
        await tester.enterText(find.byType(TextField).at(0), 'a@b.co');
        await tester.enterText(find.byType(TextField).at(1), 'long-enough-1');
        await tester.tap(
          find.bySemanticsLabel('I agree to the Terms and Privacy Policy'),
        );
        await tester.pump();
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Check your email'), findsOneWidget);
        expect(find.text('CREATE'), findsNothing);
        expect(container.read(coreConsentPendingProvider), isFalse);
      },
    );

    testWidgets('server errors are shown', (tester) async {
      final auth = FakeAuth()
        ..failure = const AuthFailure('User already registered');
      await pumpScreen(tester, const SignUpScreen(), auth);
      await tester.enterText(find.byType(TextField).at(0), 'a@b.co');
      await tester.enterText(find.byType(TextField).at(1), 'long-enough-1');
      await tester.tap(
        find.bySemanticsLabel('I agree to the Terms and Privacy Policy'),
      );
      await tester.pump();
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('User already registered'), findsOneWidget);
    });

    testWidgets('Apple / Google need the agreement first', (tester) async {
      final auth = FakeAuth();
      await pumpScreen(tester, const SignUpScreen(), auth);
      await tester.tap(find.text('Continue with Apple'));
      await tester.pumpAndSettle();
      expect(auth.calls, isEmpty);
      expect(find.textContaining('agree to the Terms'), findsWidgets);

      await tester.tap(
        find.bySemanticsLabel('I agree to the Terms and Privacy Policy'),
      );
      await tester.pump();
      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();
      expect(auth.calls, ['google']);
    });

    testWidgets(
      'without Supabase keys the first auth attempt fails loudly with the fix',
      (tester) async {
        tester.view.physicalSize = const Size(390 * 3, 844 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        // No auth override: the real provider needs a Supabase client, which needs keys.
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: buildReTheme(),
              home: const SignUpScreen(),
            ),
          ),
        );
        await tester.enterText(find.byType(TextField).at(0), 'a@b.co');
        await tester.enterText(find.byType(TextField).at(1), 'long-enough-1');
        await tester.tap(
          find.bySemanticsLabel('I agree to the Terms and Privacy Policy'),
        );
        await tester.pump();
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();
        expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
      },
    );
  });

  group('log in', () {
    testWidgets('logs in with trimmed email and goes home', (tester) async {
      final auth = FakeAuth();
      await pumpScreen(tester, const LoginScreen(), auth);
      await tester.enterText(find.byType(TextField).at(0), 'a@b.co ');
      await tester.enterText(find.byType(TextField).at(1), 'pw');
      await tester.pump();
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      expect(auth.calls, ['signIn:a@b.co']);
    });

    testWidgets('forgot password needs an email first, then sends the reset', (
      tester,
    ) async {
      final auth = FakeAuth();
      await pumpScreen(tester, const LoginScreen(), auth);
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email above first.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'a@b.co');
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(auth.calls, ['reset:a@b.co']);
    });

    testWidgets('password visibility toggles', (tester) async {
      await pumpScreen(tester, const LoginScreen(), FakeAuth());
      bool obscured() =>
          tester.widget<TextField>(find.byType(TextField).at(1)).obscureText;
      expect(obscured(), isTrue);
      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pump();
      expect(obscured(), isFalse);
    });
  });

  group('router', () {
    GoRouter make({
      required bool signedIn,
      bool hasBackend = true,
      bool isDev = true,
    }) => buildRouter(
      isDev: isDev,
      hasBackend: hasBackend,
      isSignedIn: () => signedIn,
    );

    Future<void> open(WidgetTester tester, GoRouter router) async {
      await loadAppFonts();
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            theme: buildReTheme(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('signed out users are sent to Welcome', (tester) async {
      await open(tester, make(signedIn: false));
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('signed out users cannot reach protected routes', (
      tester,
    ) async {
      final r = make(signedIn: false);
      await open(tester, r);
      r.go('/import');
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('signed in users skip the auth screens', (tester) async {
      final r = make(signedIn: true);
      await open(tester, r);
      r.go('/login');
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(StatusScreen), findsOneWidget);
      expect(find.byType(ReTabBar), findsOneWidget);
    });

    testWidgets(
      'without a backend nothing is gated and the app starts at Welcome',
      (tester) async {
        await open(tester, make(signedIn: false, hasBackend: false));
        expect(find.byType(WelcomeScreen), findsOneWidget);
      },
    );

    testWidgets('the gallery exists only in dev', (tester) async {
      final prod = make(signedIn: false, hasBackend: false, isDev: false);
      await open(tester, prod);
      prod.go('/gallery');
      await tester.pumpAndSettle();
      expect(find.text('Component library'), findsNothing);
    });
  });
}
