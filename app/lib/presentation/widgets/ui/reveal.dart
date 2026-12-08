import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';

/// Entrance: fades in while rising [offset] px, after `index × 40ms`
/// (capped at [AppMotion.maxStaggered] steps so long lists never wait).
/// Plays once per mount. Under reduced motion it renders immediately.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 16,
    this.duration = AppMotion.medium,
  });

  final Widget child;
  final int index;
  final double offset;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  // The stagger delay is folded into the controller (an Interval curve)
  // rather than a Timer, so nothing is left pending when the widget is
  // disposed mid-entrance (and tests never see stray timers).
  late final Duration _delay =
      AppMotion.stagger * widget.index.clamp(0, AppMotion.maxStaggered);
  late final AnimationController _c =
      AnimationController(vsync: this, duration: _delay + widget.duration);
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(
      _delay.inMicroseconds / (_delay + widget.duration).inMicroseconds,
      1,
      curve: AppMotion.emphasized,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _t,
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, widget.offset * (1 - _t.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
