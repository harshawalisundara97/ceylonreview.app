// Portfolio capture entry point (not part of the shipped app).
//
//   flutter build web -t lib/main_screenshots.dart
//
// Renders the real app screens (Phase 1 "Nocturne Cinema" build) with live,
// read-only Supabase data. Nothing is written. Three display rules, all
// documented in docs/portfolio/ceylon-review/README.md:
//  1. Places whose current photo is misleading show the approved designed
//     placeholder (image_url treated as empty), as approved in the photo plan.
//  2. Ratings and review counts are computed from the real review rows, not
//     the seeded numbers stored on places.
//  3. Signed-in screens use a read-only stand-in for the owner's session:
//     the owner's display name and their real (public) reviews; the email is
//     not shown, favourites are private and show their empty state, admin
//     tools are hidden. No sign-in happens.
// URL query: ?screen=home|category|detail|map|review|search|profile|login|register
//            &id=<place id> &cat=<category> &locale=en|si|ta
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'application/auth_provider.dart';
import 'application/category_theme_provider.dart';
import 'application/repository_providers.dart';
import 'application/reviews_provider.dart';
import 'core/font_licenses.dart';
import 'core/l10n_ext.dart';
import 'core/supabase_config.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';
import 'data/sample/sample_favorites_repository.dart';
import 'data/supabase/supabase_places_repository.dart';
import 'domain/models/category.dart';
import 'domain/models/place.dart';
import 'domain/models/review.dart';
import 'domain/models/user.dart';
import 'domain/repositories/places_repository.dart';
import 'presentation/screens/category/category_screen.dart';
import 'presentation/screens/login/login_screen.dart';
import 'presentation/screens/place_detail/place_detail_screen.dart';
import 'presentation/screens/write_review/write_review_screen.dart';
import 'presentation/shell/app_shell.dart';

/// Current photo shows something else (approved: placeholder until a
/// licensed or official photo is live).
const _misleadingPhotos = {
  'beach-wadiya',
  'ministry-of-crab',
  'nuga-gama',
  'tri-hotel',
  'odel',
  'heritance-kandalama',
};

const _ownerId = 'e054ef70-bda8-4807-aa70-db2e0464e13b';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  final client = Supabase.instance.client;
  final reviewRows = await client.from('reviews').select();
  final reviews = reviewRows.map(_reviewFromRow).toList();
  final q = Uri.base.queryParameters;
  final screen = q['screen'] ?? 'home';
  final signedOut = screen == 'login' || screen == 'register';
  final ownerName = reviews
      .firstWhere((r) => r.authorId == _ownerId)
      .authorName;

  runApp(ProviderScope(
    overrides: [
      placesRepositoryProvider.overrideWithValue(
          _HonestPlaces(SupabasePlacesRepository(client), reviews)),
      favoritesRepositoryProvider
          .overrideWithValue(SampleFavoritesRepository()),
      isAdminProvider.overrideWith((ref) async => false),
      myReviewsProvider.overrideWith((ref) async =>
          reviews.where((r) => r.authorId == _ownerId).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt))),
      authProvider.overrideWith(() => _StandInAuth(signedOut
          ? null
          : AppUser(id: _ownerId, name: ownerName, email: ''))),
    ],
    child: _CaptureApp(screen: screen, q: q),
  ));
}

class _CaptureApp extends ConsumerStatefulWidget {
  const _CaptureApp({required this.screen, required this.q});
  final String screen;
  final Map<String, String> q;

  @override
  ConsumerState<_CaptureApp> createState() => _CaptureAppState();
}

class _CaptureAppState extends ConsumerState<_CaptureApp> {
  final _nav = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cat = PlaceCategory.values
          .where((c) => c.name == widget.q['cat'])
          .firstOrNull;
      if (cat != null) ref.read(activeCategoryProvider.notifier).select(cat);
      final id = widget.q['id'];
      final route = switch (widget.screen) {
        'category' => const CategoryScreen(),
        'detail' => PlaceDetailScreen(placeId: id!),
        'review' => WriteReviewScreen(initialPlaceId: id),
        _ => null,
      };
      if (route != null) {
        _nav.currentState!.push(PageRouteBuilder(
            pageBuilder: (_, __, ___) => route,
            transitionDuration: Duration.zero));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(activeCategoryProvider);
    final locale = widget.q['locale'];
    final Widget home = switch (widget.screen) {
      'login' || 'register' => const LoginScreen(),
      'map' => const AppShell(initialIndex: 1),
      'profile' => const AppShell(initialIndex: 4),
      _ => const AppShell(),
    };
    return MaterialApp(
      navigatorKey: _nav,
      title: 'Ceylon Review',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale == null ? null : Locale(locale),
      theme: AppTheme.of(category),
      themeMode: ThemeMode.dark,
      themeAnimationDuration: AppMotion.slow,
      // Phone safe areas (status bar / home indicator), so layouts match a
      // device rather than a browser window.
      builder: (context, child) {
        const insets = EdgeInsets.only(top: 59, bottom: 34);
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(padding: insets, viewPadding: insets),
          child: child!,
        );
      },
      home: home,
    );
  }
}

class _StandInAuth extends AuthNotifier {
  _StandInAuth(this._user);
  final AppUser? _user;

  @override
  AppUser? build() => _user;
}

/// Live places, with real-review ratings and misleading photos removed.
class _HonestPlaces implements PlacesRepository {
  _HonestPlaces(this._inner, this._reviews);
  final PlacesRepository _inner;
  final List<Review> _reviews;

  Place _fix(Place p) {
    final mine = _reviews.where((r) => r.placeId == p.id).toList();
    final avg = mine.isEmpty
        ? 0.0
        : mine.map((r) => r.rating).reduce((a, b) => a + b) / mine.length;
    return Place(
      id: p.id,
      name: p.name,
      category: p.category,
      district: p.district,
      latitude: p.latitude,
      longitude: p.longitude,
      rating: double.parse(avg.toStringAsFixed(1)),
      reviewCount: mine.length,
      description: p.description,
      imageUrl: _misleadingPhotos.contains(p.id) ? '' : p.imageUrl,
      trending: p.trending,
      priceLevel: p.priceLevel,
      opensAt: p.opensAt,
      closesAt: p.closesAt,
      addedBy: p.addedBy,
    );
  }

  Future<List<Place>> _all(Future<List<Place>> f) async =>
      (await f).map(_fix).toList();

  @override
  Future<List<Place>> fetchAll() => _all(_inner.fetchAll());
  @override
  Future<List<Place>> fetchByCategory(PlaceCategory c) =>
      _all(_inner.fetchByCategory(c));
  @override
  Future<List<Place>> fetchTrending() => _all(_inner.fetchTrending());
  @override
  Future<List<Place>> search(String q) => _all(_inner.search(q));
  @override
  Future<Place?> fetchById(String id) async {
    final p = await _inner.fetchById(id);
    return p == null ? null : _fix(p);
  }

  @override
  Future<Place> addPlace(Place place) =>
      throw UnsupportedError('read-only capture build');
  @override
  Future<void> delete(String id) =>
      throw UnsupportedError('read-only capture build');
}

Review _reviewFromRow(Map<String, dynamic> row) => Review(
      id: row['id'] as String,
      placeId: row['place_id'] as String,
      authorId: row['user_id'] as String,
      authorName: row['author_name'] as String,
      rating: row['rating'] as int,
      text: row['text'] as String,
      createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
      photoUrls: (row['photo_urls'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
