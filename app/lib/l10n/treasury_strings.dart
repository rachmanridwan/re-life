/// Copy for Treasury.
abstract final class TreasuryStrings {
  static const title = 'Treasury';
  static const privateTag = 'Private · on device';
  static const never =
      'Treasury never affects attributes, level or class. Nothing here leaves your phone.';
  static const emptyTitle = 'Your private money tracker';
  static const emptyBody =
      'Log what you spend and earn in a few taps. It is kept encrypted on this phone, never uploaded, and never changes your stats.';
  static const addFirst = 'Log your first expense';
  static const noBudgets =
      'No budgets yet. A monthly limit per category shows how much is left.';
  static const noGoals =
      'No savings goals yet. An emergency fund shows how many months of spending it covers.';
  static const noBills =
      'No recurring bills yet. Add rent or a subscription to track paying on time.';
  static const noTransactions = 'Nothing logged this month.';
  static const scoreNeedsData = 'Not enough data yet';
  static const scoreNote =
      'Savings rate, budgets, emergency fund, bills and steadiness. Parts without data are left out.';
  static const locked =
      'Treasury is encrypted with a key that never leaves the phone it was made on. This copy came from another phone (or its key is gone), so it cannot be opened here and cannot be recovered. You can start a new, empty Treasury.';
  static const keypadMax = 'That is the largest amount Treasury can hold.';
  static String months(double m) => '${m.toStringAsFixed(1)} months';
}
