import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// Preset bottom scrims for text over photography.
enum Scrim {
  none,

  /// Light protection for a kicker / small label.
  soft,

  /// Card scrim: legible title + meta over the lower third.
  card,

  /// Hero scrim that dissolves the photo into the screen ground.
  hero,
}

/// The one way the app shows place photography.
///
/// * Disk + memory cached ([CachedNetworkImageProvider]) and decoded at the
///   size it is drawn ([ResizeImage]) — the main perf lever for a photo-led UI.
/// * Fades in over [AppMotion.medium] (instant under reduced motion).
/// * Optional bottom [scrim], 2px category [hairline] and [overlay] slot.
/// * Fails gracefully into a category-lit placeholder, never a grey box.
class CinematicImage extends StatelessWidget {
  const CinematicImage({
    super.key,
    required this.url,
    this.scrim = Scrim.none,
    this.hairline,
    this.glowColor,
    this.borderRadius,
    this.alignment = Alignment.center,
    this.overlay,
    this.semanticLabel,
    this.placeholder,
  });

  final String url;
  final Scrim scrim;

  /// Draws a 2px line in this colour along the bottom edge.
  final Color? hairline;

  /// Colour of the fallback glow (defaults to the active category).
  final Color? glowColor;
  final BorderRadius? borderRadius;
  final Alignment alignment;

  /// Content laid over the photo and scrim (fills the box).
  final Widget? overlay;
  final String? semanticLabel;

  /// Shown when there is no [url] or it fails to load, in place of the
  /// default category glow. Loading still shows the glow.
  final Widget? placeholder;

  /// Swappable so widget tests can avoid the platform cache plugins.
  @visibleForTesting
  static ImageProvider Function(String url) providerFor =
      (url) => CachedNetworkImageProvider(url);

  /// The cached provider for [url], for widgets that draw a photo
  /// differently (e.g. the full-screen viewer's `BoxFit.contain`).
  static ImageProvider providerOf(String url) => providerFor(url);

  static const _scrims = <Scrim, Gradient?>{
    Scrim.none: null,
    Scrim.soft: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0x8C000000), Color(0x00000000)],
      stops: [0, 0.45],
    ),
    Scrim.card: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xD9101018), Color(0x66101018), Color(0x00101018)],
      stops: [0, 0.38, 0.72],
    ),
    Scrim.hero: LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [Color(0xFF161826), Color(0x8C161826), Color(0x00161826)],
      stops: [0.02, 0.4, 0.78],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduced = Motion.reduced(context);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final gradient = _scrims[scrim];

    Widget glow() => _GlowPlaceholder(
          color: glowColor ?? tokens.categoryColor,
        );
    Widget fallback() => placeholder ?? glow();

    final content = LayoutBuilder(
      builder: (context, constraints) {
        // Decode at draw size (rounded up to 64px buckets so slightly
        // different layouts share one cache entry).
        final logicalW = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final decodeW = ((logicalW * dpr / 64).ceil() * 64).clamp(64, 2048);

        final image = url.isEmpty
            ? fallback()
            : Image(
                image: ResizeImage(providerFor(url),
                    width: decodeW, policy: ResizeImagePolicy.fit),
                fit: BoxFit.cover,
                alignment: alignment,
                width: double.infinity,
                height: double.infinity,
                semanticLabel: semanticLabel,
                excludeFromSemantics: semanticLabel == null,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => fallback(),
                frameBuilder: (context, child, frame, wasSync) {
                  if (wasSync || reduced) return child;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      glow(),
                      AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: AppMotion.medium,
                        curve: Curves.easeOut,
                        child: child,
                      ),
                    ],
                  );
                },
              );

        return Stack(
          fit: StackFit.expand,
          children: [
            image,
            if (gradient != null)
              DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
            if (hairline != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 2,
                child: ColoredBox(color: hairline!.withValues(alpha: 0.8)),
              ),
            if (overlay != null) Positioned.fill(child: overlay!),
          ],
        );
      },
    );

    if (borderRadius == null) return content;
    return ClipRRect(borderRadius: borderRadius!, child: content);
  }
}

/// Loading / failure state: a dark tile lit from below by the category.
class _GlowPlaceholder extends StatelessWidget {
  const _GlowPlaceholder({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, 0.9),
          radius: 1.2,
          colors: [
            color.withValues(alpha: 0.26),
            context.tokens.surfaceRaised,
          ],
        ),
      ),
      child: Center(
        child: Icon(Icons.landscape_rounded,
            size: 28, color: color.withValues(alpha: 0.35)),
      ),
    );
  }
}
