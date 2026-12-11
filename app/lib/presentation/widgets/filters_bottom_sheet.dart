import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n_ext.dart';

import '../../application/location_provider.dart';
import '../../application/place_filters_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models/category.dart';
import '../../domain/models/place_filters.dart';
import '../l10n/display_format.dart';

/// Categories where a price level is meaningful. Hidden for temples, nature,
/// and beach — those places aren't priced.
bool categoryHasPricing(PlaceCategory category) => switch (category) {
      PlaceCategory.food ||
      PlaceCategory.hotels ||
      PlaceCategory.shopping =>
        true,
      PlaceCategory.home => true,
      PlaceCategory.nature ||
      PlaceCategory.beach ||
      PlaceCategory.temples =>
        false,
    };

Future<void> showFiltersSheet(
    BuildContext context, WidgetRef ref, PlaceCategory category) {
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => _FiltersSheet(category: category),
  );
}

class _FiltersSheet extends ConsumerWidget {
  const _FiltersSheet({required this.category});

  final PlaceCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final filters = ref.watch(placeFiltersProvider);
    final notifier = ref.read(placeFiltersProvider.notifier);
    final location = ref.watch(locationProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.filters, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            if (categoryHasPricing(category)) ...[
              Text(l10n.price, style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final level in [1, 2, 3])
                    ChoiceChip(
                      label: Text('₨' * level),
                      selected: filters.priceLevel == level,
                      onSelected: (selected) =>
                          notifier.setPriceLevel(selected ? level : null),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(l10n.hours, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.openNow),
              value: filters.openNowOnly,
              onChanged: notifier.setOpenNowOnly,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.sortBy, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final sort in PlaceSort.values)
                  ChoiceChip(
                    label: Text(sort.localizedLabel(l10n)),
                    selected: filters.sortBy == sort,
                    onSelected: (selected) {
                      if (!selected) return;
                      if (sort == PlaceSort.distance &&
                          location.value == null) {
                        ref.read(locationProvider.notifier).refresh();
                      }
                      notifier.setSortBy(sort);
                    },
                  ),
              ],
            ),
            if (filters.sortBy == PlaceSort.distance &&
                location.value == null &&
                !location.isLoading) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.locationAccessSortByDistance,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                TextButton(
                  onPressed: notifier.reset,
                  child: Text(l10n.reset),
                ),
                const Spacer(),
                FilledButton(
                  // The theme's default minimumSize is Size.fromHeight(...),
                  // an infinite width meant for full-bleed buttons. This
                  // button sits inline next to a Spacer, which itself gives
                  // an unbounded width — combined, that produces an invalid
                  // infinite-width layout. Give it a finite floor instead.
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(88, AppSpacing.minTap)),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.apply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
