import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/category_theme_provider.dart';
import '../../application/places_provider.dart';
import '../../application/reviews_provider.dart';
import '../../core/l10n_ext.dart';
import '../../l10n/generated/app_localizations.dart'
    show lookupAppLocalizations;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models/category.dart';
import '../../domain/models/place.dart';
import '../../domain/models/rating_summary.dart';
import '../l10n/category_labels.dart';
import '../widgets/category_pill_row.dart';
import '../widgets/place_card.dart';
import '../widgets/section_header.dart';
import '../widgets/user_avatar.dart';
import '../widgets/ui/category_glow.dart';
import '../widgets/ui/cinematic_image.dart';
import '../widgets/ui/cinematic_place_card.dart';
import '../widgets/ui/depth_card.dart';
import '../widgets/ui/floating_nav_bar.dart';
import '../widgets/ui/glass.dart';
import '../widgets/ui/perspective_carousel.dart';
import '../widgets/ui/rating_block.dart';
import '../widgets/ui/reveal.dart';
import '../widgets/ui/skeleton.dart';

/// Developer-only review surface for design system v2 (Phase 1 of the
/// redesign). Not reachable from the shipped app — it has its own entry
/// point, `lib/main_gallery.dart`. Every place, rating and review shown is
/// read live from the app's real repositories; nothing is mocked.
///
/// [page] selects one section for clean screenshots: `all`, `type`,
/// `colour`, `featured`, `cards`, `rating`, `controls`.
class ComponentGallery extends ConsumerWidget {
  const ComponentGallery({super.key, this.page = 'all'});

  final String page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(allPlacesProvider);
    final trending = ref.watch(trendingPlacesProvider);
    final all = page == 'all';

    return Scaffold(
      extendBody: true,
      body: CategoryGlow(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
            children: [
              const _Header(),
              if (all || page == 'type') const _TypeSection(),
              if (all || page == 'colour') const _ColourSection(),
              if (all || page == 'featured')
                trending.when(
                  data: (list) => _FeaturedSection(places: list),
                  loading: () => const _LoadingBlock(height: 480),
                  error: (e, _) => _Error('$e'),
                ),
              if (all || page == 'cards')
                places.when(
                  data: (list) => _CardsSection(places: list),
                  loading: () => const _LoadingBlock(height: 420),
                  error: (e, _) => _Error('$e'),
                ),
              if (all || page == 'rating')
                places.when(
                  data: (list) => _RatingSection(places: list),
                  loading: () => const _LoadingBlock(height: 240),
                  error: (e, _) => _Error('$e'),
                ),
              if (all || page == 'controls')
                places.when(
                  data: (list) => _ControlsSection(places: list),
                  loading: () => const _LoadingBlock(height: 420),
                  error: (e, _) => _Error('$e'),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _DemoNav(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, AppSpacing.xl, AppSpacing.gutter, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker('Design system v2 · Nocturne Cinema',
                    color: context.tokens.textMuted),
                const SizedBox(height: AppSpacing.sm),
                Text(context.l10n.appTitle,
                    style: theme.textTheme.displayMedium),
              ],
            ),
          ),
          const UserAvatar(name: 'Ceylon Review', radius: 22),
        ],
      ),
    );
  }
}

class _TypeSection extends StatelessWidget {
  const _TypeSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final si = lookupAppLocalizations(const Locale('si'));
    final ta = lookupAppLocalizations(const Locale('ta'));
    final en = lookupAppLocalizations(const Locale('en'));

    Widget row(String label, Widget sample) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(label, color: tokens.textMuted),
              const SizedBox(height: AppSpacing.xs),
              sample,
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(kicker: 'Typography', title: 'Fraunces & Inter'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row(
                'Hero · Fraunces 40',
                Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '${en.tagline.split(',').first}, ',
                      style: theme.textTheme.displayLarge),
                  TextSpan(
                      text: en.tagline.split(',').skip(1).join(',').trim(),
                      style: AppTypography.italic(40, tokens.categoryColor)),
                ])),
              ),
              row(
                  'Headline · Fraunces 22',
                  Text(en.trendingThisWeek,
                      style: theme.textTheme.headlineSmall)),
              row('Body · Inter 15',
                  Text(en.tagline, style: theme.textTheme.bodyMedium)),
              row(
                  'සිංහල · Noto Serif / Sans Sinhala',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(si.trendingThisWeek,
                          style: theme.textTheme.headlineSmall),
                      Text(si.tagline, style: theme.textTheme.bodyMedium),
                    ],
                  )),
              row(
                  'தமிழ் · Noto Serif / Sans Tamil',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ta.trendingThisWeek,
                          style: theme.textTheme.headlineSmall),
                      Text(ta.tagline, style: theme.textTheme.bodyMedium),
                    ],
                  )),
              row(
                  'Numeral · Fraunces tabular',
                  Text('4.7',
                      style: AppTypography.numeral(64, AppColors.textPrimary))),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColourSection extends StatelessWidget {
  const _ColourSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget swatch(Color c, String name, {bool ring = false}) => Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(color: context.tokens.hairline),
                boxShadow: ring
                    ? [
                        BoxShadow(
                            color: c.withValues(alpha: 0.45), blurRadius: 18)
                      ]
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: 64,
              child: Text(name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall),
            ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
            kicker: 'Colour', title: 'Night ground, category light'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.md,
            children: [
              swatch(AppColors.bgDeep, 'bg deep'),
              swatch(AppColors.bg, 'bg'),
              swatch(AppColors.surface, 'surface'),
              swatch(AppColors.accent, 'accent', ring: true),
              swatch(AppColors.accentBright, 'accent+', ring: true),
              swatch(AppColors.star, 'star', ring: true),
              for (final c in PlaceCategory.selectable)
                swatch(AppColors.categoryColor(c), c.localizedLabel(l10n),
                    ring: true),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const CategoryPillRow(),
      ],
    );
  }
}

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
            kicker: 'PerspectiveCarousel · CinematicPlaceCard',
            title: l10n.trendingThisWeek),
        PerspectiveCarousel(
          height: 440,
          itemCount: places.length,
          itemBuilder: (context, i) => CinematicPlaceCard(
            place: places[i],
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _CardsSection extends StatelessWidget {
  const _CardsSection({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final byRating = [...places]..sort((a, b) => b.rating.compareTo(a.rating));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
            kicker: 'PlaceCard · compact', title: context.l10n.placesYoullLove),
        SizedBox(
          height: 254,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            itemCount: byRating.length.clamp(0, 8),
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (_, i) => Reveal(
              index: i,
              child: PlaceCard(place: byRating[i], width: 220, onTap: () {}),
            ),
          ),
        ),
        const SectionHeader(kicker: 'PlaceCard · list', title: 'Full width'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: PlaceCard(
              place: byRating.firstWhere((p) => p.isOpenNow != null,
                  orElse: () => byRating.first),
              onTap: () {}),
        ),
      ],
    );
  }
}

