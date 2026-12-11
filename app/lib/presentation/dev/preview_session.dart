import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../application/auth_provider.dart';
import '../../application/repository_providers.dart';
import '../../application/reports_provider.dart';
import '../../data/supabase/supabase_places_repository.dart';
import '../../data/supabase/supabase_reviews_repository.dart';
import '../../domain/models/category.dart';
import '../../domain/models/place.dart';
import '../../domain/models/report.dart';
import '../../domain/models/review.dart';
import '../../domain/models/user.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/repositories/photo_storage_repository.dart';
import '../../domain/repositories/places_repository.dart';
import '../../domain/repositories/reviews_repository.dart';

/// Developer-only signed-in preview for the gallery entry point
/// (`lib/main_gallery.dart?…&user=1`). Not reachable from the shipped app.
///
/// Reads stay real (places, reviews, leaderboard come from Supabase).
/// Everything the preview user does — saving places, posting a review —
/// stays in memory for the tab's lifetime and never reaches the backend.
/// The preview user has no reviews and no rank of their own, so their
/// profile shows the honest empty state, not invented activity.
const previewUser = AppUser(
  id: '00000000-0000-0000-0000-000000000000',
  name: 'Preview Reviewer',
  email: 'preview@example.invalid',
);

/// Provider overrides for a signed-in preview.
///
/// [saved]: bookmark this many of the top-rated real places up front, so
/// the Saved tab can be reviewed with content. [admin]: show admin-only UI;
/// the moderation queue is empty because real reports are admin-only.
List<Override> previewSessionOverrides({int saved = 0, bool admin = false}) => [
      authProvider.overrideWith(_PreviewAuthNotifier.new),
      isAdminProvider.overrideWith((ref) => Future.value(admin)),
      openReportsProvider.overrideWith((ref) => Future.value(const <Report>[])),
      favoritesRepositoryProvider.overrideWith((ref) =>
          _PreviewFavorites(ref.watch(_realPlacesProvider), saved)),
      reviewsRepositoryProvider.overrideWith((ref) =>
          _PreviewReviews(ref.watch(_realReviewsProvider))),
      placesRepositoryProvider.overrideWith((ref) =>
          _ReadOnlyPlaces(ref.watch(_realPlacesProvider))),
      photoStorageRepositoryProvider.overrideWithValue(_NoUploads()),
    ];

// The un-overridden repositories, read through providers of their own so
// the overrides above can wrap them.
final _realPlacesProvider = Provider<PlacesRepository>(
    (ref) => SupabasePlacesRepository(Supabase.instance.client));
final _realReviewsProvider = Provider<ReviewsRepository>(
    (ref) => SupabaseReviewsRepository(Supabase.instance.client));

class _PreviewAuthNotifier extends AuthNotifier {
  @override
  AppUser? build() => previewUser;

  @override
  Future<void> signOut() async => state = null;
}

class _PreviewFavorites implements FavoritesRepository {
  _PreviewFavorites(this._places, this._seed);

  final PlacesRepository _places;
  final int _seed;

  /// Its cover photo shows an identifiable person; keep it out of review
  /// captures (see docs/redesign/phase-2/README.md).
  static const _avoid = {'ministry-of-crab'};
  Set<String>? _ids;

  @override
  Future<Set<String>> fetchMyFavoriteIds() async {
    if (_ids == null) {
      final all = await _places.fetchAll();
      final ranked = [...all]..sort((a, b) => b.rating.compareTo(a.rating));
      // Spread the seed across categories so grouping is visible.
      final picked = <String>[];
      for (final c in PlaceCategory.selectable) {
        if (picked.length >= _seed) break;
        picked.addAll(ranked
            .where((p) => p.category == c && !_avoid.contains(p.id))
            .take(2)
            .map((p) => p.id)
            .take(_seed - picked.length));
      }
      _ids = picked.toSet();
    }
    return {..._ids!};
  }

  @override
  Future<void> add(String placeId) async => (_ids ??= {}).add(placeId);

  @override
  Future<void> remove(String placeId) async => _ids?.remove(placeId);
}

class _PreviewReviews implements ReviewsRepository {
  _PreviewReviews(this._real);

  final ReviewsRepository _real;
  final List<Review> _mine = [];

  @override
  Future<List<Review>> fetchForPlace(String placeId) async => [
        ..._mine.where((r) => r.placeId == placeId),
        ...await _real.fetchForPlace(placeId),
      ];

  @override
  Future<List<Review>> fetchMine() async => [..._mine];

  @override
  Future<Review> add({
    required String placeId,
    required String authorName,
    required int rating,
    required String text,
    List<String> photoUrls = const [],
  }) async {
    final review = Review(
      id: 'preview-${_mine.length + 1}',
      placeId: placeId,
      authorId: previewUser.id,
      authorName: authorName,
      rating: rating,
      text: text,
      createdAt: DateTime.now(),
      photoUrls: photoUrls,
    );
    _mine.insert(0, review);
    return review;
  }

  @override
  Future<void> delete(String reviewId) async =>
      _mine.removeWhere((r) => r.id == reviewId);
}

class _ReadOnlyPlaces implements PlacesRepository {
  _ReadOnlyPlaces(this._real);

  final PlacesRepository _real;

  @override
  Future<List<Place>> fetchAll() => _real.fetchAll();

  @override
  Future<List<Place>> fetchByCategory(PlaceCategory category) =>
      _real.fetchByCategory(category);

  @override
  Future<List<Place>> fetchTrending() => _real.fetchTrending();

  @override
  Future<Place?> fetchById(String id) => _real.fetchById(id);

  @override
  Future<List<Place>> search(String query) => _real.search(query);

  @override
  Future<Place> addPlace(Place place) =>
      Future.error(UnsupportedError('Preview: places are not saved.'));

  @override
  Future<void> delete(String id) =>
      Future.error(UnsupportedError('Preview: places are not deleted.'));
}

class _NoUploads implements PhotoStorageRepository {
  @override
  Future<String> uploadPhoto(Uint8List bytes, {required String fileName}) =>
      Future.error(UnsupportedError('Preview: photos are not uploaded.'));

  @override
  Future<void> deletePhoto(String url) async {}
}
