import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/geo/sri_lanka_outline.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/place.dart';
import 'dark_map.dart';

/// Projects (longitude, latitude) onto a tilted island slab that fits a
/// box. Shared by the painter and the pin layer so pins sit exactly on the
/// coastline they belong to. Pure, so it is unit tested.
class IslandProjection {
  IslandProjection({
    required this.size,
    required this.tilt,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 40),
  }) {
    final usable = padding.deflateSize(size);
    final aspect = _spanX / _spanY;
    var w = usable.width;
    var h = w / aspect;
    if (h > usable.height) {
      h = usable.height;
      w = h * aspect;
    }
    _flat = Rect.fromCenter(
      center: padding.topLeft + Offset(usable.width / 2, usable.height / 2),
      width: w,
      height: h,
    );
    _matrix = Matrix4.identity()
      ..translateByDouble(_flat.center.dx, _flat.center.dy, 0, 1)
      ..setEntry(3, 2, 0.0011)
      ..rotateX(tilt)
      ..translateByDouble(-_flat.center.dx, -_flat.center.dy, 0, 1);
  }

  final Size size;

  /// Rotation about the horizontal axis, in radians (0 = flat map).
  final double tilt;
  final EdgeInsets padding;

  static const minLng = 79.6, maxLng = 81.95, minLat = 5.85, maxLat = 9.9;

  /// Longitude degrees are shorter than latitude degrees at ~8°N.
  static final double _lngScale = math.cos(7.8 * math.pi / 180);
  static final double _spanX = (maxLng - minLng) * _lngScale;
  static const double _spanY = maxLat - minLat;

  late final Rect _flat;
  late final Matrix4 _matrix;

  /// The untilted map position of a coordinate.
  Offset flat(double lng, double lat) => Offset(
        _flat.left + (lng - minLng) * _lngScale / _spanX * _flat.width,
        _flat.top + (maxLat - lat) / _spanY * _flat.height,
      );

  /// The on-screen position of a coordinate on the tilted slab.
  Offset project(double lng, double lat) =>
      MatrixUtils.transformPoint(_matrix, flat(lng, lat));

  Path outline() {
    final path = Path();
    for (final (i, (lng, lat)) in sriLankaOutline.indexed) {
      final p = project(lng, lat);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }
}

/// The island as a lit slab, tilted towards the viewer, with upright
/// ("billboard") pins for [places]. The tilt eases in once (static under
/// reduced motion). Tapping a pin calls [onSelect].
class IslandDiorama extends StatefulWidget {
  const IslandDiorama({
    super.key,
    required this.places,
    required this.selectedId,
    required this.onSelect,
    this.user,
    this.bottomInset = 0,
  });

  final List<Place> places;
  final String? selectedId;
  final ValueChanged<Place> onSelect;

  /// The user's position as (longitude, latitude), if known.
  final (double, double)? user;

  /// Space at the bottom covered by other UI (carousel, nav bar).
  final double bottomInset;

  static const tilt = 0.62;

  @override
  State<IslandDiorama> createState() => _IslandDioramaState();
}

class _IslandDioramaState extends State<IslandDiorama>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: AppMotion.camera * 2);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_intro.isAnimating || _intro.isCompleted) return;
    if (Motion.reduced(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LayoutBuilder(builder: (context, c) {
      final size = c.biggest;
      return AnimatedBuilder(
        animation: _intro,
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(_intro.value);
          final projection = IslandProjection(
            size: size,
            tilt: IslandDiorama.tilt * t,
            padding: EdgeInsets.fromLTRB(28, 132, 28, 28 + widget.bottomInset),
          );
          // Back to front, so nearer pins overlap farther ones.
          final pins = [
            for (final p in widget.places)
              (p, projection.project(p.longitude, p.latitude)),
          ]..sort((a, b) {
              final selA = a.$1.id == widget.selectedId ? 1 : 0;
              final selB = b.$1.id == widget.selectedId ? 1 : 0;
              if (selA != selB) return selA - selB;
              return a.$2.dy.compareTo(b.$2.dy);
            });
          final user = widget.user == null
              ? null
              : projection.project(widget.user!.$1, widget.user!.$2);

          return Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SlabPainter(
                  projection: projection,
                  edge: tokens.categoryColor,
                  accent: tokens.accent,
                  depth: 16 * t,
                ),
              ),
            ),
            if (user != null)
              Positioned(
                left: user.dx - 9,
                top: user.dy - 9,
                child: const IgnorePointer(child: _UserDot()),
              ),
            for (final (place, at) in pins)
              _BillboardPin(
                place: place,
                at: at,
                selected: place.id == widget.selectedId,
                onTap: () => widget.onSelect(place),
              ),
          ]);
        },
      );
    });
  }
}

