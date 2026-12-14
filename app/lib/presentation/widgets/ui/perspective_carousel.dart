import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// A horizontally paged carousel where cards live in 3D space: the centred
/// card faces the viewer; neighbours turn away (±[maxRotationDegrees] on Y),
/// shrink toward [minScale] and dim — "floating destination cards".
///
/// Only a transform per visible page — no relayout, no saveLayer — so it
/// stays cheap on mid-range Android. Under reduced motion pages render flat.
class PerspectiveCarousel extends StatefulWidget {
  const PerspectiveCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 420,
    this.viewportFraction = 0.78,
    this.maxRotationDegrees = 14,
    this.minScale = 0.86,
    this.onPageChanged,
    this.controller,
    this.showIndicator = true,
    this.indicatorColor,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double height;
  final double viewportFraction;
  final double maxRotationDegrees;
  final double minScale;
  final ValueChanged<int>? onPageChanged;
  final PageController? controller;
  final bool showIndicator;
  final Color? indicatorColor;

  @override
  State<PerspectiveCarousel> createState() => _PerspectiveCarouselState();
}

class _PerspectiveCarouselState extends State<PerspectiveCarousel> {
  late PageController _controller = widget.controller ??
      PageController(viewportFraction: widget.viewportFraction);
  bool get _ownsController => widget.controller == null;

  @override
  void didUpdateWidget(PerspectiveCarousel old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      if (old.controller == null) _controller.dispose();
      _controller = widget.controller ??
          PageController(viewportFraction: widget.viewportFraction);
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  double _page() {
    if (_controller.hasClients &&
        _controller.positions.length == 1 &&
        _controller.position.haveDimensions) {
      return _controller.page ?? _controller.initialPage.toDouble();
    }
    return _controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final maxRot = widget.maxRotationDegrees * math.pi / 180;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.itemCount,
            onPageChanged: widget.onPageChanged,
            clipBehavior: Clip.none,
            itemBuilder: (context, i) => AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                if (reduced) return child!;
                // -1 … 0 … 1: position of this page relative to centre.
                final d = (i - _page()).clamp(-1.0, 1.0);
                final scale = 1 - (1 - widget.minScale) * d.abs();
                final transform = Matrix4.identity()
                  ..setEntry(3, 2, 0.0011)
                  ..rotateY(-d * maxRot)
                  ..scaleByDouble(scale, scale, 1, 1);
                return Transform(
                  alignment: d > 0
                      ? Alignment.centerLeft
                      : (d < 0 ? Alignment.centerRight : Alignment.center),
                  transform: transform,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      color: Colors.black.withValues(alpha: 0.42 * d.abs()),
                    ),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: widget.itemBuilder(context, i),
              ),
            ),
          ),
        ),
        if (widget.showIndicator && widget.itemCount > 1) ...[
          const SizedBox(height: AppSpacing.lg),
          _ProgressLine(
            controller: _controller,
            count: widget.itemCount,
            page: _page,
            color: widget.indicatorColor,
          ),
        ],
      ],
    );
  }
}

/// A thin track with a segment that glides between positions — reads as a
/// film strip rather than Material dots.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.controller,
    required this.count,
    required this.page,
    this.color,
  });

  final PageController controller;
  final int count;
  final double Function() page;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const width = 96.0;
    final segment = width / count;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: 2,
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final p = page().clamp(0.0, (count - 1).toDouble());
            return Stack(children: [
              Positioned.fill(
                child: ColoredBox(color: tokens.hairline),
              ),
              Positioned(
                left: p * segment,
                width: segment,
                top: 0,
                bottom: 0,
                child: ColoredBox(color: color ?? tokens.categoryColor),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
