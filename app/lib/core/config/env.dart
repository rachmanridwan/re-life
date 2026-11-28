import 'package:flutter/services.dart' show appFlavor;

/// Build-time configuration, passed with
/// `--dart-define-from-file=env/dev.json` (see app/env/README.md).
///
/// Only public client values belong here (Supabase URL + anon key). Service-role
/// keys and OAuth secrets live server-side and must never be bundled into the
/// app (AGENTS.md rule 8).
class AppEnv {
  const AppEnv({
    required this.flavor,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    this.sentryDsn = '',
  });

  factory AppEnv.fromEnvironment() => AppEnv(
    flavor: appFlavor ?? 'dev',
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    sentryDsn: const String.fromEnvironment('SENTRY_DSN'),
  );

  final String flavor;
  final String supabaseUrl;
  final String supabaseAnonKey;

  /// Crash reporting. Empty (or a placeholder) means off; it also needs the person's consent in Settings.
  final String sentryDsn;
  bool get hasSentry => _real(sentryDsn);

  bool get isDev => flavor == 'dev';

  /// URL scheme for OAuth redirects (Apple/Google sign-in). Same as the bundle id of the flavor;
  /// it must also be registered in Info.plist and in Supabase Auth's redirect allow-list.
  String get authRedirectUrl =>
      '${isDev ? 'id.co.jexa.relife.dev' : 'id.co.jexa.relife'}://login-callback';

  bool get hasSupabase => _real(supabaseUrl) && _real(supabaseAnonKey);

  static bool _real(String v) => v.isNotEmpty && !v.contains('__TODO');

  /// Fails loudly the first time a Supabase client is needed (not at startup,
  /// so the offline-first shell and the gallery still run without keys).
  void requireSupabase() {
    if (!hasSupabase) {
      throw StateError(
        'SUPABASE_URL / SUPABASE_ANON_KEY are missing or still __TODO placeholders. '
        'Copy app/env/dev.example.json to app/env/dev.json, fill it in, and run with '
        '--dart-define-from-file=env/dev.json.',
      );
    }
  }
}
