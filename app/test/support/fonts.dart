import 'dart:io';

import 'package:flutter/services.dart';

bool _loaded = false;

/// Loads the bundled fonts so widget tests lay text out with real metrics (the default test font is
/// much wider and reports overflows that do not happen on a device).
Future<void> loadAppFonts() async {
  if (_loaded) return;
  for (final f in const {
    'Inter': 'assets/fonts/Inter.ttf',
    'SpaceGrotesk': 'assets/fonts/SpaceGrotesk.ttf',
    'JetBrainsMono': 'assets/fonts/JetBrainsMono.ttf',
  }.entries) {
    final loader = FontLoader(f.key)
      ..addFont(
        Future.value(ByteData.sublistView(File(f.value).readAsBytesSync())),
      );
    await loader.load();
  }
  _loaded = true;
}
