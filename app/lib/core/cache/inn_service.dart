import 'package:supabase_flutter/supabase_flutter.dart';

import 'quests_service.dart' show ServiceFailure;

/// Rest (Inn) stays. The database checks the limits from the active rules (minimum length, days per year);
/// this only turns its refusals into words.
abstract class InnService {
  Future<void> start({required String startDay, required int days});

  /// Ends a stay: the days up to yesterday stay as rest, today and after are normal days. A stay that has not
  /// started yet is simply removed.
  Future<void> endNow({
    required String id,
    required String startDay,
    required String today,
  });
}

class SupabaseInnService implements InnService {
  SupabaseInnService(this._client);
  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } on PostgrestException catch (e) {
      final m = e.message;
      if (m.contains('inn_min_stay'))
        throw const ServiceFailure(
          'A stay has to last at least the minimum number of days.',
        );
      if (m.contains('inn_year_limit'))
        throw const ServiceFailure(
          'That would use more rest days than the year allows.',
        );
      throw const ServiceFailure(
        'Could not save. Check your connection and try again.',
      );
    }
  }

  @override
  Future<void> start({
    required String startDay,
    required int days,
  }) => _guard(() async {
    final end = DateTime.parse(startDay).add(Duration(days: days - 1));
    final endDay =
        '${end.year.toString().padLeft(4, '0')}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}';
    await _client.from('inn_stays').insert({
      'user_id': _uid,
      'start_date': startDay,
      'end_date': endDay,
    });
  });

  @override
  Future<void> endNow({
    required String id,
    required String startDay,
    required String today,
  }) => _guard(() async {
    if (startDay.compareTo(today) >= 0) {
      await _client.from('inn_stays').delete().eq('id', id);
      return;
    }
    final y = DateTime.parse(today).subtract(const Duration(days: 1));
    final yesterday =
        '${y.year.toString().padLeft(4, '0')}-${y.month.toString().padLeft(2, '0')}-${y.day.toString().padLeft(2, '0')}';
    await _client
        .from('inn_stays')
        .update({'end_date': yesterday})
        .eq('id', id);
  });
}
