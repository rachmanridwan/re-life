import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../legal/legal.dart';
import 'hk_point.dart';

/// What came back from one `ingest` call.
class IngestSummary {
  const IngestSummary({
    this.received = 0,
    this.stored = 0,
    this.merged = 0,
    this.held = 0,
  });
  final int received;
  final int stored;
  final int merged;
  final int held;

  IngestSummary operator +(IngestSummary o) => IngestSummary(
    received: received + o.received,
    stored: stored + o.stored,
    merged: merged + o.merged,
    held: held + o.held,
  );
}

class IngestFailure implements Exception {
  const IngestFailure(this.code);

  /// Server error code, e.g. `consent_required`, `source_not_connected`.
  final String code;
  @override
  String toString() => 'IngestFailure($code)';
}

/// Server side of the HealthKit connection: consent, the source row, uploads, disconnect.
abstract class HealthBackend {
  Future<void> recordConsent();

  /// Creates the user's `healthkit` source row if missing.
  Future<void> ensureSource();

  Future<IngestSummary> upload(List<HkPoint> points);

  /// Tells the server the sync is complete so it rebuilds skills, level and attributes now
  /// (otherwise they only refresh at the daily run). Never throws: a failed refresh is retried daily.
  Future<bool> finish();

  /// Removes the source and, by cascade, all its events (PRD §8.6).
  Future<void> disconnect();
}

class SupabaseHealthBackend implements HealthBackend {
  SupabaseHealthBackend(this._client);
  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  @override
  Future<void> recordConsent() async {
    final existing = await _client
        .from('consents')
        .select('id')
        .eq('user_id', _uid)
        .eq('kind', ConsentKind.healthkit)
        .eq('version', LegalVersions.healthkit)
        .isFilter('revoked_at', null)
        .limit(1);
    if (existing.isNotEmpty) return;
    await _client.from('consents').insert({
      'user_id': _uid,
      'kind': ConsentKind.healthkit,
      'version': LegalVersions.healthkit,
    });
  }

  @override
  Future<void> ensureSource() async {
    await _client.from('sources').upsert({
      'user_id': _uid,
      'kind': 'healthkit',
      'status': 'connected',
    }, onConflict: 'user_id,kind');
  }

  @override
  Future<IngestSummary> upload(List<HkPoint> points) async {
    final Object? data;
    try {
      final res = await _client.functions.invoke(
        'ingest',
        body: {'points': points.map((p) => p.toJson()).toList()},
      );
      data = res.data is String ? jsonDecode(res.data as String) : res.data;
    } on FunctionException catch (e) {
      final details = e.details is String
          ? jsonDecode(e.details as String)
          : e.details;
      throw IngestFailure(
        details is Map ? '${details['error']}' : 'http_${e.status}',
      );
    }
    if (data is! Map) throw const IngestFailure('bad_response');
    return IngestSummary(
      received: data['received'] as int? ?? 0,
      stored: data['stored'] as int? ?? 0,
      merged: data['merged'] as int? ?? 0,
      held: data['held'] as int? ?? 0,
    );
  }

  @override
  Future<bool> finish() async {
    try {
      final res = await _client.functions.invoke(
        'ingest',
        body: {'points': <Object>[], 'final': true},
      );
      final data = res.data is String
          ? jsonDecode(res.data as String)
          : res.data;
      return data is Map && data['projected'] == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> disconnect() async {
    await _client
        .from('sources')
        .delete()
        .eq('user_id', _uid)
        .eq('kind', 'healthkit');
    await _client
        .from('consents')
        .update({'revoked_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', _uid)
        .eq('kind', ConsentKind.healthkit)
        .isFilter('revoked_at', null);
  }
}
