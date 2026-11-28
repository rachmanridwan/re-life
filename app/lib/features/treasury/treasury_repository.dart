import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/cache/projection_providers.dart' show currentUserIdProvider;
import 'treasury_database.dart';
import 'treasury_logic.dart';

/// A refused change, in words the person can act on.
class TreasuryFailure implements Exception {
  const TreasuryFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Everything Treasury shows, read from the encrypted file in one go (a person's Treasury is small).
class TreasuryData {
  const TreasuryData({
    required this.categories,
    required this.methods,
    required this.transactions,
    required this.budgets,
    required this.goals,
    required this.bills,
    required this.payments,
  });
  final List<TrCategory> categories;
  final List<TrMethod> methods;
  final List<TrTransaction> transactions;
  final List<TrBudget> budgets;
  final List<TrGoal> goals;
  final List<TrRecurringData> bills;
  final List<TrBillPayment> payments;

  String categoryName(int id) =>
      categories.where((c) => c.id == id).firstOrNull?.name ?? 'Other';
  String? methodName(int? id) =>
      id == null ? null : methods.where((m) => m.id == id).firstOrNull?.name;
  List<TrCategory> categoriesOf(String kind) =>
      categories.where((c) => c.kind == kind && !c.archived).toList();

  bool get isEmpty =>
      transactions.isEmpty && budgets.isEmpty && goals.isEmpty && bills.isEmpty;
}

const maxAmount =
    999999999999; // under a trillion rupiah: far beyond any real entry, safe in an int column

class TreasuryRepository {
  TreasuryRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final TreasuryDatabase _db;
  final DateTime Function() _now;

  String get today => dayString(_now());

  Future<TreasuryData> load() async => TreasuryData(
    categories: await (_db.select(
      _db.trCategories,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get(),
    methods: await (_db.select(
      _db.trMethods,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get(),
    transactions:
        await (_db.select(_db.trTransactions)..orderBy([
              (t) => OrderingTerm.desc(t.occurredOn),
              (t) => OrderingTerm.desc(t.id),
            ]))
            .get(),
    budgets: await _db.select(_db.trBudgets).get(),
    goals: await (_db.select(
      _db.trGoals,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get(),
    bills: await (_db.select(
      _db.trRecurring,
    )..orderBy([(t) => OrderingTerm.asc(t.dayOfMonth)])).get(),
    payments: await _db.select(_db.trBillPayments).get(),
  );

  // ---------------------------------------------------------------- checks

  void _amount(int amount) {
    if (amount <= 0) throw const TreasuryFailure('Enter an amount above zero.');
    if (amount > maxAmount)
      throw const TreasuryFailure('That amount is too large.');
  }

  String _name(String name) {
    final n = name.trim();
    if (n.isEmpty || n.length > 40)
      throw const TreasuryFailure('A name needs 1 to 40 characters.');
    return n;
  }

  String _day(String day) {
    final d = DateTime.tryParse(day);
    if (d == null || dayString(d) != day)
      throw const TreasuryFailure('That date is not valid.');
    if (day.compareTo(today) > 0)
      throw const TreasuryFailure('Treasury cannot log the future.');
    return day;
  }

  // ---------------------------------------------------------------- transactions

  Future<int> addTransaction({
    required String kind,
    required int amount,
    required int categoryId,
    int? methodId,
    String? note,
    String? day,
  }) async {
    _amount(amount);
    if (kind != 'expense' && kind != 'income')
      throw const TreasuryFailure('Choose expense or income.');
    final cat = await (_db.select(
      _db.trCategories,
    )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
    if (cat == null || cat.kind != kind)
      throw const TreasuryFailure('Choose a category.');
    final n = note?.trim();
    if (n != null && n.length > 200)
      throw const TreasuryFailure('Keep the note under 200 characters.');
    return _db
        .into(_db.trTransactions)
        .insert(
          TrTransactionsCompanion.insert(
            kind: kind,
            amount: amount,
            categoryId: categoryId,
            methodId: Value(methodId),
            note: Value(n == null || n.isEmpty ? null : n),
            occurredOn: _day(day ?? today),
            createdAt: _now().toUtc().toIso8601String(),
          ),
        );
  }

  Future<void> updateTransaction(
    int id, {
    required String kind,
    required int amount,
    required int categoryId,
    int? methodId,
    String? note,
    required String day,
  }) async {
    _amount(amount);
    final cat = await (_db.select(
      _db.trCategories,
    )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
    if (cat == null || cat.kind != kind)
      throw const TreasuryFailure('Choose a category.');
    final n = note?.trim();
    await (_db.update(_db.trTransactions)..where((t) => t.id.equals(id))).write(
      TrTransactionsCompanion(
        kind: Value(kind),
        amount: Value(amount),
        categoryId: Value(categoryId),
        methodId: Value(methodId),
        note: Value(n == null || n.isEmpty ? null : n),
        occurredOn: Value(_day(day)),
      ),
    );
  }

  Future<void> deleteTransaction(int id) async {
    await (_db.delete(
      _db.trBillPayments,
    )..where((p) => p.transactionId.equals(id))).go();
    await (_db.delete(_db.trTransactions)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------- budgets

  Future<void> setBudget(int categoryId, int limit) async {
    _amount(limit);
    final cat = await (_db.select(
      _db.trCategories,
    )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
    if (cat == null || cat.kind != 'expense')
      throw const TreasuryFailure('Budgets are for expense categories.');
    await _db
        .into(_db.trBudgets)
        .insert(
          TrBudgetsCompanion.insert(categoryId: categoryId, limitAmount: limit),
          onConflict: DoUpdate(
            (_) => TrBudgetsCompanion(limitAmount: Value(limit)),
            target: [_db.trBudgets.categoryId],
          ),
        );
  }

  Future<void> deleteBudget(int categoryId) => (_db.delete(
    _db.trBudgets,
  )..where((b) => b.categoryId.equals(categoryId))).go();

  // ---------------------------------------------------------------- goals

  Future<void> addGoal({
    required String name,
    required int target,
    bool emergency = false,
    int saved = 0,
  }) async {
    final n = _name(name);
    _amount(target);
    if (saved < 0 || saved > maxAmount)
      throw const TreasuryFailure('That amount is not valid.');
    await _db.transaction(() async {
      // one emergency fund: making a new one replaces the flag on the old one
      if (emergency) {
        await (_db.update(
          _db.trGoals,
        )).write(const TrGoalsCompanion(emergency: Value(false)));
      }
      await _db
          .into(_db.trGoals)
          .insert(
            TrGoalsCompanion.insert(
              name: n,
              targetAmount: target,
              savedAmount: Value(saved),
              emergency: Value(emergency),
              createdAt: _now().toUtc().toIso8601String(),
            ),
          );
    });
  }

  /// Adds (or, with a negative delta, takes out) savings. The saved amount never goes below zero.
  Future<void> adjustGoal(int id, int delta) async {
    final g = await (_db.select(
      _db.trGoals,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (g == null) return;
    final next = (g.savedAmount + delta).clamp(0, maxAmount);
    await (_db.update(_db.trGoals)..where((x) => x.id.equals(id))).write(
      TrGoalsCompanion(savedAmount: Value(next)),
    );
  }

  Future<void> deleteGoal(int id) =>
      (_db.delete(_db.trGoals)..where((g) => g.id.equals(id))).go();

  // ---------------------------------------------------------------- bills

  Future<void> addBill({
    required String name,
    required int amount,
    required int dayOfMonth,
    required int categoryId,
    int? methodId,
    String? createdOn,
  }) async {
    final n = _name(name);
    _amount(amount);
    if (dayOfMonth < 1 || dayOfMonth > 28)
      throw const TreasuryFailure('Pick a day from 1 to 28.');
    await _db
        .into(_db.trRecurring)
        .insert(
          TrRecurringCompanion.insert(
            name: n,
            amount: amount,
            dayOfMonth: dayOfMonth,
            categoryId: categoryId,
            methodId: Value(methodId),
            createdOn: Value(_day(createdOn ?? today)),
          ),
        );
  }

  Future<void> deleteBill(int id) async {
    await (_db.delete(
      _db.trBillPayments,
    )..where((p) => p.recurringId.equals(id))).go();
    await (_db.delete(_db.trRecurring)..where((b) => b.id.equals(id))).go();
  }

  /// Marks this month's bill as paid today and logs it as an expense.
  Future<void> payBill(int id, {String? on}) async {
    final b = await (_db.select(
      _db.trRecurring,
    )..where((x) => x.id.equals(id))).getSingleOrNull();
    if (b == null) return;
    final day = on ?? today;
    final month = monthOf(day);
    final existing =
        await (_db.select(_db.trBillPayments)
              ..where((p) => p.recurringId.equals(id) & p.month.equals(month)))
            .getSingleOrNull();
    if (existing != null) return; // a double tap pays once
    await _db.transaction(() async {
      final txId = await _db
          .into(_db.trTransactions)
          .insert(
            TrTransactionsCompanion.insert(
              kind: 'expense',
              amount: b.amount,
              categoryId: b.categoryId,
              methodId: Value(b.methodId),
              note: Value(b.name),
              occurredOn: _day(day),
              createdAt: _now().toUtc().toIso8601String(),
              recurringId: Value(b.id),
            ),
          );
      await _db
          .into(_db.trBillPayments)
          .insert(
            TrBillPaymentsCompanion.insert(
              recurringId: id,
              month: month,
              paidOn: day,
              transactionId: Value(txId),
            ),
          );
    });
  }
}

// ---------------------------------------------------------------- providers

final treasuryKeyStoreProvider = Provider<TreasuryKeyStore>(
  (_) => KeychainTreasuryKeys(),
);

final treasuryStorageProvider = Provider<TreasuryStorage>(
  (ref) => TreasuryStorage(keys: ref.watch(treasuryKeyStoreProvider)),
);

/// The signed-in person's encrypted Treasury file, or null when signed out. Closed when the account changes.
final treasuryDatabaseProvider = Provider<TreasuryDatabase?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return null;
  final db = ref.watch(treasuryStorageProvider).open(uid);
  ref.onDispose(db.close);
  return db;
});

final treasuryRepositoryProvider = Provider<TreasuryRepository?>((ref) {
  final db = ref.watch(treasuryDatabaseProvider);
  return db == null ? null : TreasuryRepository(db);
});

class TreasuryController extends AsyncNotifier<TreasuryData?> {
  @override
  Future<TreasuryData?> build() async {
    final repo = ref.watch(treasuryRepositoryProvider);
    if (repo == null) return null;
    try {
      final data = await repo.load();
      final uid = ref.read(currentUserIdProvider);
      if (uid != null)
        await ref.read(treasuryStorageProvider).keepOutOfBackups(uid);
      return data;
    } catch (e) {
      // A file this phone cannot unlock is a state of its own, not a failure to retry.
      if (looksLocked(e)) throw const TreasuryLocked();
      rethrow;
    }
  }

  /// Runs a change and reloads. Failures reach the caller as [TreasuryFailure].
  Future<T> change<T>(Future<T> Function(TreasuryRepository repo) job) async {
    final repo = ref.read(treasuryRepositoryProvider);
    if (repo == null) throw const TreasuryFailure('Sign in to use Treasury.');
    final out = await job(repo);
    state = AsyncData(await repo.load());
    return out;
  }

  /// Deletes the Treasury this phone cannot open (and its key) and starts an empty one.
  Future<void> startOver() async {
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) return;
    // Close the connection first and wait for it: a file that is still open can be left behind. (A file that
    // never opened, the locked case, may refuse to close; that is fine.)
    try {
      await ref.read(treasuryDatabaseProvider)?.close();
    } catch (_) {}
    ref.invalidate(treasuryDatabaseProvider);
    await ref.read(treasuryStorageProvider).erase(uid);
    ref.invalidate(treasuryRepositoryProvider);
    ref.invalidateSelf();
    await future;
  }
}

/// A Treasury that cannot be unlocked is not retried (Riverpod 3 retries a throwing provider by default):
/// trying again can never succeed, and the person has to be told. Other failures retry a few times.
final treasuryProvider =
    AsyncNotifierProvider<TreasuryController, TreasuryData?>(
      TreasuryController.new,
      retry: (count, error) => error is TreasuryLocked || count >= 3
          ? null
          : Duration(seconds: count + 1),
    );
