import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../application/auth_provider.dart';
import '../../../application/favorites_provider.dart';
import '../../../application/location_provider.dart';
import '../../../application/place_filters_provider.dart';
import '../../../application/places_provider.dart';
import '../../../application/repository_providers.dart';
import '../../../application/reviews_provider.dart';
import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/place.dart';
import '../../../domain/models/rating_summary.dart';
import '../../../domain/models/review.dart';
import '../../l10n/category_labels.dart';
import '../../l10n/display_format.dart';
import '../../widgets/photo_viewer.dart';
import '../../widgets/review_tile.dart';
import '../../widgets/save_toggle.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/category_glow.dart';
import '../../widgets/ui/cinematic_image.dart';
import '../../widgets/osm_attribution.dart';
import '../../widgets/ui/dark_map.dart';
import '../../widgets/ui/glass.dart';
import '../../widgets/ui/rating_block.dart';
import '../../widgets/ui/reveal.dart';
import '../../widgets/ui/skeleton.dart';
import '../write_review/write_review_screen.dart';
import '../../widgets/place_photo.dart';

/// Opens turn-by-turn directions to [place] in the device's maps app
/// (Google Maps on Android, or the browser). Returns false if nothing could
/// handle the link.
Future<bool> openDirections(Place place) {
  final uri = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '${place.latitude},${place.longitude}',
  });
  return launchUrl(uri, mode: LaunchMode.externalApplication)
      .catchError((Object _) => false);
}

/// Place Details: a tall parallax hero with the place's name, status and
/// price over it; then the real rating distribution, the description,
/// details, a location preview, traveller photos and reviews. A glass
/// action bar keeps Directions and Write a Review in reach.
class PlaceDetailScreen extends ConsumerWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeAsync = ref.watch(placeByIdProvider(placeId));
    final l10n = context.l10n;

    return placeAsync.when(
      // Keep showing the place while it refreshes (e.g. after a review).
      skipLoadingOnRefresh: true,
      loading: () => const _DetailSkeleton(),
      error: (_, __) => _DetailMessage(
        icon: Icons.cloud_off_rounded,
        message: l10n.couldNotLoadThisPlace,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(placeByIdProvider(placeId)),
      ),
      data: (place) {
        if (place == null) {
          return _DetailMessage(
            icon: Icons.wrong_location_outlined,
            message: l10n.thisPlaceNoLongerExists,
            actionLabel: l10n.goBack,
            onAction: () => Navigator.of(context).maybePop(),
          );
        }
        return _PlaceDetailBody(place: place);
      },
    );
  }
}

class _PlaceDetailBody extends ConsumerWidget {
  const _PlaceDetailBody({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final reviews = ref.watch(reviewsForPlaceProvider(place.id));
    final isFavorite =
        (ref.watch(myFavoriteIdsProvider).value ?? const {}).contains(place.id);
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final color = AppColors.categoryColor(place.category);
    final media = MediaQuery.of(context);
    final heroHeight = (media.size.height * 0.52).clamp(320.0, 500.0);
    final barHeight = 64 + media.padding.bottom;

    Future<void> toggleSaved() => toggleSavedPlace(context, ref, place.id);

    final list = reviews.value;
    final reviewPhotos = [for (final r in list ?? const <Review>[]) ...r.photoUrls];

    var section = 0;
    Widget reveal(Widget child) => Reveal(index: section++, child: child);

    return Theme(
      // Accents on this page follow the place's own category.
      data: Theme.of(context).copyWith(extensions: [
        tokens.copyWith(
          categoryColor: color,
          categoryTint: color.withValues(alpha: 0.12),
          categoryTintStrong: color.withValues(alpha: 0.24),
        ),
      ]),
      child: Scaffold(
        extendBody: true,
        body: CustomScrollView(
          slivers: [
            _HeroAppBar(
              place: place,
              height: heroHeight,
              isFavorite: isFavorite,
              isAdmin: isAdmin,
              onToggleSaved: toggleSaved,
            ),
            SliverPadding(
              padding: EdgeInsets.only(bottom: barHeight + AppSpacing.xl),
              sliver: SliverList.list(children: [
                // The curated photo's credit, right under it (nothing for
                // places without one).
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, 0),
                  child: PhotoCreditLine(place: place),
                ),
                reveal(Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.gutter,
                      AppSpacing.lg, AppSpacing.gutter, 0),
                  child: _RatingCard(place: place, reviews: reviews),
                )),
                if (place.description.trim().isNotEmpty)
                  reveal(_About(text: place.description)),
                reveal(_Details(place: place)),
                reveal(_LocationPreview(place: place)),
                if (reviewPhotos.isNotEmpty)
                  reveal(_PhotoCollage(
                    photos: [
                      if (place.imageUrl.isNotEmpty) place.imageUrl,
                      ...reviewPhotos,
                    ],
                  )),
                reveal(_ReviewsSection(place: place, reviews: reviews)),
              ]),
            ),
          ],
        ),
        bottomNavigationBar: _ActionBar(place: place),
      ),
    );
  }
}

