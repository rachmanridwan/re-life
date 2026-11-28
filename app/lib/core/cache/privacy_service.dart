import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

/// A refused or failed privacy action, in words the person can act on.
class PrivacyFailure implements Exception {
  const PrivacyFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The server wants a recent sign-in before it deletes the account (a stolen or left-open session must not be
/// able to). The person is asked to sign in again, then deletes.
class ReauthRequired implements Exception {
  const ReauthRequired();
  @override
  String toString() =>
      'For your safety, sign in again before deleting your account.';
}

/// What the server did when a source was deleted.
class SourceDeleted {
  const SourceDeleted({required this.events, required this.projected});
  final int events;
  final bool projected;
}

/// The privacy centre's server actions: export everything, delete one source, delete the account.
abstract class PrivacyService {
  /// Everything the server holds about the person, as the server sent it.
  Future<Map<String, dynamic>> exportAll();

  /// Deletes a source and what came only from it ('healthkit', 'github', 'wakatime', 'strava', 'app').
  Future<SourceDeleted> deleteSource(String kind);

  /// Deletes the account and every row of it on the server. The phone's own data is wiped by the caller.
  Future<void> deleteAccount();
}

class SupabasePrivacyService implements PrivacyService {
  SupabasePrivacyService(this._client);
  final SupabaseClient _client;

  Future<T> _run<T>(Future<T> Function() job, String failure) async {
    try {
      return await job();
    } on FunctionException {
      throw PrivacyFailure(failure);
    } catch (_) {
      throw const PrivacyFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
  }

  @override
  Future<Map<String, dynamic>> exportAll() => _run(() async {
    final r = await _client.functions.invoke('export', body: const {});
    final d = r.data;
    // A very large export may come back as text.
    final map = d is String ? jsonDecode(d) : d;
    return (map as Map).cast<String, dynamic>();
  }, 'The export could not be prepared. Try again in a moment.');

  @override
  Future<SourceDeleted> deleteSource(String kind) => _run(() async {
    final r = await _client.functions.invoke(
      'source',
      body: {'action': 'delete', 'kind': kind},
    );
    final d = (r.data as Map);
    return SourceDeleted(
      events: (d['events'] as num?)?.toInt() ?? 0,
      projected: d['projected'] == true,
    );
  }, 'That source could not be deleted. It may already be gone.');

  @override
  Future<void> deleteAccount() => _run(() async {
    await _client.functions.invoke(
      'delete-account',
      body: {'confirm': 'DELETE'},
    );
  }, 'The account could not be deleted. Nothing was removed; try again.');
}

// ---------------------------------------------------------------- export files

/// One cell of a CSV. Quotes are doubled, and a cell that starts like a formula (= + - @ or a tab) is
/// prefixed so a spreadsheet shows it as text instead of running it (CSV injection).
String csvCell(Object? v) {
  var s = v == null ? '' : (v is Map || v is List ? jsonEncode(v) : '$v');
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  return s.contains(RegExp('[",\n\r]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String csvRow(Iterable<Object?> cells) => cells.map(csvCell).join(',');

/// The activity log (every event the server holds) as a CSV, from the export document.
String activityCsv(Map<String, dynamic> export) {
  final events = ((export['tables'] as Map?)?['events'] as List? ?? const [])
      .cast<Map<String, dynamic>>();
  const cols = [
    'start_at',
    'end_at',
    'kind',
    'activity',
    'tier',
    'hold_reason',
    'proof_ref',
    'quantity',
  ];
  return [
    csvRow(cols),
    for (final e in events) csvRow([for (final c in cols) e[c]]),
  ].join('\n');
}

/// The export as files to share: the complete JSON and the activity CSV.
Map<String, String> exportFiles(Map<String, dynamic> export) => {
  'relife-export.json': const JsonEncoder.withIndent('  ').convert(export),
  'relife-activity.csv': activityCsv(export),
};
