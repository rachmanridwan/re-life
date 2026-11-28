import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' show Database;

part 'treasury_database.g.dart';

// Treasury: everything here stays on the phone (AGENTS rule 5). It is its own SQLCipher file, opened with
// a random key kept in the iOS Keychain, and it is never read by the sync, the server or any log. There is
// deliberately no server-side table for any of it. Money is whole rupiah (IDR has no minor unit in use).

class TrCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// 'expense' | 'income'
  TextColumn get kind => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

class TrMethods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

class TrTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'expense' | 'income'
  TextColumn get kind => text()();
  IntColumn get amount => integer()();
  IntColumn get categoryId => integer().references(TrCategories, #id)();
  IntColumn get methodId => integer().nullable().references(TrMethods, #id)();
  TextColumn get note => text().nullable()();

  /// Local calendar day, YYYY-MM-DD.
  TextColumn get occurredOn => text()();

  /// 'manual' now; 'auto' for the auto-logging that arrives later ("Verified" needs 80% of these).
  TextColumn get source => text().withDefault(const Constant('manual'))();
  IntColumn get recurringId => integer().nullable()();
  TextColumn get createdAt => text()();
}

class TrBudgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(TrCategories, #id)();

  /// Monthly limit.
  IntColumn get limitAmount => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {categoryId},
  ];
}

class TrGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get targetAmount => integer()();
  IntColumn get savedAmount => integer().withDefault(const Constant(0))();

  /// The emergency fund is measured in months of spending instead of a plain percentage.
  BoolColumn get emergency => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
}

class TrRecurring extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get amount => integer()();

  /// 1 to 28, so every month has the day.
  IntColumn get dayOfMonth => integer()();
  IntColumn get categoryId => integer().references(TrCategories, #id)();
  IntColumn get methodId => integer().nullable().references(TrMethods, #id)();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// One row per bill per month once it is paid.
class TrBillPayments extends Table {
  IntColumn get recurringId => integer().references(TrRecurring, #id)();

  /// YYYY-MM
  TextColumn get month => text()();
  TextColumn get paidOn => text()();
  IntColumn get transactionId => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {recurringId, month};
}

const defaultExpenseCategories = [
  'Food',
  'Transport',
  'Bills',
  'Shopping',
  'Health',
  'Fun',
  'Education',
  'Other',
];
const defaultIncomeCategories = ['Salary', 'Gift', 'Other income'];
const defaultMethods = ['Cash', 'Bank', 'E-wallet', 'Card'];

@DriftDatabase(
  tables: [
    TrCategories,
    TrMethods,
    TrTransactions,
    TrBudgets,
    TrGoals,
    TrRecurring,
    TrBillPayments,
  ],
)
class TreasuryDatabase extends _$TreasuryDatabase {
  TreasuryDatabase(super.e);

  /// Opens the encrypted Treasury file of one signed-in user. The file is `treasury-<user>.sqlite` in the
  /// app-support folder and the key is `treasury_key_<user>` in the Keychain, so a second account on the
  /// same phone gets its own, empty Treasury and cannot read the first one's.
  factory TreasuryDatabase.open(String userId, TreasuryKeyStore keys) =>
      TreasuryDatabase(
        LazyDatabase(() async {
          final dir = await getApplicationSupportDirectory();
          final key = await keys.keyFor(userId);
          return NativeDatabase.createInBackground(
            File(p.join(dir.path, 'treasury-$userId.sqlite')),
            setup: (db) => applyKey(db, key),
          );
        }),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch((b) {
        b.insertAll(trCategories, [
          for (final n in defaultExpenseCategories)
            TrCategoriesCompanion.insert(name: n, kind: 'expense'),
          for (final n in defaultIncomeCategories)
            TrCategoriesCompanion.insert(name: n, kind: 'income'),
        ]);
        b.insertAll(trMethods, [
          for (final n in defaultMethods) TrMethodsCompanion.insert(name: n),
        ]);
      });
    },
  );
}

/// Unlocks a SQLCipher database with a raw 256-bit key. Must be the first statement on the connection.
void applyKey(Database db, String hexKey) {
  assert(RegExp(r'^[0-9a-f]{64}$').hasMatch(hexKey));
  db.execute("PRAGMA key = \"x'$hexKey'\";");
  // Reading the schema fails here, not later, when the key is wrong.
  db.select('SELECT count(*) FROM sqlite_master');
}

/// Where the Treasury key lives. The key never leaves the Keychain except into this process's memory.
abstract class TreasuryKeyStore {
  /// The user's key, created on first use.
  Future<String> keyFor(String userId);

  /// Forgets the key: the encrypted file can then never be read again (erase Treasury, delete account).
  Future<void> forget(String userId);
}

class KeychainTreasuryKeys implements TreasuryKeyStore {
  KeychainTreasuryKeys([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // This device only, after the first unlock: not synced to iCloud Keychain and not restored onto
            // another phone, so the data cannot be unlocked anywhere else.
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
              synchronizable: false,
            ),
          );
  final FlutterSecureStorage _storage;

  static String _name(String userId) => 'treasury_key_$userId';

  @override
  Future<String> keyFor(String userId) async {
    final existing = await _storage.read(key: _name(userId));
    if (existing != null && RegExp(r'^[0-9a-f]{64}$').hasMatch(existing)) {
      return existing;
    }
    final r = Random.secure();
    final key = List.generate(
      32,
      (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _storage.write(key: _name(userId), value: key);
    return key;
  }

  @override
  Future<void> forget(String userId) => _storage.delete(key: _name(userId));
}
