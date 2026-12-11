import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'ui/cinematic_image.dart';
import 'ui/glass.dart';

/// Full-screen, swipeable, pinch-zoomable viewer for a list of photo URLs,
/// with an "n / N" counter. Swipe down (when not zoomed) to close.
/// Used by review photos and the place detail gallery.
class PhotoViewer extends StatefulWidget {
  const PhotoViewer(
      {super.key, required this.photoUrls, required this.initialIndex});

  final List<String> photoUrls;
  final int initialIndex;

  static void open(BuildContext context,
      {required List<String> photoUrls, required int initialIndex}) {
    Navigator.of(context).push(PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      fullscreenDialog: true,
      transitionDuration: Motion.of(context, AppMotion.slow),
      reverseTransitionDuration: Motion.of(context, AppMotion.medium),
      pageBuilder: (_, __, ___) =>
          PhotoViewer(photoUrls: photoUrls, initialIndex: initialIndex),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    ));
  }

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController _pages =
      PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  final _zoom = TransformationController();
  bool _zoomed = false;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(() {
      final zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01;
      if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = widget.photoUrls.length;
    final fade = (1 - _drag.abs() / 400).clamp(0.0, 1.0);

    final pager = PageView.builder(
      controller: _pages,
      itemCount: count,
      // While zoomed, one-finger drags pan the photo instead of paging.
      physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
      onPageChanged: (i) {
        _zoom.value = Matrix4.identity();
        setState(() => _index = i);
      },
      itemBuilder: (_, i) => Semantics(
        image: true,
        label: l10n.photoNofM(i + 1, count),
        child: InteractiveViewer(
          transformationController: i == _index ? _zoom : null,
          minScale: 1,
          maxScale: 4,
          panEnabled: _zoomed,
          child: Center(
            child: Image(
              image: CinematicImage.providerOf(widget.photoUrls[i]),
              fit: BoxFit.contain,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image_rounded,
                  color: Colors.white54,
                  size: 48),
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.96 * fade),
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onVerticalDragUpdate:
                  _zoomed ? null : (d) => setState(() => _drag += d.delta.dy),
              onVerticalDragEnd: _zoomed
                  ? null
                  : (d) {
                      if (_drag.abs() > 120 ||
                          (d.primaryVelocity ?? 0).abs() > 900) {
                        _close();
                      } else {
                        setState(() => _drag = 0);
                      }
                    },
              child: Transform.translate(
                offset: Offset(0, _drag),
                child: pager,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Opacity(
                opacity: fade,
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.close_rounded,
                      tooltip: l10n.close,
                      onPressed: _close,
                    ),
                    const Spacer(),
                    if (count > 1)
                      GlassPanel(
                        borderRadius:
                            BorderRadius.circular(AppRadius.pill),
                        tint: Colors.black.withValues(alpha: 0.4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: 6),
                        child: Text(
                          '${_index + 1} / $count',
                          semanticsLabel: l10n.photoNofM(_index + 1, count),
                          style: AppTypography.numeral(14, Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
