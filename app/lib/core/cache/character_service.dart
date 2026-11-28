import 'package:supabase_flutter/supabase_flutter.dart';

import 'quests_service.dart' show ServiceFailure;

/// The few things a person chooses about their character after the Prologue. Everything derived (class
/// ranks, achievements, patch notes) is written by the server; the database refuses a main class that is
/// not earned or a title that is not unlocked.
abstract class CharacterService {
  Future<void> setMainClass(String? classId);
  Future<void> setDisplayedTitle(String? titleId);

  /// Marks a patch note as opened (the server keeps the first time only).
  Future<void> openPatchNote(String weekStart);
}

class SupabaseCharacterService implements CharacterService {
  SupabaseCharacterService(this._client);
  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  Future<void> _guard(Future<void> Function() run, String refused) async {
    try {
      await run();
    } on PostgrestException catch (e) {
      throw ServiceFailure(
        e.code == '23514'
            ? refused
            : 'Could not save. Check your connection and try again.',
      );
    }
  }

  @override
  Future<void> setMainClass(String? classId) => _guard(
    () => _client
        .from('profiles')
        .update({'main_class_id': classId})
        .eq('id', _uid),
    'You have not earned that class yet.',
  );

  @override
  Future<void> setDisplayedTitle(String? titleId) => _guard(
    () => _client
        .from('profiles')
        .update({'displayed_title': titleId})
        .eq('id', _uid),
    'That title is not unlocked yet.',
  );

  @override
  Future<void> openPatchNote(String weekStart) => _guard(
    () => _client
        .from('patch_notes')
        .update({'opened_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', _uid)
        .eq('week_start', weekStart)
        .isFilter('opened_at', null),
    'That patch note could not be opened.',
  );
}
