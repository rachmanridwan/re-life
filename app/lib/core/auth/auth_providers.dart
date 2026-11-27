import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../backend/backend.dart';
import '../providers.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthRepository(client.auth, ref.watch(appEnvProvider));
});

/// Session state. Without Supabase keys nobody can sign in, so this is simply false.
final signedInProvider = StreamProvider<bool>((ref) {
  if (!ref.watch(appEnvProvider).hasSupabase) return Stream.value(false);
  return ref.watch(authRepositoryProvider).signedIn;
});
