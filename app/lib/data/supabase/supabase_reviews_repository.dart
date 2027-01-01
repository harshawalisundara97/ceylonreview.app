import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/review.dart';
import '../../domain/repositories/reviews_repository.dart';

/// Reviews backed by the Supabase `reviews` table. A database trigger keeps
/// `places.rating` / `review_count` in sync on every insert.
class SupabaseReviewsRepository implements ReviewsRepository {
  SupabaseReviewsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Review>> fetchForPlace(String placeId) async {
    final rows = await _client
        .from('reviews')
        .select()
        .eq('place_id', placeId)
        .order('created_at', ascending: false);
    return rows.map(_reviewFromRow).toList();
  }

  @override
  Future<List<Review>> fetchMine() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final rows = await _client
        .from('reviews')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map(_reviewFromRow).toList();
  }

  @override
  Future<Review> add({
    required String placeId,
    required String authorName,
    required int rating,
    required String text,
    List<String> photoUrls = const [],
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('You must be signed in to write a review.');
    }
    try {
      final row = await _client
          .from('reviews')
          .insert({
            'place_id': placeId,
            'user_id': userId,
            'author_name': authorName,
            'rating': rating,
            'text': text,
            'photo_urls': photoUrls,
          })
          .select()
          .single();
      return _reviewFromRow(row);
    } on PostgrestException catch (e) {
      // unique_violation: one review per person per place.
      if (e.code == '23505') throw const DuplicateReview();
      rethrow;
    }
  }

  @override
  Future<void> delete(String reviewId) async {
    await _client.from('reviews').delete().eq('id', reviewId);
  }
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
