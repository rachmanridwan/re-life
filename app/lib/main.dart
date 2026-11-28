import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/analytics/analytics_providers.dart';
import 'core/backend/backend.dart';
import 'core/config/env.dart';
import 'core/crash/crash_reporting.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final env = AppEnv.fromEnvironment();
  await initBackend(env);
  final container = ProviderContainer();
  // Crash reports start only when there is a DSN and the person said yes in Settings.
  final consent = await container.read(analyticsConsentProvider.future);
  await runWithCrashReporting(
    dsn: env.hasSentry ? env.sentryDsn : '',
    consent: consent,
    environment: env.flavor,
    release: 'relife@0.1.0+1',
    app: () async => runApp(
      UncontrolledProviderScope(container: container, child: const ReLifeApp()),
    ),
  );
}
