import 'package:flutter/painting.dart';

/// Design tokens from design/README.md and the inline markup of the canvas
/// screens (the markup is the spec). Do not hard-code colors elsewhere.
abstract final class ReColors {
  // Core
  static const ink = Color(0xFF111113);
  static const paper = Color(0xFFF5F5F2);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE4E4E0);
  static const borderStrong = Color(0xFFD4D4CF); // secondary button, inputs
  static const borderDashed = Color(0xFFC8C8C2); // "target" chip
  static const track = Color(0xFFECECE8); // progress track, disabled fill
  static const muted = Color(0xFF5E5E66);
  static const subtle = Color(0xFF8A8A92); // disabled text
  static const tabInactive = Color(0xFF6B6B73);

  // Accent (measured stats, links)
  static const accent = Color(0xFF4338CA);
  static const accentTint = Color(0xFFEEF0FF);
  static const accentTintSoft = Color(0xFFF2F3FF);
  static const accentText = Color(0xFF3730A3);

  // Earned stats
  static const earned = Color(0xFF0F766E);
  static const earnedTint = Color(0xFFEEF7F5);
  static const earnedText = Color(0xFF115E59);

  // Status
  static const success = Color(0xFF16A34A);
  static const successTint = Color(0xFFECFDF3);
  static const successText = Color(0xFF166534);
  static const warning = Color(0xFFD97706);
  static const warningText = Color(0xFFB45309);
  static const proofTint = Color(0xFFFEF3C7);
  static const proofText = Color(0xFF92400E);

  // Dark surfaces (onboarding / tutorial)
  static const darkBase = Color(0xFF111113);
  static const darkRaised = Color(0xFF1C1C22);
  static const darkHigh = Color(0xFF26262E);
  static const darkInfo = Color(0xFF1A1A24);
  static const darkBorder = Color(0xFF3F3F46);
  static const darkBorderSoft = Color(0xFF2A2A31);
  static const darkBorderActive = Color(0xFF3B3B66);
  static const darkText = Color(0xFFF5F5F2);
  static const darkMuted = Color(0xFFA1A1AA);
  static const darkBody = Color(0xFFD4D4D8);
  static const darkIcon = Color(0xFFC7CBFF);
  static const bodyOnLight = Color(0xFF3F3F46);
}

abstract final class ReRadius {
  static const card = 20.0;
  static const tile = 14.0;
  static const button = 16.0; // large buttons; small ones use [buttonSmall]
  static const buttonSmall = 12.0;
  static const row = 16.0; // quest card / list card
  static const pill = 999.0;
}

abstract final class ReSpace {
  /// Minimum touch target (pt).
  static const touch = 44.0;
}

abstract final class ReFonts {
  static const heading = 'SpaceGrotesk';
  static const ui = 'Inter';
  static const mono = 'JetBrainsMono';
}

/// Text styles. The bundled fonts are variable fonts, so each style also sets
/// the `wght` axis explicitly.
abstract final class ReText {
  static TextStyle _style(
    String family,
    double size,
    int weight, {
    Color color = ReColors.ink,
    double? height,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    height: height,
  );

  static TextStyle heading(
    double size, {
    Color color = ReColors.ink,
    int weight = 700,
  }) => _style(ReFonts.heading, size, weight, color: color);

  static TextStyle ui(
    double size, {
    int weight = 400,
    Color color = ReColors.ink,
    double? height,
  }) => _style(ReFonts.ui, size, weight, color: color, height: height);

  /// Every number in the app uses the mono face.
  static TextStyle mono(
    double size, {
    int weight = 700,
    Color color = ReColors.ink,
  }) => _style(ReFonts.mono, size, weight, color: color);

  // Named styles from the component library "Type" card.
  static final h1 = heading(30);
  static final sectionTitle = heading(18);
  static final body = ui(15, height: 1.5);
  static final caption = ui(12, color: ReColors.muted);
  static final display = mono(30);
}
