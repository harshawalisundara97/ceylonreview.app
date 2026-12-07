import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../application/auth_provider.dart';
import '../../../application/category_theme_provider.dart';
import '../../../application/location_provider.dart';
import '../../../application/place_filters_provider.dart';
import '../../../application/places_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/place.dart';
import '../../l10n/category_labels.dart';
import '../../l10n/display_format.dart';
import '../../widgets/category_pill_row.dart';
import '../../widgets/filters_bottom_sheet.dart';
import '../../widgets/place_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/cinematic_image.dart';
import '../../widgets/ui/cinematic_place_card.dart';
import '../../widgets/ui/depth_card.dart';
import '../../widgets/ui/glass.dart';
import '../../widgets/ui/perspective_carousel.dart';
import '../../widgets/ui/reveal.dart';
import '../../widgets/ui/search_bar_frame.dart';
import '../../widgets/ui/skeleton.dart';
import '../category/category_screen.dart';
import '../place_detail/place_detail_screen.dart';
import '../search/search_screen.dart';

/// Home / Discover. Each section has its own composition so nothing reads
/// as a repeated card grid: header, search bar, a 3D featured carousel,
/// "Explore by mood" portrait tiles, a ranked editorial list, "Near you",
/// and the category mosaic. Everything shown comes from real data.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Beyond this distance from every place, the header says "Sri Lanka"
  /// instead of naming the nearest place's district.
  static const nearbyDistrictKm = 30.0;

  static void openPlace(BuildContext context, String placeId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlaceDetailScreen(placeId: placeId)),
    );
  }

  static void openCategory(
      BuildContext context, WidgetRef ref, PlaceCategory category) {
    ref.read(activeCategoryProvider.notifier).select(category);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CategoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activeCategory = ref.watch(activeCategoryProvider);

    return Scaffold(
      body: CategoryGlow(
        child: SafeArea(
          bottom: false,
          child: ListView(
            key: const Key('home-scroll'),
            padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
            children: [
              const _Header(),
              const Padding(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, 0),
                child: _SearchBar(),
              ),
              SectionHeader(title: l10n.trendingThisWeek),
              const _FeaturedCarousel(),
              SectionHeader(title: l10n.exploreByMood),
              const _MoodTiles(),
              SectionHeader(title: l10n.topRatedOnTheIsland),
              const _TopRated(),
              SectionHeader(title: l10n.nearYou),
              const _NearYou(),
              SectionHeader(
                title: activeCategory == PlaceCategory.home
                    ? l10n.placesYoullLove
                    : activeCategory.localizedDisplayName(l10n),
                action: activeCategory == PlaceCategory.home
                    ? null
                    : _ShowAllChip(category: activeCategory),
              ),
              const _Mosaic(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    final weekday = DateFormat.EEEE(Localizations.localeOf(context).toString())
        .format(DateTime.now());
    final district = _nearestDistrict(ref);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(
                  district == null
                      ? l10n.homeKicker(weekday)
                      : l10n.homeKickerNear(weekday, district),
                  color: context.tokens.textSecondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  user != null
                      ? l10n.homeGreeting(user.name.split(' ').first)
                      : l10n.homeGreetingGuest,
                  style: theme.textTheme.displaySmall,
                ),
              ],
            ),
          ),
          if (user != null) ...[
            const SizedBox(width: AppSpacing.md),
            UserAvatar(name: user.name, radius: 22),
          ],
        ],
      ),
    );
  }

  /// District of the nearest place when the device is within
  /// [HomeScreen.nearbyDistrictKm] of it; otherwise null.
  String? _nearestDistrict(WidgetRef ref) {
    final position = ref.watch(locationProvider).value;
    final places = ref.watch(allPlacesProvider).value;
    if (position == null || places == null || places.isEmpty) return null;
    final from = latlong.LatLng(position.latitude, position.longitude);
    Place? nearest;
    double best = double.infinity;
    for (final p in places) {
      final d = distanceToPlaceKm(from, p)!;
      if (d < best) {
        best = d;
        nearest = p;
      }
    }
    return best <= HomeScreen.nearbyDistrictKm ? nearest!.district : null;
  }
}

