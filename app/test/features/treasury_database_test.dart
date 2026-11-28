import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/features/treasury/treasury_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

const _keyA =
    'a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90';
const _keyB =
    'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';
const _secret = 'landlord-deposit-for-flat-12B';

void main() {
  late Directory dir;
  late File file;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('treasury_test');
    file = File('${dir.path}/treasury.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  TreasuryDatabase open(String key) =>
      TreasuryDatabase(NativeDatabase(file, setup: (db) => applyKey(db, key)));

  Future<void> writeSecret() async {
    final db = open(_keyA);
    final cat = await db.select(db.trCategories).get();
    await db
        .into(db.trTransactions)
        .insert(
          TrTransactionsCompanion.insert(
            kind: 'expense',
            amount: 1234567,
            categoryId: cat.first.id,
            occurredOn: '2026-11-28',
            createdAt: '2026-11-28T00:00:00Z',
            note: const Value(_secret),
          ),
        );
    await db.close();
  }

  group('Treasury storage (ROADMAP M8 accept)', () {
    test('the data is unreadable from the file without the key', () async {
      await writeSecret();

      // 1. a plain SQLite open cannot even read the schema
      final plain = sql.sqlite3.open(file.path);
      addTearDown(plain.close);
      expect(
        () => plain.select('SELECT count(*) FROM sqlite_master'),
        throwsA(isA<sql.SqliteException>()),
      );

      // 2. a wrong key cannot either
      final wrong = sql.sqlite3.open(file.path);
      addTearDown(wrong.close);
      expect(() => applyKey(wrong, _keyB), throwsA(isA<sql.SqliteException>()));

      // 3. neither the text nor the SQLite header is in the bytes
      final bytes = file.readAsBytesSync();
      expect(String.fromCharCodes(bytes).contains(_secret), isFalse);
      expect(String.fromCharCodes(bytes).contains('SQLite format 3'), isFalse);
      expect(String.fromCharCodes(bytes).contains('expense'), isFalse);
      expect(String.fromCharCodes(bytes).contains('Food'), isFalse);

      // 4. the right key reads it back
      final db = open(_keyA);
      addTearDown(db.close);
      final rows = await db.select(db.trTransactions).get();
      expect(rows.single.note, _secret);
      expect(rows.single.amount, 1234567);
    });

    test(
      'a new Treasury starts with default categories and payment methods',
      () async {
        final db = open(_keyA);
        addTearDown(db.close);
        final cats = await db.select(db.trCategories).get();
        expect(
          cats.where((c) => c.kind == 'expense').map((c) => c.name),
          defaultExpenseCategories,
        );
        expect(
          cats.where((c) => c.kind == 'income').map((c) => c.name),
          defaultIncomeCategories,
        );
        expect(
          (await db.select(db.trMethods).get()).map((m) => m.name),
          defaultMethods,
        );
      },
    );

    test('the engine is SQLCipher, so the key really encrypts', () {
      final db = sql.sqlite3.openInMemory();
      addTearDown(db.close);
      expect(db.select('PRAGMA cipher_version'), isNotEmpty);
    });
  });

  group('Keychain key store', () {
    test(
      'creates a 256-bit key once, per user, and forgets it on request',
      () async {
        FlutterSecureStorage.setMockInitialValues({});
        final keys = KeychainTreasuryKeys();
        final a = await keys.keyFor('user-a');
        expect(a, matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(
          await keys.keyFor('user-a'),
          a,
          reason: 'the same key every time',
        );
        final b = await keys.keyFor('user-b');
        expect(b, isNot(a), reason: 'each account has its own key');
        await keys.forget('user-a');
        expect(
          await keys.keyFor('user-a'),
          isNot(a),
          reason: 'a forgotten key is gone for good',
        );
      },
    );

    test('a corrupted stored value is replaced, not used', () async {
      FlutterSecureStorage.setMockInitialValues({
        'treasury_key_u': 'not-a-key',
      });
      final k = await KeychainTreasuryKeys().keyFor('u');
      expect(k, matches(RegExp(r'^[0-9a-f]{64}$')));
    });
  });
}
