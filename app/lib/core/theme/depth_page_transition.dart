import 'package:flutter/material.dart';

import 'app_spacing.dart';

/// App-wide "depth" page transition: the incoming page rises out of the
/// scene (scale 0.94 → 1 with a fade) while the page underneath recedes
/// (scale → 0.96 and dims), so navigation reads as moving *into* a place.
///
/// Registered in [ThemeData.pageTransitionsTheme], so every
/// `MaterialPageRoute` gets it without touching call sites. Under reduced
/// motion it degrades to a plain cross-fade.
class DepthPageTransitionsBuilder extends PageTransitionsBuilder {
  const DepthPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.shared;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return DepthTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

/// The transition itself, usable outside routes (e.g. tab switches).
class DepthTransition extends StatelessWidget {
  const DepthTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  static final _inScale = Tween<double>(begin: 0.94, end: 1.0)
      .chain(CurveTween(curve: AppMotion.emphasized));
  static final _inFade =
      CurveTween(curve: const Interval(0.0, 0.6, curve: Curves.easeOut));
  static final _outScale = Tween<double>(begin: 1.0, end: 0.96)
      .chain(CurveTween(curve: AppMotion.emphasized));
  static final _outDim = Tween<double>(begin: 0.0, end: 0.45)
      .chain(CurveTween(curve: Curves.easeOut));

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: secondaryAnimation,
      builder: (context, inner) {
        // Keep the widget structure identical for every value so the page
        // underneath never loses its state when it starts receding.
        final out = secondaryAnimation.value;
        return Transform.scale(
          scale: _outScale.transform(out),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: _outDim.transform(out)),
            ),
            child: inner,
          ),
        );
      },
      child: FadeTransition(
        opacity: animation.drive(_inFade),
        child: ScaleTransition(
          scale: animation.drive(_inScale),
          child: child,
        ),
      ),
    );
  }
}