/// The hero: photo with a gentle parallax, a scrim into the page, the
/// title block over it, and glass back / save (/ delete for admins)
/// buttons that stay legible in every state. When collapsed, the name
/// moves into the bar.
class _HeroAppBar extends StatelessWidget {
  const _HeroAppBar({
    required this.place,
    required this.height,
    required this.isFavorite,
    required this.isAdmin,
    required this.onToggleSaved,
  });

  final Place place;
  final double height;
  final bool isFavorite;
  final bool isAdmin;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = AppColors.categoryColor(place.category);
    final theme = Theme.of(context);

    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: height,
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: Center(
        child: GlassIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      actions: [
        GlassIconButton(
          icon: isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          iconColor: isFavorite ? color : null,
          tooltip: isFavorite ? l10n.removeFromSaved : l10n.savePlace,
          onPressed: onToggleSaved,
        ),
        if (isAdmin) ...[
          const SizedBox(width: AppSpacing.sm),
          GlassIconButton(
            icon: Icons.delete_outline_rounded,
            iconColor: AppColors.error,
            tooltip: l10n.deletePlace,
            onPressed: () => _confirmDeletePlace(context, place.id),
          ),
        ],
        const SizedBox(width: AppSpacing.lg),
      ],
      flexibleSpace: LayoutBuilder(builder: (context, constraints) {
        final settings = context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
        final min = settings?.minExtent ?? kToolbarHeight;
        final max = settings?.maxExtent ?? height;
        final current = constraints.maxHeight;
        // 0 = fully expanded, 1 = collapsed to the toolbar.
        final t = ((max - current) / (max - min)).clamp(0.0, 1.0);

        return Stack(fit: StackFit.expand, children: [
          FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            stretchModes: const [StretchMode.zoomBackground],
            background: PlacePhoto(
              place: place,
              showPlaceholderLabel: true,
              scrim: Scrim.hero,
              glowColor: color,
              describe: true,
            ),
          ),
          // Top protection so the status bar and buttons stay legible on
          // bright photos.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x99000000), Color(0x00000000)],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.gutter,
            right: AppSpacing.gutter,
            bottom: AppSpacing.lg,
            child: IgnorePointer(
              ignoring: t > 0.5,
              child: Opacity(
                opacity: (1 - t * 1.8).clamp(0.0, 1.0),
                child: _HeroTitle(place: place),
              ),
            ),
          ),
          // Collapsed: the name joins the bar between the buttons.
          Positioned(
            left: 72,
            right: isAdmin ? 132 : 76,
            top: MediaQuery.paddingOf(context).top,
            height: kToolbarHeight,
            child: IgnorePointer(
              child: Opacity(
                opacity: ((t - 0.75) * 4).clamp(0.0, 1.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

class _HeroTitle extends ConsumerWidget {
  const _HeroTitle({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final color = AppColors.categoryColor(place.category);
    final position = ref.watch(locationProvider).value;
    final km = position == null
        ? null
        : distanceToPlaceKm(
            LatLng(position.latitude, position.longitude), place);

    final chips = <Widget>[
      if (place.isOpenNow != null) _OpenChip(place: place),
      if (place.priceLevel != null)
        _MetaChip(
          text: '₨' * place.priceLevel!,
          semanticsLabel: '${l10n.priceLevel} ${place.priceLevel}',
        ),
      if (km != null)
        _MetaChip(icon: Icons.near_me_rounded, text: formatDistanceKm(km)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Kicker(place.category.localizedLabel(l10n), color: color, dot: true),
            Text('·', style: AppTypography.overline(tokens.textSecondary)),
            Text(place.district.toUpperCase(),
                style: AppTypography.overline(AppColors.textPrimary)),
            if (place.addedBy != null) ...[
              Text('·', style: AppTypography.overline(tokens.textSecondary)),
              Text(l10n.community,
                  style: AppTypography.overline(tokens.textSecondary)),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(
            place.name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.displaySmall
                ?.copyWith(color: AppColors.textPrimary, height: 1.08),
          ),
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: chips,
          ),
        ],
      ],
    );
  }
}

/// "Open now · Closes 22:00" / "Closed · Opens 08:00", in the user's
/// time format.
class _OpenChip extends StatelessWidget {
  const _OpenChip({required this.place});

  final Place place;

  static String? formatTime(BuildContext context, String? hhmm) {
    if (hhmm == null) return null;
    final parts = hhmm.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: h, minute: m),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = place.isOpenNow ?? false;
    final opens = formatTime(context, place.opensAt);
    final closes = formatTime(context, place.closesAt);
    final detail = open
        ? (closes == null ? null : l10n.closesTime(closes))
        : (opens == null ? null : l10n.opensTime(opens));
    return _MetaChip(
      dotColor: open ? AppColors.positive : AppColors.negative,
      text: [open ? l10n.openNow : l10n.closed, if (detail != null) detail]
          .join(' · '),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.text,
    this.icon,
    this.dotColor,
    this.semanticsLabel,
  });

  final String text;
  final IconData? icon;
  final Color? dotColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      blur: 12,
      tint: AppColors.bgDeep.withValues(alpha: 0.5),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (dotColor != null) ...[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        if (icon != null) ...[
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            text,
            semanticsLabel: semanticsLabel,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ]),
    );
  }
}

/// The rating numeral and the real 5→1 distribution of loaded reviews.
class _RatingCard extends StatelessWidget {
  const _RatingCard({required this.place, required this.reviews});

  final Place place;
  final AsyncValue<List<Review>> reviews;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final list = reviews.value;
    return CategoryGlow(
      alignment: Alignment.topLeft,
      intensity: 0.5,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xlg),
        decoration: BoxDecoration(
          color: tokens.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: tokens.hairline.withValues(alpha: 0.6)),
        ),
        child: place.isRated
            ? RatingBlock(
                ratingLabel: place.ratingLabel,
                rating: place.rating,
                reviewCountLabel: place.reviewCountLabel,
                summary: list == null ? null : RatingSummary.fromReviews(list),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Kicker(context.l10n.newPlace, dot: true),
                  const SizedBox(height: AppSpacing.sm),
                  Text(context.l10n.notYetRated,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(context.l10n.notYetRatedBody,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: tokens.textSecondary)),
                ],
              ),
      ),
    );
  }
}

