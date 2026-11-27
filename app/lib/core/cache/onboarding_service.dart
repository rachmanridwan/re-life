import 'package:supabase_flutter/supabase_flutter.dart';

/// What the server said about a Training action.
class TrainingResult {
  const TrainingResult({this.error, this.arrives, this.open = const []});
  final String? error;

  /// For an unavailable chapter: which feature switches it on ("Trials").
  final String? arrives;
  final List<int> open;
  bool get ok => error == null;
}

abstract class OnboardingService {
  Future<void> saveCharacter({
    required String name,
    required int avatarColor,
    required List<String> focusGoals,
  });
  Future<void> setTargetClass(String classId);

  /// Marks the Prologue complete. The server does it once, ever; calling again is harmless.
  Future<void> completePrologue();

  /// start | clear | skip | finish | dismiss (see supabase/functions/training).
  Future<TrainingResult> training(String action, {int? chapter});
}

class SupabaseOnboardingService implements OnboardingService {
  SupabaseOnboardingService(this._client);
  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  @override
  Future<void> saveCharacter({
    required String name,
    required int avatarColor,
    required List<String> focusGoals,
  }) async {
    try {
      await _client.from('profiles').upsert({
        'id': _uid,
        'display_name': name.trim(),
        'avatar': {'color': avatarColor},
        'focus_goals': focusGoals,
      }, onConflict: 'id');
    } on PostgrestException catch (e) {
      throw StateError(
        e.message.contains('profile_name')
            ? 'A name needs 1 to 40 characters.'
            : 'Could not save your character. Try again.',
      );
    }
  }

  @override
  Future<void> setTargetClass(String classId) async {
    try {
      await _client
          .from('profiles')
          .update({'target_class_id': classId})
          .eq('id', _uid);
    } on PostgrestException {
      throw StateError('Could not save your target class. Try again.');
    }
  }

  @override
  Future<void> completePrologue() async {
    try {
      await _client.functions.invoke('prologue', body: {'action': 'complete'});
    } on FunctionException catch (e) {
      final d = e.details;
      throw StateError(
        d is Map && d['error'] == 'no_character'
            ? 'Create your character first.'
            : 'Could not finish the Prologue. Try again.',
      );
    }
  }

  @override
  Future<TrainingResult> training(String action, {int? chapter}) async {
    try {
      await _client.functions.invoke(
        'training',
        body: {'action': action, 'chapter': ?chapter},
      );
      return const TrainingResult();
    } on FunctionException catch (e) {
      final d = e.details;
      if (d is Map) {
        return TrainingResult(
          error: '${d['error']}',
          arrives: d['arrives'] as String?,
          open: [
            for (final n in (d['open'] as List? ?? const []))
              (n as num).toInt(),
          ],
        );
      }
      return TrainingResult(error: 'http_${e.status}');
    }
  }
}
