import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../providers.dart';

/// Initializes Supabase when keys are configured. Without keys the app still starts (the
/// gallery and offline shell work); the first use of [supabaseClientProvider] then fails loudly.
Future<void> initBackend(AppEnv env) async {
  if (!env.hasSupabase) return;
  await Supabase.initialize(
    url: env.supabaseUrl,
    publishableKey: env.supabaseAnonKey,
  );
}

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  ref.watch(appEnvProvider).requireSupabase();
  return Supabase.instance.client;
});
