import 'package:flutter/material.dart';

import '../../domain/models/category.dart';

/// Primary-family colors for one category.
///
/// Ceylon Review is dark-only ("Nocturne Cinema"): category colours are used
/// as *light in the scene* — kickers, hairlines, glows, pins, focus — while
/// surfaces stay neutral. Values are the dark-mode category primaries from
/// `tokens/colors.css`.
class CategoryPalette {
  const CategoryPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.tint,
    required this.tintStrong,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// Soft wash of the category colour over the ground — headers, chips.
  final Color tint;
  final Color tintStrong;
}

/// All colour tokens of the Ceylon Review design system (v2, dark-only).
/// See docs/superpowers/specs/2026-12-05-premium-immersive-redesign-design.md §3.1.
abstract final class AppColors {
  // ---- Ground & surfaces (Nocturne) ----
  /// Behind heroes, map ocean, onboarding canvas.
  static const bgDeep = Color(0xFF0E0F18);

  /// Screen ground.
  static const bg = Color(0xFF161826);

  /// Sheets, raised panels.
  static const surfaceRaised = Color(0xFF1B1D2A);

  /// Cards, inputs, list rows.
  static const surface = Color(0xFF232532);
  static const surfaceHigh = Color(0xFF2B2E3D);
  static const surfaceHighest = Color(0xFF343749);
  static const surfaceBright = Color(0xFF3A3D4D);

  /// 1px card edge.
  static const hairline = Color(0xFF3F424D);
  static const divider = Color(0xFF34364A);

  // ---- Text (warm white) ----
  static const textPrimary = Color(0xFFF2EFEA);

  /// 68% warm white — ≥ 7:1 on [bg].
  static const textSecondary = Color(0xADF2EFEA);

  /// 52% warm white — meta only, ≥ 4.5:1 on [bg].
  static const textMuted = Color(0x85F2EFEA);

  // ---- Interface accent (Nocturne blurple) ----
  /// Borders on primary actions, focus rings, progress fills.
  static const accent = Color(0xFF9184D9);

  /// Accent labels and icons, avatar fill, FAB.
  static const accentBright = Color(0xFFB5ABFC);
  static const onAccent = Color(0xFF1B1730);

  // ---- Ratings & signals ----
  static const star = Color(0xFFFFB951);
  static const starEmpty = Color(0xFF3F424D);
  static const positive = Color(0xFFA7DC7F);
  static const negative = Color(0xFFFFB59C);
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000A);
  static const scrim = Color(0x99000000);

  // ---- Brand marks (logo / splash only) ----
  static const ceylonGreen = Color(0xFF0F6E56);
  static const goldenAmber = Color(0xFFEF9F27);

  // ---- Category palettes ----
  static const _palettes = <PlaceCategory, CategoryPalette>{
    // "All" uses the interface accent so the home context reads as brand.
    PlaceCategory.home: CategoryPalette(
      primary: accentBright,
      onPrimary: onAccent,
      primaryContainer: Color(0xFF3B3566),
      onPrimaryContainer: Color(0xFFE6E0FF),
      tint: Color(0xFF1D1D30),
      tintStrong: Color(0xFF26263F),
    ),
    PlaceCategory.food: CategoryPalette(
      primary: Color(0xFFFFB59C),
      onPrimary: Color(0xFF5C1900),
      primaryContainer: Color(0xFF7A2D14),
      onPrimaryContainer: Color(0xFFFFDBCE),
      tint: Color(0xFF241813),
      tintStrong: Color(0xFF33211A),
    ),
    PlaceCategory.nature: CategoryPalette(
      primary: Color(0xFFA7DC7F),
      onPrimary: Color(0xFF1A3700),
      primaryContainer: Color(0xFF2C5410),
      onPrimaryContainer: Color(0xFFC2F0A0),
      tint: Color(0xFF1A2114),
      tintStrong: Color(0xFF243117),
    ),
    PlaceCategory.beach: CategoryPalette(
      primary: Color(0xFF5BD6F0),
      onPrimary: Color(0xFF003640),
      primaryContainer: Color(0xFF00586A),
      onPrimaryContainer: Color(0xFFABEDFB),
      tint: Color(0xFF132226),
      tintStrong: Color(0xFF0D2C34),
    ),
    PlaceCategory.hotels: CategoryPalette(
      primary: Color(0xFFD5BBFF),
      onPrimary: Color(0xFF41216B),
      primaryContainer: Color(0xFF5E3585),
      onPrimaryContainer: Color(0xFFEDDCFF),
      tint: Color(0xFF1E1826),
      tintStrong: Color(0xFF2B2138),
    ),
    PlaceCategory.temples: CategoryPalette(
      primary: Color(0xFFFFB95E),
      onPrimary: Color(0xFF4A2800),
      primaryContainer: Color(0xFF6E4100),
      onPrimaryContainer: Color(0xFFFFDDB3),
      tint: Color(0xFF231A0F),
      tintStrong: Color(0xFF34270F),
    ),
    PlaceCategory.shopping: CategoryPalette(
      primary: Color(0xFFFFB0CD),
      onPrimary: Color(0xFF5E1136),
      primaryContainer: Color(0xFF8A0E48),
      onPrimaryContainer: Color(0xFFFFD9E5),
      tint: Color(0xFF241620),
      tintStrong: Color(0xFF341F2C),
    ),
  };

  static CategoryPalette paletteOf(PlaceCategory category) =>
      _palettes[category]!;

  /// The colour identifying a category everywhere (kickers, hairlines, pins,
  /// glows) — independent of which category is currently active.
  static Color categoryColor(PlaceCategory category) =>
      _palettes[category]!.primary;
}
