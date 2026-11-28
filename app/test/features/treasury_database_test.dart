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

  group('a Treasury this phone cannot unlock', () {
    test('a wrong key reads as locked, and a transient error does not', () async {
      await writeSecret();
      final wrong = TreasuryStorage(
        keys: _FixedKeys(_keyB),
        directory: () async => dir,
        background: false,
      );
      // the file was written as treasury.sqlite above; copy it to the name storage uses
      file.copySync('${dir.path}/treasury-u1.sqlite');
      final db = wrong.open('u1');
      addTearDown(db.close);
      Object? error;
      try {
        await db.select(db.trCategories).get();
      } catch (e) {
        error = e;
      }
      expect(error, isNotNull);
      expect(looksLocked(error!), isTrue);
      expect(looksLocked(StateError('disk full')), isFalse);
      expect(looksLocked(const TreasuryLocked()), isTrue);
    });

    test(
      'erasing deletes the file and its side files and forgets the key',
      () async {
        final keys = _FixedKeys(_keyA);
        final storage = TreasuryStorage(
          keys: keys,
          directory: () async => dir,
          background: false,
        );
        final db = storage.open('u1');
        await db.select(db.trCategories).get();
        await db.close();
        for (final suffix in ['-wal', '-shm']) {
          File('${dir.path}/treasury-u1.sqlite$suffix').writeAsStringSync('x');
        }
        expect(File('${dir.path}/treasury-u1.sqlite').existsSync(), isTrue);
        await storage.erase('u1');
        expect(
          Directory(
            dir.path,
          ).listSync().where((f) => f.path.contains('treasury-u1')),
          isEmpty,
        );
        expect(keys.forgotten, ['u1']);
      },
    );

    test(
      'an existing v1 file gains the bill creation day when it is opened',
      () async {
        // a v1 database: the recurring table without created_on
        final raw = sql.sqlite3.open(file.path);
        applyKey(raw, _keyA);
        raw.execute(
          'CREATE TABLE tr_categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, kind TEXT NOT NULL, archived INTEGER NOT NULL DEFAULT 0)',
        );
        raw.execute(
          'CREATE TABLE tr_recurring (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, amount INTEGER NOT NULL, day_of_month INTEGER NOT NULL, category_id INTEGER NOT NULL, method_id INTEGER, active INTEGER NOT NULL DEFAULT 1)',
        );
        raw.execute(
          "INSERT INTO tr_recurring (name, amount, day_of_month, category_id) VALUES ('Rent', 100, 5, 1)",
        );
        raw.execute('PRAGMA user_version = 1');
        raw.close();
        final db = open(_keyA);
        addTearDown(db.close);
        final bills = await db.select(db.trRecurring).get();
        expect(
          bills.single.createdOn,
          '1970-01-01',
          reason: 'an old bill counts from the start',
        );
      },
    );
  });
}

class _FixedKeys implements TreasuryKeyStore {
  _FixedKeys(this._key);
  final String _key;
  final forgotten = <String>[];
  @override
  Future<String> keyFor(String userId) async => _key;
  @override
  Future<void> forget(String userId) async => forgotten.add(userId);
}
