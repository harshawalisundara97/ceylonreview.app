import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:ceylon_review/application/auth_provider.dart';
import 'package:ceylon_review/application/place_images_provider.dart';
import 'package:ceylon_review/application/repository_providers.dart';
import 'package:ceylon_review/core/l10n_ext.dart';
import 'package:ceylon_review/core/theme/app_theme.dart';
import 'package:ceylon_review/data/sample/sample_favorites_repository.dart';
import 'package:ceylon_review/data/sample/sample_place_images_repository.dart';
import 'package:ceylon_review/data/sample/sample_places_repository.dart';
import 'package:ceylon_review/data/sample/sample_reviews_repository.dart';
import 'package:ceylon_review/data/supabase/supabase_place_images_repository.dart';
import 'package:ceylon_review/domain/models/category.dart';
import 'package:ceylon_review/domain/models/place.dart';
import 'package:ceylon_review/domain/models/place_image.dart';
import 'package:ceylon_review/domain/models/user.dart';
import 'package:ceylon_review/domain/repositories/place_images_repository.dart';
import 'package:ceylon_review/presentation/screens/photo_credits/photo_credits_screen.dart';
import 'package:ceylon_review/presentation/screens/place_detail/place_detail_screen.dart';
import 'package:ceylon_review/presentation/widgets/place_photo.dart';
import 'package:ceylon_review/presentation/widgets/ui/cinematic_image.dart';

const _base = 'https://example.invalid/storage/v1/object/public/place-images';

PlaceImage _hero(String placeId, {double fx = 0.5, double fy = 0.5}) =>
    PlaceImage(
      placeId: placeId,
      variantUrls: {
        for (final w in [720, 1280, 1920, 2560])
          w: '$_base/places/$placeId/abc/w$w.webp',
      },
      width: 6000,
      height: 4000,
      focalX: fx,
      focalY: fy,
      altText: 'View of $placeId',
      author: 'Jane Photographer',
      licence: 'CC BY-SA 4.0',
      licenceUrl: 'https://creativecommons.org/licenses/by-sa/4.0',
      sourceUrl: 'https://commons.wikimedia.org/wiki/File:Example.jpg',
      attributionText:
          '“Example” by Jane Photographer, CC BY-SA 4.0, via Wikimedia Commons',
    );

Place _place({String id = 'p1', String imageUrl = ''}) => Place(
      id: id,
      name: 'Test Place',
      category: PlaceCategory.food,
      district: 'Colombo',
      latitude: 6.9,
      longitude: 79.8,
      rating: 4.5,
      reviewCount: 10,
      description: 'A test place.',
      imageUrl: imageUrl,
    );

class _ThrowingRepo implements PlaceImagesRepository {
  @override
  Future<Map<String, PlaceImage>> fetchHeroes() async =>
      throw Exception('relation "place_images" does not exist');
}

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(this._user);
  final AppUser? _user;

  @override
  AppUser? build() => _user;
}