class _About extends StatefulWidget {
  const _About({required this.text});

  final String text;

  @override
  State<_About> createState() => _AboutState();
}

class _AboutState extends State<_About> {
  bool _expanded = false;
  static const _lines = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final style =
        Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: l10n.about,
            padding: const EdgeInsets.only(
                top: AppSpacing.section, bottom: AppSpacing.md),
          ),
          LayoutBuilder(builder: (context, c) {
            final painter = TextPainter(
              text: TextSpan(text: widget.text, style: style),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: _lines,
            )..layout(maxWidth: c.maxWidth);
            final overflows = painter.didExceedMaxLines;
            painter.dispose();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSize(
                  duration: Motion.of(context, AppMotion.medium),
                  curve: AppMotion.emphasized,
                  alignment: Alignment.topCenter,
                  child: Text(
                    widget.text,
                    style: style,
                    maxLines: _expanded ? null : _lines,
                    overflow: _expanded ? null : TextOverflow.fade,
                  ),
                ),
                if (overflows)
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, AppSpacing.minTap),
                      foregroundColor: tokens.accentBright,
                    ),
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(_expanded ? l10n.showLess : l10n.readMore),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

/// Facts the place actually has: hours, price, district, who added it.
class _Details extends StatelessWidget {
  const _Details({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final opens = _OpenChip.formatTime(context, place.opensAt);
    final closes = _OpenChip.formatTime(context, place.closesAt);
    final rows = <(IconData, String, String)>[
      if (opens != null && closes != null)
        (Icons.schedule_rounded, l10n.hours, '$opens – $closes'),
      if (place.priceLevel != null)
        (Icons.payments_outlined, l10n.price, '₨' * place.priceLevel!),
      (Icons.place_outlined, l10n.district, place.district),
      (
        Icons.category_outlined,
        l10n.category,
        place.category.localizedDisplayName(l10n)
      ),
      if (place.addedBy != null)
        (Icons.groups_2_outlined, l10n.listedBy, l10n.aFellowTraveller),
    ];
    final tokens = context.tokens;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.details,
            padding: const EdgeInsets.only(
                top: AppSpacing.section, bottom: AppSpacing.md),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              border: Border.all(color: tokens.hairline.withValues(alpha: 0.6)),
            ),
            child: Column(children: [
              for (final (i, (icon, label, value)) in rows.indexed) ...[
                if (i > 0)
                  Divider(
                      height: 1,
                      indent: 52,
                      color: tokens.hairline.withValues(alpha: 0.5)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(children: [
                    Icon(icon, size: 20, color: tokens.categoryColor),
                    const SizedBox(width: AppSpacing.lg),
                    // Label left, value right; with large text or long
                    // translations the value drops below the label instead
                    // of either breaking mid-word.
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AppSpacing.md,
                        runSpacing: 2,
                        children: [
                          Text(label,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: tokens.textSecondary)),
                          Text(value, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

/// A still, dark map of the place's surroundings with its pin; tapping it
/// (or the button) opens directions in the maps app.
class _LocationPreview extends StatelessWidget {
  const _LocationPreview({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final point = LatLng(place.latitude, place.longitude);
    const pinSize = 40.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.location,
            padding: const EdgeInsets.only(
                top: AppSpacing.section, bottom: AppSpacing.md),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: tokens.hairline),
              ),
              child: SizedBox(
                height: 180,
                child: Stack(children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: FlutterMap(
                        options: MapOptions(
                          initialCenter: point,
                          initialZoom: 13.5,
                          interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none),
                          backgroundColor: AppColors.bg,
                        ),
                        children: [
                          const DarkTileLayer(),
                          MarkerLayer(markers: [
                            Marker(
                              point: point,
                              width: pinSize,
                              height: PlacePin.heightFor(pinSize),
                              alignment: Alignment.topCenter,
                              child: PlacePin(
                                  category: place.category, selected: true),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => _directions(context, place),
                        child: Semantics(
                          button: true,
                          label: '${l10n.getDirections}: ${place.name}',
                        ),
                      ),
                    ),
                  ),
                  // Above the directions tap area, so the credit's link works.
                  const Positioned(
                      left: AppSpacing.xs,
                      right: AppSpacing.xs,
                      bottom: AppSpacing.xs,
                      child: OsmAttribution.badge()),
                ]),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // District left, "Open in Maps" right; the button drops below
          // when large text leaves no room beside it.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.place_outlined,
                  size: 18, color: tokens.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              Text(place.district,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: tokens.textSecondary)),
            ]),
            TextButton.icon(
              onPressed: () => _directions(context, place),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.openInMaps),
              style: TextButton.styleFrom(
                  foregroundColor: tokens.accentBright),
            ),
          ]),
        ],
      ),
    );
  }
}

