import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/notifications/reminders.dart';

void main() {
  group('prefs', () {
    test('round trip', () {
      const p = ReminderPrefs(
        daily: TimeOfDay(hour: 7, minute: 5),
        patchNotes: true,
      );
      expect(p.encode(), 'd=07:05;p=1');
      final q = ReminderPrefs.decode(p.encode());
      expect([q.daily!.hour, q.daily!.minute, q.patchNotes], [7, 5, true]);
      expect(
        ReminderPrefs.decode(const ReminderPrefs().encode()).daily,
        isNull,
      );
    });
    test('garbage and nothing decode to everything off', () {
      for (final s in [null, '', 'x', 'd=25:99;p=2', 'd=;p', '==']) {
        final p = ReminderPrefs.decode(s);
        expect([p.daily, p.patchNotes], [null, false], reason: '$s');
      }
    });
    test('copyWith clears the daily time on request', () {
      const p = ReminderPrefs(
        daily: TimeOfDay(hour: 8, minute: 0),
        patchNotes: true,
      );
      expect(p.copyWith(clearDaily: true).daily, isNull);
      expect(p.copyWith(clearDaily: true).patchNotes, isTrue);
    });
  });

  group('when the next reminder fires', () {
    test('daily: later today, or tomorrow if the time has passed', () {
      final now = DateTime(2026, 11, 28, 18, 0);
      expect(nextDailyAt(now, 20, 30), DateTime(2026, 11, 28, 20, 30));
      expect(nextDailyAt(now, 8, 0), DateTime(2026, 11, 29, 8, 0));
      expect(
        nextDailyAt(now, 18, 0),
        DateTime(2026, 11, 29, 18, 0),
        reason: 'the exact minute is already past',
      );
    });
    test('weekly: the coming Tuesday at 09:00, never in the past', () {
      expect(
        nextWeekdayAt(DateTime(2026, 11, 28, 10), DateTime.tuesday, 9, 0),
        DateTime(2026, 12, 1, 9, 0),
      ); // a Saturday
      expect(
        nextWeekdayAt(DateTime(2026, 12, 1, 8), DateTime.tuesday, 9, 0),
        DateTime(2026, 12, 1, 9, 0),
      ); // Tuesday morning
      expect(
        nextWeekdayAt(DateTime(2026, 12, 1, 9, 30), DateTime.tuesday, 9, 0),
        DateTime(2026, 12, 8, 9, 0),
      ); // Tuesday after
      expect(
        nextWeekdayAt(DateTime(2026, 12, 2, 9), DateTime.tuesday, 9, 0),
        DateTime(2026, 12, 8, 9, 0),
      ); // Wednesday
    });
    test('across a month and year end', () {
      expect(
        nextWeekdayAt(DateTime(2026, 12, 30, 12), DateTime.tuesday, 9, 0),
        DateTime(2027, 1, 5, 9, 0),
      );
    });
  });
}
