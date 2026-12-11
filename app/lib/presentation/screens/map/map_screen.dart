import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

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
import '../../../domain/models/place.dart';
import '../../l10n/category_labels.dart';
import '../../l10n/display_format.dart';
import '../../widgets/category_pill_row.dart';
import '../../widgets/section_header.dart';
import '../../widgets/ui/cinematic_image.dart';
import '../../widgets/osm_attribution.dart';
import '../../widgets/ui/dark_map.dart';
import '../../widgets/ui/glass.dart';
import '../../widgets/ui/island_diorama.dart';
import '../add_place/add_place_screen.dart';
import '../place_detail/place_detail_screen.dart';
import '../../widgets/ui/rating_inline.dart';
import '../../widgets/place_photo.dart';

enum MapMode { island, streets }

/// Map: the active category's places in two views — the whole island as a
/// tilted diorama, or a dark street map (OpenStreetMap) to zoom into. A
/// snapping carousel at the bottom stays in sync with the selected pin.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.initialMode = MapMode.island});

  final MapMode initialMode;

  /// The whole island in the street view.
  static const islandCenter = LatLng(7.85, 80.75);
  static const islandZoom = 7.2;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with TickerProviderStateMixin {
  late MapMode _mode = widget.initialMode;
  final _map = MapController();
  final _cards = PageController(viewportFraction: 0.86);
  String? _selectedId;
  AnimationController? _flight;
  bool _mapReady = false;

  @override
  void dispose() {
    _flight?.dispose();
    _cards.dispose();
    super.dispose();
  }

  /// Places for the carousel: nearest first when we know where the user
  /// is, otherwise best-rated first.
  List<Place> _ordered(List<Place> places, LatLng? from) {
    final list = [...places];
    if (from != null) {
      list.sort((a, b) => distanceToPlaceKm(from, a)!
          .compareTo(distanceToPlaceKm(from, b)!));
    } else {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  /// Glides the street camera to [target]: a short arc out and back in for
  /// long hops, a straight move for short ones; instant under reduced
  /// motion.
  void _flyTo(LatLng target, double zoom) {
    if (!_mapReady) return;
    _flight?.dispose();
    _flight = null;
    final start = _map.camera.center;
    final startZoom = _map.camera.zoom;
    if (Motion.reduced(context)) {
      _map.move(target, zoom);
      return;
    }
    final km = const Distance().as(LengthUnit.Kilometer, start, target);
    final dip = (km / 80).clamp(0.0, 1.6);
    final c = AnimationController(vsync: this, duration: AppMotion.camera);
    final curve = CurvedAnimation(parent: c, curve: AppMotion.emphasized);
    c.addListener(() {
      final t = curve.value;
      final lat = start.latitude + (target.latitude - start.latitude) * t;
      final lng = start.longitude + (target.longitude - start.longitude) * t;
      final z = startZoom +
          (zoom - startZoom) * t -
          dip * math.sin(math.pi * t);
      _map.move(LatLng(lat, lng), z);
    });
    _flight = c..forward();
  }

  void _select(Place place, List<Place> ordered, {bool fromCarousel = false}) {
    setState(() => _selectedId = place.id);
    if (_mode == MapMode.streets) {
      final zoom = _mapReady ? math.max(_map.camera.zoom, 10.0) : 10.0;
      _flyTo(LatLng(place.latitude, place.longitude), zoom);
    }
    if (!fromCarousel && _cards.hasClients) {
      final page = ordered.indexWhere((p) => p.id == place.id);
      if (page < 0) return;
      if (Motion.reduced(context)) {
        _cards.jumpToPage(page);
      } else {
        _cards.animateToPage(page,
            duration: AppMotion.slow, curve: AppMotion.emphasized);
      }
    }
  }

  void _recentre() =>
      _flyTo(MapScreen.islandCenter, MapScreen.islandZoom);

  Future<void> _goToMe(LatLng? me) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (me == null) {
      await ref.read(locationProvider.notifier).refresh();
      final p = ref.read(locationProvider).value;
      if (p == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.enableLocationToUse)));
        return;
      }
      me = LatLng(p.latitude, p.longitude);
    }
    if (_mode != MapMode.streets) setState(() => _mode = MapMode.streets);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _flyTo(me!, 12));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = ref.watch(activeCategoryProvider);
    final placesAsync = ref.watch(placesByCategoryProvider(category));
    final signedIn = ref.watch(authProvider) != null;
    final position = ref.watch(locationProvider).value;
    final me =
        position == null ? null : LatLng(position.latitude, position.longitude);

    // A new category starts the carousel over.
    ref.listen(activeCategoryProvider, (_, __) {
      setState(() => _selectedId = null);
      if (_cards.hasClients) _cards.jumpToPage(0);
    });

    final places = _ordered(placesAsync.value ?? const [], me);
    final selected = places.where((p) => p.id == _selectedId).firstOrNull ??
        places.firstOrNull;
    final carouselHeight = 112.0;
    final bottomInset = AppSpacing.navClearance - AppSpacing.md;

    final Widget map = switch (_mode) {
      MapMode.island => IslandDiorama(
          key: const ValueKey('island'),
          places: places,
          selectedId: selected?.id,
          onSelect: (p) => _select(p, places),
          user: me == null ? null : (me.longitude, me.latitude),
          bottomInset: carouselHeight + bottomInset,
        ),
      MapMode.streets => FlutterMap(
          key: const ValueKey('streets'),
          mapController: _map,
          options: MapOptions(
            initialCenter: selected == null
                ? MapScreen.islandCenter
                : LatLng(selected.latitude, selected.longitude),
            initialZoom: selected == null ? MapScreen.islandZoom : 10,
            minZoom: 6,
            maxZoom: 18,
            backgroundColor: AppColors.bg,
            onMapReady: () => _mapReady = true,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            const DarkTileLayer(),
            if (me != null)
              MarkerLayer(markers: [
                Marker(
                  point: me,
                  width: 22,
                  height: 22,
                  child: const _UserMarker(),
                ),
              ]),
            MarkerLayer(markers: [
              for (final place in [
                ...places.where((p) => p.id != selected?.id),
                if (selected != null) selected,
              ])
                Marker(
                  point: LatLng(place.latitude, place.longitude),
                  width: AppSpacing.minTap,
                  height: PlacePin.heightFor(40) + 4,
                  alignment: Alignment.topCenter,
                  child: Semantics(
                    button: true,
                    selected: place.id == selected?.id,
                    label: place.name,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _select(place, places),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: PlacePin(
                          category: place.category,
                          selected: place.id == selected?.id,
                          size: place.id == selected?.id ? 40 : 32,
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ],
        ),
    };

    return Scaffold(
      backgroundColor: AppColors.bgDeep,
      body: Stack(children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: Motion.of(context, AppMotion.slow),
            child: map,
          ),
        ),
        // Top protection for the status bar and the pill row.
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 150,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xE60E0F18), Color(0x000E0F18)],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.sm),
              child: CategoryPillRow(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, AppSpacing.md, AppSpacing.gutter, 0),
              child: Row(children: [
                if (placesAsync.isLoading)
                  const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                else if (placesAsync.hasValue)
                  Expanded(
                      child: Kicker(l10n.placeCount(places.length), dot: true))
                else
                  const Spacer(),
                const SizedBox(width: AppSpacing.sm),
                // The switch keeps its natural size where it fits and
                // shrinks (rather than overflowing) on narrow screens with
                // long labels or large text.
                ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: (MediaQuery.sizeOf(context).width -
                              2 * AppSpacing.gutter) *
                          0.72),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: _ModeSwitch(
                      mode: _mode,
                      onChanged: (m) => setState(() {
                        _mode = m;
                        _mapReady = false;
                      }),
                    ),
                  ),
                ),
              ]),
            ),
          ]),
        ),
        if (_mode == MapMode.streets)
          Positioned(
            right: AppSpacing.gutter,
            bottom: bottomInset + carouselHeight + AppSpacing.lg,
            child: Column(children: [
              GlassIconButton(
                icon: Icons.fit_screen_rounded,
                tooltip: l10n.showWholeIsland,
                onPressed: _recentre,
              ),
              const SizedBox(height: AppSpacing.sm),
              GlassIconButton(
                icon: Icons.my_location_rounded,
                tooltip: l10n.myLocation,
                onPressed: () => _goToMe(me),
              ),
            ]),
          ),
        if (signedIn)
          Positioned(
            left: AppSpacing.gutter,
            bottom: bottomInset + carouselHeight + AppSpacing.lg,
            child: GlassIconButton(
              icon: Icons.add_location_alt_rounded,
              iconColor: context.tokens.accentBright,
              tooltip: l10n.addAPlace,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AddPlaceScreen()),
              ),
            ),
          ),
        if (_mode == MapMode.streets)
          Positioned(
            left: 6,
            right: 6,
            bottom: bottomInset + carouselHeight + 2,
            child: const OsmAttribution.badge(),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: bottomInset,
          height: carouselHeight,
          child: placesAsync.when(
            skipLoadingOnRefresh: true,
            loading: () => const SizedBox.shrink(),
            error: (_, __) => _MapMessage(
              text: l10n.couldNotLoadMap,
              actionLabel: l10n.tryAgain,
              onAction: () => ref.invalidate(placesByCategoryProvider(category)),
            ),
            data: (_) => places.isEmpty
                ? _MapMessage(text: l10n.noPlacesInCategory)
                : PageView.builder(
                    key: ValueKey('cards-${category.name}'),
                    controller: _cards,
                    itemCount: places.length,
                    onPageChanged: (i) =>
                        _select(places[i], places, fromCarousel: true),
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs + 2),
                      child: _PlaceCardMini(
                        place: places[i],
                        selected: places[i].id == selected?.id,
                        distanceKm: distanceToPlaceKm(me, places[i]),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                PlaceDetailScreen(placeId: places[i].id),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final MapMode mode;
  final ValueChanged<MapMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    Widget option(MapMode m, IconData icon, String label) {
      final on = m == mode;
      return Semantics(
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: () => onChanged(m),
          child: AnimatedContainer(
            duration: Motion.of(context, AppMotion.micro),
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: on ? tokens.accent.withValues(alpha: 0.32) : null,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon,
                  size: 16,
                  color: on ? AppColors.textPrimary : tokens.textSecondary),
              const SizedBox(width: 6),
              Text(label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color:
                          on ? AppColors.textPrimary : tokens.textSecondary)),
            ]),
          ),
        ),
      );
    }

    return GlassPanel(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      tint: AppColors.bgDeep.withValues(alpha: 0.55),
      padding: const EdgeInsets.all(3),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        option(MapMode.island, Icons.landscape_rounded, l10n.mapIsland),
        option(MapMode.streets, Icons.map_rounded, l10n.mapStreets),
      ]),
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tokens.accentBright,
        border: Border.all(color: AppColors.textPrimary, width: 3),
        boxShadow: [
          BoxShadow(
              color: tokens.accentBright.withValues(alpha: 0.6), blurRadius: 14),
        ],
      ),
    );
  }
}

