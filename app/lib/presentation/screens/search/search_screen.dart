import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../../application/auth_provider.dart';
import '../../../application/location_provider.dart';
import '../../../application/place_filters_provider.dart';
import '../../../application/places_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/place.dart';
import '../../../domain/models/place_filters.dart';
import '../../l10n/category_labels.dart';
import '../../l10n/display_format.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/cinematic_image.dart';
import '../../widgets/ui/glass.dart';
import '../../widgets/ui/search_bar_frame.dart';
import '../../widgets/ui/skeleton.dart';
import '../add_place/add_place_screen.dart';
import '../place_detail/place_detail_screen.dart';
import 'recent_searches.dart';
import '../../widgets/ui/rating_inline.dart';
import '../../widgets/place_photo.dart';

/// Search & Filters: an auto-focused field (it flies in from Home's search
/// bar), inline filters on the shared [placeFiltersProvider], and three
/// states: suggestions (recent + popular), results, and nothing found.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  /// How long typing must pause before a query is sent.
  static const debounce = Duration(milliseconds: 250);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  /// The query results are shown for (trails the text by [debounce]).
  String _query = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      setState(() => _query = '');
      return;
    }
    _debounce = Timer(SearchScreen.debounce, () {
      if (mounted) setState(() => _query = text.trim());
    });
    setState(() {}); // shows/hides the clear button
  }

  /// Fills the field and searches straight away (suggestion chips).
  void _searchNow(String text) {
    _debounce?.cancel();
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    ref.read(recentSearchesProvider.notifier).add(text);
    setState(() => _query = text.trim());
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
    _focus.requestFocus();
  }

  void _openPlace(Place place) {
    ref.read(recentSearchesProvider.notifier).add(_query);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlaceDetailScreen(placeId: place.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduced = Motion.reduced(context);

    return Scaffold(
      body: CategoryGlow(
        intensity: 0.6,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter, AppSpacing.md, AppSpacing.gutter, 0),
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip:
                          MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: HeroMode(
                        enabled: !reduced,
                        child: Hero(
                          tag: searchBarHeroTag,
                          child: SearchBarFrame(
                            focused: _focus.hasFocus,
                            trailing: _controller.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: MaterialLocalizations.of(context)
                                        .deleteButtonTooltip,
                                    icon: const Icon(Icons.close_rounded,
                                        size: 20),
                                    onPressed: _clear,
                                  ),
                            child: TextField(
                              key: const Key('search-field'),
                              controller: _controller,
                              focusNode: _focus,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onChanged: _onChanged,
                              onSubmitted: _searchNow,
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: InputDecoration(
                                hintText: l10n.searchHint,
                                isCollapsed: true,
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _InlineFilters(),
              Expanded(
                child: _query.isEmpty
                    ? _Suggestions(onPick: _searchNow)
                    : _Results(query: _query, onOpen: _openPlace),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sort · price · open now, as one scrollable chip row.
class _InlineFilters extends ConsumerWidget {
  const _InlineFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final filters = ref.watch(placeFiltersProvider);
    final notifier = ref.read(placeFiltersProvider.notifier);
    final location = ref.watch(locationProvider);

    Widget divider() => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Center(
            child: SizedBox(
              height: 24,
              child: VerticalDivider(width: 1, color: tokens.hairline),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            key: const Key('search-filters'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            children: [
              for (final sort in PlaceSort.values) ...[
                ChoiceChip(
                  label: Text(sort.localizedLabel(l10n)),
                  selected: filters.sortBy == sort,
                  showCheckmark: false,
                  onSelected: (_) {
                    if (sort == PlaceSort.distance && location.value == null) {
                      ref.read(locationProvider.notifier).refresh();
                    }
                    notifier.setSortBy(sort);
                  },
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              divider(),
              const SizedBox(width: AppSpacing.sm),
              FilterChip(
                avatar: Icon(Icons.schedule_rounded,
                    size: 16,
                    color: filters.openNowOnly
                        ? tokens.accentBright
                        : tokens.textSecondary),
                label: Text(l10n.openNow),
                selected: filters.openNowOnly,
                showCheckmark: false,
                onSelected: notifier.setOpenNowOnly,
              ),
              const SizedBox(width: AppSpacing.sm),
              divider(),
              for (final level in [1, 2, 3]) ...[
                const SizedBox(width: AppSpacing.sm),
                FilterChip(
                  label: Text('₨' * level),
                  selected: filters.priceLevel == level,
                  showCheckmark: false,
                  tooltip: l10n.priceLevel,
                  onSelected: (on) => notifier.setPriceLevel(on ? level : null),
                ),
              ],
            ],
          ),
        ),
        if (filters.sortBy == PlaceSort.distance &&
            location.value == null &&
            !location.isLoading)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, 0),
            child: Text(
              l10n.locationAccessSortByDistance,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

/// Before typing: this session's searches and what is trending.
class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final recent = ref.watch(recentSearchesProvider);
    final trending = ref.watch(trendingPlacesProvider);

    return ListView(
      key: const Key('search-suggestions'),
      padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.xl),
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            title: l10n.recentSearches,
            action: TextButton(
              onPressed: () =>
                  ref.read(recentSearchesProvider.notifier).clear(),
              child: Text(l10n.clearRecentSearches),
            ),
          ),
          for (final q in recent)
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              leading: Icon(Icons.history_rounded, color: tokens.textMuted),
              title: Text(q, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Icon(Icons.north_west_rounded,
                  size: 18, color: tokens.textMuted),
              onTap: () => onPick(q),
            ),
        ],
        SectionHeader(title: l10n.popularRightNow),
        trending.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Skeleton(height: 40),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (places) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final p in places)
                  ActionChip(
                    avatar: Icon(Icons.trending_up_rounded,
                        size: 16, color: AppColors.categoryColor(p.category)),
                    label: Text(p.name),
                    onPressed: () => onPick(p.name),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.query, required this.onOpen});

  final String query;
  final ValueChanged<Place> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final results = ref.watch(placeSearchProvider(query));
    final filters = ref.watch(placeFiltersProvider);
    final position = ref.watch(locationProvider).value;
    final from = position == null
        ? null
        : latlong.LatLng(position.latitude, position.longitude);
    final bottom = MediaQuery.paddingOf(context).bottom + AppSpacing.xl;

    return results.when(
      skipLoadingOnReload: true,
      loading: () => ListView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: Skeleton(height: 64),
            ),
        ],
      ),
      error: (_, __) => _Message(
        icon: Icons.wifi_off_rounded,
        text: l10n.searchFailedCheckConnection,
      ),
      data: (raw) {
        final list = applyPlaceFilters(raw, filters, from: from);
        if (list.isEmpty) {
          if (raw.isNotEmpty) {
            return _Message(
              icon: Icons.filter_alt_off_rounded,
              text: l10n.noPlacesMatchFilters,
              action: OutlinedButton(
                onPressed: () =>
                    ref.read(placeFiltersProvider.notifier).reset(),
                child: Text(l10n.resetFilters),
              ),
            );
          }
          final signedIn = ref.watch(authProvider) != null;
          return _Message(
            icon: Icons.travel_explore_rounded,
            text: l10n.noPlacesFound(query),
            action: !signedIn
                ? null
                : OutlinedButton.icon(
                    icon: const Icon(Icons.add_location_alt_rounded),
                    label: Text(l10n.cantFindAddPlace),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AddPlaceScreen(initialName: query),
                      ),
                    ),
                  ),
          );
        }
        return ListView.separated(
          key: const Key('search-results'),
          padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter, AppSpacing.lg, AppSpacing.gutter, bottom),
          itemCount: list.length + 1,
          separatorBuilder: (_, i) =>
              SizedBox(height: i == 0 ? AppSpacing.md : AppSpacing.sm),
          itemBuilder: (context, i) {
            if (i == 0) {
              return Text(
                l10n.nMatches(list.length),
                style: Theme.of(context).textTheme.titleSmall,
              );
            }
            final place = list[i - 1];
            return _ResultRow(
              place: place,
              query: query,
              distanceKm: distanceToPlaceKm(from, place),
              onTap: () => onOpen(place),
            );
          },
        );
      },
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.place,
    required this.query,
    required this.distanceKm,
    required this.onTap,
  });

  final Place place;
  final String query;
  final double? distanceKm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final color = AppColors.categoryColor(place.category);
    final meta = [
      place.district,
      if (distanceKm != null) formatDistanceKm(distanceKm!),
    ].join(' · ');

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: tokens.hairline),
          ),
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 64,
                child: PlacePhoto(
                  place: place,
                  glowColor: color,
                  hairline: color,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Kicker(place.category.localizedLabel(l10n), color: color),
                    const SizedBox(height: AppSpacing.xs),
                    Text.rich(
                      highlightMatch(
                        place.name,
                        query,
                        base: theme.textTheme.titleSmall!,
                        match: theme.textTheme.titleSmall!.copyWith(
                          color: tokens.accentBright,
                          decoration: TextDecoration.underline,
                          decorationColor: tokens.accentBright,
                        ),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              RatingInline(
                  place: place,
                  starSize: 16,
                  style: theme.textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

/// [text] with the first case-insensitive occurrence of [query] in [match].
@visibleForTesting
TextSpan highlightMatch(
  String text,
  String query, {
  required TextStyle base,
  required TextStyle match,
}) {
  final q = query.trim();
  final i = q.isEmpty ? -1 : text.toLowerCase().indexOf(q.toLowerCase());
  if (i < 0) return TextSpan(text: text, style: base);
  return TextSpan(style: base, children: [
    if (i > 0) TextSpan(text: text.substring(0, i)),
    TextSpan(text: text.substring(i, i + q.length), style: match),
    if (i + q.length < text.length)
      TextSpan(text: text.substring(i + q.length)),
  ]);
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      children: [
        const SizedBox(height: AppSpacing.xxl),
        Icon(icon,
            size: 48, color: tokens.categoryColor.withValues(alpha: 0.7)),
        const SizedBox(height: AppSpacing.lg),
        Text(text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium),
        if (action != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Center(child: action!),
        ],
      ],
    );
  }
}
