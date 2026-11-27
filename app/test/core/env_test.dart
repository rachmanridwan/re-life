import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/config/env.dart';

void main() {
  test('placeholders and empty values are not usable Supabase config', () {
    const empty = AppEnv(flavor: 'dev', supabaseUrl: '', supabaseAnonKey: '');
    const todo = AppEnv(
      flavor: 'dev',
      supabaseUrl: '__TODO_SUPABASE_URL__',
      supabaseAnonKey: '__TODO_SUPABASE_ANON_KEY__',
    );
    expect(empty.hasSupabase, isFalse);
    expect(todo.hasSupabase, isFalse);
    expect(empty.requireSupabase, throwsStateError);
    expect(todo.requireSupabase, throwsStateError);
  });

  test('real values pass', () {
    const ok = AppEnv(
      flavor: 'prod',
      supabaseUrl: 'https://x.supabase.co',
      supabaseAnonKey: 'anon',
    );
    expect(ok.hasSupabase, isTrue);
    ok.requireSupabase();
    expect(ok.isDev, isFalse);
  });
}
