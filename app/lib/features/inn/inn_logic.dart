import '../../core/cache/projection_models.dart';

/// How many Inn days fall in the 365 days ending [today], like the server's own check.
int innDaysUsed(Iterable<InnStay> stays, String today) {
  final end = DateTime.parse(today);
  final from = end.subtract(const Duration(days: 364));
  var used = 0;
  for (final s in stays) {
    final a = DateTime.parse(s.start);
    final b = DateTime.parse(s.end);
    final lo = a.isAfter(from) ? a : from;
    final hi = b.isBefore(end) ? b : end;
    if (!hi.isBefore(lo)) used += hi.difference(lo).inDays + 1;
  }
  return used;
}

/// The stay that covers [today], if any.
InnStay? activeStay(Iterable<InnStay> stays, String today) {
  for (final s in stays) {
    if (s.covers(today)) return s;
  }
  return null;
}

/// The largest stay that can still be started today: what is left of the year's allowance.
int innDaysLeft(Iterable<InnStay> stays, String today, int perYear) =>
    (perYear - innDaysUsed(stays, today)).clamp(0, perYear);

String isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String addDays(String day, int n) =>
    isoDay(DateTime.parse(day).add(Duration(days: n)));
