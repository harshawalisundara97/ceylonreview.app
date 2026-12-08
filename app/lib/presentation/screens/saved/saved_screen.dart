import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../application/auth_provider.dart';
import '../../../application/favorites_provider.dart';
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
import '../../widgets/category_pill_row.dart';
import '../../widgets/place_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/reveal.dart';
import '../../widgets/ui/skeleton.dart';
import '../place_detail/place_detail_screen.dart';

/// Saved: the places the user bookmarked, grouped by category, with a
/// filter for one category. Unsave with the bookmark on any card.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key, this.onExplore});

  /// Takes the user somewhere to find places (the shell's Home tab).
  final VoidCallback? onExplore;

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  /// Null shows every category.
  PlaceCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(authProvider);
    final ids = ref.watch(myFavoriteIdsProvider);
    final places = ref.watch(allPlacesProvider);
    final position = ref.watch(locationProvider).value;
    final from = position == null
        ? null
        : LatLng(position.latitude, position.longitude);

    final Widget content;
    if (user == null) {
      content = _Message(
        icon: Icons.bookmark_outline_rounded,
        title: l10n.navSaved,
        body: l10n.signInToSave,
      );
    } else if (ids.hasError || (places.hasError && places.value == null)) {
      content = _Message(
        icon: Icons.cloud_off_rounded,
        title: l10n.couldNotLoadSaved,
        actionLabel: l10n.tryAgain,
        onAction: () {
          ref.invalidate(myFavoriteIdsProvider);
          ref.invalidate(allPlacesProvider);
        },
      );
    } else if (ids.value == null || places.value == null) {
      content = const _Loading();
    } else {
      final saved = places.value!
          .where((p) => ids.value!.contains(p.id))
          .toList()
        ..sort((a, b) => b.rating.compareTo(a.rating));
      if (saved.isEmpty) {
        content = _Message(
          icon: Icons.bookmark_add_outlined,
          title: l10n.savedEmptyTitle,
          body: l10n.savedEmptyBody,
          actionLabel: widget.onExplore == null ? null : l10n.explorePlaces,
          onAction: widget.onExplore,
        );
      } else {
        content = _SavedList(
          saved: saved,
          filter: saved.any((p) => p.category == _filter) ? _filter : null,
          onFilter: (c) => setState(() => _filter = c),
          from: from,
        );
      }
    }

    return Scaffold(body: content);
  }
}

class _SavedList extends StatelessWidget {
  const _SavedList({
    required this.saved,
    required this.filter,
    required this.onFilter,
    required this.from,
  });

  final List<Place> saved;
  final PlaceCategory? filter;
  final ValueChanged<PlaceCategory?> onFilter;
  final LatLng? from;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final categories = [
      for (final c in PlaceCategory.selectable)
        if (saved.any((p) => p.category == c)) c,
    ];
    final shown = [
      for (final c in categories)
        if (filter == null || filter == c) c,
    ];

    var reveal = 0;
    return CustomScrollView(slivers: [
      SliverSafeArea(
        bottom: false,
        sliver: SliverToBoxAdapter(
          child: CategoryGlow(
            alignment: const Alignment(-0.8, -1.2),
            intensity: 0.6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.gutter,
                  AppSpacing.xl, AppSpacing.gutter, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Kicker(l10n.placeCount(saved.length), dot: true),
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    header: true,
                    child: Text(l10n.navSaved,
                        style: theme.textTheme.displaySmall),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (categories.length > 1)
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
              children: [
                _FilterPill(
                  label: l10n.categoryAll,
                  count: saved.length,
                  color: tokens.accentBright,
                  selected: filter == null,
                  onTap: () => onFilter(null),
                ),
                for (final c in categories) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _FilterPill(
                    label: c.localizedLabel(l10n),
                    icon: CategoryPillRow.iconOf(c),
                    count: saved.where((p) => p.category == c).length,
                    color: AppColors.categoryColor(c),
                    selected: filter == c,
                    onTap: () => onFilter(filter == c ? null : c),
                  ),
                ],
              ],
            ),
          ),
        ),
      for (final c in shown) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: c.localizedDisplayName(l10n),
            kicker: l10n.placeCount(
                saved.where((p) => p.category == c).length),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          sliver: SliverList.list(children: [
            for (final pair in _pairs(saved.where((p) => p.category == c)))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Reveal(
                  index: reveal++,
                  child: _PairRow(places: pair, from: from),
                ),
              ),
          ]),
        ),
      ],
      const SliverToBoxAdapter(
          child: SizedBox(height: AppSpacing.navClearance)),
    ]);
  }

  static List<List<Place>> _pairs(Iterable<Place> places) {
    final list = places.toList();
    return [
      for (var i = 0; i < list.length; i += 2)
        list.sublist(i, i + 2 > list.length ? list.length : i + 2),
    ];
  }
}

class _PairRow extends StatelessWidget {
  const _PairRow({required this.places, required this.from});

  final List<Place> places;
  final LatLng? from;

  @override
  Widget build(BuildContext context) {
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
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => PlaceDetailScreen(placeId: place.id))),
            ),
          ],
        ],
      );
    });
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: Motion.of(context, AppMotion.micro),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.16)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? color : tokens.hairline),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 6),
                ],
                Text(label,
                    style: AppTypography.overline(
                        selected ? color : tokens.textSecondary)),
                const SizedBox(width: 6),
                Text('$count',
                    style: AppTypography.numeral(14, tokens.textMuted)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.gutter),
        children: const [
          SizedBox(height: AppSpacing.xl),
          Skeleton(width: 90, height: 12),
          SizedBox(height: AppSpacing.md),
          Skeleton(width: 160, height: 36),
          SizedBox(height: AppSpacing.xl),
          Row(children: [
            Expanded(child: Skeleton(height: 220, radius: AppRadius.lg)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: Skeleton(height: 220, radius: AppRadius.lg)),
          ]),
        ],
      ),
    );
  }
}

/// Empty / error / signed-out state.
class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.xxl,
              AppSpacing.xxl, AppSpacing.navClearance),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CategoryGlow(
              alignment: Alignment.center,
              intensity: 0.8,
              child: SizedBox.square(
                dimension: 120,
                child: Icon(icon, size: 48, color: tokens.accentBright),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(body!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: tokens.textSecondary)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(minimumSize: const Size(180, 48)),
                child: Text(actionLabel!),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
