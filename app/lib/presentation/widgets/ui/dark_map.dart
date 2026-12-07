import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../domain/models/category.dart';
import '../category_pill_row.dart';

/// OpenStreetMap's standard tile server (free; attribution required).
const osmTiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Remaps a light OSM tile into the Nocturne ground: luminance is inverted
/// and laid between the screen colour (#161826, land) and a soft
/// lavender-grey (labels), so roads read as dark channels and water as a
/// slightly lighter sheet. One matrix; no tile restyling service needed.
const darkTileMatrix = <double>[
  -0.1488, -0.5006, -0.0505, 0, 190.5, //
  -0.1488, -0.5006, -0.0505, 0, 192.5, //
  -0.1531, -0.5149, -0.0520, 0, 210.6, //
  0, 0, 0, 1, 0,
];

/// OSM tiles drawn through [darkTileMatrix].
class DarkTileLayer extends StatelessWidget {
  const DarkTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: osmTiles,
      userAgentPackageName: 'com.ceylonreview.ceylon_review',
      tileBuilder: (context, tile, _) => ColorFiltered(
        colorFilter: const ColorFilter.matrix(darkTileMatrix),
        child: tile,
      ),
    );
  }
}

/// A small "© OpenStreetMap contributors" credit for map surfaces.
class OsmCredit extends StatelessWidget {
  const OsmCredit({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgDeep.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

/// Teardrop map pin in a category's colour, with the category icon.
/// [selected] lifts and enlarges it with a glow.
class PlacePin extends StatelessWidget {
  const PlacePin({
    super.key,
    required this.category,
    this.selected = false,
    this.size = 40,
  });

  final PlaceCategory category;
  final bool selected;
  final double size;

  /// Height of the pin's box for a given [size]: the tip sits on the
  /// bottom edge, so markers should use `Alignment.topCenter`.
  static double heightFor(double size) => size * 1.25;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.categoryColor(category);
    final scale = selected ? 1.18 : 1.0;
    return AnimatedScale(
      scale: scale,
      alignment: Alignment.bottomCenter,
      duration: Motion.of(context, AppMotion.medium),
      curve: AppMotion.emphasized,
      child: SizedBox(
        width: size,
        height: heightFor(size),
        child: CustomPaint(
          painter: _PinPainter(color: color, glow: selected),
          child: Align(
            alignment: const Alignment(0, -0.42),
            child: Icon(
              CategoryPillRow.iconOf(category),
              size: size * 0.42,
              color: AppColors.bgDeep,
            ),
          ),
        ),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter({required this.color, required this.glow});

  final Color color;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final r = w / 2;
    final c = Offset(r, r);
    final tip = Offset(r, size.height);
    // Circle head joined to the tip by two tangents.
    final angle = math.asin(r / (size.height - r));
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(c.dx - r * math.cos(angle), c.dy + r * math.sin(angle))
      ..arcTo(Rect.fromCircle(center: c, radius: r), math.pi - angle,
          math.pi + 2 * angle, false)
      ..close();

    if (glow) {
      canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: 0.55)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    }
    canvas.drawShadow(path, Colors.black, 4, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.bgDeep.withValues(alpha: 0.6));
  }

  @override
  bool shouldRepaint(_PinPainter old) =>
      old.color != color || old.glow != glow;
}
