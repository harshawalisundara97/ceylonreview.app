// Regression tests: each one failed before the fix it protects. Issue ids
// refer to TASK.md.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:ceylon_review/application/auth_provider.dart';
import 'package:ceylon_review/application/favorites_provider.dart';
import 'package:ceylon_review/application/place_filters_provider.dart';
import 'package:ceylon_review/application/reports_provider.dart';
import 'package:ceylon_review/application/repository_providers.dart';
import 'package:ceylon_review/application/reviews_provider.dart';
import 'package:ceylon_review/core/theme/app_theme.dart';
import 'package:ceylon_review/data/sample/sample_places_repository.dart';
import 'package:ceylon_review/data/sample/sample_reports_repository.dart';
import 'package:ceylon_review/data/sample/sample_reviews_repository.dart';
import 'package:ceylon_review/domain/models/category.dart';
import 'package:ceylon_review/domain/models/place.dart';
import 'package:ceylon_review/domain/models/report.dart';
import 'package:ceylon_review/domain/models/review.dart';
import 'package:ceylon_review/domain/models/user.dart';
import 'package:ceylon_review/domain/repositories/favorites_repository.dart';
import 'package:ceylon_review/domain/repositories/geocoding_repository.dart';
import 'package:ceylon_review/domain/repositories/reviews_repository.dart';
import 'package:ceylon_review/l10n/generated/app_localizations.dart';
import 'package:ceylon_review/presentation/l10n/display_format.dart';
import 'package:ceylon_review/presentation/screens/add_place/add_place_screen.dart';
import 'package:ceylon_review/presentation/screens/write_review/write_review_screen.dart';

class _SignedIn extends AuthNotifier {
  @override
  AppUser? build() =>
      const AppUser(id: 'u1', name: 'Test User', email: 't@example.com');
}

/// Favorites whose first load and writes complete when the test says so.
class _ControlledFavorites implements FavoritesRepository {
  final load = Completer<Set<String>>();
  final writes = <String, Completer<void>>{};

  @override
  Future<Set<String>> fetchMyFavoriteIds() => load.future;

  @override
  Future<void> add(String placeId) =>
      (writes[placeId] = Completer<void>()).future;

  @override
  Future<void> remove(String placeId) =>
      (writes[placeId] = Completer<void>()).future;
}

/// Refuses every new review with [error].
class _RefusingReviews extends SampleReviewsRepository {
  _RefusingReviews(this.error) : super(seed: []);

  final Object error;

  @override
  Future<Review> add({
    required String placeId,
    required String authorName,
    required int rating,
    required String text,
    List<String> photoUrls = const [],
  }) async =>
      throw error;
}

class _SlowGeocoding implements GeocodingRepository {
  final result = Completer<LatLng?>();

  @override
  Future<LatLng?> search(String query) => result.future;
}

Place _place({
  double latitude = 6.9271,
  double longitude = 79.8612,
  String? opensAt,
  String? closesAt,
}) =>
    Place(
      id: 'p',
      name: 'Place',
      category: PlaceCategory.food,
      district: 'Colombo',
      latitude: latitude,
      longitude: longitude,
      rating: 0,
      reviewCount: 0,
      description: '',
      imageUrl: '',
      opensAt: opensAt,
      closesAt: closesAt,
    );