/// Looks like the search field, opens the Search screen (the bar flies
/// there). The filter icon opens the filter sheet directly.
class _SearchBar extends ConsumerWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final category = ref.watch(activeCategoryProvider);
    final filtersActive = ref.watch(placeFiltersProvider).isActive;

    return HeroMode(
      enabled: !Motion.reduced(context),
      child: Hero(
        tag: searchBarHeroTag,
        child: SearchBarFrame(
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 24,
                child: VerticalDivider(width: 1, color: tokens.hairline),
              ),
              IconButton(
                tooltip: l10n.filters,
                icon: Badge(
                  isLabelVisible: filtersActive,
                  smallSize: 7,
                  backgroundColor: tokens.accentBright,
                  child: Icon(Icons.filter_list_rounded,
                      color: tokens.accentBright),
                ),
                onPressed: () => showFiltersSheet(context, ref, category),
              ),
            ],
          ),
          child: Semantics(
            button: true,
            label: l10n.search,
            child: InkWell(
              key: const Key('home-search-bar'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              ),
              child: SizedBox(
                height: SearchBarFrame.height,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ExcludeSemantics(
                    child: Text(
                      l10n.searchHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: tokens.textMuted),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Trending places as floating film stills in a 3D carousel.
class _FeaturedCarousel extends ConsumerWidget {
  const _FeaturedCarousel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingPlacesProvider);
    final position = ref.watch(locationProvider).value;
    final from = position == null
        ? null
        : latlong.LatLng(position.latitude, position.longitude);

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final fraction = width < 380 ? 0.82 : (width > 600 ? 0.56 : 0.78);
      final height = (width * fraction * 1.22).clamp(320.0, 460.0);

      return trending.when(
        loading: () => Padding(
          padding:
              EdgeInsets.symmetric(horizontal: width * (1 - fraction) / 2 + 6),
          child: Skeleton(height: height, radius: AppRadius.xl),
        ),
        error: (_, __) => const _ErrorNote(),
        data: (places) => places.isEmpty
            ? const SizedBox.shrink()
            : RepaintBoundary(
                child: PerspectiveCarousel(
                  key: const Key('home-featured'),
                  height: height,
                  viewportFraction: fraction,
                  itemCount: places.length,
                  itemBuilder: (context, i) => CinematicPlaceCard(
                    place: places[i],
                    distanceKm: distanceToPlaceKm(from, places[i]),
                    onTap: () => HomeScreen.openPlace(context, places[i].id),
                  ),
                ),
              ),
      );
    });
  }
}

/// Category navigation as portrait tiles, each lit by its best-rated photo.
class _MoodTiles extends ConsumerWidget {
  const _MoodTiles();

  static const tileWidth = 112.0;
  static const tileHeight = 150.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(allPlacesProvider).value ?? const <Place>[];
    final active = ref.watch(activeCategoryProvider);
    final l10n = context.l10n;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    Place? bestOf(PlaceCategory c) {
      final inCategory = places.where((p) => p.category == c).toList()
        ..sort((a, b) {
          final r = b.rating.compareTo(a.rating);
          return r != 0 ? r : b.reviewCount.compareTo(a.reviewCount);
        });
      return inCategory.isEmpty ? null : inCategory.first;
    }

