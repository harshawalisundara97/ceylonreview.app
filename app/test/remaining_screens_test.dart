// Phase 2 (remaining screens): Place Details, Map, Write Review, Saved,
// Profile, Leaderboard, Login, Reset Password, Add Place and Moderation —
// their states, and their layout across en/si/ta, widths and text scale.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlong;

import 'package:ceylon_review/application/auth_provider.dart';
import 'package:ceylon_review/application/location_provider.dart';
import 'package:ceylon_review/application/repository_providers.dart';
import 'package:ceylon_review/core/l10n_ext.dart';
import 'package:ceylon_review/core/theme/app_theme.dart';
import 'package:ceylon_review/l10n/generated/app_localizations.dart'
    show lookupAppLocalizations;
import 'package:ceylon_review/data/sample/sample_auth_repository.dart';
import 'package:ceylon_review/data/sample/sample_favorites_repository.dart';
import 'package:ceylon_review/data/sample/sample_leaderboard_repository.dart';
import 'package:ceylon_review/data/sample/sample_photo_storage_repository.dart';
import 'package:ceylon_review/data/sample/sample_places_repository.dart';
import 'package:ceylon_review/data/sample/sample_reports_repository.dart';
import 'package:ceylon_review/data/sample/sample_reviews_repository.dart';
import 'package:ceylon_review/domain/models/category.dart';
import 'package:ceylon_review/domain/models/leaderboard_entry.dart';
import 'package:ceylon_review/domain/models/place.dart';
import 'package:ceylon_review/domain/models/report.dart';
import 'package:ceylon_review/domain/models/review.dart';
import 'package:ceylon_review/domain/models/user.dart';
import 'package:ceylon_review/domain/repositories/auth_repository.dart';
import 'package:ceylon_review/domain/repositories/geocoding_repository.dart';
import 'package:ceylon_review/domain/repositories/leaderboard_repository.dart';
import 'package:ceylon_review/domain/repositories/reports_repository.dart';
import 'package:ceylon_review/presentation/screens/add_place/add_place_screen.dart';
import 'package:ceylon_review/presentation/screens/leaderboard/leaderboard_screen.dart';
import 'package:ceylon_review/presentation/screens/login/login_screen.dart';
import 'package:ceylon_review/presentation/screens/login/reset_password_screen.dart';
import 'package:ceylon_review/presentation/screens/map/map_screen.dart';
import 'package:ceylon_review/presentation/screens/moderation/moderation_screen.dart';
import 'package:ceylon_review/presentation/screens/place_detail/place_detail_screen.dart';
import 'package:ceylon_review/presentation/screens/profile/profile_screen.dart';
import 'package:ceylon_review/presentation/screens/saved/saved_screen.dart';
import 'package:ceylon_review/presentation/screens/splash/splash_screen.dart';
import 'package:ceylon_review/presentation/screens/write_review/write_review_screen.dart';
import 'package:ceylon_review/presentation/widgets/place_card.dart';
import 'package:ceylon_review/presentation/widgets/review_tile.dart';
import 'package:ceylon_review/presentation/widgets/ui/island_diorama.dart';

// ---------------------------------------------------------------------------
// Fakes and helpers
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthNotifier {
  _FakeAuth(this._user);
  final AppUser? _user;
  @override
  AppUser? build() => _user;
}

class _FakeLocation extends LocationNotifier {
  @override
  Future<Position?> build() async => null;

  @override
  Future<void> refresh() async {}
}

class _NoGeocoding implements GeocodingRepository {
  @override
  Future<latlong.LatLng?> search(String query) async => null;
}

/// A young leaderboard: two people, nobody third.
class _TwoEntryLeaderboard implements LeaderboardRepository {
  static const _entries = [
    LeaderboardEntry(userId: 'a', name: 'Amali', points: 60, rank: 1),
    LeaderboardEntry(userId: 'b', name: 'Bimal', points: 10, rank: 2),
  ];

  @override
  Future<List<LeaderboardEntry>> fetchLeaderboard() async => _entries;

