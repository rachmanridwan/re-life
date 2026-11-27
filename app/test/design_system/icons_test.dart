import 'package:flutter_test/flutter_test.dart';
import 'package:relife/design_system/design_system.dart';

void main() {
  test('icon set matches the canvas: 55 unique ids', () {
    expect(ReIconId.values.length, 55);
    expect(ReIconId.values.map((i) => i.id).toSet().length, 55);
  });

  test('canvas ids round-trip (int is exposed as intelligence)', () {
    expect(ReIconId.byId('int'), ReIconId.intelligence);
    expect(ReIconId.byId('nope'), isNull);
  });

  test('every icon path parses and stays inside the 24 grid', () {
    for (final icon in ReIconId.values) {
      final bounds = ReIcon.pathFor(icon).getBounds();
      expect(bounds.isEmpty, isFalse, reason: icon.id);
      expect(bounds.left, greaterThanOrEqualTo(-0.5), reason: icon.id);
      expect(bounds.top, greaterThanOrEqualTo(-0.5), reason: icon.id);
      expect(bounds.right, lessThanOrEqualTo(24.5), reason: icon.id);
      expect(bounds.bottom, lessThanOrEqualTo(24.5), reason: icon.id);
    }
  });

  test('stroke is 1.8 below 40 px and 1.5 from 40 px', () {
    expect(ReIcon.strokeFor(22), 1.8);
    expect(ReIcon.strokeFor(40), 1.5);
    expect(ReIcon.strokeFor(96), 1.5);
  });

  test('exactly six attribute icons', () {
    expect(
      ReIconId.values.where((i) => i.isAttribute).map((i) => i.id).toList(),
      ['str', 'agi', 'vit', 'int', 'dex', 'wil'],
    );
  });
}
