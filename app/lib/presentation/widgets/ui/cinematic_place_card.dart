import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../domain/models/place.dart';
import '../../l10n/category_labels.dart';
import '../../l10n/display_format.dart';
import '../section_header.dart';
import 'cinematic_image.dart';
import 'depth_card.dart';
import 'rating_inline.dart';
import '../place_photo.dart';

/// Portrait "film still" card for featured destinations: full-bleed photo,
/// category light glowing beneath the card, dotted kicker, serif name and a
/// rating line — all from the real [Place]. Designed for
/// [PerspectiveCarousel] (Home featured rail, onboarding).
///
/// [heroTag], when set, wraps the photo in a [Hero] for the shared-element
/// flight into Place detail.
class CinematicPlaceCard extends StatelessWidget {
  const CinematicPlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.distanceKm,
    this.heroTag,
    this.trailing,
  });

  final Place place;
  final VoidCallback onTap;
  final double? distanceKm;
  final Object? heroTag;

  /// Top-right slot (e.g. a save button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final color = AppColors.categoryColor(place.category);

    Widget photo = PlacePhoto(
      place: place,
      scrim: Scrim.card,
      glowColor: color,
      describe: true,
    );
    if (heroTag != null) photo = Hero(tag: heroTag!, child: photo);

    final meta = [
      if (distanceKm != null) formatDistanceKm(distanceKm!),
      place.district,
    ].join(' · ');

    return DepthCard(
      onTap: onTap,
      tilt: true,
      depth: Depth.float,
      glowColor: color,
      borderRadius: AppRadius.xl,
      semanticLabel: place.name,
      child: Stack(
        fit: StackFit.expand,
        children: [
          photo,
          // Category light pooling at the bottom edge of the frame.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 140,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 1.4),
                    radius: 1.2,
                    colors: [color.withValues(alpha: 0.30), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          if (trailing != null)
            Positioned(
                top: AppSpacing.md, right: AppSpacing.md, child: trailing!),
          Positioned(
            left: AppSpacing.xlg,
            right: AppSpacing.xlg,
            bottom: AppSpacing.xlg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Kicker(place.category.localizedLabel(l10n),
                    color: color, dot: true),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  place.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.displayMedium
                      ?.copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    RatingInline(
                      place: place,
                      starSize: 16,
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        [
                          if (place.isRated)
                            reviewsLabel(l10n, place.reviewCount),
                          if (meta.isNotEmpty) meta,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
