// The Supabase repositories against a mocked HTTP layer: what they ask the
// backend for, how they map rows, and how they fail. No network access.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthFlowType, AuthClientOptions, PostgrestException, SupabaseClient;

import 'package:ceylon_review/data/supabase/supabase_auth_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_favorites_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_leaderboard_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_photo_storage_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_places_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_reports_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_reviews_repository.dart';
import 'package:ceylon_review/domain/models/category.dart';
import 'package:ceylon_review/domain/models/report.dart';
import 'package:ceylon_review/domain/repositories/auth_repository.dart';
import 'package:ceylon_review/domain/repositories/reviews_repository.dart';

const _userId = '00000000-0000-0000-0000-000000000001';

String _jwt() {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'sub': _userId, 'exp': 4102444800, 'role': 'authenticated'})}.'
      '${base64Url.encode(utf8.encode('signature')).replaceAll('=', '')}';
}

final _session = {
  'access_token': _jwt(),
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'refresh',
  'user': {
    'id': _userId,
    'aud': 'authenticated',
    'email': 'sanduni@example.com',
    'app_metadata': <String, dynamic>{},
    'user_metadata': {'name': 'Sanduni P.'},
    'created_at': '2026-01-01T00:00:00Z',
  },
};

final _placeRow = {
  'id': 'odel',
  'name': 'Odel',
  'category': 'shopping',
  'district': 'Colombo',
  'latitude': 6.9,
  'longitude': 79,
  'rating': 4,
  'review_count': 2,
  'description': 'A department store.',
  'image_url': 'https://img.example/odel.jpg',
  'trending': true,
  'price_level': 2,
  'opens_at': '10:00',
  'closes_at': '20:00',
  'added_by': null,
};

/// A fake backend: answers sign-in, and hands everything else to [handler].
class _Backend {
  _Backend([this.handler]);

  final http.Response Function(http.Request)? handler;
  final requests = <http.Request>[];

  late final client = SupabaseClient(
    'https://test.example',
    'sb_publishable_test',
    authOptions: const AuthClientOptions(
        autoRefreshToken: false, authFlowType: AuthFlowType.implicit),
    httpClient: MockClient((request) async {
      if (request.url.path == '/auth/v1/token') {
        return _json(_session, request);
      }
      requests.add(request);
      final r = handler?.call(request) ?? http.Response('[]', 200);
      return http.Response.bytes(r.bodyBytes, r.statusCode,
          headers: {'content-type': 'application/json'}, request: request);
    }),
  );

  Future<void> signIn() => client.auth
      .signInWithPassword(email: 'sanduni@example.com', password: 'secret');

  http.Request get single => requests.single;

  static http.Response _json(Object body, http.Request request) =>
      http.Response(jsonEncode(body), 200,
          headers: {'content-type': 'application/json'}, request: request);
}

http.Response _ok(Object body) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), 200);

