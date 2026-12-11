import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n_ext.dart';

import '../../application/favorites_provider.dart';
import '../../application/reviews_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models/place.dart';
import '../l10n/category_labels.dart';
import '../l10n/display_format.dart';
import 'save_toggle.dart';
import 'section_header.dart';
import 'ui/cinematic_image.dart';
import 'ui/depth_card.dart';
import 'place_photo.dart';

/// Place card (design system v2): cinematic photo tile with a category
/// hairline, glass save button and "You: 4★" badge over the image, then a
/// dotted category kicker, the name and a meta row below it.
///
/// Two layouts: compact carousel card ([width] set, 4:3 photo) and full-width
/// list card (16:9 photo). Press feedback comes from [DepthCard].
class PlaceCard extends ConsumerWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.width,
    this.distanceKm,
  });

  final Place place;
  final VoidCallback onTap;

  /// When set, renders the compact carousel layout.
  final double? width;

  /// Distance from the device's current location, in kilometres. Shown next
  /// to the district when available.
  final double? distanceKm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final tokens = context.tokens;
    final color = AppColors.categoryColor(place.category);
    final isFavorite =
        (ref.watch(myFavoriteIdsProvider).value ?? const {}).contains(place.id);
    final myRating = ref.watch(myReviewRatingsProvider)[place.id];
    final compact = width != null;

    final card = DepthCard(
      onTap: onTap,
      glowColor: color,
      semanticLabel: place.name,
      child: LayoutBuilder(builder: (context, constraints) {
        // In a fixed-height carousel the photo absorbs whatever the text
        // block needs (large text / long translations), so the card never
        // overflows; elsewhere the photo keeps its aspect ratio.
        final fillHeight = compact && constraints.hasBoundedHeight;
        Widget photoFrame(Widget photo) => fillHeight
            ? Expanded(child: photo)
            : AspectRatio(aspectRatio: compact ? 4 / 3 : 16 / 9, child: photo);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            photoFrame(
              PlacePhoto(
                place: place,
                scrim: Scrim.soft,
                hairline: color,
                glowColor: color,
                overlay: Stack(
                  children: [
                    if (myRating != null)
                      Positioned(
                        top: AppSpacing.sm,
                        left: AppSpacing.sm,
                        child: _PhotoBadge(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star_rounded,
                                  size: 12, color: tokens.star),
                              const SizedBox(width: 4),
                              Text(
                                l10n.youRated('$myRating'),
                                style: AppTypography.overline(
                                    AppColors.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Bottom-left badges: community attribution and, on
                    // compact cards (no room below), the open/closed state.
                    if (place.addedBy != null ||
                        (compact && place.isOpenNow != null))
                      Positioned(
                        left: AppSpacing.sm,
                        bottom: AppSpacing.sm,
                        right: AppSpacing.sm,
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (place.addedBy != null)
                              _PhotoBadge(
                                child: Text(l10n.community,
                                    style: AppTypography.overline(
                                        AppColors.textPrimary)),
                              ),
                            if (compact && place.isOpenNow != null)
                              _PhotoBadge(
                                  child:
                                      _OpenNowChip(isOpen: place.isOpenNow!)),
                          ],
                        ),
                      ),
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: IconButton(
                        tooltip: isFavorite
                            ? l10n.removeFromSaved
                            : l10n.savePlace,
                        onPressed: () =>
                            toggleSavedPlace(context, ref, place.id),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              tokens.bgDeep.withValues(alpha: 0.45),
                          side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        icon: AnimatedSwitcher(
                          duration: Motion.of(context, AppMotion.micro),
                          transitionBuilder: (child, a) =>
                              ScaleTransition(scale: a, child: child),
                          child: Icon(
                            isFavorite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            key: ValueKey(isFavorite),
                            size: 20,
                            color: isFavorite ? color : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md,
                  AppSpacing.md, compact ? AppSpacing.sm : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Kicker(place.category.localizedLabel(l10n),
                      color: color, dot: true),
                  SizedBox(height: compact ? 4 : 6),
                  Text(
                    place.name,
                    style: compact
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: compact ? 4 : 6),
                  _MetaRow(
                    rated: place.isRated,
                    rating: place.isRated ? place.ratingLabel : l10n.newPlace,
                    // Compact cards are as narrow as half a phone screen:
                    // the count alone there, so the distance keeps its room.
                    count: !place.isRated
                        ? ''
                        : compact
                            ? ' (${place.reviewCountLabel})'
                            : ' · ${reviewsLabel(l10n, place.reviewCount)}',
                    where: distanceKm != null
                        ? formatDistanceKm(distanceKm!)
                        : place.district,
                  ),
                  if (!compact && place.isOpenNow != null) ...[
                    const SizedBox(height: 6),
                    _OpenNowChip(isOpen: place.isOpenNow!),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
    );

    return width != null ? SizedBox(width: width, child: card) : card;
  }
}

/// Small dark chip readable over photography.
class _PhotoBadge extends StatelessWidget {
  const _PhotoBadge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.tokens.bgDeep.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: child,
    );
  }
}

class _OpenNowChip extends StatelessWidget {
  const _OpenNowChip({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isOpen ? AppColors.positive : AppColors.negative;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            isOpen ? context.l10n.openNow : context.l10n.closed,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// ★ rating · count on the left, ↗ distance (or district) on the right.
///
/// When the card is too narrow for both, the count gives way (the distance
/// is the more useful of the two), then the glyph, then the text is cut.
class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.rated,
    required this.rating,
    required this.count,
    required this.where,
  });

  /// False for a place nobody has reviewed: [rating] is then "New",
  /// shown without a star.
  final bool rated;
  final String rating;
  final String count;
  final String where;

  static const _star = 15.0 + 3;
  static const _gap = AppSpacing.sm;
  static const _glyph = 12.0 + 3;

  static double _width(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final style = theme.textTheme.labelSmall;
    final ratingStyle = theme.textTheme.labelMedium;

    return LayoutBuilder(builder: (context, constraints) {
      final free = constraints.maxWidth -
          (rated ? _star : 0) -
          _width(context, rating, ratingStyle).ceilToDouble();
      final whereWidth = _gap + _glyph + _width(context, where, style);
      final showCount = _width(context, count, style) + whereWidth <= free - 1;
      final showGlyph = free >= _gap + _glyph + 24;

      final whereText = Text(where,
          style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
      final glyph = [
        const SizedBox(width: _gap),
        Icon(Icons.near_me_rounded, size: 12, color: tokens.textMuted),
        const SizedBox(width: 3),
      ];

      return Row(
        children: [
          if (rated) ...[
            Icon(Icons.star_rounded, size: 15, color: tokens.star),
            const SizedBox(width: 3),
          ],
          Text(rating,
              style: rated
                  ? ratingStyle
                  : ratingStyle?.copyWith(color: tokens.accentBright)),
          if (showCount) ...[
            // Both fit: the count takes the slack, the distance sits right.
            Expanded(
              child: Text(count,
                  style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            ...glyph,
            whereText,
          ] else
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (showGlyph) ...glyph,
                  Flexible(child: whereText),
                ],
              ),
            ),
        ],
      );
    });
  }
}
