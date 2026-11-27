import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'db/app_database.dart';

final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromEnvironment());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});
