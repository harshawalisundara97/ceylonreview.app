import 'package:flutter/material.dart';

/// Type system v2 — "Nocturne Cinema".
///
/// * **Fraunces** (serif) for editorial display roles: hero, display,
///   headline, and big rating numerals.
/// * **Inter** for all interface text.
/// * **Noto** Sinhala/Tamil fallbacks so si/ta locales render with proper
///   glyphs (serif fallbacks for display roles, sans for UI).
///
/// All faces are bundled under `assets/fonts/` (see pubspec) — nothing is
/// fetched at runtime. Accessibility floor: body text never below 14px.
abstract final class AppTypography {
  static const display = 'Fraunces';
  static const text = 'Inter';

  static const displayFallback = <String>[
    'NotoSerifSinhala',
    'NotoSerifTamil',
    'NotoSansSinhala',
    'NotoSansTamil',
  ];
  static const textFallback = <String>['NotoSansSinhala', 'NotoSansTamil'];

  static TextStyle _display(double size, double height, FontWeight w,
          {double tracking = 0}) =>
      TextStyle(
        fontFamily: display,
        fontFamilyFallback: displayFallback,
        fontSize: size,
        height: height,
        fontWeight: w,
        letterSpacing: size * tracking,
      );

  static TextStyle _text(double size, double height, FontWeight w,
          {double tracking = 0}) =>
      TextStyle(
        fontFamily: text,
        fontFamilyFallback: textFallback,
        fontSize: size,
        height: height,
        fontWeight: w,
        letterSpacing: size * tracking,
      );

  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) {
    TextStyle c(TextStyle s, [Color? color]) =>
        s.copyWith(color: color ?? primary);

    return TextTheme(
      // Fraunces — editorial.
      displayLarge: c(_display(40, 1.02, FontWeight.w500, tracking: -0.01)),
      displayMedium: c(_display(32, 1.08, FontWeight.w500, tracking: -0.01)),
      displaySmall: c(_display(28, 1.12, FontWeight.w500)),
      headlineMedium: c(_display(26, 1.15, FontWeight.w500)),
      headlineSmall: c(_display(22, 1.2, FontWeight.w500)),
      // Inter — interface.
      titleLarge: c(_text(18, 1.3, FontWeight.w600, tracking: -0.005)),
      titleMedium: c(_text(16, 1.35, FontWeight.w600)),
      titleSmall: c(_text(15, 1.35, FontWeight.w600)),
      bodyLarge: c(_text(16, 1.55, FontWeight.w400)),
      bodyMedium: c(_text(15, 1.55, FontWeight.w400)),
      bodySmall: c(_text(14, 1.5, FontWeight.w400), secondary),
      labelLarge: c(_text(15, 1.2, FontWeight.w600)),
      labelMedium: c(_text(14, 1.2, FontWeight.w500)),
      labelSmall: c(_text(12, 1.25, FontWeight.w500), secondary),
    );
  }

  /// Uppercase kicker / category overline with wide tracking.
  static TextStyle overline(Color color) =>
      _text(11, 1.2, FontWeight.w600, tracking: 0.12).copyWith(color: color);

  /// Big serif numeral for ratings and stats (tabular figures).
  static TextStyle numeral(double size, Color color) =>
      _display(size, 1.0, FontWeight.w400).copyWith(
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Editorial italic accent (e.g. a single emphasised word in a hero).
  static TextStyle italic(double size, Color color) =>
      _display(size, 1.08, FontWeight.w400)
          .copyWith(fontStyle: FontStyle.italic, color: color);
}
