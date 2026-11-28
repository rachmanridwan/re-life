import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../config/env.dart';

/// What the UI needs from authentication. Implementations: [SupabaseAuthRepository] and, in
/// tests, a fake.
abstract class AuthRepository {
  /// True while a session exists. Emits the current state first.
  Stream<bool> get signedIn;
  String? get userId;

  /// The signed-in person's email, and how they signed in ('email', 'apple', 'google'), for the screens that
  /// ask them to confirm it is really them before something sensitive.
  String? get email;
  String? get provider;

  /// Returns true when a session was created; false when the user must confirm their email first.
  Future<bool> signUpWithEmail(String email, String password);
  Future<void> signInWithEmail(String email, String password);
  Future<void> signInWithApple();
  Future<void> signInWithGoogle();
  Future<void> sendPasswordReset(String email);

  /// Ends this phone's session. The local session goes first, and a server that no longer knows the user
  /// (a deleted account) is not an error.
  Future<void> signOut();
}

/// Auth failures with a message that is safe to show.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth, this._env);

  final sb.GoTrueClient _auth;
  final AppEnv _env;

  @override
  Stream<bool> get signedIn async* {
    yield _auth.currentSession != null;
    yield* _auth.onAuthStateChange.map((e) => e.session != null).distinct();
  }

  @override
  String? get userId => _auth.currentUser?.id;
  @override
  String? get email => _auth.currentUser?.email;
  @override
  String? get provider => _auth.currentUser?.appMetadata['provider'] as String?;

  @override
  Future<bool> signUpWithEmail(String email, String password) async {
    final res = await _guard(
      () => _auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: _env.authRedirectUrl,
      ),
    );
    return res.session != null;
  }

  @override
  Future<void> signInWithEmail(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> signInWithApple() => _oauth(sb.OAuthProvider.apple);

  @override
  Future<void> signInWithGoogle() => _oauth(sb.OAuthProvider.google);

  Future<void> _oauth(sb.OAuthProvider provider) => _guard(
    () => _auth.signInWithOAuth(provider, redirectTo: _env.authRedirectUrl),
  );

  @override
  Future<void> sendPasswordReset(String email) => _guard(
    () => _auth.resetPasswordForEmail(email, redirectTo: _env.authRedirectUrl),
  );

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on sb.AuthException catch (e) {
      throw AuthFailure(e.message);
    }
  }
}
