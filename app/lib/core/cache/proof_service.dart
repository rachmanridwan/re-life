import 'package:supabase_flutter/supabase_flutter.dart';

/// Why an upgrade was refused, in words the user can act on.
class ProofFailure implements Exception {
  const ProofFailure(this.code);
  final String code;

  String get message => switch (code) {
    'bad_url' => 'That does not look like a valid https link.',
    'not_found' => 'This entry no longer exists.',
    'not_self_reported' =>
      'Only entries you typed in yourself can be upgraded, and each only once.',
    'held' => 'This entry needs a check first, so it cannot be upgraded.',
    'merged' => 'This entry was merged into a better recording.',
    _ => 'Could not attach the proof. Try again.',
  };

  @override
  String toString() => 'ProofFailure($code)';
}

abstract class ProofService {
  /// Turns a self-reported event into tier B (proof, half XP until reviewed). Links only for now.
  Future<void> attach({required String eventId, required String url});
}

class SupabaseProofService implements ProofService {
  SupabaseProofService(this._client);
  final SupabaseClient _client;

  @override
  Future<void> attach({required String eventId, required String url}) async {
    try {
      await _client.functions.invoke(
        'attach-proof',
        body: {'event_id': eventId, 'url': url},
      );
    } on FunctionException catch (e) {
      final d = e.details;
      throw ProofFailure(d is Map ? '${d['error']}' : 'http_${e.status}');
    }
  }
}
