import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/features/inn/inn_logic.dart';

InnStay stay(String a, String b) => InnStay(id: '$a$b', start: a, end: b);

void main() {
  test('days used counts only the 365 days ending today', () {
    expect(innDaysUsed([], '2026-11-28'), 0);
    expect(innDaysUsed([stay('2026-11-01', '2026-11-05')], '2026-11-28'), 5);
    expect(
      innDaysUsed([stay('2025-01-01', '2025-01-10')], '2026-11-28'),
      0,
      reason: 'a year ago',
    );
    // a stay straddling the start of the window counts only its part inside: window starts 2025-11-29
    expect(innDaysUsed([stay('2025-11-28', '2025-12-02')], '2026-11-28'), 4);
    expect(
      innDaysUsed([stay('2026-11-28', '2026-12-05')], '2026-11-28'),
      1,
      reason: 'a stay that runs ahead counts only up to today',
    );
  });

  test('days left and the active stay', () {
    final s = [stay('2026-11-20', '2026-11-29')];
    expect(innDaysLeft(s, '2026-11-28', 30), 30 - 9);
    expect(
      innDaysLeft([stay('2026-10-01', '2026-11-27')], '2026-11-28', 30),
      0,
      reason: 'never negative',
    );
    expect(activeStay(s, '2026-11-28')!.end, '2026-11-29');
    expect(activeStay(s, '2026-11-30'), isNull);
    expect(activeStay(s, '2026-11-19'), isNull);
    expect(s.single.days, 10);
  });

  test('day arithmetic', () {
    expect(addDays('2026-11-30', 1), '2026-12-01');
    expect(addDays('2026-01-01', -1), '2025-12-31');
    expect(isoDay(DateTime(2026, 3, 5)), '2026-03-05');
  });
}
