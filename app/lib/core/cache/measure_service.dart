import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/focus/focus_tracker.dart';

/// What the server decided about a submitted Trial.
class TrialOutcome {
  const TrialOutcome({
    required this.trial,
    required this.value,
    required this.durationS,
    required this.percentile,
    required this.vo2max,
  });
  final String trial;

  /// Reps, seconds or metres, as the SERVER measured or accepted it.
  final double value;
  final int durationS;
  final double percentile;
  final double? vo2max;
}

class TrialSubmit {
  const TrialSubmit.ok(this.outcome) : error = null, reason = null, days = null;
  const TrialSubmit.failed(this.error, {this.reason, this.days})
    : outcome = null;
  final TrialOutcome? outcome;

  /// 'cooldown' | 'rejected' | 'no_character' | 'network' | ...
  final String? error;

  /// For 'rejected': why (low_confidence, gps_gaps, ...).
  final String? reason;

  /// For 'cooldown': days until the Trial can be retaken.
  final int? days;
  bool get ok => outcome != null;
}

class FocusOutcome {
  const FocusOutcome({
    required this.verified,
    required this.actualMin,
    required this.unverifiedReason,
  });
  final bool verified;
  final double actualMin;
  final String? unverifiedReason;
}

class FocusSubmit {
  const FocusSubmit.ok(this.outcome) : error = null, reason = null;
  const FocusSubmit.failed(this.error, {this.reason}) : outcome = null;
  final FocusOutcome? outcome;
  final String? error;
  final String? reason;
  bool get ok => outcome != null;
}

/// Sends measurements to the server. The phone measures; the server re-checks and decides what counts.
/// Every submission carries a client id, so a retry after a dropped connection never counts twice.
abstract class MeasureService {
  Future<TrialSubmit> submitTrial({
    required String trial,
    required String clientId,
    num? value,
    int? durationS,
    double? confidence,
    List<List<num>>? track,
  });

  Future<FocusSubmit> submitFocus(FocusReport report, String clientId);
}

class SupabaseMeasureService implements MeasureService {
  SupabaseMeasureService(this._client);
  final SupabaseClient _client;

  @override
  Future<TrialSubmit> submitTrial({
    required String trial,
    required String clientId,
    num? value,
    int? durationS,
    double? confidence,
    List<List<num>>? track,
  }) async {
    try {
      final r = await _client.functions.invoke(
        'trial',
        body: {
          'trial': trial,
          'client_id': clientId,
          'value': ?value,
          'duration_s': ?durationS,
          'confidence': ?confidence,
          'track': ?track,
        },
      );
      final res = (r.data as Map)['result'] as Map;
      return TrialSubmit.ok(
        TrialOutcome(
          trial: res['trial'] as String,
          value: (res['value'] as num).toDouble(),
          durationS: (res['duration_s'] as num).toInt(),
          percentile: (res['percentile'] as num).toDouble(),
          vo2max: (res['vo2max'] as num?)?.toDouble(),
        ),
      );
    } on FunctionException catch (e) {
      final d = e.details;
      if (d is Map) {
        return TrialSubmit.failed(
          '${d['error']}',
          reason: d['reason'] as String?,
          days: (d['days'] as num?)?.toInt(),
        );
      }
      return TrialSubmit.failed('http_${e.status}');
    } catch (_) {
      return const TrialSubmit.failed('network');
    }
  }

  @override
  Future<FocusSubmit> submitFocus(FocusReport report, String clientId) async {
    try {
      final r = await _client.functions.invoke(
        'focus',
        body: report.toJson(clientId),
      );
      final s = (r.data as Map)['session'] as Map;
      return FocusSubmit.ok(
        FocusOutcome(
          verified: s['verified'] == true,
          actualMin: (s['actual_min'] as num).toDouble(),
          unverifiedReason: s['unverified_reason'] as String?,
        ),
      );
    } on FunctionException catch (e) {
      final d = e.details;
      if (d is Map) {
        return FocusSubmit.failed(
          '${d['error']}',
          reason: d['reason'] as String?,
        );
      }
      return FocusSubmit.failed('http_${e.status}');
    } catch (_) {
      return const FocusSubmit.failed('network');
    }
  }
}

/// A random v4 id the app makes once per attempt. Sent with the submission, so a retry after a dropped
/// connection is recognised by the server and never counts twice.
String newClientId([math.Random? random]) {
  final r = random ?? math.Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  String h(int from, int to) => b
      .sublist(from, to)
      .map((x) => x.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${h(0, 4)}-${h(4, 6)}-${h(6, 8)}-${h(8, 10)}-${h(10, 16)}';
}

/// "Now", replaceable in tests.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