class _BillboardPin extends StatelessWidget {
  const _BillboardPin({
    required this.place,
    required this.at,
    required this.selected,
    required this.onTap,
  });

  final Place place;
  final Offset at;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 40.0 : 30.0;
    final height = PlacePin.heightFor(size);
    // The touch target is at least 44 wide, centred on the pin's tip.
    const target = AppSpacing.minTap;
    return Positioned(
      left: at.dx - target / 2,
      top: at.dy - height,
      width: target,
      height: height + 6,
      child: Semantics(
        button: true,
        selected: selected,
        label: place.name,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(children: [
            PlacePin(category: place.category, selected: selected, size: size),
            // Contact shadow where the pin meets the slab.
            Container(
              width: size * 0.5,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.black.withValues(alpha: 0.45),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tokens.accentBright,
        border: Border.all(color: AppColors.textPrimary, width: 3),
        boxShadow: [
          BoxShadow(
              color: tokens.accentBright.withValues(alpha: 0.6), blurRadius: 12),
        ],
      ),
    );
  }
}

class _SlabPainter extends CustomPainter {
  _SlabPainter({
    required this.projection,
    required this.edge,
    required this.accent,
    required this.depth,
  });

  final IslandProjection projection;
  final Color edge;
  final Color accent;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final top = projection.outline();
    final bounds = top.getBounds();

    // Ambient shadow on the "sea".
    canvas.drawPath(
      top.shift(Offset(0, depth + 18)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );

    // The slab's thickness: the outline stepped down, darkest at the base.
    const steps = 8;
    for (var i = steps; i >= 1; i--) {
      final f = i / steps;
      canvas.drawPath(
        top.shift(Offset(0, depth * f)),
        Paint()
          ..color = Color.lerp(
              AppColors.surfaceRaised, AppColors.bgDeep, f)!,
      );
    }
    // A thin rim of category light along the base edge.
    canvas.drawPath(
      top.shift(Offset(0, depth)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = edge.withValues(alpha: 0.35),
    );

    // The top face, lit from the north.
    canvas.drawPath(
      top,
      Paint()
        ..shader = ui.Gradient.linear(
          bounds.topCenter,
          bounds.bottomCenter,
          [
            Color.lerp(AppColors.surfaceHigh, accent, 0.18)!,
            AppColors.surface,
          ],
        ),
    );

    // Faint graticule clipped to the island, for scale and depth.
    canvas.save();
    canvas.clipPath(top);
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = AppColors.textPrimary.withValues(alpha: 0.06);
    for (var lat = 6.0; lat <= 9.75; lat += 0.5) {
      canvas.drawLine(projection.project(IslandProjection.minLng, lat),
          projection.project(IslandProjection.maxLng, lat), grid);
    }
    for (var lng = 79.75; lng <= 81.9; lng += 0.5) {
      canvas.drawLine(projection.project(lng, IslandProjection.minLat),
          projection.project(lng, IslandProjection.maxLat), grid);
    }
    canvas.restore();

    // Coastline: a soft glow and a crisp line.
    canvas.drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = edge.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      top,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round
        ..color = edge.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_SlabPainter old) =>
      old.projection.tilt != projection.tilt ||
      old.projection.size != projection.size ||
      old.edge != edge ||
      old.depth != depth;
}
