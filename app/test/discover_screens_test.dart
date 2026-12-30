// Phase 2 ("Discover"): Home, Category and Search screens, the helpers they
// share, and their layout across en/si/ta, widths and text scale.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlong;

import 'package:ceylon_review/application/auth_provider.dart';
import 'package:ceylon_review/application/category_theme_provider.dart';
import 'package:ceylon_review/application/location_provider.dart';
import 'package:ceylon_review/application/place_filters_provider.dart';
import 'package:ceylon_review/application/repository_providers.dart';
import 'package:ceylon_review/application/reviews_provider.dart';
import 'package:ceylon_review/core/l10n_ext.dart';
import 'package:ceylon_review/core/theme/app_theme.dart';
import 'package:ceylon_review/data/sample/sample_favorites_repository.dart';
import 'package:ceylon_review/data/sample/sample_places_repository.dart';
import 'package:ceylon_review/data/sample/sample_reviews_repository.dart';
import 'package:ceylon_review/domain/models/category.dart';
import 'package:ceylon_review/domain/models/place.dart';
import 'package:ceylon_review/domain/models/place_filters.dart';
import 'package:ceylon_review/domain/models/user.dart';
import 'package:ceylon_review/presentation/l10n/display_format.dart';
import 'package:ceylon_review/presentation/screens/category/category_screen.dart';
import 'package:ceylon_review/presentation/screens/home/home_screen.dart';
import 'package:ceylon_review/presentation/screens/search/recent_searches.dart';
import 'package:ceylon_review/presentation/screens/search/search_screen.dart';
import 'package:ceylon_review/presentation/widgets/category_pill_row.dart';
import 'package:ceylon_review/presentation/widgets/place_card.dart';
import 'package:ceylon_review/presentation/widgets/ui/cinematic_image.dart';
import 'package:ceylon_review/presentation/widgets/ui/cinematic_place_card.dart';

// ---------------------------------------------------------------------------
// Fakes and helpers
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthNotifier {
  _FakeAuth(this._user);
  final AppUser? _user;
  @override
  AppUser? build() => _user;
}

/// A fixed position (or none), counting calls to [refresh].
class _FakeLocation extends LocationNotifier {
  _FakeLocation(this._position);
  final Position? _position;
  int refreshes = 0;

  @override
  Future<Position?> build() async => _position;

  @override
  Future<void> refresh() async => refreshes++;
}

class _FailingSearchRepository extends SamplePlacesRepository {
  @override
  Future<List<Place>> search(String query) async => throw Exception('offline');
}

/// Colombo Fort: the nearest sample places are in Colombo district.
Position _colombo() => Position(
      latitude: 6.9271,
      longitude: 79.8612,
      timestamp: DateTime(2026, 1, 1),
      accuracy: 10,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );

const _signedIn = AppUser(id: 'u1', name: 'Nadeesha Perera', email: 'n@x.lk');

/// [screen] as the app's first route, with sample repositories, a fixed
/// [location] and the given locale, text scale and motion setting.
Widget _app(
  Widget screen, {
  _FakeLocation? location,
  AppUser? user,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reducedMotion = false,
  SamplePlacesRepository? places,
}) {
  return ProviderScope(
    // No automatic retries: a failing provider fails once, with no timers
    // left pending at the end of the test.
    retry: (_, __) => null,
    overrides: [
      placesRepositoryProvider
          .overrideWithValue(places ?? SamplePlacesRepository()),
      favoritesRepositoryProvider
          .overrideWithValue(SampleFavoritesRepository()),
      reviewsRepositoryProvider.overrideWithValue(SampleReviewsRepository()),
      authProvider.overrideWith(() => _FakeAuth(user)),
      myReviewRatingsProvider.overrideWithValue(const {}),
      locationProvider.overrideWith(() => location ?? _FakeLocation(null)),
    ],
    child: MaterialApp(
      theme: AppTheme.of(PlaceCategory.home),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: screen,
    ),
  );
}