Future<void> _directions(BuildContext context, Place place) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.couldNotOpenMaps;
  final ok = await openDirections(place);
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

/// Up to five photos: one large, the rest stacked; the last tile shows how
/// many more there are. Every tile opens the full-screen viewer.
class _PhotoCollage extends StatelessWidget {
  const _PhotoCollage({required this.photos});

  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final shown = photos.take(3).toList();
    final more = photos.length - shown.length;

    Widget tile(int i, {bool last = false}) => Semantics(
          button: true,
          label: l10n.photoNofM(i + 1, photos.length),
          child: GestureDetector(
            onTap: () =>
                PhotoViewer.open(context, photoUrls: photos, initialIndex: i),
            child: CinematicImage(
              url: photos[i],
              borderRadius: BorderRadius.circular(AppRadius.md),
              overlay: last && more > 0
                  ? ColoredBox(
                      color: Colors.black.withValues(alpha: 0.5),
                      child: Center(
                        child: Text('+$more',
                            style: AppTypography.numeral(
                                26, AppColors.textPrimary)),
                      ),
                    )
                  : null,
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.travellerPhotos,
            padding: const EdgeInsets.only(
                top: AppSpacing.section, bottom: AppSpacing.md),
            action: Text('${photos.length}',
                style: AppTypography.numeral(18, tokens.textSecondary)),
          ),
          SizedBox(
            height: 220,
            child: switch (shown.length) {
              1 => tile(0),
              2 => Row(children: [
                  Expanded(child: tile(0)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: tile(1, last: true)),
                ]),
              _ => Row(children: [
                  Expanded(flex: 3, child: tile(0)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: Column(children: [
                      Expanded(child: tile(1)),
                      const SizedBox(height: AppSpacing.sm),
                      Expanded(child: tile(2, last: true)),
                    ]),
                  ),
                ]),
            },
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends ConsumerWidget {
  const _ReviewsSection({required this.place, required this.reviews});

  final Place place;
  final AsyncValue<List<Review>> reviews;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final count = reviews.value?.length;

    final Widget body = reviews.when(
      skipLoadingOnRefresh: true,
      loading: () => Column(children: [
        for (var i = 0; i < 2; i++) ...[
          const Skeleton(height: 120, radius: AppRadius.tile),
          const SizedBox(height: AppSpacing.md),
        ],
      ]),
      error: (_, __) => _InlineState(
        icon: Icons.cloud_off_rounded,
        message: l10n.couldNotLoadReviews,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(reviewsForPlaceProvider(place.id)),
      ),
      data: (list) => list.isEmpty
          ? _InlineState(
              icon: Icons.rate_review_outlined,
              message: l10n.noReviewsYetBeFirst,
              actionLabel: l10n.writeAReview,
              onAction: () => _writeReview(context, place),
            )
          : Column(children: [
              for (final review in list) ...[
                ReviewTile(review: review),
                const SizedBox(height: AppSpacing.md),
              ],
            ]),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.whatPeopleSaid,
            padding: const EdgeInsets.only(
                top: AppSpacing.section, bottom: AppSpacing.md),
            action: count == null || count == 0
                ? null
                : Text(reviewsLabel(l10n, count),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: tokens.textSecondary)),
          ),
          body,
        ],
      ),
    );
  }
}

