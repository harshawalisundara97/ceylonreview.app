import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/place_images_provider.dart';
import '../../core/l10n_ext.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models/category.dart';
import '../../domain/models/place.dart';
import '../../domain/models/place_image.dart';

/// A place's photo, filling its box with `BoxFit.cover`.
///
/// Uses the curated photo from `place_images` when there is one (the WebP
/// variant that suits the box width at this screen density, cropped around
/// its focal point), else `Place.imageUrl`, else — or if loading fails — the
/// designed [PlacePhotoPlaceholder].
class PlacePhoto extends ConsumerWidget {
  const PlacePhoto({
    super.key,
    required this.place,
    this.showPlaceholderLabel = false,
  });

  final Place place;

  /// Show "Photo coming soon" under the placeholder icon (large boxes only).
  final bool showPlaceholderLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroes = ref.watch(placeHeroImagesProvider);
    final placeholder = PlacePhotoPlaceholder(
      category: place.category,
      showLabel: showPlaceholderLabel,
    );
    final backdrop = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
    );
    // Wait for the curated list (one small query, cached) rather than load
    // the fallback image first and then swap.
    if (heroes.isLoading && !heroes.hasValue) return backdrop;
    final hero = heroes.value?[place.id];

    return LayoutBuilder(builder: (context, constraints) {
      final logicalWidth = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : MediaQuery.sizeOf(context).width;
      final pixelWidth = logicalWidth * MediaQuery.devicePixelRatioOf(context);
      final url = hero?.urlForWidth(pixelWidth) ?? place.imageUrl;
      if (url.isEmpty) return placeholder;
      return Image.network(
        url,
        fit: BoxFit.cover,
        alignment: hero?.alignment ?? Alignment.center,
        semanticLabel: hero?.altText ?? place.name,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
            wasSynchronouslyLoaded || frame != null ? child : backdrop,
        errorBuilder: (_, __, ___) => placeholder,
      );
    });
  }
}

/// Designed stand-in for a place without a usable photo: the category's
/// colour and icon, never a stock or unrelated image.
class PlacePhotoPlaceholder extends StatelessWidget {
  const PlacePhotoPlaceholder({
    super.key,
    required this.category,
    this.showLabel = false,
  });

  final PlaceCategory category;
  final bool showLabel;

  static IconData iconOf(PlaceCategory category) => switch (category) {
        PlaceCategory.home => Icons.explore_rounded,
        PlaceCategory.food => Icons.restaurant_rounded,
        PlaceCategory.nature => Icons.forest_rounded,
        PlaceCategory.beach => Icons.beach_access_rounded,
        PlaceCategory.hotels => Icons.hotel_rounded,
        PlaceCategory.temples => Icons.temple_buddhist_rounded,
        PlaceCategory.shopping => Icons.shopping_bag_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final seed = AppColors.seedOf(category);
    final label = context.l10n.photoComingSoon;
    return Semantics(
      label: label,
      image: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(seed.withValues(alpha: 0.38),
                  theme.colorScheme.surfaceContainerHigh),
              Color.alphaBlend(seed.withValues(alpha: 0.10),
                  theme.colorScheme.surfaceContainerHigh),
            ],
          ),
        ),
        child: LayoutBuilder(builder: (context, c) {
          final size = (c.biggest.shortestSide * 0.28).clamp(20.0, 72.0);
          return Align(
            alignment: showLabel ? const Alignment(0, -0.3) : Alignment.center,
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(iconOf(category),
                      size: size, color: seed.withValues(alpha: 0.75)),
                  if (showLabel) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      label,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// "Photo: Author · Licence" under a curated photo; tap for the full credit.
class PhotoCreditLine extends ConsumerWidget {
  const PhotoCreditLine({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hero = ref.watch(placeHeroImagesProvider).value?[place.id];
    if (hero == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => showPhotoCreditSheet(context, hero),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Icon(Icons.photo_camera_outlined,
                size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${context.l10n.photoBy(hero.author)} · ${hero.licence}',
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.info_outline_rounded,
                size: 14, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Full credit: attribution, licence and source, selectable and copyable.
Future<void> showPhotoCreditSheet(BuildContext context, PlaceImage image) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      final l10n = context.l10n;
      Widget field(String label, String value) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                const SizedBox(height: 2),
                SelectableText(value, style: theme.textTheme.bodySmall),
              ],
            ),
          );
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.photoCredits, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              SelectableText(image.attributionText,
                  style: theme.textTheme.bodyMedium),
              field(
                  l10n.photoLicence,
                  [image.licence, image.licenceUrl]
                      .whereType<String>()
                      .join('\n')),
              field(l10n.photoSource, image.sourceUrl),
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l10n.copyCredit),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(
                        text: '${image.attributionText}\n${image.sourceUrl}'));
                    messenger.showSnackBar(
                        SnackBar(content: Text(l10n.creditCopied)));
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