/// A phone-sized surface (430 × 932) for the rest of the test.
void _phone(WidgetTester tester, [Size size = const Size(430, 932)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

ProviderContainer _container(WidgetTester tester, Type screen) =>
    ProviderScope.containerOf(tester.element(find.byType(screen)));

Finder get _homeScroll => find
    .descendant(
        of: find.byKey(const Key('home-scroll')),
        matching: find.byType(Scrollable))
    .first;

Place _p(
  String id, {
  double rating = 4,
  int? price,
  double lat = 7,
  double lng = 80,
  String? opensAt,
  String? closesAt,
}) =>
    Place(
      id: id,
      name: id,
      category: PlaceCategory.food,
      district: 'D',
      latitude: lat,
      longitude: lng,
      rating: rating,
      reviewCount: 10,
      description: '',
      imageUrl: '',
      priceLevel: price,
      opensAt: opensAt,
      closesAt: closesAt,
    );

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

List<String> _ids(List<Place> places) => [for (final p in places) p.id];

void main() {
  setUpAll(() => CinematicImage.providerFor = (url) => NetworkImage(url));

  // -------------------------------------------------------------------------
  group('Discover helpers', () {
    test('applyPlaceFilters filters by price level', () {
      final places = [_p('a', price: 1), _p('b', price: 2), _p('c')];
      expect(
        _ids(applyPlaceFilters(places, const PlaceFilters(priceLevel: 2))),
        ['b'],
      );
    });

    test('applyPlaceFilters keeps only places open now', () {
      // Opening hours are Sri Lanka time (UTC+05:30), not device time.
      final now =
          DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
      final open = _p('open',
          opensAt: _hhmm(now.subtract(const Duration(hours: 1))),
          closesAt: _hhmm(now.add(const Duration(hours: 1))));
      final noHours = _p('no-hours');
      expect(
        _ids(applyPlaceFilters(
            [noHours, open], const PlaceFilters(openNowOnly: true))),
        ['open'],
      );
    });

    test('applyPlaceFilters sorts by rating, then by price (unpriced last)',
        () {
      final places = [
        _p('mid', rating: 4.2, price: 2),
        _p('none', rating: 4.9),
        _p('cheap', rating: 3.9, price: 1),
      ];
      expect(_ids(applyPlaceFilters(places, const PlaceFilters())),
          ['none', 'mid', 'cheap']);
      expect(
        _ids(applyPlaceFilters(
            places, const PlaceFilters(sortBy: PlaceSort.price))),
        ['cheap', 'mid', 'none'],
      );
    });

    test('applyPlaceFilters sorts by distance only when a position is known',
        () {
      final places = [
        _p('far', lat: 9.6, lng: 80.0),
        _p('near', lat: 6.93, lng: 79.86),
        _p('mid', lat: 7.29, lng: 80.63),
      ];
      const filters = PlaceFilters(sortBy: PlaceSort.distance);
      expect(
        _ids(applyPlaceFilters(places, filters,
            from: const latlong.LatLng(6.9271, 79.8612))),
        ['near', 'mid', 'far'],
      );
      expect(_ids(applyPlaceFilters(places, filters)), ['far', 'near', 'mid']);
    });

    test('formatDistanceKm keeps one decimal only under 10 km', () {
      expect(formatDistanceKm(0.04), '0.0 km');
      expect(formatDistanceKm(2.345), '2.3 km');
      expect(formatDistanceKm(9.94), '9.9 km');
      expect(formatDistanceKm(9.97), '10 km');
      expect(formatDistanceKm(128.4), '128 km');
    });

    test('compactCount and Place.reviewCountLabel agree', () {
      const cases = {
        999: '999',
        1000: '1.0k',
        1240: '1.2k',
        8680: '8.7k',
        9960: '10k',
        12500: '13k',
      };
      cases.forEach((n, label) {
        expect(compactCount(n), label, reason: 'compactCount($n)');
        final place = _p('x');
        final counted = Place(
          id: place.id,
          name: place.name,
          category: place.category,
          district: place.district,
          latitude: place.latitude,
          longitude: place.longitude,
          rating: place.rating,
          reviewCount: n,
          description: '',
          imageUrl: '',
        );
        expect(counted.reviewCountLabel, label, reason: 'reviewCountLabel($n)');
      });
    });

    testWidgets('reviewsLabel and sort labels are localized', (tester) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(_app(Builder(builder: (context) {
        l10n = context.l10n;
        return const SizedBox();
      })));
      expect(reviewsLabel(l10n, 1), '1 review');
      expect(reviewsLabel(l10n, 0), '0 reviews');
      expect(reviewsLabel(l10n, 2300), '2.3k reviews');
      expect(PlaceSort.rating.localizedLabel(l10n), 'Rating');
      expect(PlaceSort.distance.localizedLabel(l10n), 'Nearest');
      expect(PlaceSort.price.localizedLabel(l10n), 'Price');
    });

    test('highlightMatch marks the first case-insensitive match', () {
      const base = TextStyle(fontSize: 10);
      const match = TextStyle(fontSize: 20);
      String marked(TextSpan span) => [
            for (final c in span.children ?? const <InlineSpan>[])
              if ((c as TextSpan).style == match) c.text!,
          ].join();

      final middle =
          highlightMatch('Mirissa Beach', 'BEA', base: base, match: match);
      expect(middle.toPlainText(), 'Mirissa Beach');
      expect(marked(middle), 'Bea');
      expect(middle.children, hasLength(3));

      final start = highlightMatch('Odel', 'od', base: base, match: match);
      expect(marked(start), 'Od');
      expect(start.children, hasLength(2));

      final none = highlightMatch('Odel', 'xyz', base: base, match: match);
      expect(none.children, isNull);
      expect(none.text, 'Odel');

      final empty = highlightMatch('Odel', '  ', base: base, match: match);
      expect(empty.children, isNull);
    });

    test('rhythmRows alternates a feature tile with a pair', () {
      final ps = [for (var i = 0; i < 6; i++) _p('$i')];
      List<List<String>> rows(int n) =>
          [for (final r in rhythmRows(ps.take(n).toList())) _ids(r)];
      expect(rows(0), isEmpty);
      expect(rows(1), [
        ['0']
      ]);
      expect(rows(2), [
        ['0'],
        ['1']
      ]);
      expect(rows(4), [
        ['0'],
        ['1', '2'],
        ['3']
      ]);
      expect(rows(5), [
        ['0'],
        ['1', '2'],
        ['3'],
        ['4']
      ]);
      expect(rows(6), [
        ['0'],
        ['1', '2'],
        ['3'],
        ['4', '5']
      ]);
    });

    test('RecentSearchesNotifier trims, dedupes, caps and clears', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(recentSearchesProvider.notifier);

      notifier.add('  ');
      expect(container.read(recentSearchesProvider), isEmpty);

      notifier
        ..add(' kottu ')
        ..add('Galle')
        ..add('KOTTU');
      expect(container.read(recentSearchesProvider), ['KOTTU', 'Galle']);

      for (var i = 0; i < 10; i++) {
        notifier.add('q$i');
      }
      expect(container.read(recentSearchesProvider),
          hasLength(RecentSearchesNotifier.max));
      expect(container.read(recentSearchesProvider).first, 'q9');

      notifier.clear();
      expect(container.read(recentSearchesProvider), isEmpty);
    });
  });

  // -------------------------------------------------------------------------
  group('Home', () {
    testWidgets('shows the greeting, every section and the mosaic',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Where to, then?'), findsOneWidget);
      expect(find.textContaining('SRI LANKA'), findsOneWidget);
      expect(find.byKey(const Key('home-featured')), findsOneWidget);
      expect(find.byType(CinematicPlaceCard), findsWidgets);
      expect(find.text('Trending This Week'), findsOneWidget);
      expect(find.byKey(const Key('home-moods')), findsOneWidget);
      for (final c in PlaceCategory.selectable.take(3)) {
        expect(find.byKey(Key('mood-${c.name}')), findsOneWidget);
      }

      await tester.scrollUntilVisible(
          find.byKey(const Key('home-location-card')), 300,
          scrollable: _homeScroll);
      expect(find.text("See what's near you"), findsOneWidget);
      expect(find.byKey(const Key('home-near-you')), findsNothing);

      await tester.scrollUntilVisible(find.text("Places You'll Love"), 300,
          scrollable: _homeScroll);
      await tester.scrollUntilVisible(find.byKey(const Key('home-mosaic')), 300,
          scrollable: _homeScroll);
      expect(find.byKey(const Key('home-show-all')), findsNothing);
    });

    testWidgets('ranks the five best-rated places with serif numerals',
        (tester) async {
      _phone(tester);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
          find.byKey(const Key('home-top-rated')), 300,
          scrollable: _homeScroll);
      await tester.drag(_homeScroll, const Offset(0, -300));
      await tester.pumpAndSettle();

      // Rating first, then review count breaks ties among the 4.8s.
      for (final label in [
        '01. Temple of the Tooth Relic',
        '02. Dambulla Cave Temple',
        '03. Ministry of Crab',
        '04. Sinharaja Forest Reserve',
        '05. Heritance Kandalama',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      expect(find.bySemanticsLabel(RegExp(r'^06\. ')), findsNothing);
      semantics.dispose();
    });

    testWidgets('with a location, names the district and lists places nearby',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(
          _app(const HomeScreen(), location: _FakeLocation(_colombo())));
      await tester.pumpAndSettle();

      expect(find.textContaining('· COLOMBO'), findsOneWidget);

      await tester.scrollUntilVisible(
          find.byKey(const Key('home-near-you')), 300,
          scrollable: _homeScroll);
      expect(find.byKey(const Key('home-location-card')), findsNothing);
      final rail = find.byKey(const Key('home-near-you'));
      expect(find.descendant(of: rail, matching: find.byType(PlaceCard)),
          findsWidgets);
      // Colombo places come first, with a distance under 10 km.
      expect(find.descendant(of: rail, matching: find.textContaining(' km')),
          findsWidgets);
    });

    testWidgets('"Turn on location" asks for the position again',
        (tester) async {
      _phone(tester);
      final location = _FakeLocation(null);
      await tester.pumpWidget(_app(const HomeScreen(), location: location));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Turn on location'), 300,
          scrollable: _homeScroll);
      await tester.tap(find.text('Turn on location'));
      await tester.pump();
      expect(location.refreshes, 1);
    });

    testWidgets('a mood tile opens its category; Show all returns to All',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('mood-beach')));
      await tester.tap(find.byKey(const Key('mood-beach')));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryScreen), findsOneWidget);
      expect(find.text('Golden coastlines, surf breaks and quiet coves.'),
          findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryScreen), findsNothing);

      // Back on Home the mosaic now shows beaches, with a way back to All.
      await tester.scrollUntilVisible(
          find.byKey(const Key('home-show-all')), 300,
          scrollable: _homeScroll);
      expect(_container(tester, HomeScreen).read(activeCategoryProvider),
          PlaceCategory.beach);
      await tester.tap(find.byKey(const Key('home-show-all')));
      await tester.pumpAndSettle();
      expect(_container(tester, HomeScreen).read(activeCategoryProvider),
          PlaceCategory.home);
      expect(find.byKey(const Key('home-show-all')), findsNothing);
    });

    testWidgets('the search bar opens Search; its filter icon opens the sheet',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const HomeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.filter_list_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Sort by'), findsOneWidget);
      Navigator.of(tester.element(find.text('Sort by'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home-search-bar')));
      await tester.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.byKey(const Key('search-field')), findsOneWidget);
    });

    testWidgets('reduced motion: Search opens without the hero flight',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const HomeScreen(), reducedMotion: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home-search-bar')));
      await tester.pumpAndSettle();
      final heroMode = tester.widget<HeroMode>(find
          .ancestor(
              of: find.byKey(const Key('search-field')),
              matching: find.byType(HeroMode))
          .first);
      expect(heroMode.enabled, isFalse);
      expect(tester.takeException(), isNull);
    });
  });

  // -------------------------------------------------------------------------
  group('Category', () {
    Future<ProviderContainer> pumpCategory(
      WidgetTester tester,
      PlaceCategory category, {
      _FakeLocation? location,
    }) async {
      _phone(tester);
      await tester.pumpWidget(_app(const CategoryScreen(), location: location));
      final container = _container(tester, CategoryScreen);
      container.read(activeCategoryProvider.notifier).select(category);
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('hero shows counts, title and blurb; the rail switches it',
        (tester) async {
      await pumpCategory(tester, PlaceCategory.beach);

      // 4 beaches with 3,100 + 2,700 + 980 + 1,900 reviews.
      expect(find.text('4 PLACES · 8.7K REVIEWS'), findsOneWidget);
      expect(find.text('Golden coastlines, surf breaks and quiet coves.'),
          findsOneWidget);

      await tester.tap(find.text('NATURE'));
      await tester.pumpAndSettle();
      expect(find.text('3 PLACES · 5.1K REVIEWS'), findsOneWidget);
    });

    testWidgets('sort chips offer Price only where prices apply',
        (tester) async {
      final container = await pumpCategory(tester, PlaceCategory.beach);
      final sort = find.byKey(const Key('category-sort'));
      expect(find.descendant(of: sort, matching: find.text('Rating')),
          findsOneWidget);
      expect(find.descendant(of: sort, matching: find.text('Nearest')),
          findsOneWidget);
      expect(find.descendant(of: sort, matching: find.text('Price')),
          findsNothing);

      container
          .read(activeCategoryProvider.notifier)
          .select(PlaceCategory.food);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: sort, matching: find.text('Price')));
      await tester.pumpAndSettle();
      expect(container.read(placeFiltersProvider).sortBy, PlaceSort.price);
    });

    testWidgets('Nearest without a location asks for it and explains why',
        (tester) async {
      final location = _FakeLocation(null);
      await pumpCategory(tester, PlaceCategory.beach, location: location);

      await tester.tap(find.descendant(
          of: find.byKey(const Key('category-sort')),
          matching: find.text('Nearest')));
      await tester.pumpAndSettle();
      expect(location.refreshes, 1);
      expect(find.text('Enable location access to sort by distance.'),
          findsOneWidget);
    });

    testWidgets('lays places out as a feature tile, then a pair',
        (tester) async {
      await pumpCategory(tester, PlaceCategory.beach,
          location: _FakeLocation(_colombo()));
      expect(find.byType(CinematicPlaceCard), findsOneWidget);
      await tester.drag(
          find.byKey(const Key('category-scroll')), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.byType(PlaceCard), findsNWidgets(2));
    });

    testWidgets('the rail scrolls the active pill into view', (tester) async {
      _phone(tester, const Size(360, 640));
      await tester.pumpWidget(_app(const CategoryScreen()));
      _container(tester, CategoryScreen)
          .read(activeCategoryProvider.notifier)
          .select(PlaceCategory.shopping);
      await tester.pumpAndSettle();

      final pill = tester.getRect(find.descendant(
          of: find.byType(CategoryPillRow), matching: find.text('SHOPPING')));
      expect(pill.left, greaterThanOrEqualTo(0));
      expect(pill.right, lessThanOrEqualTo(360));
      // Only the rail moved: the page is still at the top.
      expect(
          tester
              .state<ScrollableState>(find
                  .descendant(
                      of: find.byKey(const Key('category-scroll')),
                      matching: find.byType(Scrollable))
                  .first)
              .position
              .pixels,
          0);
    });

    testWidgets('hero text fades as the header collapses', (tester) async {
      await pumpCategory(tester, PlaceCategory.beach);
      double opacity() => tester
          .widget<Opacity>(find
              .ancestor(
                  of: find.text('Beaches'), matching: find.byType(Opacity))
              .first)
          .opacity;
      expect(opacity(), 1);

      await tester.drag(
          find.byKey(const Key('category-scroll')), const Offset(0, -120));
      await tester.pump();
      expect(opacity(), lessThan(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('filters that match nothing offer a reset', (tester) async {
      final container = await pumpCategory(tester, PlaceCategory.beach);
      // Beaches carry no price level.
      container.read(placeFiltersProvider.notifier).setPriceLevel(1);
      await tester.pumpAndSettle();
      expect(find.text('No places match these filters.'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(container.read(placeFiltersProvider).isActive, isFalse);
      expect(find.byType(CinematicPlaceCard), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('PlaceCard meta row', () {
    const place = Place(
      id: 'arugam-bay',
      name: 'Arugam Bay',
      category: PlaceCategory.beach,
      district: 'Ampara',
      latitude: 6.84,
      longitude: 81.83,
      rating: 4.7,
      reviewCount: 1900,
      description: '',
      imageUrl: '',
    );

    Future<void> pumpCard(WidgetTester tester, double width) async {
      _phone(tester);
      await tester.pumpWidget(_app(Scaffold(
        body: Center(
          child: PlaceCard(
              place: place, width: width, distanceKm: 218.4, onTap: () {}),
        ),
      )));
      await tester.pumpAndSettle();
    }

    testWidgets('a compact card shows the short count and the distance',
        (tester) async {
      await pumpCard(tester, 400);
      expect(find.text(' (1.9k)'), findsOneWidget);
      expect(find.text('218 km'), findsOneWidget);
      expect(find.byIcon(Icons.near_me_rounded), findsOneWidget);
    });

    testWidgets('too narrow for both, the count gives way to the distance',
        (tester) async {
      await pumpCard(tester, 150);
      expect(find.text(' (1.9k)'), findsNothing);
      expect(find.text('218 km'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // -------------------------------------------------------------------------
  group('Search', () {
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const Key('search-field')), text);
      await tester.pump(SearchScreen.debounce);
      await tester.pumpAndSettle();
    }

    testWidgets('popular chips search; picks become recent searches',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const SearchScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('search-suggestions')), findsOneWidget);
      expect(find.text('Popular right now'), findsOneWidget);
      expect(find.text('Recent searches'), findsNothing);

      await tester.tap(find.widgetWithText(ActionChip, 'Mirissa Beach'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('search-results')), findsOneWidget);
      expect(find.text('1 match'), findsOneWidget);
      expect(find.text('Mirissa Beach', findRichText: true), findsWidgets);

      // Clearing the field brings back suggestions, now with the recent one.
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Mirissa Beach'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(find.text('Recent searches'), findsNothing);
    });

    testWidgets('typing searches after the debounce, highlighting the match',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const SearchScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('search-field')), 'beach');
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('search-results')), findsNothing);
      await tester.pump(SearchScreen.debounce);
      await tester.pumpAndSettle();

      // Mirissa, Unawatuna and Hiriketiya Beach, and Beach Wadiya.
      expect(find.text('4 matches'), findsOneWidget);
      // Each result's name underlines the part that matched.
      final marked = <String>[];
      for (final rich in tester.widgetList<RichText>(find.descendant(
          of: find.byKey(const Key('search-results')),
          matching: find.byType(RichText)))) {
        rich.text.visitChildren((span) {
          if (span is TextSpan &&
              span.style?.decoration == TextDecoration.underline) {
            marked.add(span.text!);
          }
          return true;
        });
      }
      expect(marked, hasLength(4));
      expect(marked.map((m) => m.toLowerCase()), everyElement('beach'));
    });

    testWidgets('inline filters narrow results; reset restores them',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const SearchScreen()));
      await tester.pumpAndSettle();
      await type(tester, 'Mirissa');
      expect(find.text('1 match'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('₨'), 100,
          scrollable: find.descendant(
              of: find.byKey(const Key('search-filters')),
              matching: find.byType(Scrollable)));
      await tester.tap(find.text('₨'));
      await tester.pumpAndSettle();
      expect(find.text('No places match these filters.'), findsOneWidget);

      await tester.tap(find.text('Reset filters'));
      await tester.pumpAndSettle();
      expect(find.text('1 match'), findsOneWidget);
    });

    testWidgets('no results: Add Place is offered only when signed in',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const SearchScreen()));
      await tester.pumpAndSettle();
      await type(tester, 'zzqx');
      expect(find.text('No places found for "zzqx"'), findsOneWidget);
      expect(find.text("Can't find it? Add this place"), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_app(const SearchScreen(), user: _signedIn));
      await tester.pumpAndSettle();
      await type(tester, 'zzqx');
      expect(find.text("Can't find it? Add this place"), findsOneWidget);
    });

    testWidgets('a failed search says so', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
          _app(const SearchScreen(), places: _FailingSearchRepository()));
      await tester.pumpAndSettle();
      await type(tester, 'galle');
      expect(
          find.text('Search failed — check your connection.'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('Overflow matrix (Discover screens)', () {
    const locales = [Locale('en'), Locale('si'), Locale('ta')];
    const widths = [320.0, 390.0, 430.0];
    const scales = [1.0, 1.3];

    Future<void> check(
      WidgetTester tester,
      String name,
      Widget Function() build, {
      Future<void> Function(WidgetTester tester)? then,
    }) async {
      for (final locale in locales) {
        for (final w in widths) {
          for (final s in scales) {
            // Tall, so most of each screen is laid out at once.
            _phone(tester, Size(w, 1800));
            await tester.pumpWidget(_app(build(),
                locale: locale,
                textScale: s,
                location: _FakeLocation(_colombo())));
            await tester.pumpAndSettle();
            if (then != null) await then(tester);
            final e = tester.takeException();
            expect(e, isNull,
                reason: '$name overflowed at ${locale.languageCode} '
                    'w=$w scale=$s: $e');
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    }

    testWidgets('Home', (tester) async {
      await check(tester, 'Home', () => const HomeScreen(),
          then: (tester) async {
        await tester.drag(_homeScroll, const Offset(0, -1600));
        await tester.pumpAndSettle();
      });
    });

    testWidgets('Category (food: price chip, pairs)', (tester) async {
      await check(tester, 'Category', () => const CategoryScreen(),
          then: (tester) async {
        _container(tester, CategoryScreen)
            .read(activeCategoryProvider.notifier)
            .select(PlaceCategory.food);
        await tester.pumpAndSettle();
      });
    });

    testWidgets('Search (suggestions, then results)', (tester) async {
      await check(tester, 'Search', () => const SearchScreen(),
          then: (tester) async {
        expect(tester.takeException(), isNull);
        await tester.enterText(
            find.byKey(const Key('search-field')), 'colombo');
        await tester.pump(SearchScreen.debounce);
        await tester.pumpAndSettle();
      });
    });
  });
}
