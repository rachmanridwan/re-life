import '../../core/cache/privacy_service.dart' show csvRow;
import 'treasury_repository.dart';

/// Treasury as CSV files, made on the phone from the encrypted file. The server never sees them: the person
/// shares them wherever they choose.
Map<String, String> treasuryFiles(TreasuryData d) => {
  'relife-treasury-entries.csv': [
    csvRow([
      'date',
      'type',
      'amount_rp',
      'category',
      'paid_with',
      'note',
      'source',
    ]),
    for (final t in d.transactions)
      csvRow([
        t.occurredOn,
        t.kind,
        t.amount,
        d.categoryName(t.categoryId),
        d.methodName(t.methodId),
        t.note,
        t.source,
      ]),
  ].join('\n'),
  'relife-treasury-budgets.csv': [
    csvRow(['category', 'monthly_limit_rp']),
    for (final b in d.budgets)
      csvRow([d.categoryName(b.categoryId), b.limitAmount]),
  ].join('\n'),
  'relife-treasury-goals.csv': [
    csvRow(['name', 'target_rp', 'saved_rp', 'emergency_fund']),
    for (final g in d.goals)
      csvRow([g.name, g.targetAmount, g.savedAmount, g.emergency]),
  ].join('\n'),
  'relife-treasury-bills.csv': [
    csvRow(['name', 'amount_rp', 'due_day', 'active', 'added_on']),
    for (final b in d.bills)
      csvRow([b.name, b.amount, b.dayOfMonth, b.active, b.createdOn]),
  ].join('\n'),
};
