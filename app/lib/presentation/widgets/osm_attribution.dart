import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_spacing.dart';

/// OpenStreetMap tile endpoint shared by every map in the app.
const osmTileUrlTemplate = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Where the "© OpenStreetMap contributors" credit links to.
final osmCopyrightUri = Uri.parse('https://www.openstreetmap.org/copyright');

/// Visible "© OpenStreetMap contributors" credit, linked to
/// [osmCopyrightUri]. The OSM tile usage policy and the ODbL require it on
/// every map that shows OSM tiles. Add it as the last `FlutterMap` child.
///
/// It sits inside the ambient safe area, so on a tab of the app shell,
/// which uses `Scaffold.extendBody`, it clears the floating nav bar. Pass
/// `respectSafeArea: false` for a small inline map that is not at a screen
/// edge, so the device insets do not push it away from the map's corner.
///
/// Unlike flutter_map's `SimpleAttributionWidget` (a fixed `Row`), the text
/// wraps instead of overflowing on narrow maps or at large text scales.
class OsmAttribution extends StatelessWidget {
  const OsmAttribution({
    super.key,
    this.alignment = Alignment.bottomLeft,
    this.respectSafeArea = true,
  }) : badge = false;

  /// The credit at the right, for a map that positions it itself: give it
  /// both side insets (e.g. `Positioned(left:, right:, bottom:)`) and it
  /// keeps to its text's width, wrapping rather than spilling past the
  /// map's left edge at large text sizes.
  const OsmAttribution.badge({super.key})
      : alignment = Alignment.bottomRight,
        respectSafeArea = false,
        badge = true;

  static const text = '© OpenStreetMap contributors';

  final Alignment alignment;
  final bool respectSafeArea;
  final bool badge;

  static Future<void> openCopyright() =>
      launchUrl(osmCopyrightUri, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppRadius.sm);

    final label = Material(
      color: scheme.surface.withValues(alpha: 0.85),
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: openCopyright,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Semantics(
            link: true,
            child: Text(
              text,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurface,
                decoration: TextDecoration.underline,
                decorationColor: scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
    if (badge) {
      return Align(alignment: alignment, heightFactor: 1, child: label);
    }

    final credit = Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: label,
      ),
    );

    return respectSafeArea ? SafeArea(child: credit) : credit;
  }
}
