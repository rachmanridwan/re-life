import 'package:sentry_flutter/sentry_flutter.dart';

// Crash reporting (Sentry), only when there is a DSN and the person allowed it. It is set up so it cannot carry
// personal data: no default PII, no screenshots, no view hierarchy, no HTTP bodies, few breadcrumbs, and a
// scrubber that removes the user, the request and anything an error message might hold.

const _maxMessage = 200;

String _shape(String text) {
  // A message may have been built from data; keep only a short, number-free shape of it.
  final shape = text
      .replaceAll(RegExp(r'\S+@\S+'), '<email>')
      .replaceAll(RegExp(r'\d+(\.\d+)?'), '#');
  return shape.length > _maxMessage ? shape.substring(0, _maxMessage) : shape;
}

/// Removes what must never leave the phone from an event. Pure, so it is tested. (`copyWith(user: null)` keeps
/// the old value, so this works on the JSON form, where a field is really removed.)
SentryEvent? scrubEvent(SentryEvent event) {
  final j = event.toJson();
  for (final k in const ['user', 'request', 'server_name', 'extra']) {
    j.remove(k);
  }
  // A free-form message may hold anything; keep only its shape: no digits, no words that look like an email.
  final msg = j['message'];
  if (msg is Map) {
    j['message'] = {'formatted': _shape('${msg['formatted'] ?? ''}')};
  }
  // Error texts are often built from data ("could not parse 72.5", a name, an email): keep the type and the
  // stack trace, drop the text. That is enough to count crashes and find the line.
  final ex = j['exception'];
  if (ex is Map && ex['values'] is List) {
    for (final v in ex['values'] as List) {
      if (v is Map) v.remove('value');
    }
  }
  // The phone's name is often the owner's name.
  final ctx = j['contexts'];
  if (ctx is Map && ctx['device'] is Map) {
    (ctx['device'] as Map).remove('name');
  }
  return SentryEvent.fromJson(j);
}

Breadcrumb? scrubBreadcrumb(Breadcrumb? b, Hint hint) {
  if (b == null) return null;
  // Navigation and lifecycle only: no taps on labelled controls, no HTTP, no logs that could hold values.
  const keep = {'navigation', 'app.lifecycle', 'system'};
  if (!keep.contains(b.category) && b.type != 'navigation') return null;
  return Breadcrumb(
    timestamp: b.timestamp,
    category: b.category,
    type: b.type,
    level: b.level,
  ); // no message, no data
}

/// Starts Sentry and then runs the app inside it. Without a DSN or consent the app just runs.
Future<void> runWithCrashReporting({
  required String dsn,
  required bool consent,
  required String environment,
  required String release,
  required Future<void> Function() app,
}) async {
  if (dsn.isEmpty || !consent) return app();
  await SentryFlutter.init((o) {
    o.dsn = dsn;
    o.environment = environment;
    o.release = release;
    o.sendDefaultPii = false;
    o.attachScreenshot = false;
    o.captureFailedRequests = false;
    o.maxBreadcrumbs = 20;
    o.tracesSampleRate =
        0; // crashes and sessions only: "crash-free sessions" is the number we need
    o.enableAutoSessionTracking = true;
    o.beforeSend = (event, hint) => scrubEvent(event);
    o.beforeBreadcrumb = scrubBreadcrumb;
  }, appRunner: app);
}

Future<void> stopCrashReporting() => Sentry.close();