    return SizedBox(
      height: tileHeight + 12 * (textScale - 1).clamp(0, 1),
      child: ListView.separated(
        key: const Key('home-moods'),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        itemCount: PlaceCategory.selectable.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) {
          final category = PlaceCategory.selectable[i];
          final color = AppColors.categoryColor(category);
          final photo = bestOf(category);
          return Reveal(
            index: i,
            child: SizedBox(
              width: tileWidth,
              child: DepthCard(
                key: Key('mood-${category.name}'),
                borderRadius: AppRadius.tile,
                glowColor: color,
                depth: category == active ? Depth.float : Depth.edge,
                semanticLabel: category.localizedDisplayName(l10n),
                onTap: () => HomeScreen.openCategory(context, ref, category),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CinematicImage(
                      url: photo?.imageUrl ?? '',
                      glowColor: color,
                      scrim: Scrim.card,
                    ),
                    // Category light rising from the bottom of the tile.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            color.withValues(alpha: 0.38),
                            color.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.6],
                        ),
                      ),
                    ),
                    if (category == active)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.tile),
                          border: Border.all(color: color, width: 1.5),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(CategoryPillRow.iconOf(category),
                              size: 20, color: color),
                          const Spacer(),
                          ExcludeSemantics(
                            child: Text(
                              category.localizedLabel(l10n),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The five best-rated places, as an editorial ranked list.
class _TopRated extends ConsumerWidget {
  const _TopRated();

  static const count = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(allPlacesProvider);
    return places.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Column(children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: Skeleton(height: 92),
            ),
        ]),
      ),
      error: (_, __) => const _ErrorNote(),
      data: (list) {
        final ranked = [...list]..sort((a, b) {
            final r = b.rating.compareTo(a.rating);
            return r != 0 ? r : b.reviewCount.compareTo(a.reviewCount);
          });
        return Column(
          key: const Key('home-top-rated'),
          children: [
            for (var i = 0; i < ranked.length && i < count; i++)
              Reveal(
                index: i,
                child: _RankedRow(rank: i + 1, place: ranked[i]),
              ),
          ],
        );
      },
    );
  }
}

class _RankedRow extends StatelessWidget {
  const _RankedRow({required this.rank, required this.place});

  final int rank;
  final Place place;

  static const photoWidth = 128.0;
  static const numeralInset = 34.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final color = AppColors.categoryColor(place.category);
    final numeral = rank.toString().padLeft(2, '0');