/// Carousel card: photo, category, name, rating and where.
class _PlaceCardMini extends StatelessWidget {
  const _PlaceCardMini({
    required this.place,
    required this.selected,
    required this.distanceKm,
    required this.onTap,
  });

  final Place place;
  final bool selected;
  final double? distanceKm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final color = AppColors.categoryColor(place.category);
    final where = distanceKm == null
        ? place.district
        : '${formatDistanceKm(distanceKm!)} · ${place.district}';

    return GlassPanel(
      tint: AppColors.surfaceRaised.withValues(alpha: 0.86),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AnimatedContainer(
        duration: Motion.of(context, AppMotion.medium),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
              color: selected ? color.withValues(alpha: 0.8) : tokens.hairline),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: PlacePhoto(
                    place: place,
                    glowColor: color,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Kicker(place.category.localizedLabel(l10n),
                          color: color),
                      const SizedBox(height: 2),
                      Text(place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Row(children: [
                        RatingInline(
                            place: place,
                            style: AppTypography.numeral(
                                14, AppColors.textPrimary)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(where,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: tokens.textSecondary)),
                        ),
                      ]),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: tokens.textMuted),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapMessage extends StatelessWidget {
  const _MapMessage({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      child: GlassPanel(
        tint: AppColors.surfaceRaised.withValues(alpha: 0.86),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(children: [
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ]),
      ),
    );
  }
}
