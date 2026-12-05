import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

/// Spacing tokens — 4px half-steps on an 8px grid.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xlg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 56;

  /// Screen edge gutter.
  static const double gutter = 20;

  /// Vertical gap between Home/detail sections.
  static const double section = 32;

  /// Minimum tap target.
  static const double minTap = 44;

  /// Clearance under scroll content so the floating nav never covers it.
  static const double navClearance = 112;
}

/// Corner radii.
abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 10;

  /// Buttons, inputs.
  static const double md = 14;

  /// Photo tiles.
  static const double tile = 16;

  /// Cards.
  static const double lg = 22;

  /// Hero cards, sheets.
  static const double xl = 28;
  static const double pill = 999;
}

/// Motion tokens. Always gate animations with [Motion.reduced].
abstract final class AppMotion {
  /// Press feedback.
  static const fast = Duration(milliseconds: 120);

  /// Toggles, small state changes.
  static const micro = Duration(milliseconds: 160);

  /// Card / section entrances.
  static const medium = Duration(milliseconds: 240);

  /// Category colour cross-fade — the signature interaction.
  static const slow = Duration(milliseconds: 360);

  /// Shared-element (Hero) flights and page transitions.
  static const shared = Duration(milliseconds: 420);

  /// Map camera moves.
  static const camera = Duration(milliseconds: 700);

  /// Stagger per list item on entrance (capped by [maxStaggered]).
  static const stagger = Duration(milliseconds: 40);
  static const maxStaggered = 6;

  /// Material 3 "emphasized" curve.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve standard = Cubic(0.2, 0, 0, 1.0);
  static const Curve decelerate = Cubic(0.05, 0.7, 0.1, 1);
}

/// Reduced-motion helper. When the platform asks for fewer animations
/// (iOS Reduce Motion / Android "Remove animations"), every animated
/// component renders its end state instead.
abstract final class Motion {
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d] normally, [Duration.zero] under reduced motion.
  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}
