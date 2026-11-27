import 'package:supabase_flutter/supabase_flutter.dart';

/// A refused or failed change, in words the user can act on.
class ServiceFailure implements Exception {
  const ServiceFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The writes a person may make to habits and to-dos. Everything derived from data (verified habit
/// checks, quest progress, linked-task closure) is written by the server only.
abstract class QuestsService {
  Future<void> createHabit({
    required String name,
    required Map<String, dynamic>? rule,
    required List<int> weekdays,
  });
  Future<void> archiveHabit(String id);
  Future<void> setManualCheck({
    required String habitId,
    required String date,
    required bool passed,
  });
  Future<void> createTodo({
    required String title,
    required String category,
    required String size,
    required String kind,
    String? skillId,
    Map<String, dynamic>? linkRule,
  });
  Future<void> setTodoDone(String id, bool done);
  Future<void> deleteTodo(String id);

  /// Asks the server to rebuild the projection now. Best effort: a failure only means the numbers
  /// catch up at the next sync.
  Future<void> refreshProjection();
}

class SupabaseQuestsService implements QuestsService {
  SupabaseQuestsService(this._client);
  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser!.id;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on PostgrestException catch (e) {
      throw ServiceFailure(_friendly(e));
    }
  }

  String _friendly(PostgrestException e) {
    final m = e.message;
    if (m.contains('todo_locked'))
      return 'That to-do can no longer be changed.';
    if (m.contains('habit_locked'))
      return 'A habit\'s check cannot be changed after it is created.';
    if (m.contains('habit_rule')) return 'That habit check is not supported.';
    if (m.contains('todo_skill'))
      return 'That skill does not belong to this category.';
    if (e.code == '42501') return 'Not allowed.';
    return 'Could not save. Check your connection and try again.';
  }

  @override
  Future<void> createHabit({
    required String name,
    required Map<String, dynamic>? rule,
    required List<int> weekdays,
  }) => _guard(
    () => _client.from('habits').insert({
      'user_id': _uid,
      'name': name.trim(),
      'verified': rule != null,
      'rule': rule,
      'weekdays': weekdays,
    }),
  );

  @override
  Future<void> archiveHabit(String id) => _guard(
    () => _client
        .from('habits')
        .update({'archived_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id),
  );

  @override
  Future<void> setManualCheck({
    required String habitId,
    required String date,
    required bool passed,
  }) => _guard(() async {
    if (passed) {
      await _client.from('habit_checks').upsert({
        'habit_id': habitId,
        'user_id': _uid,
        'date': date,
        'passed': true,
        'source': 'manual',
      }, onConflict: 'habit_id,date');
    } else {
      await _client
          .from('habit_checks')
          .delete()
          .eq('habit_id', habitId)
          .eq('date', date)
          .eq('source', 'manual');
    }
  });

  @override
  Future<void> createTodo({
    required String title,
    required String category,
    required String size,
    required String kind,
    String? skillId,
    Map<String, dynamic>? linkRule,
  }) => _guard(
    () => _client.from('todos').insert({
      'user_id': _uid,
      'title': title.trim(),
      'category': category,
      'size': size,
      'kind': kind,
      'skill_id': skillId,
      'link_rule': linkRule,
    }),
  );

  @override
  Future<void> setTodoDone(String id, bool done) =>
      // The server stamps the time; whatever is sent here is ignored.
      _guard(
        () => _client
            .from('todos')
            .update({
              'done_at': done ? DateTime.now().toUtc().toIso8601String() : null,
            })
            .eq('id', id),
      );

  @override
  Future<void> deleteTodo(String id) =>
      _guard(() => _client.from('todos').delete().eq('id', id));

  @override
  Future<void> refreshProjection() async {
    try {
      await _client.functions.invoke('refresh');
    } catch (_) {
      // ignored on purpose
    }
  }
}
