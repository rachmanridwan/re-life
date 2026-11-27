import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/db/app_database.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('local meta stores and overwrites values', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await db.getMeta('cursor'), isNull);
    await db.setMeta('cursor', '1');
    await db.setMeta('cursor', '2');
    expect(await db.getMeta('cursor'), '2');
  });

  test(
    'the native engine is SQLCipher (DECISIONS #30), needed for Treasury in M8',
    () {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);
      final rows = db.select('PRAGMA cipher_version');
      expect(
        rows,
        isNotEmpty,
        reason: 'PRAGMA cipher_version is empty: plain SQLite is loaded',
      );
      expect(rows.first.values.first, isNotNull);
    },
  );
}
