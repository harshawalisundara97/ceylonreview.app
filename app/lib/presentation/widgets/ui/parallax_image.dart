import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';

/// Paints [child] (usually a [CinematicImage]) larger than its frame and
/// slides it against the scroll direction, so photos read as a layer
/// *behind* the card — classic parallax, done in the paint phase with a
/// [Flow] (no rebuilds, no relayout while scrolling).
///
/// [factor] is how far the layer travels relative to the frame; 0 disables.
/// Disabled under reduced motion.
class ParallaxImage extends StatelessWidget {
  const ParallaxImage({
    super.key,
    required this.child,
    this.factor = 0.18,
    this.axis = Axis.vertical,
  });

  final Widget child;
  final double factor;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable == null || factor == 0 || Motion.reduced(context)) {
      return child;
    }
    return ClipRect(
      child: Flow(
        delegate: _ParallaxDelegate(
          scrollable: scrollable,
          frameContext: context,
          factor: factor,
          axis: axis,
        ),
        children: [child],
      ),
    );
  }
}

class _ParallaxDelegate extends FlowDelegate {
  _ParallaxDelegate({
    required this.scrollable,
    required this.frameContext,
    required this.factor,
    required this.axis,
  }) : super(repaint: scrollable.position);

  final ScrollableState scrollable;
  final BuildContext frameContext;
  final double factor;
  final Axis axis;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    // Oversize the layer along the scroll axis so it never shows an edge.
    final grow = 1 + factor * 2;
    return axis == Axis.vertical
        ? BoxConstraints.tightFor(
            width: constraints.maxWidth,
            height: constraints.maxHeight * grow)
        : BoxConstraints.tightFor(
            width: constraints.maxWidth * grow,
            height: constraints.maxHeight);
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final viewport = scrollable.context.findRenderObject() as RenderBox?;
    final frame = frameContext.findRenderObject() as RenderBox?;
    if (viewport == null ||
        frame == null ||
        !viewport.hasSize ||
        !frame.hasSize ||
        !frame.attached) {
      context.paintChild(0);
      return;
    }
    final frameOffset =
        frame.localToGlobal(frame.size.center(Offset.zero), ancestor: viewport);
    final child = context.getChildSize(0)!;

    if (axis == Axis.vertical) {
      // -1 (frame at top of viewport) … 1 (at bottom).
      final t = ((frameOffset.dy / viewport.size.height) * 2 - 1)
          .clamp(-1.5, 1.5);
      final travel = child.height - context.size.height;
      final dy = -travel / 2 - t * travel / 2;
      context.paintChild(0, transform: Matrix4.translationValues(0, dy, 0));
    } else {
      final t =
          ((frameOffset.dx / viewport.size.width) * 2 - 1).clamp(-1.5, 1.5);
      final travel = child.width - context.size.width;
      final dx = -travel / 2 - t * travel / 2;
      context.paintChild(0, transform: Matrix4.translationValues(dx, 0, 0));
    }
  }

  @override
  bool shouldRepaint(_ParallaxDelegate old) =>
      scrollable != old.scrollable ||
      frameContext != old.frameContext ||
      factor != old.factor ||
      axis != old.axis;
}
