import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relife/design_system/design_system.dart';
import 'package:relife/features/gallery/gallery_screen.dart';

void main() {
  testWidgets('gallery renders every canvas section without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: buildReTheme(), home: const GalleryScreen()),
    );
    for (final title in [
      'Component library',
      'Color tokens',
      'Type',
      'Buttons',
      'Inputs',
      'Badges and chips',
      'Progress',
      'Cards and rows',
      'Tab bar (shared component)',
    ]) {
      await tester.scrollUntilVisible(
        find.text(title),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(title), findsOneWidget);
    }
    final e = tester.takeException();
    expect(e is FlutterError ? e.toStringDeep() : e, isNull);
  });
}