class _RatingSection extends ConsumerWidget {
  const _RatingSection({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Show the place with the most *written* reviews; the bars are computed
    // from those real review rows only.
    final withReviews = places.where((p) => p.reviewCount > 0).toList();
    if (withReviews.isEmpty) return const SizedBox.shrink();
    final summaries = {
      for (final p in withReviews)
        p.id: ref.watch(reviewsForPlaceProvider(p.id)).value ?? const [],
    };
    final best = withReviews.reduce(
        (a, b) => summaries[a.id]!.length >= summaries[b.id]!.length ? a : b);
    final summary = RatingSummary.fromReviews(summaries[best.id]!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(kicker: 'RatingBlock · ${best.name}', title: 'Ratings'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: DepthCard(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xlg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBlock(
                    ratingLabel: best.ratingLabel,
                    rating: best.rating,
                    reviewCountLabel: best.reviewCountLabel,
                    summary: summary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Bars: ${summary.total} written review'
                    '${summary.total == 1 ? '' : 's'} loaded for this place.',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ControlsSection extends StatelessWidget {
  const _ControlsSection({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hero = places.firstWhere(
        (p) => p.category == PlaceCategory.beach && p.imageUrl.isNotEmpty,
        orElse: () => places.first);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
            kicker: 'Glass · buttons · depth', title: 'Controls'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: SizedBox(
            height: 220,
            child: DepthCard(
              tilt: true,
              depth: Depth.float,
              glowColor: AppColors.categoryColor(hero.category),
              borderRadius: AppRadius.xl,
              onTap: () {},
              child: CinematicImage(
                url: hero.imageUrl,
                scrim: Scrim.card,
                overlay: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GlassIconButton(
                              icon: Icons.arrow_back_rounded,
                              tooltip: 'Back',
                              onPressed: () {}),
                          const Spacer(),
                          GlassIconButton(
                              icon: Icons.bookmark_rounded,
                              iconColor: AppColors.categoryColor(hero.category),
                              tooltip: l10n.navSaved,
                              onPressed: () {}),
                          const SizedBox(width: AppSpacing.sm),
                          GlassIconButton(
                              icon: Icons.ios_share_rounded,
                              tooltip: l10n.share,
                              onPressed: () {}),
                        ],
                      ),
                      const Spacer(),
                      GlassPanel(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        child: Kicker(
                            '${hero.category.localizedLabel(l10n)} · ${hero.district}',
                            color: AppColors.textPrimary,
                            dot: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Column(
            children: [
              FilledButton(onPressed: () {}, child: Text(l10n.writeAReview)),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                        onPressed: () {}, child: Text(l10n.getDirections)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextButton(
                        onPressed: () {}, child: Text(l10n.viewPlace)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Row(
                children: [
                  Expanded(child: Skeleton(height: 64)),
                  SizedBox(width: AppSpacing.md),
                  Expanded(child: Skeleton(height: 64)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DemoNav extends ConsumerStatefulWidget {
  @override
  ConsumerState<_DemoNav> createState() => _DemoNavState();
}

class _DemoNavState extends ConsumerState<_DemoNav> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FloatingNavBar(
      centerIndex: 2,
      selectedIndex: _i,
      onSelected: (i) => setState(() => _i = i),
      items: [
        NavItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            label: l10n.navHome),
        NavItem(
            icon: Icons.map_outlined,
            selectedIcon: Icons.map_rounded,
            label: l10n.navMap),
        NavItem(
            icon: Icons.add_rounded,
            selectedIcon: Icons.edit_rounded,
            label: l10n.navPost),
        NavItem(
            icon: Icons.bookmark_outline_rounded,
            selectedIcon: Icons.bookmark_rounded,
            label: l10n.navSaved),
        NavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: l10n.navProfile),
      ],
    );
  }
}

class _LoadingBlock extends StatelessWidget {
  const _LoadingBlock({required this.height});
  final double height;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Skeleton(height: height, radius: AppRadius.xl),
      );
}

class _Error extends StatelessWidget {
  const _Error(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Text(message, style: TextStyle(color: AppColors.error)),
      );
}

/// Applies `?cat=` from the gallery URL to the app-wide category theme.
void applyGalleryCategory(WidgetRef ref, String? cat) {
  final match = PlaceCategory.values.where((c) => c.name == cat);
  if (match.isNotEmpty) {
    ref.read(activeCategoryProvider.notifier).select(match.first);
  }
}
