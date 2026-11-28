import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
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

  /// The day the bill was added. A bill counts from its first due date on or after this day, so adding rent
  /// on the 28th does not make this month's 5th a missed payment.
  TextColumn get createdOn =>
      text().withDefault(const Constant('1970-01-01'))();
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

  @override
  int get schemaVersion => 2;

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
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(trRecurring, trRecurring.createdOn);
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

/// The file a person's Treasury cannot be opened with the key this phone has: it was backed up from another
/// phone (the key never travels), or the Keychain item is gone. The data cannot be recovered.
class TreasuryLocked implements Exception {
  const TreasuryLocked();
  @override
  String toString() =>
      'This Treasury was locked on another phone and cannot be opened here.';
}

/// SQLite's "file is not a database" (code 26) is what a wrong key looks like.
bool looksLocked(Object e) {
  if (e is TreasuryLocked) return true;
  final t = e.toString().toLowerCase();
  return t.contains('not a database') ||
      t.contains('code 26') ||
      t.contains('sqlite_notadb');
}

/// Where Treasury files live and how they are opened, erased and kept out of backups.
class TreasuryStorage {
  TreasuryStorage({
    required this.keys,
    Future<Directory> Function()? directory,
    this.background = true,
  }) : _directory = directory ?? getApplicationSupportDirectory;
  final TreasuryKeyStore keys;
  final Future<Directory> Function() _directory;

  /// Open on a background isolate (the app). Tests open in the foreground.
  final bool background;

  static const _channel = MethodChannel('relife/files');

  Future<File> fileFor(String userId) async =>
      File(p.join((await _directory()).path, 'treasury-$userId.sqlite'));

  /// Opens one signed-in user's encrypted Treasury. The file is `treasury-<user>.sqlite` and the key is
  /// `treasury_key_<user>` in the Keychain, so a second account on the same phone gets its own, empty Treasury.
  TreasuryDatabase open(String userId) => TreasuryDatabase(
    LazyDatabase(() async {
      final file = await fileFor(userId);
      final key = await keys.keyFor(userId);
      void setup(dynamic db) => applyKey(db as Database, key);
      return background
          ? NativeDatabase.createInBackground(file, setup: setup)
          : NativeDatabase(file, setup: setup);
    }),
  );

  /// Deletes the file (and SQLite's side files) and forgets the key. Used to start a new Treasury when the old
  /// one can no longer be opened, and by "erase Treasury" and "delete account" (M9).
  Future<void> erase(String userId) async {
    final file = await fileFor(userId);
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File('${file.path}$suffix');
      if (await f.exists()) await f.delete();
    }
    await keys.forget(userId);
  }

  /// A backed-up copy could never be read on another phone (the key stays here), so keep the file out of
  /// iCloud backups. Best effort: it only matters on iOS.
  Future<void> keepOutOfBackups(String userId) async {
    try {
      await _channel.invokeMethod<void>(
        'excludeFromBackup',
        (await fileFor(userId)).path,
      );
    } on MissingPluginException {
      // not iOS (tests): nothing to exclude
    } on PlatformException {
      // a file that does not exist yet: tried again at the next load
    }
  }
}
