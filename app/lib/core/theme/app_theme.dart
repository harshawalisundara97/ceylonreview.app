import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;

import '../../domain/models/category.dart';
import 'app_colors.dart';
import 'depth_page_transition.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Design tokens not covered by [ColorScheme], exposed via
/// `Theme.of(context).extension<CeylonTokens>()` or [CeylonTokensX.tokens].
///
/// Every field lerps, so the app-wide 360ms category cross-fade
/// (`MaterialApp.themeAnimationDuration`) animates all of them.
class CeylonTokens extends ThemeExtension<CeylonTokens> {
  const CeylonTokens({
    required this.accent,
    required this.accentBright,
    required this.onAccent,
    required this.star,
    required this.starEmpty,
    required this.categoryColor,
    required this.categoryTint,
    required this.categoryTintStrong,
    required this.glow,
    required this.hairline,
    required this.textSecondary,
    required this.textMuted,
    required this.bgDeep,
    required this.surfaceRaised,
  });

  /// Interface accent (borders, focus, progress).
  final Color accent;

  /// Accent labels / icons.
  final Color accentBright;
  final Color onAccent;
  final Color star;
  final Color starEmpty;

  /// The active category's colour (accent-bright for "All").
  final Color categoryColor;
  final Color categoryTint;
  final Color categoryTintStrong;

  /// Ambient category light — radial glows behind heroes and cards.
  final Color glow;
  final Color hairline;
  final Color textSecondary;
  final Color textMuted;
  final Color bgDeep;
  final Color surfaceRaised;

  @override
  CeylonTokens copyWith({
    Color? accent,
    Color? accentBright,
    Color? onAccent,
    Color? star,
    Color? starEmpty,
    Color? categoryColor,
    Color? categoryTint,
    Color? categoryTintStrong,
    Color? glow,
    Color? hairline,
    Color? textSecondary,
    Color? textMuted,
    Color? bgDeep,
    Color? surfaceRaised,
  }) =>
      CeylonTokens(
        accent: accent ?? this.accent,
        accentBright: accentBright ?? this.accentBright,
        onAccent: onAccent ?? this.onAccent,
        star: star ?? this.star,
        starEmpty: starEmpty ?? this.starEmpty,
        categoryColor: categoryColor ?? this.categoryColor,
        categoryTint: categoryTint ?? this.categoryTint,
        categoryTintStrong: categoryTintStrong ?? this.categoryTintStrong,
        glow: glow ?? this.glow,
        hairline: hairline ?? this.hairline,
        textSecondary: textSecondary ?? this.textSecondary,
        textMuted: textMuted ?? this.textMuted,
        bgDeep: bgDeep ?? this.bgDeep,
        surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      );

  @override
  CeylonTokens lerp(CeylonTokens? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CeylonTokens(
      accent: l(accent, other.accent),
      accentBright: l(accentBright, other.accentBright),
      onAccent: l(onAccent, other.onAccent),
      star: l(star, other.star),
      starEmpty: l(starEmpty, other.starEmpty),
      categoryColor: l(categoryColor, other.categoryColor),
      categoryTint: l(categoryTint, other.categoryTint),
      categoryTintStrong: l(categoryTintStrong, other.categoryTintStrong),
      glow: l(glow, other.glow),
      hairline: l(hairline, other.hairline),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      bgDeep: l(bgDeep, other.bgDeep),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
    );
  }
}

extension CeylonTokensX on BuildContext {
  CeylonTokens get tokens => Theme.of(this).extension<CeylonTokens>()!;
}

/// Builds the app's [ThemeData] for the active category.
///
/// Ceylon Review is dark-only: there is a single brightness. Swapping the
/// category swaps only the category family (primary + tokens); surfaces,
/// type and components stay stable.
abstract final class AppTheme {
  static ThemeData of(PlaceCategory category) {
    final p = AppColors.paletteOf(category);

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: AppColors.accentBright,
      onSecondary: AppColors.onAccent,
      tertiary: AppColors.star,
      onTertiary: const Color(0xFF432C00),
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      surface: AppColors.bg,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceDim: AppColors.bgDeep,
      surfaceBright: AppColors.surfaceBright,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceRaised,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
      outline: AppColors.hairline,
      outlineVariant: AppColors.divider,
      scrim: AppColors.scrim,
      inverseSurface: AppColors.textPrimary,
      onInverseSurface: AppColors.bg,
    );

    final textTheme = AppTypography.textTheme(
      primary: AppColors.textPrimary,
      secondary: AppColors.textSecondary,
    );