  @override
  Future<LeaderboardEntry?> fetchMyRank(String userId) async => null;
}

/// Lists reports but fails to resolve them.
class _FailingResolveReports extends SampleReportsRepository {
  @override
  Future<void> resolve(String reportId, {required bool actioned}) async =>
      throw Exception('offline');
}

/// Records what the auth screens asked of the repository.
class _RecordingAuth extends SampleAuthRepository {
  _RecordingAuth({this.failReset = false});
  final bool failReset;
  bool signedOut = false;
  final resetEmails = <String>[];

  @override
  Future<void> signOut() async => signedOut = true;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (failReset) throw const AuthFailure('Too many requests.');
    resetEmails.add(email);
  }
}

/// Accepts nothing: every report fails to send.
class _FailingSubmitReports extends SampleReportsRepository {
  @override
  Future<void> submit({
    required String reviewId,
    required String reporterId,
    required ReportReason reason,
    String? note,
  }) async =>
      throw Exception('offline');
}

/// Someone else's review, which the signed-in user may report.
final _othersReview = Review(
  id: 'r-other',
  placeId: 'ministry-of-crab',
  authorId: 'u-someone-else',
  authorName: 'Kasun R.',
  rating: 2,
  text: 'Overpriced for what it was.',
  createdAt: DateTime(2026, 5, 2),
);

const _user = AppUser(id: 'u-sanduni', name: 'Sanduni P.', email: 's@x.lk');
const _unranked =
    AppUser(id: 'u-new', name: 'Nimal Silva', email: 'n@x.lk');

final _en = lookupAppLocalizations(const Locale('en'));

/// A place nobody has reviewed yet, as a community-added place starts.
const _unrated = Place(
  id: 'new-place',
  name: 'Kandy Lake Walk',
  category: PlaceCategory.nature,
  district: 'Kandy',
  latitude: 7.2906,
  longitude: 80.6413,
  rating: 0,
  reviewCount: 0,
  description: 'A shaded loop around the lake.',
  imageUrl: '',
);

