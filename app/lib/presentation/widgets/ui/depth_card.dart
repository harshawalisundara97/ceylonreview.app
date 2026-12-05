import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// Elevation levels of design system v2: an edge, never stacked shadows.
enum Depth {
  /// 1px hairline only.
  edge,

  /// Hairline + one soft shadow tinted with the category colour — the card
  /// floats above the ground.
  float,
}

/// A pressable surface with physical feedback:
///
/// * press → scales to 0.97 (120ms) and springs back;
/// * with [tilt], the card leans toward the finger (±[maxTiltDegrees] on
///   both axes, real perspective) while pressed or dragged, then springs flat.
///
/// Under reduced motion it is a plain tappable card. Hit-testing follows the
/// transform, so the tilted card stays tappable where it is drawn.
class DepthCard extends StatefulWidget {
  const DepthCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = AppRadius.lg,
    this.depth = Depth.edge,
    this.glowColor,
    this.tilt = false,
    this.maxTiltDegrees = 6,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double borderRadius;
  final Depth depth;

  /// Shadow tint for [Depth.float] (defaults to the active category).
  final Color? glowColor;
  final bool tilt;
  final double maxTiltDegrees;
  final Color? color;
  final String? semanticLabel;

  @override
  State<DepthCard> createState() => _DepthCardState();
}

class _DepthCardState extends State<DepthCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spring = AnimationController.unbounded(
    vsync: this,
  )..value = 0;

  /// 0 = rest, 1 = fully pressed.
  double _press = 0;
  bool _tracking = false;
  Offset _tilt = Offset.zero; // normalized -1..1 on each axis
  Offset _tiltFrom = Offset.zero;
  double _pressFrom = 0;

  static const _springDesc =
      SpringDescription(mass: 1, stiffness: 380, damping: 26);

  @override
  void initState() {
    super.initState();
    _spring.addListener(() {
      // Spring runs 1 → 0 from the captured release state.
      final t = _spring.value.clamp(-0.2, 1.2);
      setState(() {
        _press = _pressFrom * t;
        _tilt = _tiltFrom * t;
      });
    });
  }

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  void _down(Offset local, Size size) {
    _spring.stop();
    _tracking = true;
    setState(() {
      _press = 1;
      if (widget.tilt) _tilt = _normalized(local, size);
    });
  }

  void _move(Offset local, Size size) {
    if (!widget.tilt || !_tracking) return;
    setState(() => _tilt = _normalized(local, size));
  }

  void _release() {
    if (!_tracking) return;
    _tracking = false;
    _pressFrom = _press;
    _tiltFrom = _tilt;
    _spring
      ..value = 1
      ..animateWith(SpringSimulation(_springDesc, 1, 0, 0));
  }

  Offset _normalized(Offset local, Size size) {
    if (size.isEmpty) return Offset.zero;
    return Offset(
        ((local.dx / size.width) * 2 - 1).clamp(-1.0, 1.0),
        ((local.dy / size.height) * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduced = Motion.reduced(context);
    final radius = BorderRadius.circular(widget.borderRadius);

    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.color ?? Theme.of(context).colorScheme.surface,
        borderRadius: radius,
        border: Border.all(color: tokens.hairline),
        boxShadow: widget.depth == Depth.float
            ? [
                BoxShadow(
                  color: (widget.glowColor ?? tokens.categoryColor)
                      .withValues(alpha: 0.22),
                  blurRadius: 32,
                  spreadRadius: -6,
                  offset: const Offset(0, 16),
                ),
              ]
            : null,
      ),
      child: ClipRRect(borderRadius: radius, child: widget.child),
    );

    final interactive = widget.onTap != null || widget.onLongPress != null;
    if (!interactive) return decorated;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: Builder(builder: (context) {
        Size size() => context.size ?? Size.zero;
        final maxTilt = widget.maxTiltDegrees * 3.1415926535 / 180;
        final transform = reduced
            ? Matrix4.identity()
            : (Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateX(-_tilt.dy * maxTilt)
              ..rotateY(_tilt.dx * maxTilt)
              ..scaleByDouble(1 - 0.03 * _press, 1 - 0.03 * _press, 1, 1));

        // Raw pointer events drive the tilt so this card never competes
        // with an enclosing scroll view in the gesture arena; once a scroll
        // wins, onTapCancel releases the card.
        return Listener(
          onPointerDown:
              reduced ? null : (e) => _down(e.localPosition, size()),
          onPointerMove:
              reduced ? null : (e) => _move(e.localPosition, size()),
          onPointerUp: reduced ? null : (_) => _release(),
          onPointerCancel: reduced ? null : (_) => _release(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onTapCancel: reduced ? null : _release,
            child: Transform(
              alignment: Alignment.center,
              transform: transform,
              child: decorated,
            ),
          ),
        );
      }),
    );
  }
}