    const buttonShape = StadiumBorder();
    const buttonSize = Size.fromHeight(AppSpacing.minTap + 8);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      fontFamily: AppTypography.text,
      fontFamilyFallback: AppTypography.textFallback,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: AppColors.divider,
      // iOS keeps the native swipe-back gesture; everything else gets the
      // signature depth transition.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: DepthPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: DepthPageTransitionsBuilder(),
        TargetPlatform.windows: DepthPageTransitionsBuilder(),
        TargetPlatform.fuchsia: DepthPageTransitionsBuilder(),
      }),
      extensions: [
        CeylonTokens(
          accent: AppColors.accent,
          accentBright: AppColors.accentBright,
          onAccent: AppColors.onAccent,
          star: AppColors.star,
          starEmpty: AppColors.starEmpty,
          categoryColor: p.primary,
          categoryTint: p.tint,
          categoryTintStrong: p.tintStrong,
          glow: p.primary.withValues(alpha: 0.22),
          hairline: AppColors.hairline,
          textSecondary: AppColors.textSecondary,
          textMuted: AppColors.textMuted,
          bgDeep: AppColors.bgDeep,
          surfaceRaised: AppColors.surfaceRaised,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.hairline),
        ),
        margin: EdgeInsets.zero,
      ),
      // Primary action: outlined accent on a faint accent wash — never a
      // solid flood (Nocturne).
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(buttonSize),
          shape: const WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          side: WidgetStateProperty.resolveWith((s) => BorderSide(
              color: s.contains(WidgetState.disabled)
                  ? AppColors.hairline
                  : AppColors.accent)),
          backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled)
                  ? Colors.transparent
                  : AppColors.accent.withValues(alpha: 0.14)),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.disabled)
                  ? AppColors.textMuted
                  : AppColors.accentBright),
          overlayColor: WidgetStatePropertyAll(
              AppColors.accentBright.withValues(alpha: 0.10)),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: buttonShape,
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.hairline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accentBright,
          textStyle: textTheme.labelLarge,
          minimumSize: const Size(AppSpacing.minTap, AppSpacing.minTap),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(AppSpacing.minTap, AppSpacing.minTap),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentBright,
        foregroundColor: AppColors.onAccent,
        elevation: 0,
        shape: CircleBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
        labelStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        floatingLabelStyle:
            textTheme.bodySmall?.copyWith(color: AppColors.accentBright),
        prefixIconColor: AppColors.textSecondary,
        suffixIconColor: AppColors.textSecondary,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        border: _inputBorder(AppColors.hairline),
        enabledBorder: _inputBorder(AppColors.hairline),
        focusedBorder: _inputBorder(AppColors.accent, width: 1.5),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 1.5),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.accentBright,
        selectionColor: AppColors.accent.withValues(alpha: 0.35),
        selectionHandleColor: AppColors.accentBright,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.accent.withValues(alpha: 0.18),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.hairline),
        labelStyle: textTheme.labelMedium,
        checkmarkColor: AppColors.accentBright,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppColors.accentBright
                : AppColors.textSecondary),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppColors.accent.withValues(alpha: 0.32)
                : Colors.transparent),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected)
                ? AppColors.accent
                : AppColors.hairline),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: const WidgetStatePropertyAll(
              BorderSide(color: AppColors.hairline)),
          backgroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? AppColors.accent.withValues(alpha: 0.18)
                  : Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith((s) =>
              s.contains(WidgetState.selected)
                  ? AppColors.accentBright
                  : AppColors.textSecondary),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accentBright,
        linearTrackColor: AppColors.surface,
        circularTrackColor: Colors.transparent,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        minVerticalPadding: AppSpacing.md,
      ),
      dividerTheme: const DividerThemeData(
          color: AppColors.divider, thickness: 1, space: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.surfaceRaised,
        showDragHandle: true,
        dragHandleColor: AppColors.hairline,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.hairline),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.hairline),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: textTheme.bodyMedium,
        menuStyle: const MenuStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.surfaceRaised),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: AppColors.accentBright.withValues(alpha: 0.18),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((s) =>
            textTheme.labelSmall?.copyWith(
                fontSize: 11,
                color: s.contains(WidgetState.selected)
                    ? AppColors.accentBright
                    : AppColors.textMuted)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected)
                  ? AppColors.accentBright
                  : AppColors.textMuted,
            )),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHighest,
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        actionTextColor: AppColors.accentBright,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surfaceHighest,
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        textStyle: textTheme.labelSmall?.copyWith(color: AppColors.textPrimary),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: color, width: width),
      );
}