Widget _app(
  Widget screen, {
  AppUser? user = _user,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reducedMotion = false,
  SamplePlacesRepository? places,
  SampleFavoritesRepository? favorites,
  LeaderboardRepository? leaderboard,
  ReportsRepository? reports,
  AuthRepository? auth,
  bool admin = false,
}) {
  return ProviderScope(
    retry: (_, __) => null,
    overrides: [
      placesRepositoryProvider
          .overrideWithValue(places ?? SamplePlacesRepository()),
      favoritesRepositoryProvider
          .overrideWithValue(favorites ?? SampleFavoritesRepository()),
      reviewsRepositoryProvider.overrideWithValue(SampleReviewsRepository()),
      leaderboardRepositoryProvider
          .overrideWithValue(leaderboard ?? SampleLeaderboardRepository()),
      reportsRepositoryProvider
          .overrideWithValue(reports ?? SampleReportsRepository()),
      photoStorageRepositoryProvider
          .overrideWithValue(SamplePhotoStorageRepository()),
      geocodingRepositoryProvider.overrideWithValue(_NoGeocoding()),
      authRepositoryProvider
          .overrideWithValue(auth ?? SampleAuthRepository()),
      authProvider.overrideWith(() => _FakeAuth(user)),
      isAdminProvider.overrideWith((ref) => Future.value(admin)),
      locationProvider.overrideWith(_FakeLocation.new),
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

/// The error and, for a layout overflow, the widget that caused it.
String _describe(Object? e) {
  if (e is! FlutterError) return '$e';
  final creator = e
      .toString()
      .split('\n')
      .where((l) => l.contains('lib/presentation'))
      .take(1)
      .join()
      .trim();
  return '${e.message.split('\n').first} $creator';
}

void _phone(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<SampleFavoritesRepository> _savedFavorites(List<String> ids) async {
  final repo = SampleFavoritesRepository();
  for (final id in ids) {
    await repo.add(id);
  }
  return repo;
}

Future<SampleReportsRepository> _oneReport([SampleReportsRepository? repo]) async {
  final reports = repo ?? SampleReportsRepository();
  await reports.submit(
    reviewId: 'r1',
    reporterId: 'u-2',
    reason: ReportReason.spam,
    note: 'Copied from another site.',
  );
  return reports;
}

void main() {
  // -------------------------------------------------------------------------
  // Unrated places: never "★ 0.0"
  // -------------------------------------------------------------------------
  group('Unrated places', () {
    test('Place.isRated follows the review count', () {
      expect(_unrated.isRated, isFalse);
      expect(
          const Place(
            id: 'x',
            name: 'x',
            category: PlaceCategory.food,
            district: 'x',
            latitude: 0,
            longitude: 0,
            rating: 4.2,
            reviewCount: 3,
            description: '',
            imageUrl: '',
          ).isRated,
          isTrue);
    });

    testWidgets('a card shows "New", not a zero rating', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(
          Scaffold(body: Center(child: PlaceCard(place: _unrated, onTap: () {})))));
      await tester.pump();
      expect(find.text(_en.newPlace), findsOneWidget);
      expect(find.text('0.0'), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
    });

    testWidgets('Place Details says "Not yet rated" instead of a numeral',
        (tester) async {
      _phone(tester);
      final places = SamplePlacesRepository();
      await places.addPlace(_unrated);
      await tester.pumpWidget(_app(
          const PlaceDetailScreen(placeId: 'new-place'),
          places: places));
      await tester.pumpAndSettle();
      expect(find.text(_en.notYetRated), findsOneWidget);
      expect(find.text('0.0'), findsNothing);
    });

    testWidgets('a rated place keeps its numeral', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
          _app(const PlaceDetailScreen(placeId: 'mirissa-beach')));
      await tester.pumpAndSettle();
      expect(find.text(_en.notYetRated), findsNothing);
      expect(find.text('4.7'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Island projection (pure)
  // -------------------------------------------------------------------------
  group('IslandProjection', () {
    const size = Size(390, 700);

    test('flat map: north is up, east is right, all inside the padding', () {
      final p = IslandProjection(size: size, tilt: 0);
      final jaffna = p.project(80.01, 9.66);
      final dondra = p.project(80.59, 5.92);
      final colombo = p.project(79.86, 6.93);
      final batticaloa = p.project(81.69, 7.71);
      expect(jaffna.dy, lessThan(dondra.dy));
      expect(colombo.dx, lessThan(batticaloa.dx));
      final b = p.outline().getBounds();
      expect(b.left, greaterThanOrEqualTo(24 - 0.5));
      expect(b.top, greaterThanOrEqualTo(24 - 0.5));
      expect(b.right, lessThanOrEqualTo(size.width - 24 + 0.5));
      expect(b.bottom, lessThanOrEqualTo(size.height - 40 + 0.5));
    });

    test('with no tilt, project equals the flat position', () {
      final p = IslandProjection(size: size, tilt: 0);
      final flat = p.flat(80.6, 7.3);
      final projected = p.project(80.6, 7.3);
      expect((flat - projected).distance, lessThan(0.001));
    });

    test('tilting foreshortens the island vertically', () {
      final flat = IslandProjection(size: size, tilt: 0).outline().getBounds();
      final tilted = IslandProjection(size: size, tilt: IslandDiorama.tilt)
          .outline()
          .getBounds();
      expect(tilted.height, lessThan(flat.height));
    });
  });

  // -------------------------------------------------------------------------
  // Saved
  // -------------------------------------------------------------------------
  group('Saved', () {
    testWidgets('guests are asked to sign in', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const SavedScreen(), user: null));
      await tester.pumpAndSettle();
      expect(find.text(_en.signInToSave), findsOneWidget);
    });

    testWidgets('empty: explains and offers to explore', (tester) async {
      _phone(tester);
      var explored = 0;
      await tester
          .pumpWidget(_app(SavedScreen(onExplore: () => explored++)));
      await tester.pumpAndSettle();
      expect(find.text(_en.savedEmptyTitle), findsOneWidget);
      await tester.tap(find.text(_en.explorePlaces));
      expect(explored, 1);
    });

    testWidgets('groups saved places by category, with a filter',
        (tester) async {
      _phone(tester, const Size(390, 1600));
      final favorites =
          await _savedFavorites(['nuga-gama', 'mirissa-beach', 'odel']);
      await tester
          .pumpWidget(_app(const SavedScreen(), favorites: favorites));
      await tester.pumpAndSettle();
      expect(find.text('Nuga Gama'), findsOneWidget);
      expect(find.text('Mirissa Beach'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget); // section heading

      await tester.tap(find.text('BEACHES').first); // the filter pill
      await tester.pumpAndSettle();
      expect(find.text('Mirissa Beach'), findsOneWidget);
      expect(find.text('Nuga Gama'), findsNothing);
    });

    testWidgets('unsaving from a card removes it', (tester) async {
      _phone(tester, const Size(390, 1200));
      final favorites = await _savedFavorites(['odel']);
      await tester
          .pumpWidget(_app(const SavedScreen(), favorites: favorites));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(_en.removeFromSaved));
      await tester.pumpAndSettle();
      expect(find.text('Odel'), findsNothing);
      expect(find.text(_en.savedEmptyTitle), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Leaderboard
  // -------------------------------------------------------------------------
  group('Leaderboard', () {
    testWidgets('an unranked viewer is invited to join', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const LeaderboardScreen(), user: _unranked));
      await tester.pumpAndSettle();
      expect(find.text(_en.notOnLeaderboardYet), findsOneWidget);
    });

    testWidgets('a ranked viewer is not', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const LeaderboardScreen()));
      await tester.pumpAndSettle();
      expect(find.text(_en.notOnLeaderboardYet), findsNothing);
      expect(find.text('#4'), findsOneWidget); // Sanduni's own rank card
    });

    testWidgets('with two people, the third step stays, empty',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const LeaderboardScreen(),
          leaderboard: _TwoEntryLeaderboard()));
      await tester.pumpAndSettle();
      expect(find.text('Amali'), findsOneWidget);
      expect(find.text('Bimal'), findsOneWidget);
      expect(find.text('3'), findsOneWidget); // the open pedestal
    });

    testWidgets('reduced motion: points show at once, no count-up',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(
          _app(const LeaderboardScreen(), reducedMotion: true));
      await tester.pump(); // providers resolve
      await tester.pump();
      expect(find.text(_en.nPts('1240')), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  // -------------------------------------------------------------------------
  // Moderation
  // -------------------------------------------------------------------------
  group('Moderation', () {
    testWidgets('empty queue explains itself', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const ModerationScreen(), admin: true));
      await tester.pumpAndSettle();
      expect(find.text(_en.noOpenReports), findsOneWidget);
      expect(find.text(_en.moderationEmptyBody), findsOneWidget);
    });

    testWidgets('a report shows its reason and note; Dismiss clears it',
        (tester) async {
      _phone(tester);
      final reports = await _oneReport();
      await tester.pumpWidget(
          _app(const ModerationScreen(), admin: true, reports: reports));
      await tester.pumpAndSettle();
      expect(find.text(_en.reportReasonSpam), findsOneWidget);
      expect(find.textContaining('Copied from another site.'), findsOneWidget);

      await tester.tap(find.text(_en.dismiss));
      await tester.pumpAndSettle();
      expect(find.text(_en.noOpenReports), findsOneWidget);
    });

    testWidgets('cancelling the delete confirmation keeps the report',
        (tester) async {
      _phone(tester);
      final reports = await _oneReport();
      await tester.pumpWidget(
          _app(const ModerationScreen(), admin: true, reports: reports));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.deleteReview));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.cancel));
      await tester.pumpAndSettle();
      expect(find.text(_en.reportReasonSpam), findsOneWidget);
      expect(await reports.fetchOpen(), hasLength(1));
    });

    testWidgets('a failed resolve says so and keeps the card usable',
        (tester) async {
      _phone(tester);
      final reports = await _oneReport(_FailingResolveReports());
      await tester.pumpWidget(
          _app(const ModerationScreen(), admin: true, reports: reports));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.dismiss));
      await tester.pumpAndSettle();
      expect(find.text(_en.couldNotResolveReport), findsOneWidget);
      final dismiss = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, _en.dismiss));
      expect(dismiss.onPressed, isNotNull);
    });
  });

  // -------------------------------------------------------------------------
  // Add Place
  // -------------------------------------------------------------------------
  group('Add Place', () {
    testWidgets('an empty submit flags every missing field inline',
        (tester) async {
      _phone(tester, const Size(390, 2600));
      await tester.pumpWidget(_app(const AddPlaceScreen()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(_en.addPlace));
      await tester.tap(find.text(_en.addPlace));
      await tester.pumpAndSettle();
      expect(find.text(_en.nameRequired), findsOneWidget);
      expect(find.text(_en.pickACategory), findsOneWidget);
      expect(find.text(_en.districtRequired), findsOneWidget);
      expect(find.text(_en.dropAPin), findsOneWidget);
    });

    testWidgets('picking a category clears its error', (tester) async {
      _phone(tester, const Size(390, 2600));
      await tester.pumpWidget(_app(const AddPlaceScreen()));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(_en.addPlace));
      await tester.tap(find.text(_en.addPlace));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Nature'));
      await tester.tap(find.text('Nature'));
      await tester.pumpAndSettle();
      expect(find.text(_en.pickACategory), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  // Login and Reset Password
  // -------------------------------------------------------------------------
  group('Login', () {
    testWidgets('Register reveals the name field and changes the action',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const LoginScreen(), user: null));
      await tester.pumpAndSettle();
      expect(find.text(_en.name), findsNothing);
      await tester.tap(find.text(_en.register));
      await tester.pumpAndSettle();
      expect(find.text(_en.name), findsOneWidget);
      expect(find.text(_en.createAccount), findsOneWidget);
    });

    testWidgets('the eye toggles password visibility', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const LoginScreen(), user: null));
      await tester.pumpAndSettle();
      // Email, then password.
      bool obscured() =>
          tester.widget<EditableText>(find.byType(EditableText).last).obscureText;
      expect(obscured(), isTrue);
      await tester.tap(find.byTooltip(_en.showPassword));
      await tester.pump();
      expect(obscured(), isFalse);
      expect(find.byTooltip(_en.hidePassword), findsOneWidget);
    });
  });

  group('Reset Password', () {
    testWidgets('mismatched passwords are caught inline', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
          _app(ResetPasswordScreen(onDone: () {}), user: null));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'secret123');
      await tester.enterText(fields.at(1), 'secret124');
      await tester.tap(find.text(_en.updatePassword));
      await tester.pumpAndSettle();
      expect(find.text(_en.passwordsDontMatch), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  // Map
  // -------------------------------------------------------------------------
  group('Map', () {
    testWidgets('island view lists places; a pin selects its card',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const MapScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(IslandDiorama), findsOneWidget);
      // Tapping a pin by its semantics label brings its card to the front.
      final pin = find.bySemanticsLabel('Horton Plains');
      expect(pin, findsWidgets);
      await tester.tap(pin.first, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Horton Plains'), findsWidgets);
    });

    testWidgets('reduced motion: the island needs no intro animation',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(_app(const MapScreen(), reducedMotion: true));
      await tester.pump();
      await tester.pump();
      expect(find.byType(IslandDiorama), findsOneWidget);
      // Nothing left to animate once data is in.
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
    });
  });

  // -------------------------------------------------------------------------
  // Overflow matrix
  // -------------------------------------------------------------------------
  // -------------------------------------------------------------------------
  // Splash, report sheet, sign-out and forgot-password dialogs
  // -------------------------------------------------------------------------
  group('Splash', () {
    testWidgets('plays through and hands over', (tester) async {
      var finished = 0;
      await tester.pumpWidget(
          _app(SplashScreen(onFinished: () => finished++), user: null));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(finished, 0, reason: 'still animating');
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 400));
      expect(finished, 1);
      await tester.pump(const Duration(seconds: 3));
      expect(finished, 1);
    });

    testWidgets('reduced motion settles at once and hands over sooner',
        (tester) async {
      var finished = 0;
      await tester.pumpWidget(_app(SplashScreen(onFinished: () => finished++),
          user: null, reducedMotion: true));
      await tester.pump(const Duration(milliseconds: 650));
      expect(finished, 1);
      // Jumping to the settled frame must not hand over a second time.
      await tester.pump(const Duration(seconds: 3));
      expect(finished, 1);
    });
  });

  group('Report sheet', () {
    Widget tile(ReportsRepository reports, {AppUser? user = _user}) => _app(
          Scaffold(
              body: SingleChildScrollView(
                  child: ReviewTile(review: _othersReview))),
          user: user,
          reports: reports,
        );

    testWidgets('guests get no report button', (tester) async {
      await tester.pumpWidget(tile(SampleReportsRepository(), user: null));
      await tester.pumpAndSettle();
      expect(find.byTooltip(_en.reportThisReview), findsNothing);
    });

    testWidgets('authors cannot report their own review', (tester) async {
      const author =
          AppUser(id: 'u-someone-else', name: 'Kasun R.', email: 'k@x.lk');
      await tester.pumpWidget(tile(SampleReportsRepository(), user: author));
      await tester.pumpAndSettle();
      expect(find.byTooltip(_en.reportThisReview), findsNothing);
      expect(find.text(_en.you), findsOneWidget);
    });

    testWidgets('sends the chosen reason and thanks the reporter',
        (tester) async {
      _phone(tester);
      final reports = SampleReportsRepository();
      await tester.pumpWidget(tile(reports));
      await tester.tap(find.byTooltip(_en.reportThisReview));
      await tester.pumpAndSettle();
      expect(find.text(_en.reportSheetBody), findsOneWidget);

      // Nothing is sent before a reason is picked.
      await tester.tap(find.text(_en.submitReport));
      await tester.pumpAndSettle();
      expect(await reports.fetchOpen(), isEmpty);

      await tester.tap(find.text(_en.reportReasonSpam));
      await tester.pump();
      await tester.tap(find.text(_en.submitReport));
      await tester.pumpAndSettle();

      final open = await reports.fetchOpen();
      expect(open, hasLength(1));
      expect(open.single.reviewId, 'r-other');
      expect(open.single.reporterId, _user.id);
      expect(open.single.reason, ReportReason.spam);
      expect(find.text(_en.reportSheetBody), findsNothing);
      expect(find.text(_en.reportSubmittedThankYou), findsOneWidget);
    });

    testWidgets('a failed send keeps the sheet open with an error',
        (tester) async {
      _phone(tester);
      await tester.pumpWidget(tile(_FailingSubmitReports()));
      await tester.tap(find.byTooltip(_en.reportThisReview));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.reportReasonFake));
      await tester.pump();
      await tester.tap(find.text(_en.submitReport));
      await tester.pumpAndSettle();

      expect(find.text(_en.reportSheetBody), findsOneWidget);
      expect(find.text(_en.couldNotSubmitReport), findsOneWidget);
      expect(find.text(_en.reportSubmittedThankYou), findsNothing);
    });
  });

  group('Profile sign-out', () {
    Future<void> openDialog(WidgetTester tester) async {
      final button = find.widgetWithText(OutlinedButton, _en.signOut);
      // The sliver builds lazily: scroll it into being, then fully on screen.
      await tester.scrollUntilVisible(button, 300,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(_en.signOutConfirmTitle), findsOneWidget);
    }

    testWidgets('cancel keeps the traveller signed in', (tester) async {
      _phone(tester);
      final auth = _RecordingAuth();
      await tester.pumpWidget(_app(const ProfileScreen(), auth: auth));
      await tester.pumpAndSettle();
      await openDialog(tester);
      await tester.tap(find.text(_en.cancel));
      await tester.pumpAndSettle();

      expect(auth.signedOut, isFalse);
      expect(find.text(_en.signOutConfirmTitle), findsNothing);
      expect(find.widgetWithText(OutlinedButton, _en.signOut), findsOneWidget);
    });

    testWidgets('confirming signs out', (tester) async {
      _phone(tester);
      final auth = _RecordingAuth();
      await tester.pumpWidget(_app(const ProfileScreen(), auth: auth));
      await tester.pumpAndSettle();
      await openDialog(tester);
      await tester.tap(find.widgetWithText(FilledButton, _en.signOut));
      // Signed out, Profile shows its spinner until the router returns to
      // Login, so the tree never settles.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(auth.signedOut, isTrue);
      expect(find.text(_en.signOutConfirmTitle), findsNothing);
      expect(find.widgetWithText(OutlinedButton, _en.signOut), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('Forgot password', () {
    Future<void> openDialog(WidgetTester tester, AuthRepository auth) async {
      _phone(tester);
      await tester.pumpWidget(
          _app(const LoginScreen(), user: null, auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.forgotPassword));
      await tester.pumpAndSettle();
      expect(find.text(_en.resetYourPassword), findsOneWidget);
    }

    Finder dialogField() => find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextFormField));

    testWidgets('checks the address, then confirms the link was sent',
        (tester) async {
      final auth = _RecordingAuth();
      await openDialog(tester, auth);

      await tester.enterText(dialogField(), 'not-an-email');
      await tester.tap(find.text(_en.sendResetLink));
      await tester.pumpAndSettle();
      expect(find.text(_en.enterValidEmail), findsOneWidget);
      expect(auth.resetEmails, isEmpty);

      await tester.enterText(dialogField(), ' sanduni@example.com ');
      await tester.tap(find.text(_en.sendResetLink));
      await tester.pumpAndSettle();
      expect(auth.resetEmails, ['sanduni@example.com']);
      expect(find.text(_en.checkYourEmail), findsOneWidget);
      expect(find.text(_en.resetLinkSent('sanduni@example.com')),
          findsOneWidget);

      await tester.tap(find.text(_en.done));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('shows the service\'s reason when sending fails',
        (tester) async {
      await openDialog(tester, _RecordingAuth(failReset: true));
      await tester.enterText(dialogField(), 'sanduni@example.com');
      await tester.tap(find.text(_en.sendResetLink));
      await tester.pumpAndSettle();
      expect(find.text('Too many requests.'), findsOneWidget);
      expect(find.text(_en.checkYourEmail), findsNothing);
    });
  });

  group('Overflow matrix (remaining screens)', () {
    const locales = [Locale('en'), Locale('si'), Locale('ta')];
    const widths = [320.0, 360.0, 390.0, 430.0];
    const scales = [1.0, 1.3];

    /// [build] makes the whole app for a locale and text scale (via [_app]).
    Future<void> check(
      WidgetTester tester,
      String name,
      Future<Widget> Function(Locale locale, double scale) build, {
      double height = 1800,
      Future<void> Function(WidgetTester tester)? then,
    }) async {
      for (final locale in locales) {
        for (final w in widths) {
          for (final s in scales) {
            _phone(tester, Size(w, height));
            final original = FlutterError.onError;
            final sources = <String>[];
            FlutterError.onError = (details) {
              sources.addAll(details
                  .toString()
                  .split('\n')
                  .where((l) => l.contains('lib/presentation'))
                  .take(1)
                  .map((l) => l.trim()));
              original?.call(details);
            };
            addTearDown(() => FlutterError.onError = original);
            await tester.pumpWidget(await build(locale, s));
            await tester.pumpAndSettle();
            if (then != null) await then(tester);
            final e = tester.takeException();
            expect(e, isNull,
                reason: '$name overflowed at ${locale.languageCode} '
                    'w=$w scale=$s: ${_describe(e)} ${sources.join(' | ')}');
            FlutterError.onError = original;
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    }

    testWidgets('Place Details', (tester) async {
      await check(
          tester,
          'Place Details',
          (l, s) async => _app(const PlaceDetailScreen(placeId: 'horton-plains'),
              locale: l, textScale: s));
    });

    testWidgets('Place Details (unrated)', (tester) async {
      await check(tester, 'Place Details (unrated)', (l, s) async {
        final places = SamplePlacesRepository();
        await places.addPlace(_unrated);
        return _app(const PlaceDetailScreen(placeId: 'new-place'),
            places: places, locale: l, textScale: s);
      });
    });

    testWidgets('Saved', (tester) async {
      await check(tester, 'Saved', (l, s) async {
        final favorites = await _savedFavorites(
            ['nuga-gama', 'mirissa-beach', 'odel', 'horton-plains']);
        return _app(const SavedScreen(),
            favorites: favorites, locale: l, textScale: s);
      });
    });

    testWidgets('Profile', (tester) async {
      await check(tester, 'Profile',
          (l, s) async => _app(const ProfileScreen(), locale: l, textScale: s));
    });

    testWidgets('Leaderboard (ranked, then a young board, unranked)',
        (tester) async {
      await check(
          tester,
          'Leaderboard',
          (l, s) async =>
              _app(const LeaderboardScreen(), locale: l, textScale: s));
      await check(
          tester,
          'Leaderboard (unranked)',
          (l, s) async => _app(const LeaderboardScreen(),
              user: _unranked,
              leaderboard: _TwoEntryLeaderboard(),
              locale: l,
              textScale: s));
    });

    testWidgets('Write Review (every step)', (tester) async {
      await check(
          tester,
          'Write Review',
          (l, s) async => _app(const WriteReviewScreen(initialPlaceId: 'odel'),
              locale: l, textScale: s),
          height: 900, then: (tester) async {
        await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
        await tester.pumpAndSettle();
        final l10n = tester.element(find.byType(WriteReviewScreen)).l10n;
        await tester.tap(find.text(l10n.next));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.skip));
        await tester.pumpAndSettle();
      });
    });

    testWidgets('Login (sign in, then register)', (tester) async {
      await check(
          tester,
          'Login',
          (l, s) async =>
              _app(const LoginScreen(), user: null, locale: l, textScale: s),
          height: 1000, then: (tester) async {
        final l10n = tester.element(find.byType(LoginScreen)).l10n;
        await tester.tap(find.text(l10n.register));
        await tester.pumpAndSettle();
      });
    });

    testWidgets('Reset Password', (tester) async {
      await check(
          tester,
          'Reset Password',
          (l, s) async => _app(ResetPasswordScreen(onDone: () {}),
              user: null, locale: l, textScale: s),
          height: 900);
    });

    testWidgets('Add Place (with every error showing)', (tester) async {
      await check(
          tester,
          'Add Place',
          (l, s) async =>
              _app(const AddPlaceScreen(), locale: l, textScale: s),
          height: 2600, then: (tester) async {
        final l10n = tester.element(find.byType(AddPlaceScreen)).l10n;
        await tester.ensureVisible(find.text(l10n.addPlace));
        await tester.tap(find.text(l10n.addPlace));
        await tester.pumpAndSettle();
      });
    });

    testWidgets('Moderation', (tester) async {
      await check(tester, 'Moderation', (l, s) async {
        final reports = await _oneReport();
        return _app(const ModerationScreen(),
            admin: true, reports: reports, locale: l, textScale: s);
      });
    });

    testWidgets('Map', (tester) async {
      await check(
          tester,
          'Map',
          (l, s) async => _app(const MapScreen(), locale: l, textScale: s),
          height: 844);
    });
  });
}