void _writeReview(BuildContext context, Place place) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => WriteReviewScreen(initialPlaceId: place.id),
  ));
}

/// Empty / error state inside a section: icon, message and one action.
class _InlineState extends StatelessWidget {
  const _InlineState({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: tokens.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tokens.hairline.withValues(alpha: 0.6)),
      ),
      child: Column(children: [
        Icon(icon, size: 32, color: tokens.categoryColor),
        const SizedBox(height: AppSpacing.md),
        Text(message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
      ]),
    );
  }
}

/// Glass bar pinned to the bottom: Directions and Write a Review.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return GlassPanel(
      borderRadius: BorderRadius.zero,
      tint: AppColors.bgDeep.withValues(alpha: 0.72),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: tokens.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, AppSpacing.sm, AppSpacing.gutter, AppSpacing.sm),
            child: Row(children: [
              Tooltip(
                message: l10n.getDirections,
                child: OutlinedButton(
                  onPressed: () => _directions(context, place),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.directions_rounded, size: 20),
                    // The label only where there's room for it.
                    if (MediaQuery.sizeOf(context).width >= 380) ...[
                      const SizedBox(width: AppSpacing.sm),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(l10n.directions,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ]),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _writeReview(context, place),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48)),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  // Two lines before an ellipsis: long Sinhala/Tamil
                  // labels at 320 px wrap instead of being cut.
                  label: Text(l10n.writeAReview,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: Stack(children: [
        ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            Skeleton(height: math.max(320, height * 0.52), radius: 0),
            const Padding(
              padding: EdgeInsets.all(AppSpacing.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Skeleton(height: 140, radius: AppRadius.lg),
                  SizedBox(height: AppSpacing.xl),
                  Skeleton(width: 140, height: 22),
                  SizedBox(height: AppSpacing.md),
                  Skeleton(height: 14),
                  SizedBox(height: AppSpacing.sm),
                  Skeleton(height: 14),
                  SizedBox(height: AppSpacing.sm),
                  Skeleton(width: 220, height: 14),
                ],
              ),
            ),
          ],
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: GlassIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Full-page error / not-found state with one way forward.
class _DetailMessage extends StatelessWidget {
  const _DetailMessage({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: tokens.accentBright),
            const SizedBox(height: AppSpacing.lg),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
              child: Text(actionLabel),
            ),
          ]),
        ),
      ),
    );
  }
}

Future<void> _confirmDeletePlace(BuildContext context, String placeId) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
      title: Text(l10n.deletePlaceConfirmTitle),
      content: Text(l10n.deletePlaceConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.deletePlace),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await container.read(placesRepositoryProvider).delete(placeId);
    container.invalidate(allPlacesProvider);
    container.invalidate(placesByCategoryProvider);
    container.invalidate(trendingPlacesProvider);
    if (context.mounted) Navigator.of(context).maybePop();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldNotDeletePlace)),
      );
    }
  }
}
