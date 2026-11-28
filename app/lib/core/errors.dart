import 'package:flutter_riverpod/misc.dart' show ProviderException;

import 'auth/auth_repository.dart';
import 'cache/quests_service.dart' show ServiceFailure;
import 'health/health_backend.dart';

/// Turns an exception into text that is safe to show. Never includes request payloads (health
/// data must not leak into UI error strings or logs).
String describeError(
  Object e, {
  String fallback = 'Something went wrong. Try again.',
}) {
  return switch (e) {
    // Riverpod 3 wraps an exception thrown inside a provider (e.g. missing Supabase keys).
    ProviderException(:final exception) => describeError(
      exception,
      fallback: fallback,
    ),
    AuthFailure() => e.message,
    StateError() => e.message,
    ServiceFailure() => e.message,
    IngestFailure(code: 'consent_required') =>
      'Health consent is missing. Connect Apple Health again.',
    IngestFailure(code: 'source_not_connected') =>
      'Apple Health is not connected yet. Connect it first.',
    _ => fallback,
  };
}
