import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Small key/value store for local-only metadata (e.g. last sync cursor).
/// The real cache tables (events, projections) arrive with M1–M3.
class LocalMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [LocalMeta])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the app database in the app's documents directory.
  /// Treasury uses its own encrypted file (M8), never this one.
  factory AppDatabase.open() => AppDatabase(
    LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(
        File(p.join(dir.path, 'relife.sqlite')),
      );
    }),
  );

  @override
  int get schemaVersion => 1;

  Future<String?> getMeta(String key) async => (await (select(
    localMeta,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setMeta(String key, String value) => into(
    localMeta,
  ).insertOnConflictUpdate(LocalMetaData(key: key, value: value));
}
