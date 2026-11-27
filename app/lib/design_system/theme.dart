import 'package:flutter/material.dart';

import 'tokens.dart';

/// App theme. Core app is light; dark onboarding screens use [ReColors.darkBase]
/// and friends directly (DECISIONS O9).
ThemeData buildReTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: ReColors.paper,
    canvasColor: ReColors.paper,
    fontFamily: ReFonts.ui,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ReColors.accent,
      brightness: Brightness.light,
      surface: ReColors.surface,
    ).copyWith(primary: ReColors.ink, onPrimary: ReColors.surface),
    splashFactory: NoSplash.splashFactory,
    highlightColor: ReColors.track.withValues(alpha: 0.5),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: ReColors.ink),
  );
}
