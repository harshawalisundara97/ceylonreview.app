import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// Ambient category light: a soft radial glow in the active category's
/// colour, painted behind screen content. It follows the app-wide theme
/// cross-fade, so picking "Beaches" floods the scene with cyan dusk light,
/// "Temples" with saffron. One cheap gradient paint; no animation of its own.
class CategoryGlow extends StatelessWidget {
  const CategoryGlow({
    super.key,
    required this.child,
    this.alignment = const Alignment(0.9, -1.05),
    this.radius = 1.1,
    this.intensity = 1,
    this.color,
  });

  final Widget child;
  final Alignment alignment;
  final double radius;

  /// Multiplier on the token glow alpha (0–1.5 sensible).
  final double intensity;

  /// Override colour (defaults to the active category).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final base = color ?? context.tokens.categoryColor;
    final alpha = (0.2 * intensity).clamp(0.0, 1.0);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: base.withValues(alpha: alpha)),
                duration: Motion.of(context, AppMotion.slow),
                builder: (context, c, _) => DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: alignment,
                      radius: radius,
                      colors: [c ?? Colors.transparent, Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