Widget _app(Widget child,
        {List<Override> overrides = const [], Locale? locale}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.of(PlaceCategory.home),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

Override _heroes(Map<String, PlaceImage> heroes) =>
    placeImagesRepositoryProvider
        .overrideWithValue(SamplePlaceImagesRepository(heroes));

/// URL of every network photo on screen ([CinematicImage] decodes through
/// a [ResizeImage]).
List<String> _imageUrls(WidgetTester tester) => [
      for (final image in tester.widgetList<Image>(find.byType(Image)))
        if ((image.image is ResizeImage
                ? (image.image as ResizeImage).imageProvider
                : image.image)
            case NetworkImage(:final url))
          url,
    ];

String _imageUrl(WidgetTester tester) => _imageUrls(tester).single;

void main() {
  // No platform cache plugins in widget tests.
  setUpAll(() => CinematicImage.providerFor = (url) => NetworkImage(url));

  group('PlaceImage', () {
    test('picks the smallest variant that covers the width, else the largest',
        () {
      final h = _hero('p1');
      expect(h.urlForWidth(300), endsWith('/w720.webp'));
      expect(h.urlForWidth(720), endsWith('/w720.webp'));
      expect(h.urlForWidth(721), endsWith('/w1280.webp'));
      expect(h.urlForWidth(1600), endsWith('/w1920.webp'));
      expect(h.urlForWidth(9000), endsWith('/w2560.webp'));
      expect(h.largestUrl, endsWith('/w2560.webp'));
    });

    test('maps the focal point to an alignment', () {
      expect(_hero('p1').alignment, Alignment.center);
      expect(_hero('p1', fx: 0, fy: 1).alignment, Alignment.bottomLeft);
      expect(_hero('p1', fx: 0.25, fy: 0.6).alignment.x, closeTo(-0.5, 1e-9));
    });

    test('is built from a place_images row with public variant URLs', () {
      final image = placeImageFromRow({
        'place_id': 'sigiriya',
        'storage_prefix': 'places/sigiriya/e9e60a8761',
        'width': 6000,
        'height': 4000,
        'variant_widths': [720, 1280],
        'focal_x': 0.25,
        'focal_y': 0.55,
        'alt_text': 'Sigiriya rock',
        'author': 'A',
        'licence': 'CC BY-SA 4.0',
        'licence_url': null,
        'source_url': 'https://commons.wikimedia.org/wiki/File:S.jpg',
        'attribution_text': '“S” by A, CC BY-SA 4.0, via Wikimedia Commons',
      }, (path) => '$_base/$path');
      expect(image.variantUrls, {
        720: '$_base/places/sigiriya/e9e60a8761/w720.webp',
        1280: '$_base/places/sigiriya/e9e60a8761/w1280.webp',
      });
      expect(image.licenceUrl, isNull);
      expect(image.focalX, 0.25);
    });
  });

  group('placeHeroImagesProvider', () {
    test('fails soft to no curated photos', () async {
      final container = ProviderContainer(overrides: [
        placeImagesRepositoryProvider.overrideWithValue(_ThrowingRepo()),
      ]);
      addTearDown(container.dispose);
      expect(await container.read(placeHeroImagesProvider.future), isEmpty);
    });

    test('returns the curated photos by place id', () async {
      final container = ProviderContainer(overrides: [
        _heroes({'p1': _hero('p1')})
      ]);
      addTearDown(container.dispose);
      final heroes = await container.read(placeHeroImagesProvider.future);
      expect(heroes.keys, ['p1']);
    });
  });

  group('PlacePhoto', () {
    testWidgets('uses the variant that fits the box at this density',
        (tester) async {
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final (width, variant) in [(300.0, 'w720'), (800.0, 'w1920')]) {
        await tester.pumpWidget(_app(
          Center(
            child: SizedBox(
                width: width,
                height: 200,
                child: PlacePhoto(place: _place(), describe: true)),
          ),
          overrides: [
            _heroes({'p1': _hero('p1', fx: 0.25, fy: 0.6)})
          ],
        ));
        await tester.pump();
        expect(_imageUrl(tester), endsWith('/$variant.webp'));
        final image = tester.widget<Image>(find.byType(Image));
        expect(image.fit, BoxFit.cover);
        expect((image.alignment as Alignment).x, closeTo(-0.5, 1e-9));
        expect(image.semanticLabel, 'View of p1');
      }
    });

    testWidgets('is silent to screen readers unless asked to describe',
        (tester) async {
      // Cards read the place's name beside the photo; announcing the photo
      // too would say it twice.
      await tester.pumpWidget(_app(
        SizedBox(width: 300, height: 200, child: PlacePhoto(place: _place())),
        overrides: [
          _heroes({'p1': _hero('p1')})
        ],
      ));
      await tester.pump();
      expect(tester.widget<Image>(find.byType(Image)).semanticLabel, isNull);
    });

    testWidgets('without a place shows the loading glow, not a stand-in',
        (tester) async {
      await tester.pumpWidget(_app(
        const SizedBox(width: 300, height: 200, child: PlacePhoto(place: null)),
        overrides: [_heroes({})],
      ));
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      expect(find.byType(PlacePhotoPlaceholder), findsNothing);
      expect(find.byIcon(Icons.landscape_rounded), findsOneWidget);
    });

    testWidgets('falls back to Place.imageUrl without a curated photo',
        (tester) async {
      await tester.pumpWidget(_app(
        SizedBox(
            width: 300,
            height: 200,
            child: PlacePhoto(
                place: _place(imageUrl: 'https://example.invalid/old.jpg'))),
        overrides: [_heroes({})],
      ));
      await tester.pump();
      expect(_imageUrl(tester), 'https://example.invalid/old.jpg');
    });

    testWidgets('shows the designed placeholder when there is no photo',
        (tester) async {
      await tester.pumpWidget(_app(
        SizedBox(
            width: 400,
            height: 300,
            child: PlacePhoto(place: _place(), showPlaceholderLabel: true)),
        overrides: [_heroes({})],
      ));
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      expect(find.byType(PlacePhotoPlaceholder), findsOneWidget);
      expect(find.byIcon(Icons.restaurant_rounded), findsOneWidget);
      expect(find.text('Photo coming soon'), findsOneWidget);
      expect(find.bySemanticsLabel('Photo coming soon'), findsOneWidget);
    });

    testWidgets('shows the placeholder when the image fails to load',
        (tester) async {
      await tester.pumpWidget(_app(
        SizedBox(
            width: 300,
            height: 200,
            child: PlacePhoto(
                place: _place(imageUrl: 'https://example.invalid/gone.jpg'))),
        overrides: [_heroes({})],
      ));
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image));
      final fallback = image.errorBuilder!(
          tester.element(find.byType(Image)), Exception('404'), null);
      expect(fallback, isA<PlacePhotoPlaceholder>());
      expect((fallback as PlacePhotoPlaceholder).category, PlaceCategory.food);
    });

    testWidgets('placeholder label is translated', (tester) async {
      for (final (locale, text) in [
        (const Locale('si'), 'ඡායාරූපය ඉක්මනින්'),
        (const Locale('ta'), 'புகைப்படம் விரைவில்'),
      ]) {
        await tester.pumpWidget(_app(
          SizedBox(
              width: 400,
              height: 300,
              child: PlacePhoto(place: _place(), showPlaceholderLabel: true)),
          overrides: [_heroes({})],
          locale: locale,
        ));
        await tester.pump();
        expect(find.text(text), findsOneWidget);
      }
    });
  });

  group('Photo credits', () {
    testWidgets('credit line opens the full, copyable credit', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));

      await tester
          .pumpWidget(_app(PhotoCreditLine(place: _place()), overrides: [
        _heroes({'p1': _hero('p1')})
      ]));
      await tester.pump();
      expect(
          find.text('Photo: Jane Photographer · CC BY-SA 4.0'), findsOneWidget);

      await tester.tap(find.byType(PhotoCreditLine));
      await tester.pumpAndSettle();
      expect(find.text('Photo credits'), findsOneWidget);
      expect(
          find.text(
              '“Example” by Jane Photographer, CC BY-SA 4.0, via Wikimedia Commons'),
          findsOneWidget);
      expect(find.text('https://commons.wikimedia.org/wiki/File:Example.jpg'),
          findsOneWidget);

      await tester.tap(find.text('Copy credit'));
      await tester.pump();
      expect(copied, contains('via Wikimedia Commons'));
      expect(copied,
          contains('https://commons.wikimedia.org/wiki/File:Example.jpg'));
    });

    testWidgets('no credit line without a curated photo', (tester) async {
      await tester.pumpWidget(
          _app(PhotoCreditLine(place: _place()), overrides: [_heroes({})]));
      await tester.pump();
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('credits screen lists only places with curated photos',
        (tester) async {
      await tester.pumpWidget(_app(const PhotoCreditsScreen(), overrides: [
        placesRepositoryProvider.overrideWithValue(SamplePlacesRepository()),
        _heroes({'mirissa-beach': _hero('mirissa-beach')}),
      ]));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text('Mirissa Beach'), findsOneWidget);
    });

    testWidgets('place detail shows the credit under a curated photo',
        (tester) async {
      await tester.pumpWidget(_app(
        const PlaceDetailScreen(placeId: 'mirissa-beach'),
        overrides: [
          placesRepositoryProvider.overrideWithValue(SamplePlacesRepository()),
          reviewsRepositoryProvider
              .overrideWithValue(SampleReviewsRepository(seed: [])),
          favoritesRepositoryProvider
              .overrideWithValue(SampleFavoritesRepository()),
          authProvider.overrideWith(() => _FakeAuthNotifier(null)),
          _heroes({'mirissa-beach': _hero('mirissa-beach')}),
        ],
      ));
      await tester.pump();
      await tester.pump();
      expect(find.byType(PhotoCreditLine), findsOneWidget);
      expect(
          find.text('Photo: Jane Photographer · CC BY-SA 4.0'), findsOneWidget);
      expect(_imageUrls(tester), contains(contains('/places/mirissa-beach/')));
    });
  });
}
