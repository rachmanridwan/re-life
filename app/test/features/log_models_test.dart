import 'package:flutter_test/flutter_test.dart';
import 'package:relife/features/log/log_models.dart';

import '../support/projection_fixture.dart';

void main() {
  final now = DateTime(2026, 11, 26, 12);

  test(
    'sleep stages become one row per night, steps one row per day',
    () async {
      final d = await loadSample();
      final days = buildLog(d, now: now);
      final rows = days.expand((x) => x.rows).toList();

      final sleepEvents = d.events.where((e) => e.kind == 'sleep').length;
      final sleepRows = rows.where((r) => r.title == 'Sleep').toList();
      expect(
        sleepEvents,
        greaterThan(sleepRows.length * 4),
        reason: 'five stage segments per night collapse',
      );
      expect(sleepRows.every((r) => r.eventIds.length == 5), isTrue);
      expect(sleepRows.first.meta, contains('in bed'));

      final stepRows = rows.where((r) => r.title == 'Steps').toList();
      expect(stepRows.length, d.events.where((e) => e.kind == 'steps').length);
    },
  );

  test(
    'merged duplicates are hidden; held events are shown and flagged',
    () async {
      final d = await loadSample();
      final rows = buildLog(d, now: now).expand((x) => x.rows).toList();
      final merged = d.events.where((e) => e.merged).map((e) => e.id).toSet();
      expect(
        merged,
        isNotEmpty,
        reason: 'the fixture contains a typed duplicate of a sensor run',
      );
      expect(rows.any((r) => r.eventIds.any(merged.contains)), isFalse);

      final held = rows.where((r) => r.held).toList();
      expect(held, isNotEmpty);
      expect(held.every((r) => r.meta.contains('·')), isTrue);
      expect(
        held.every((r) => !r.canUpgrade),
        isTrue,
        reason: 'a held entry cannot be upgraded',
      );
    },
  );

  test(
    'tier labels: Sensor, Self and Proof · in review; only plain self entries can be upgraded',
    () async {
      final d = await loadSample();
      final rows = buildLog(d, now: now).expand((x) => x.rows).toList();
      expect(
        rows.firstWhere((r) => r.title == 'Running' && r.tier == 'S').tierLabel,
        'Sensor',
      );
      final badminton = rows.firstWhere(
        (r) => r.title == 'Racket & team sports',
      );
      expect(
        (badminton.tierLabel, badminton.canUpgrade, badminton.xp),
        ('Self', true, 0),
      );
      final proof = rows.firstWhere((r) => r.tier == 'B');
      expect((proof.tierLabel, proof.canUpgrade), ('Proof · in review', false));
      expect(proof.xp, greaterThan(0), reason: 'proof earns half XP');
    },
  );

  test('filters', () async {
    final d = await loadSample();
    List<LogRowData> rows(LogFilter f, {Set<String>? skills}) => buildLog(
      d,
      filter: f,
      skills: skills,
      now: now,
    ).expand((x) => x.rows).toList();
    expect(rows(LogFilter.self).every((r) => r.tier == 'C'), isTrue);
    expect(rows(LogFilter.self), isNotEmpty);
    expect(rows(LogFilter.verified).every((r) => r.tier != 'C'), isTrue);
    expect(
      rows(LogFilter.verified).length + rows(LogFilter.self).length,
      rows(LogFilter.all).length,
    );
    expect(rows(LogFilter.body).every((r) => r.family == 'body'), isTrue);
    expect(
      rows(LogFilter.mind),
      isEmpty,
      reason: 'the sample has no mind or craft activity',
    );
    final running = rows(LogFilter.all, skills: {'running'});
    expect(running, isNotEmpty);
    expect(running.every((r) => r.skillIds.contains('running')), isTrue);
  });

  test(
    'days are newest first, labelled Today / Yesterday, and rows inside a day newest first',
    () async {
      final d = await loadSample();
      final days = buildLog(d, now: DateTime(2026, 11, 26, 23));
      for (var i = 1; i < days.length; i++) {
        expect(days[i - 1].date.isAfter(days[i].date), isTrue);
      }
      expect(days.first.label, anyOf('Today', 'Yesterday', startsWith('Wed')));
      for (final day in days) {
        for (var i = 1; i < day.rows.length; i++) {
          expect(
            day.rows[i - 1].when.isAfter(day.rows[i].when) ||
                day.rows[i - 1].when == day.rows[i].when,
            isTrue,
          );
        }
      }
    },
  );

  test('the 90-day window is honoured', () async {
    final d = await loadSample();
    final recent = buildLog(
      d,
      days: 7,
      now: now,
    ).expand((x) => x.rows).toList();
    final all = buildLog(d, now: now).expand((x) => x.rows).toList();
    expect(recent.length, lessThan(all.length));
  });

  test('dayLabel', () {
    expect(
      dayLabel(DateTime(2026, 11, 26), DateTime(2026, 11, 26, 9)),
      'Today',
    );
    expect(
      dayLabel(DateTime(2026, 11, 25), DateTime(2026, 11, 26, 9)),
      'Yesterday',
    );
    expect(
      dayLabel(DateTime(2026, 11, 20), DateTime(2026, 11, 26, 9)),
      'Fri 20 Nov',
    );
  });
}
