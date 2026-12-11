import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/place_images_provider.dart';
import '../../../application/places_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/place_photo.dart';

/// Every curated place photo with the credit its licence requires.
class PhotoCreditsScreen extends ConsumerWidget {
  const PhotoCreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final heroes = ref.watch(placeHeroImagesProvider).value ?? const {};
    final places = ref.watch(allPlacesProvider).value ?? const [];
    final credited = places.where((p) => heroes.containsKey(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoCredits)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.sm,
                AppSpacing.gutter, AppSpacing.md),
            child: Text(l10n.photoCreditsIntro,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: context.tokens.textSecondary)),
          ),
          if (credited.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              child: Text(l10n.noPhotoCredits,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: context.tokens.textMuted)),
            ),
          for (final place in credited)
            ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox.square(
                    dimension: 48, child: PlacePhoto(place: place)),
              ),
              title: Text(place.name),
              subtitle: Text(heroes[place.id]!.attributionText,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => showPhotoCreditSheet(context, heroes[place.id]!),
            ),
        ],
      ),
    );
  }
}
