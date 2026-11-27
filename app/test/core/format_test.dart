import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:relife/core/cache/projection_models.dart';
import 'package:relife/core/format.dart';

import '../support/projection_fixture.dart';

void main() {
  test('one rounding rule: half rounds up, used by every attribute number', () {
    expect(
      [
        for (final v in [0.4, 0.5, 51.49, 51.5, 98.6]) displayAttr(v),
      ],
      [0, 1, 51, 52, 99],
    );
  });

  test('number formatting', () {
    expect(formatInt(18420), '18,420');
    expect(formatInt(999), '999');
    expect(formatInt(1234567.6), '1,234,568');
    expect(signed(41), '+41');
    expect(signed(-3), '-3');
    expect(formatDuration(45), '45 min');
    expect(formatDuration(438), '7h 18m');
    expect(formatDuration(120), '2h');
  });

  test('ago', () {
    final now = DateTime(2026, 11, 26, 12);
    expect(ago(now.subtract(const Duration(seconds: 20)), now), 'just now');
    expect(ago(now.subtract(const Duration(minutes: 4)), now), '4 min ago');
    expect(ago(now.subtract(const Duration(hours: 3)), now), '3 h ago');
    expect(ago(now.subtract(const Duration(days: 2)), now), '2 d ago');
  });

  test(
    'the Dart curve port agrees with the simulation golden fixture (config curve, +-1 level)',
    () async {
      final d = await loadSample();
      final golden =
          jsonDecode(
                File('../simulation/golden/golden_v1.json').readAsStringSync(),
              )
              as Map<String, dynamic>;
      int levelFor(double xp) {
        var level = 1;
        for (var l = 2; l <= 99; l++) {
          if (xp >= skillXpForLevel(d, l)) {
            level = l;
          } else {
            break;
          }
        }
        return level;
      }

      for (final arch
          in (golden['archetypes'] as Map<String, dynamic>).values) {
        final main = (arch['main_xp'] as List).cast<num>();
        var cum = 0.0;
        final cumulative = [for (final x in main) cum += x];
        for (final e in (arch['checkpoints'] as Map<String, dynamic>).entries) {
          final day = int.parse(e.key);
          expect(
            (levelFor(cumulative[day - 1]) - (e.value['skill_level'] as int))
                .abs(),
            lessThanOrEqualTo(1),
            reason: 'day $day',
          );
        }
      }
    },
  );
}