void main() {
  group('SupabasePlacesRepository', () {
    test('maps a row, accepting whole-number coordinates and ratings',
        () async {
      final backend = _Backend((_) => _ok([_placeRow]));
      final place =
          (await SupabasePlacesRepository(backend.client).fetchAll()).single;
      expect(place.category, PlaceCategory.shopping);
      expect(place.longitude, 79.0);
      expect(place.rating, 4.0);
      expect(place.opensAt, '10:00');
      expect(place.addedBy, isNull);
    });

    test('category browse filters on the server; "All" does not', () async {
      final backend = _Backend();
      final repo = SupabasePlacesRepository(backend.client);
      await repo.fetchByCategory(PlaceCategory.beach);
      await repo.fetchByCategory(PlaceCategory.home);
      expect(backend.requests[0].url.queryParameters['category'], 'eq.beach');
      expect(
          backend.requests[1].url.queryParameters, isNot(contains('category')));
    });

    test('search text cannot add filters of its own', () async {
      final backend = _Backend();
      await SupabasePlacesRepository(backend.client)
          .search('x),added_by.eq.(%y');
      final or = backend.single.url.queryParameters['or']!;
      expect(','.allMatches(or), hasLength(1));
      expect('('.allMatches(or), hasLength(1));
      expect('%'.allMatches(or), hasLength(4));
    });

    test('blank search makes no request', () async {
      final backend = _Backend();
      expect(await SupabasePlacesRepository(backend.client).search(' %, '),
          isEmpty);
      expect(backend.requests, isEmpty);
    });

    test('a backend error reaches the caller', () {
      final backend = _Backend((_) =>
          http.Response('{"message":"permission denied","code":"42501"}', 403));
      expect(SupabasePlacesRepository(backend.client).fetchAll(),
          throwsA(isA<PostgrestException>()));
    });
  });

  group('Ownership', () {
    test('signed-out writes are refused before reaching the backend', () async {
      final backend = _Backend();
      final reviews = SupabaseReviewsRepository(backend.client);
      await expectLater(
          reviews.add(
              placeId: 'odel', authorName: 'A', rating: 5, text: 'Lovely.'),
          throwsStateError);
      await expectLater(SupabaseFavoritesRepository(backend.client).add('odel'),
          throwsStateError);
      expect(await reviews.fetchMine(), isEmpty);
      expect(backend.requests, isEmpty);
    });

    test('a review is stored under the session user', () async {
      final backend = _Backend((request) => _ok({
            ...jsonDecode(request.body) as Map<String, dynamic>,
            'id': 'r1',
            'created_at': '2026-01-02T03:04:05Z',
          }));
      await backend.signIn();
      final review = await SupabaseReviewsRepository(backend.client).add(
          placeId: 'odel', authorName: 'Sanduni', rating: 5, text: 'Lovely.');
      expect(review.authorId, _userId);
      expect(review.createdAt.toUtc(), DateTime.utc(2026, 1, 2, 3, 4, 5));
    });

    test('a second review of the same place is reported as a duplicate',
        () async {
      final backend = _Backend((_) => http.Response(
          jsonEncode({
            'code': '23505',
            'message': 'duplicate key value violates unique constraint '
                '"reviews_one_per_user_place"',
          }),
          409));
      await backend.signIn();
      await expectLater(
          SupabaseReviewsRepository(backend.client).add(
              placeId: 'odel', authorName: 'S', rating: 5, text: 'Lovely.'),
          throwsA(isA<DuplicateReview>()));
    });

    test('other review conflicts are not reported as duplicates', () async {
      final backend = _Backend((_) => http.Response(
          jsonEncode({'code': '23503', 'message': 'foreign key violation'}),
          409));
      await backend.signIn();
      await expectLater(
          SupabaseReviewsRepository(backend.client).add(
              placeId: 'gone', authorName: 'S', rating: 5, text: 'Lovely.'),
          throwsA(isA<PostgrestException>()));
    });

    test('my reviews and saved places are scoped to the session user',
        () async {
      final backend = _Backend();
      await backend.signIn();
      await SupabaseReviewsRepository(backend.client).fetchMine();
      await SupabaseFavoritesRepository(backend.client).fetchMyFavoriteIds();
      await SupabaseFavoritesRepository(backend.client).remove('odel');
      for (final request in backend.requests) {
        expect(request.url.queryParameters['user_id'], 'eq.$_userId');
      }
      expect(backend.requests.last.url.queryParameters['place_id'], 'eq.odel');
    });
  });

  group('SupabaseAuthRepository', () {
    test('signing in returns the profile name from the account', () async {
      final repo = SupabaseAuthRepository(_Backend().client);
      final user =
          await repo.signIn(email: ' sanduni@example.com ', password: 'x');
      expect(user.name, 'Sanduni P.');
      expect(repo.currentUser?.id, _userId);
    });

    test('sign-up without a session asks for email confirmation', () {
      final backend = _Backend((_) => _ok(_session['user']!));
      expect(
          SupabaseAuthRepository(backend.client)
              .signUp(name: 'S', email: 's@example.com', password: 'secret'),
          throwsA(isA<EmailConfirmationRequired>()));
    });

    test('signing out offline still signs this device out (CR-06)', () async {
      final backend =
          _Backend((_) => throw http.ClientException('no connection'));
      await backend.signIn();
      final repo = SupabaseAuthRepository(backend.client);
      await repo.signOut();
      expect(repo.currentUser, isNull);
    });

    test('admin only when the profile says so', () async {
      Future<bool> adminFor(List<Object> rows) async {
        final backend = _Backend((_) => _ok(rows));
        await backend.signIn();
        return SupabaseAuthRepository(backend.client).isCurrentUserAdmin();
      }

      expect(
          await adminFor([
            {'role': 'admin'}
          ]),
          isTrue);
      expect(
          await adminFor([
            {'role': 'user'}
          ]),
          isFalse);
      expect(await adminFor([]), isFalse);
      expect(
          await SupabaseAuthRepository(_Backend().client).isCurrentUserAdmin(),
          isFalse);
    });
  });

  test('leaderboard never requests private profile columns', () async {
    final backend =
        _Backend((request) => _ok(request.url.path.endsWith('/profiles')
            ? [
                {'id': 'a', 'name': 'A', 'points': 30, 'created_at': '2026'},
                {'id': 'b', 'name': 'B', 'points': 10, 'created_at': '2026'},
              ]
            : [
                {'user_id': 'a', 'rank': 2, 'snapshot_date': '2026-01-02'},
                {'user_id': 'a', 'rank': 9, 'snapshot_date': '2026-01-01'},
              ]));
    final entries =
        await SupabaseLeaderboardRepository(backend.client).fetchLeaderboard();
    expect(entries.map((e) => (e.rank, e.rankChange)), [(1, 1), (2, null)]);
    final select = backend.requests
        .firstWhere((r) => r.url.path.endsWith('/profiles'))
        .url
        .queryParameters['select']!;
    expect(select, isNot(contains('email')));
    expect(select, isNot(contains('*')));
  });

  test('the moderation queue asks for open reports only', () async {
    final backend = _Backend((_) => _ok([
          {
            'id': 'x',
            'review_id': 'r',
            'reporter_id': 'u',
            'reason': 'spam',
            'note': null,
            'status': 'open',
            'created_at': '2026-01-01T00:00:00Z',
          }
        ]));
    final report =
        (await SupabaseReportsRepository(backend.client).fetchOpen()).single;
    expect(report.reason, ReportReason.spam);
    expect(backend.single.url.queryParameters['status'], 'eq.open');
  });

  test('deleting a photo ignores URLs outside the upload bucket', () async {
    final backend = _Backend();
    await SupabasePhotoStorageRepository(backend.client)
        .deletePhoto('https://elsewhere.example/cat.jpg');
    expect(backend.requests, isEmpty);
  });
}