void main() {
  group('Distance (CR-07)', () {
    test('keeps the decimal that the UI displays', () {
      const from = LatLng(6.9271, 79.8612);
      // 0.0208° of latitude is about 2.3 km.
      final km = distanceToPlaceKm(from, _place(latitude: 6.9271 + 0.0208))!;
      expect(km, closeTo(2.3, 0.01));
      expect(formatDistanceKm(km), '2.3 km');
    });

    test('orders two places that are within the same kilometre', () {
      const from = LatLng(6.9271, 79.8612);
      final near = distanceToPlaceKm(from, _place(latitude: 6.9271 + 0.001))!;
      final far = distanceToPlaceKm(from, _place(latitude: 6.9271 + 0.004))!;
      expect(near, lessThan(far));
    });
  });

  group('Opening hours use Sri Lanka time (CR-08)', () {
    final daytime = _place(opensAt: '09:00', closesAt: '17:00');
    final overnight = _place(opensAt: '18:00', closesAt: '02:00');

    test('daytime hours, whatever zone the instant is expressed in', () {
      // 03:30 UTC is 09:00 in Sri Lanka; 11:30 UTC is 17:00.
      expect(daytime.isOpenAt(DateTime.utc(2026, 1, 5, 3, 29)), isFalse);
      expect(daytime.isOpenAt(DateTime.utc(2026, 1, 5, 3, 30)), isTrue);
      expect(daytime.isOpenAt(DateTime.utc(2026, 1, 5, 11, 29)), isTrue);
      expect(daytime.isOpenAt(DateTime.utc(2026, 1, 5, 11, 30)), isFalse);
      final instant = DateTime.utc(2026, 1, 5, 3, 30);
      expect(daytime.isOpenAt(instant.toLocal()), isTrue);
    });

    test('overnight hours wrap past midnight', () {
      // 20:00 UTC is 01:30 the next day in Sri Lanka.
      expect(overnight.isOpenAt(DateTime.utc(2026, 1, 5, 20)), isTrue);
      expect(overnight.isOpenAt(DateTime.utc(2026, 1, 5, 20, 30)), isFalse);
    });

    test('unknown without hours', () {
      expect(_place().isOpenAt(DateTime.utc(2026)), isNull);
    });
  });

  group('Saved places (CR-09)', () {
    ProviderContainer containerFor(FavoritesRepository repo) {
      final container = ProviderContainer(
        retry: (_, __) => null,
        overrides: [
          favoritesRepositoryProvider.overrideWithValue(repo),
          authProvider.overrideWith(_SignedIn.new),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('saving before the first load finishes keeps earlier saves', () async {
      final repo = _ControlledFavorites();
      final container = containerFor(repo);
      container.listen(myFavoriteIdsProvider, (_, __) {});

      final toggling =
          container.read(myFavoriteIdsProvider.notifier).toggle('new');
      repo.load.complete({'old'});
      await pumpEventQueue();
      repo.writes['new']!.complete();
      await toggling;

      expect(container.read(myFavoriteIdsProvider).value, {'old', 'new'});
    });

    test('a failed save rolls back only its own place', () async {
      final repo = _ControlledFavorites()..load.complete({});
      final container = containerFor(repo);
      await container.read(myFavoriteIdsProvider.future);
      final notifier = container.read(myFavoriteIdsProvider.notifier);

      final failing = expectLater(notifier.toggle('a'), throwsException);
      final succeeding = notifier.toggle('b');
      await pumpEventQueue();
      repo.writes['b']!.complete();
      await succeeding;
      repo.writes['a']!.completeError(Exception('offline'));
      await failing;

      expect(container.read(myFavoriteIdsProvider).value, {'b'});
    });
  });

  test('a moderated review disappears from the place page (CR-10)', () async {
    final reviews = SampleReviewsRepository(seed: []);
    final review = await reviews.add(
        placeId: 'odel', authorName: 'A', rating: 1, text: 'Spam spam spam.');
    final reports = SampleReportsRepository();
    await reports.submit(
        reviewId: review.id, reporterId: 'u2', reason: ReportReason.spam);
    final container = ProviderContainer(overrides: [
      reviewsRepositoryProvider.overrideWithValue(reviews),
      reportsRepositoryProvider.overrideWithValue(reports),
      placesRepositoryProvider.overrideWithValue(SamplePlacesRepository()),
      authProvider.overrideWith(_SignedIn.new),
    ]);
    addTearDown(container.dispose);
    expect(await container.read(reviewsForPlaceProvider('odel').future),
        hasLength(1));

    final id = (await reports.fetchOpen()).single.id;
    await container.read(reportResolverProvider).resolve(id, actioned: true);

    expect(
        await container.read(reviewsForPlaceProvider('odel').future), isEmpty);
  });

  group('Posting a refused review', () {
    Future<void> post(WidgetTester tester, Locale locale, Object error,
        {bool pickPlace = false}) async {
      tester.view.physicalSize = const Size(400, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          placesRepositoryProvider.overrideWithValue(SamplePlacesRepository()),
          reviewsRepositoryProvider.overrideWithValue(_RefusingReviews(error)),
          authProvider.overrideWith(_SignedIn.new),
        ],
        child: MaterialApp(
          theme: AppTheme.of(PlaceCategory.home),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WriteReviewScreen(initialPlaceId: pickPlace ? null : 'odel'),
        ),
      ));
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(locale);
      if (pickPlace) {
        await tester.tap(find.text(l10n.chooseAPlace));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Odel'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byIcon(Icons.star_outline_rounded).at(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.next));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.skip));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Good shops, calm cafe.');
      await tester.pump();
      await tester.tap(find.text(l10n.postReview));
      await tester.pumpAndSettle();
    }

    const messages = {
      'en': "You've already reviewed this place.",
      'si': 'ඔබ දැනටමත් මෙම ස්ථානය සමාලෝචනය කර ඇත.',
      'ta': 'இந்த இடத்திற்கு நீங்கள் ஏற்கனவே மதிப்புரை எழுதியுள்ளீர்கள்.',
    };
    for (final MapEntry(key: code, value: message) in messages.entries) {
      testWidgets('says the place is already reviewed ($code)', (tester) async {
        final locale = Locale(code);
        await post(tester, locale, const DuplicateReview());
        expect(find.text(message), findsOneWidget);
        expect(find.text(lookupAppLocalizations(locale).couldNotPostReview),
            findsNothing);
      });
    }

    testWidgets('choosing another place clears the message', (tester) async {
      await post(tester, const Locale('en'), const DuplicateReview(),
          pickPlace: true);
      expect(find.text(messages['en']!), findsOneWidget);

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Pettah');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pettah Market'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(messages['en']!), findsNothing);
    });

    testWidgets('keeps the connection message for other failures',
        (tester) async {
      await post(tester, const Locale('en'), StateError('offline'));
      expect(
          find.text(
              lookupAppLocalizations(const Locale('en')).couldNotPostReview),
          findsOneWidget);
    });
  });

  testWidgets('leaving Add Place during a location search is safe (CR-11)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final geocoding = _SlowGeocoding();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        geocodingRepositoryProvider.overrideWithValue(geocoding),
        authProvider.overrideWith(_SignedIn.new),
      ],
      child: MaterialApp(
        theme: AppTheme.of(PlaceCategory.home),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AddPlaceScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    final field = find.byWidgetPredicate(
        (w) => w is TextField && w.textInputAction == TextInputAction.search);
    await tester.enterText(field, 'Galle');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    geocoding.result.complete(const LatLng(6.03, 80.21));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
