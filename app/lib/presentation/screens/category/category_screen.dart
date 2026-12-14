import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../application/category_theme_provider.dart';
import '../../../application/location_provider.dart';
import '../../../application/place_filters_provider.dart';
import '../../../application/places_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/place.dart';
import '../../../domain/models/place_filters.dart';
import '../../l10n/category_labels.dart';
import '../../l10n/display_format.dart';
import '../../widgets/category_pill_row.dart';
import '../../widgets/filters_bottom_sheet.dart';
import '../../widgets/place_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/cinematic_image.dart';
import '../../widgets/ui/cinematic_place_card.dart';
import '../../widgets/ui/glass.dart';
import '../../widgets/ui/reveal.dart';
import '../../widgets/ui/skeleton.dart';
import '../place_detail/place_detail_screen.dart';
import '../../widgets/place_photo.dart';

/// Category Explore: an immersive photo hero for the active category, the
/// category rail pinned under it, sort chips, and a feature-tile + pair
/// rhythm instead of a uniform grid. Switching category cross-fades the
/// hero, glow and accents.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  static const railHeight = 60.0;

  /// Hero height for a screen of [screenHeight]: about 42 % of it.
  static double heroHeight(double screenHeight) =>
      (screenHeight * 0.42).clamp(300.0, 380.0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final category = ref.watch(activeCategoryProvider);
    final all = ref.watch(placesByCategoryProvider(category));
    final places = ref.watch(filteredPlacesProvider(category));
    final filters = ref.watch(placeFiltersProvider);
    final position = ref.watch(locationProvider).value;
    final from = position == null
        ? null
        : latlong.LatLng(position.latitude, position.longitude);
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: CategoryGlow(
        alignment: const Alignment(0, -0.2),
        child: CustomScrollView(
          key: const Key('category-scroll'),
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: heroHeight(size.height),
              automaticallyImplyLeading: false,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              surfaceTintColor: Colors.transparent,
              leadingWidth: AppSpacing.gutter + AppSpacing.minTap,
              leading: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.gutter),
                child: Center(
                  child: GlassIconButton(
                    icon: Icons.chevron_left_rounded,
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
              actions: [
                _FilterButton(
                  active: filters.isActive,
                  onPressed: () => showFiltersSheet(context, ref, category),
                ),
                const SizedBox(width: AppSpacing.gutter),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                stretchModes: const [StretchMode.zoomBackground],
                background: _Hero(category: category, places: all.value),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(railHeight),
                child: Container(
                  height: railHeight,
                  alignment: Alignment.center,
                  child: const CategoryPillRow(),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _SortChips(category: category)),
            ...places.when(
              loading: () => [
                const SliverPadding(
                  padding: EdgeInsets.all(AppSpacing.gutter),
                  sliver: SliverToBoxAdapter(
                    child: Column(children: [
                      AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Skeleton(radius: AppRadius.xl),
                      ),
                      SizedBox(height: AppSpacing.md),
                      Row(children: [
                        Expanded(child: Skeleton(height: 240)),
                        SizedBox(width: AppSpacing.md),
                        Expanded(child: Skeleton(height: 240)),
                      ]),
                    ]),
                  ),
                ),
              ],
              error: (_, __) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(l10n.couldNotLoadPlaces)),
                ),
              ],
              data: (list) => [
                if (list.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyFilters(active: filters.isActive),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        AppSpacing.sm,
                        AppSpacing.gutter,
                        bottomInset + AppSpacing.xxl),
                    sliver: SliverList.list(
                      children: [
                        for (final (i, row) in rhythmRows(list).indexed)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Reveal(
                              index: i,
                              child: _RhythmRow(places: row, from: from),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Splits [places] into the grid rhythm: one full-width feature tile, then
/// a pair, repeated. A single place left over becomes a feature tile.
@visibleForTesting
List<List<Place>> rhythmRows(List<Place> places) {
  final rows = <List<Place>>[];
  var i = 0;
  var feature = true;
  while (i < places.length) {
    if (feature || i == places.length - 1) {
      rows.add([places[i]]);
      i += 1;
    } else {
      rows.add([places[i], places[i + 1]]);
      i += 2;
    }
    feature = !feature;
  }
  return rows;
}

/// The category's best-rated photo under a heavy scrim, with the counts,
/// serif title and blurb. Cross-fades when the category changes.
class _Hero extends StatelessWidget {
  const _Hero({required this.category, required this.places});

  final PlaceCategory category;

  /// Every place in the category (unfiltered), or null while loading.
  final List<Place>? places;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final color = AppColors.categoryColor(category);
    final list = places ?? const <Place>[];
    final best = list.isEmpty
        ? null
        : list.reduce((a, b) => b.rating > a.rating ||
                (b.rating == a.rating && b.reviewCount > a.reviewCount)
            ? b
            : a);
    final reviews = list.fold<int>(0, (sum, p) => sum + p.reviewCount);

    // The pinned pill row rises faster than the parallax photo, so fade the
    // text out over the first part of the collapse instead of letting it
    // slide under the pills. Scroll-driven, so it holds under reduced motion.
    final bar =
        context.dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    var textOpacity = 1.0;
    if (bar != null && bar.maxExtent > bar.minExtent) {
      final t = ((bar.currentExtent - bar.minExtent) /
              (bar.maxExtent - bar.minExtent))
          .clamp(0.0, 1.0);
      textOpacity = ((t - 0.7) / 0.3).clamp(0.0, 1.0);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: Motion.of(context, AppMotion.slow),
          child: PlacePhoto(
            key: ValueKey('hero-${category.name}-${best?.id}'),
            place: best,
            glowColor: color,
            scrim: Scrim.hero,
          ),
        ),
        // Category light from the lower edge of the scene.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.6, 1.1),
              radius: 1.1,
              colors: [color.withValues(alpha: 0.26), Colors.transparent],
            ),
          ),
        ),
        Positioned(
          left: AppSpacing.gutter,
          right: AppSpacing.gutter,
          bottom: CategoryScreen.railHeight + AppSpacing.md,
          child: Opacity(
            opacity: textOpacity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (places != null)
                  Kicker(
                    key: const Key('category-counts'),
                    '${l10n.nPlaces('${list.length}')} · '
                    '${reviewsLabel(l10n, reviews)}',
                    color: color,
                    dot: true,
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  category == PlaceCategory.home
                      ? l10n.exploreSriLanka
                      : category.localizedDisplayName(l10n),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.displayLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Text(
                    category.localizedBlurb(l10n),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: context.tokens.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.active, required this.onPressed});

  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: active,
      smallSize: 8,
      backgroundColor: context.tokens.accentBright,
      child: GlassIconButton(
        icon: Icons.tune_rounded,
        tooltip: context.l10n.filters,
        onPressed: onPressed,
      ),
    );
  }
}

/// Rating · Nearest · Price, on the shared filters.
class _SortChips extends ConsumerWidget {
  const _SortChips({required this.category});

  final PlaceCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(placeFiltersProvider);
    final location = ref.watch(locationProvider);
    final sorts = [
      PlaceSort.rating,
      PlaceSort.distance,
      if (categoryHasPricing(category)) PlaceSort.price,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            key: const Key('category-sort'),
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final sort in sorts)
                ChoiceChip(
                  label: Text(sort.localizedLabel(l10n)),
                  selected: filters.sortBy == sort,
                  showCheckmark: false,
                  onSelected: (_) {
                    if (sort == PlaceSort.distance && location.value == null) {
                      ref.read(locationProvider.notifier).refresh();
                    }
                    ref.read(placeFiltersProvider.notifier).setSortBy(sort);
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
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

class _RhythmRow extends StatelessWidget {
  const _RhythmRow({required this.places, required this.from});

  final List<Place> places;
  final latlong.LatLng? from;

  void _open(BuildContext context, Place place) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PlaceDetailScreen(placeId: place.id)),
      );

  @override
  Widget build(BuildContext context) {
    if (places.length == 1) {
      final place = places.single;
      return AspectRatio(
        aspectRatio: 16 / 10,
        child: CinematicPlaceCard(
          place: place,
          distanceKm: distanceToPlaceKm(from, place),
          onTap: () => _open(context, place),
        ),
      );
    }
    return LayoutBuilder(builder: (context, constraints) {
      final tileWidth = (constraints.maxWidth - AppSpacing.md) / 2;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, place) in places.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            PlaceCard(
              place: place,
              width: tileWidth,
              distanceKm: distanceToPlaceKm(from, place),
              onTap: () => _open(context, place),
            ),
          ],
        ],
      );
    });
  }
}

class _EmptyFilters extends ConsumerWidget {
  const _EmptyFilters({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // An empty category with no filters has nothing honest to say.
    if (!active) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.filter_alt_off_rounded,
              size: 44, color: context.tokens.categoryColor),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.noPlacesMatchFilters,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: () => ref.read(placeFiltersProvider.notifier).reset(),
            child: Text(l10n.resetFilters),
          ),
        ],
      ),
    );
  }
}
