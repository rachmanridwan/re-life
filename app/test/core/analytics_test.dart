import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/analytics/analytics.dart';
import 'package:relife/core/analytics/analytics_providers.dart';
import 'package:relife/core/config/env.dart';
import 'package:relife/core/crash/crash_reporting.dart';
import 'package:relife/core/providers.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../support/projection_fixture.dart';

class _Sink implements AnalyticsSink {
  final sent = <(String, Map<String, Object>, String)>[];
  @override
  void send(String name, Map<String, Object> props, String installId) =>
      sent.add((name, props, installId));
}

void main() {
  group('schema', () {
    test('no property is named like health, money, identity or location', () {
      final banned = RegExp(
        r'name|email|weight|height|heart|hr|bpm|steps|distance|calorie|sleep|amount|balance|money|price|income|salary|lat|lon|location|address|note|text|stat|xp|score|value|count|time|duration',
        caseSensitive: false,
      );
      for (final e in analyticsSchema.entries) {
        for (final k in e.value.keys) {
          expect(
            banned.hasMatch(k),
            isFalse,
            reason: '${eventName(e.key)}.$k looks like personal data',
          );
        }
      }
    });

    test('every event has a schema and a name', () {
      for (final e in AnalyticsEvent.values) {
        expect(analyticsSchema.containsKey(e), isTrue);
        expect(eventName(e), matches(RegExp(r'^[a-z_]+$')));
      }
    });

    test('free-form values are impossible: every rule is a closed set', () {
      for (final rules in analyticsSchema.values) {
        for (final r in rules.values) {
          expect(r is OneOf || r is Flag || r is IntBetween, isTrue);
        }
      }
    });
  });

  group('validate', () {
    test('accepts what the schema declares', () {
      validateAnalytics(AnalyticsEvent.trialTaken, {
        'trial': 'plank',
        'accepted': true,
      });
      validateAnalytics(AnalyticsEvent.appOpened, {});
    });

    test('refuses an extra property, a missing one and a wrong value', () {
      expect(
        () => validateAnalytics(AnalyticsEvent.appOpened, {'x': 1}),
        throwsA(isA<AnalyticsViolation>()),
      );
      expect(
        () => validateAnalytics(AnalyticsEvent.trialTaken, {'trial': 'plank'}),
        throwsA(isA<AnalyticsViolation>()),
      );
      expect(
        () => validateAnalytics(AnalyticsEvent.trialTaken, {
          'trial': 'plank 72s',
          'accepted': true,
        }),
        throwsA(isA<AnalyticsViolation>()),
      );
      expect(
        () => validateAnalytics(AnalyticsEvent.trainingChapter, {
          'chapter': 9,
          'action': 'cleared',
        }),
        throwsA(isA<AnalyticsViolation>()),
      );
    });

    test('a violation never carries the offending value', () {
      try {
        validateAnalytics(AnalyticsEvent.trialTaken, {
          'trial': 'secret-value-123',
          'accepted': true,
        });
        fail('should throw');
      } on AnalyticsViolation catch (e) {
        expect(e.toString(), isNot(contains('secret-value-123')));
      }
    });
  });

  group('Analytics', () {
    test('sends nothing without consent, even a valid event', () {
      final s = _Sink();
      Analytics(
        sink: s,
        enabled: () => false,
        installId: () => 'i',
      ).track(AnalyticsEvent.appOpened);
      expect(s.sent, isEmpty);
    });

    test('sends a valid event with the install id once allowed', () {
      final s = _Sink();
      Analytics(
        sink: s,
        enabled: () => true,
        installId: () => 'abc',
      ).track(AnalyticsEvent.exportRequested);
      expect(s.sent.single.$1, 'export_requested');
      expect(s.sent.single.$3, 'abc');
    });

    test('strict (tests, debug) throws; release drops and counts', () {
      final s = _Sink();
      final strict = Analytics(
        sink: s,
        enabled: () => true,
        installId: () => 'i',
        strict: true,
      );
      expect(
        () => strict.track(AnalyticsEvent.appOpened, {'x': 1}),
        throwsA(isA<AnalyticsViolation>()),
      );
      final release = Analytics(
        sink: s,
        enabled: () => true,
        installId: () => 'i',
      );
      release.track(AnalyticsEvent.appOpened, {'x': 1});
      expect(release.dropped, 1);
      expect(s.sent, isEmpty);
    });
  });

  group('consent', () {
    test('is off by default; on creates an id, off forgets it', () async {
      final t = newRepo();
      final c = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(t.db)],
      );
      addTearDown(c.dispose);
      expect(await c.read(analyticsConsentProvider.future), isFalse);
      expect(await t.db.getMeta('analytics.install_id'), isNull);

      await c.read(analyticsConsentProvider.notifier).set(true);
      expect(c.read(analyticsConsentProvider).value, isTrue);
      final first = await t.db.getMeta('analytics.install_id');
      expect(first, hasLength(32));

      await c.read(analyticsConsentProvider.notifier).set(false);
      expect(c.read(analyticsConsentProvider).value, isFalse);
      expect(await t.db.getMeta('analytics.install_id'), isNull);

      await c.read(analyticsConsentProvider.notifier).set(true);
      expect(await t.db.getMeta('analytics.install_id'), isNot(first));
    });

    test('the id sent with an event follows the consent', () async {
      final t = newRepo();
      final sink = _Sink();
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(t.db),
          analyticsSinkProvider.overrideWithValue(sink),
        ],
      );
      addTearDown(c.dispose);
      await c.read(analyticsConsentProvider.future);
      // off: nothing goes
      c.read(analyticsProvider).track(AnalyticsEvent.appOpened);
      expect(sink.sent, isEmpty);

      Future<String> idNow() async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        c.read(analyticsProvider).track(AnalyticsEvent.appOpened);
        return sink.sent.last.$3;
      }

      await c.read(analyticsConsentProvider.notifier).set(true);
      c.read(analyticsProvider);
      final first = await idNow();
      expect(first, hasLength(32));
      expect(first, await t.db.getMeta('analytics.install_id'));

      await c.read(analyticsConsentProvider.notifier).set(false);
      final before = sink.sent.length;
      c.read(analyticsProvider).track(AnalyticsEvent.appOpened);
      expect(sink.sent.length, before);

      await c.read(analyticsConsentProvider.notifier).set(true);
      c.read(analyticsProvider);
      expect(await idNow(), isNot(first));
    });

    test('install ids are random and not an account id', () {
      final a = newInstallId(Random(1));
      final b = newInstallId(Random(2));
      expect(a, isNot(b));
      expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
    });
  });

  group('screens', () {
    test('every route maps into the fixed list', () {
      for (final p in [
        '/',
        '/log',
        '/attribute/STR',
        '/skill/running',
        '/trials/plank',
        '/training/3/checklist',
        '/legal/privacy',
        '/splash',
        '/some/unknown?x=1',
      ]) {
        expect(screenNames, contains(screenFor(p)), reason: p);
      }
    });

    test('Treasury screens are reported as other', () {
      for (final p in ['/treasury', '/treasury/add', '/treasury/budgets']) {
        expect(screenFor(p), 'other', reason: p);
      }
    });

    test('a route parameter never reaches the name', () {
      expect(screenFor('/skill/my-secret-skill'), 'skill');
      expect(screenFor('/unknown/alice@example.com'), 'other');
    });
  });

  group('crash scrubbing', () {
    test('removes the user, the request and the server name', () {
      final e = scrubEvent(
        SentryEvent(
          user: SentryUser(id: 'u1', email: 'a@b.c'),
          request: SentryRequest(url: 'https://x/y?token=1'),
          serverName: 'macbook-of-alice',
        ),
      )!;
      expect(e.user, isNull);
      expect(e.request, isNull);
      expect(e.serverName, isNull);
    });

    test('a message keeps its shape but loses numbers', () {
      final e = scrubEvent(
        SentryEvent(message: SentryMessage('weight 72.5 kg at 1234')),
      )!;
      expect(e.message!.formatted, 'weight # kg at #');
      final m = scrubEvent(
        SentryEvent(message: SentryMessage('failed for alice@example.com')),
      )!;
      expect(m.message!.formatted, 'failed for <email>');
    });

    test('an error text is dropped, its type kept; the phone name goes', () {
      final e = scrubEvent(
        SentryEvent(
          exceptions: [
            SentryException(type: 'FormatException', value: 'bad 72.5'),
          ],
          contexts: Contexts(
            device: SentryDevice(name: "Alice's iPhone", model: 'iPhone15,2'),
          ),
        ),
      )!;
      expect(e.exceptions!.single.type, 'FormatException');
      expect(e.exceptions!.single.value, isNull);
      expect(e.contexts.device!.name, isNull);
    });

    test('only navigation and lifecycle breadcrumbs survive, without data', () {
      final hint = Hint();
      expect(
        scrubBreadcrumb(
          Breadcrumb(category: 'ui.click', message: 'Save weight'),
          hint,
        ),
        isNull,
      );
      expect(
        scrubBreadcrumb(Breadcrumb(category: 'http', data: {'url': 'x'}), hint),
        isNull,
      );
      final nav = scrubBreadcrumb(
        Breadcrumb(category: 'navigation', data: {'to': '/x'}),
        hint,
      )!;
      expect(nav.data, isNull);
      expect(nav.message, isNull);
    });

    test(
      'runWithCrashReporting just runs the app without a DSN or consent',
      () async {
        var ran = 0;
        await runWithCrashReporting(
          dsn: '',
          consent: true,
          environment: 'dev',
          release: 'r',
          app: () async => ran++,
        );
        await runWithCrashReporting(
          dsn: 'https://k@o.ingest.sentry.io/1',
          consent: false,
          environment: 'dev',
          release: 'r',
          app: () async => ran++,
        );
        await runWithCrashReporting(
          dsn:
              const AppEnv(
                flavor: 'prod',
                supabaseUrl: '',
                supabaseAnonKey: '',
                sentryDsn: '__TODO_SENTRY_DSN__',
              ).hasSentry
              ? '__TODO_SENTRY_DSN__'
              : '',
          consent: true,
          environment: 'prod',
          release: 'r',
          app: () async => ran++,
        );
        expect(ran, 3);
        expect(Sentry.isEnabled, isFalse);
      },
    );
  });

  test(
    'no analytics call passes a value: every track() call site uses literals or flags',
    () {
      // A cheap guard that nobody wires a variable carrying data into track().
      final bad = <String>[];
      for (final f in Directory('lib').listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.dart')) continue;
        if (f.path.contains('core/analytics')) continue;
        for (final (i, l) in f.readAsLinesSync().indexed) {
          if (l.contains('.track(') &&
              RegExp(r'\b(email|name|amount|weight)\b').hasMatch(l)) {
            bad.add('${f.path}:${i + 1}');
          }
        }
      }
      expect(bad, isEmpty);
    },
  );
}