    return Semantics(
      button: true,
      label: '$numeral. ${place.name}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => HomeScreen.openPlace(context, place.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutter, vertical: AppSpacing.sm),
          child: Row(
            children: [
              SizedBox(
                width: numeralInset + photoWidth,
                height: photoWidth * 2 / 3,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: numeralInset,
                      top: 0,
                      bottom: 0,
                      width: photoWidth,
                      child: CinematicImage(
                        url: place.imageUrl,
                        glowColor: color,
                        hairline: color,
                        borderRadius: BorderRadius.circular(AppRadius.tile),
                      ),
                    ),
                    // The numeral overlaps the photo's edge, set in the
                    // serif with a soft shadow so it reads on any photo.
                    Positioned(
                      left: 0,
                      bottom: -8,
                      child: Text(
                        numeral,
                        style: AppTypography.numeral(56, AppColors.textPrimary)
                            .copyWith(shadows: const [
                          Shadow(color: Color(0xCC000000), blurRadius: 16),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Kicker(
                      '${place.category.localizedLabel(l10n)} · ${place.district}',
                      color: color,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(place.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(Icons.star_rounded, size: 15, color: tokens.star),
                        const SizedBox(width: 3),
                        Text(place.ratingLabel,
                            style: theme.textTheme.labelMedium),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            reviewsLabel(l10n, place.reviewCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Places closest to the device, or one card asking for location. Never
/// shows invented distances.
class _NearYou extends ConsumerWidget {
  const _NearYou();

  static const cardWidth = 220.0;
  static const railHeight = 256.0;
  static const count = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(locationProvider);
    final places = ref.watch(allPlacesProvider).value;
    final position = location.value;

    if (location.isLoading || (position != null && places == null)) {
      return SizedBox(
        height: railHeight,
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          children: const [
            Skeleton(width: cardWidth, height: railHeight),
            SizedBox(width: AppSpacing.md),
            Skeleton(width: cardWidth, height: railHeight),
          ],
        ),
      );
    }
    if (position == null) return const _LocationCard();

    final from = latlong.LatLng(position.latitude, position.longitude);
    final nearest = [...places!]..sort((a, b) =>
        distanceToPlaceKm(from, a)!.compareTo(distanceToPlaceKm(from, b)!));

    return SizedBox(
      height: railHeight,
      child: ListView.separated(
        key: const Key('home-near-you'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        itemCount: nearest.length.clamp(0, count),
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) => PlaceCard(
          place: nearest[i],
          width: cardWidth,
          distanceKm: distanceToPlaceKm(from, nearest[i]),
          onTap: () => HomeScreen.openPlace(context, nearest[i].id),
        ),
      ),
    );
  }
}

class _LocationCard extends ConsumerWidget {
  const _LocationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    return Padding(
      key: const Key('home-location-card'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: GlassPanel.solid(
        padding: const EdgeInsets.all(AppSpacing.xlg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.categoryColor.withValues(alpha: 0.14),
                border: Border.all(
                    color: tokens.categoryColor.withValues(alpha: 0.5)),
              ),
              child: Icon(Icons.near_me_rounded, color: tokens.categoryColor),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.nearYouLocationTitle,
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.nearYouLocationBody,
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(l10n.turnOnLocation),
                    onPressed: () =>
                        ref.read(locationProvider.notifier).refresh(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Returns Home's mosaic to every category (what tapping the active pill
/// again used to do).
class _ShowAllChip extends ConsumerWidget {
  const _ShowAllChip({required this.category});

  final PlaceCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final color = AppColors.categoryColor(category);
    return Tooltip(
      message: l10n.showAllCategories,
      child: InputChip(
        key: const Key('home-show-all'),
        label: Text(l10n.categoryAll),
        avatar: Icon(CategoryPillRow.iconOf(category), size: 16, color: color),
        deleteIcon: const Icon(Icons.close_rounded, size: 16),
        onDeleted: () => ref
            .read(activeCategoryProvider.notifier)
            .select(PlaceCategory.home),
        onPressed: () => ref
            .read(activeCategoryProvider.notifier)
            .select(PlaceCategory.home),
      ),
    );
  }
}

/// Two-column staggered mosaic for the active category (with filters).
class _Mosaic extends ConsumerWidget {
  const _Mosaic();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(activeCategoryProvider);
    final places = ref.watch(filteredPlacesProvider(category));
    final position = ref.watch(locationProvider).value;
    final from = position == null
        ? null
        : latlong.LatLng(position.latitude, position.longitude);

    return places.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Skeleton(height: 220)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: Skeleton(height: 180)),
          ],
        ),
      ),
      error: (_, __) => const _ErrorNote(),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Text(context.l10n.noPlacesMatchFilters,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () =>
                      ref.read(placeFiltersProvider.notifier).reset(),
                  child: Text(context.l10n.resetFilters),
                ),
              ],
            ),
          );
        }
        return LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth > 600 ? 3 : 2;
          final cols = List.generate(columns, (_) => <Widget>[]);
          for (var i = 0; i < list.length; i++) {
            final place = list[i];
            cols[i % columns].add(Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Reveal(
                index: i,
                child: _MosaicTile(
                  place: place,
                  imageHeight: i % 3 == 0 ? 172 : 124,
                  distanceKm: distanceToPlaceKm(from, place),
                ),
              ),
            ));
          }
          return Padding(
            key: const Key('home-mosaic'),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < columns; c++) ...[
                  if (c > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(child: Column(children: cols[c])),
                ],
              ],
            ),
          );
        });
      },
    );
  }
}

class _MosaicTile extends StatelessWidget {
  const _MosaicTile({
    required this.place,
    required this.imageHeight,
    required this.distanceKm,
  });

  final Place place;
  final double imageHeight;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final color = AppColors.categoryColor(place.category);

    return DepthCard(
      borderRadius: AppRadius.tile,
      glowColor: color,
      semanticLabel: place.name,
      onTap: () => HomeScreen.openPlace(context, place.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: imageHeight,
            width: double.infinity,
            child: CinematicImage(
              url: place.imageUrl,
              glowColor: color,
              hairline: color,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(place.category.localizedLabel(l10n), color: color),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  place.name,
                  style: theme.textTheme.labelLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 13, color: tokens.star),
                    const SizedBox(width: 3),
                    Text(place.ratingLabel, style: theme.textTheme.labelSmall),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '· ${distanceKm != null ? formatDistanceKm(distanceKm!) : place.district}',
                        style: theme.textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

class _ErrorNote extends StatelessWidget {
  const _ErrorNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Text(context.l10n.pullToRefreshError,
            style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}
