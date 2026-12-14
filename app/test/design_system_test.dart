// Design system v2 ("Nocturne Cinema") — tokens, components, motion,
// reduced-motion behaviour and layout overflow across en/si/ta.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:ceylon_review/application/auth_provider.dart';
import 'package:ceylon_review/application/category_theme_provider.dart';
import 'package:ceylon_review/application/repository_providers.dart';
import 'package:ceylon_review/application/reviews_provider.dart';
import 'package:ceylon_review/core/font_licenses.dart';
import 'package:ceylon_review/core/l10n_ext.dart';
import 'package:ceylon_review/core/theme/app_colors.dart';
import 'package:ceylon_review/core/theme/app_spacing.dart';
import 'package:ceylon_review/core/theme/app_theme.dart';
import 'package:ceylon_review/core/theme/app_typography.dart';
import 'package:ceylon_review/core/theme/depth_page_transition.dart';
import 'package:ceylon_review/data/sample/sample_favorites_repository.dart';
import 'package:ceylon_review/domain/models/category.dart';
import 'package:ceylon_review/domain/models/place.dart';
import 'package:ceylon_review/domain/models/rating_summary.dart';
import 'package:ceylon_review/domain/models/review.dart';
import 'package:ceylon_review/domain/models/user.dart';
import 'package:ceylon_review/presentation/widgets/category_pill_row.dart';
import 'package:ceylon_review/presentation/widgets/place_card.dart';
import 'package:ceylon_review/presentation/widgets/section_header.dart';
import 'package:ceylon_review/presentation/widgets/user_avatar.dart';
import 'package:ceylon_review/presentation/widgets/ui/category_glow.dart';
import 'package:ceylon_review/presentation/widgets/ui/cinematic_image.dart';
import 'package:ceylon_review/presentation/widgets/ui/cinematic_place_card.dart';
import 'package:ceylon_review/presentation/widgets/ui/depth_card.dart';
import 'package:ceylon_review/presentation/widgets/ui/floating_nav_bar.dart';
import 'package:ceylon_review/presentation/widgets/ui/perspective_carousel.dart';
import 'package:ceylon_review/presentation/widgets/ui/rating_block.dart';
import 'package:ceylon_review/presentation/widgets/ui/reveal.dart';

class _FakeAuth extends AuthNotifier {
  _FakeAuth(this._user);
  final AppUser? _user;
  @override
  AppUser? build() => _user;
}

Review _review(int rating, [String id = 'r']) => Review(
      id: '$id$rating',
      placeId: 'p',
      authorId: 'a',
      authorName: 'A',
      rating: rating,
      text: 'Lovely place to visit.',
      createdAt: DateTime(2026, 1, 1),
    );

const _place = Place(
  id: 'p1',
  name: 'Heritance Kandalama',
  category: PlaceCategory.hotels,
  district: 'Matale',
  latitude: 7.87,
  longitude: 80.70,
  rating: 4.8,
  reviewCount: 1200,
  description: 'Test',
  imageUrl: '',
  opensAt: '00:00',
  closesAt: '23:59',
);

/// Wraps [child] in the real app theme, l10n and providers.
Widget _app(
  Widget child, {
  Locale locale = const Locale('en'),
  bool reducedMotion = false,
  double textScale = 1,
  Size? size,
  List<Override> overrides = const [],
  PlaceCategory category = PlaceCategory.home,
}) {
  return ProviderScope(
    overrides: [
      favoritesRepositoryProvider
          .overrideWithValue(SampleFavoritesRepository()),
      authProvider.overrideWith(() => _FakeAuth(null)),
      myReviewRatingsProvider.overrideWithValue(const {}),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.of(category),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reducedMotion,
            textScaler: TextScaler.linear(textScale),
            size: size,
          ),
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() => CinematicImage.providerFor = (url) => NetworkImage(url));

  group('AppTheme (dark-only)', () {
    test('every category yields a dark theme on the Nocturne ground', () {
      for (final c in PlaceCategory.values) {
        final t = AppTheme.of(c);
        expect(t.brightness, Brightness.dark);
        expect(t.scaffoldBackgroundColor, AppColors.bg);
        expect(t.colorScheme.surface, AppColors.bg);
        expect(t.colorScheme.onSurface, AppColors.textPrimary);
        final tokens = t.extension<CeylonTokens>()!;
        expect(tokens.categoryColor, AppColors.categoryColor(c));
        expect(tokens.accent, AppColors.accent);
        expect(tokens.star, AppColors.star);
      }
    });

    test('category colours match the dark design-token primaries', () {
      expect(AppColors.categoryColor(PlaceCategory.food),
          const Color(0xFFFFB59C));
      expect(AppColors.categoryColor(PlaceCategory.beach),
          const Color(0xFF5BD6F0));
      expect(AppColors.categoryColor(PlaceCategory.nature),
          const Color(0xFFA7DC7F));
      expect(AppColors.categoryColor(PlaceCategory.temples),
          const Color(0xFFFFB95E));
      expect(AppColors.categoryColor(PlaceCategory.hotels),
          const Color(0xFFD5BBFF));
      expect(AppColors.categoryColor(PlaceCategory.shopping),
          const Color(0xFFFFB0CD));
    });

    test('tokens lerp so the category cross-fade animates them', () {
      final a = AppTheme.of(PlaceCategory.food).extension<CeylonTokens>()!;
      final b = AppTheme.of(PlaceCategory.beach).extension<CeylonTokens>()!;
      final mid = a.lerp(b, 0.5);
      expect(mid.categoryColor,
          Color.lerp(a.categoryColor, b.categoryColor, 0.5));
      expect(mid.glow, Color.lerp(a.glow, b.glow, 0.5));
    });

    test('typography: Fraunces display, Inter text, Sinhala/Tamil fallbacks',
        () {
      final t = AppTheme.of(PlaceCategory.home).textTheme;
      expect(t.displayLarge!.fontFamily, 'Fraunces');
      expect(t.headlineSmall!.fontFamily, 'Fraunces');
      expect(t.bodyMedium!.fontFamily, 'Inter');
      expect(t.labelLarge!.fontFamily, 'Inter');
      expect(t.bodyMedium!.fontFamilyFallback,
          containsAll(['NotoSansSinhala', 'NotoSansTamil']));
      expect(t.displayLarge!.fontFamilyFallback,
          containsAll(['NotoSerifSinhala', 'NotoSerifTamil']));
      // Accessibility floor.
      expect(t.bodySmall!.fontSize, greaterThanOrEqualTo(14));
    });

    test('body text contrast on the ground is at least 4.5:1', () {
      double lum(Color c) => c.computeLuminance();
      double ratio(Color fg, Color bg) {
        final blended = Color.alphaBlend(fg, bg);
        final l1 = lum(blended), l2 = lum(bg);
        return (l1 > l2 ? l1 + 0.05 : l2 + 0.05) /
            (l1 > l2 ? l2 + 0.05 : l1 + 0.05);
      }

      expect(ratio(AppColors.textPrimary, AppColors.bg), greaterThan(12));
      expect(ratio(AppColors.textSecondary, AppColors.bg), greaterThan(7));
      expect(ratio(AppColors.textMuted, AppColors.bg), greaterThan(4.5));
      expect(ratio(AppColors.textMuted, AppColors.surface), greaterThan(4.5));
    });

    test('pages use the depth transition (iOS keeps the native one)', () {
      final builders =
          AppTheme.of(PlaceCategory.home).pageTransitionsTheme.builders;
      expect(builders[TargetPlatform.android],
          isA<DepthPageTransitionsBuilder>());
      expect(builders[TargetPlatform.iOS],
          isNot(isA<DepthPageTransitionsBuilder>()));
    });
  });

  group('Font licences', () {
    testWidgets('every bundled font licence is registered', (tester) async {
      registerFontLicenses();
      final packages = <String>{};
      await tester.runAsync(() async {
        await for (final entry in LicenseRegistry.licenses) {
          packages.addAll(entry.packages);
        }
      });
      expect(packages, containsAll(bundledFontLicenses.keys));
    });
  });

  group('RatingSummary', () {
    test('counts real reviews per star value', () {
      final s = RatingSummary.fromReviews([
        _review(5, 'a'),
        _review(5, 'b'),
        _review(4),
        _review(1),
      ]);
      expect(s.total, 4);
      expect(s.countOf(5), 2);
      expect(s.countOf(3), 0);
      expect(s.shareOf(5), 0.5);
      expect(s.average, closeTo(3.75, 1e-9));
    });

    test('is empty, not invented, when there are no reviews', () {
      final s = RatingSummary.fromReviews(const []);
      expect(s.total, 0);
      expect(s.shareOf(5), 0);
      expect(s.average, isNull);
    });

    test('ignores out-of-range ratings', () {
      final s = RatingSummary.fromReviews([_review(0), _review(6), _review(3)]);
      expect(s.total, 1);
    });
  });

  group('Components', () {
    testWidgets('RatingBlock shows distribution bars only with reviews',
        (tester) async {
      await tester.pumpWidget(_app(const RatingBlock(
          ratingLabel: '4.7', rating: 4.7, reviewCountLabel: '12')));
      expect(find.text('4.7'), findsOneWidget);
      expect(find.byType(RatingBars), findsNothing);

      await tester.pumpWidget(_app(RatingBlock(
        ratingLabel: '4.7',
        rating: 4.7,
        reviewCountLabel: '3',
        summary: RatingSummary.fromReviews(
            [_review(5, 'a'), _review(5, 'b'), _review(4)]),
      )));
      await tester.pumpAndSettle();
      expect(find.byType(RatingBars), findsOneWidget);
    });

    testWidgets('DepthCard fires onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(Center(
        child: SizedBox(
          width: 200,
          height: 120,
          child: DepthCard(
            tilt: true,
            onTap: () => taps++,
            child: const SizedBox.expand(),
          ),
        ),
      )));
      await tester.tap(find.byType(DepthCard));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('DepthCard stays flat under reduced motion', (tester) async {
      await tester.pumpWidget(_app(
        Center(
          child: SizedBox(
            width: 200,
            height: 120,
            child: DepthCard(
                tilt: true, onTap: () {}, child: const SizedBox.expand()),
          ),
        ),
        reducedMotion: true,
      ));
      final gesture = await tester
          .startGesture(tester.getTopLeft(find.byType(DepthCard)) + const Offset(10, 10));
      await tester.pump();
      final transform = tester
          .widget<Transform>(find.descendant(
              of: find.byType(DepthCard), matching: find.byType(Transform)))
          .transform;
      expect(transform.isIdentity(), isTrue);
      await gesture.up();
    });

    testWidgets('Reveal ends fully visible, and instantly under reduced motion',
        (tester) async {
      await tester.pumpWidget(_app(const Reveal(index: 3, child: Text('hi'))));
      var fade = tester.widget<FadeTransition>(find.ancestor(
          of: find.text('hi'), matching: find.byType(FadeTransition)).first);
      expect(fade.opacity.value, lessThan(1));
      await tester.pumpAndSettle();
      fade = tester.widget<FadeTransition>(find.ancestor(
          of: find.text('hi'), matching: find.byType(FadeTransition)).first);
      expect(fade.opacity.value, 1);

      await tester.pumpWidget(_app(
          const Reveal(key: ValueKey('r2'), index: 3, child: Text('now')),
          reducedMotion: true));
      fade = tester.widget<FadeTransition>(find.ancestor(
          of: find.text('now'), matching: find.byType(FadeTransition)).first);
      expect(fade.opacity.value, 1);
    });

    testWidgets('PerspectiveCarousel pages and reports the page',
        (tester) async {
      final pages = <int>[];
      await tester.pumpWidget(_app(PerspectiveCarousel(
        height: 300,
        itemCount: 4,
        onPageChanged: pages.add,
        itemBuilder: (_, i) => Container(key: ValueKey('card$i')),
      )));
      expect(find.byKey(const ValueKey('card0')), findsOneWidget);
      await tester.fling(
          find.byType(PageView), const Offset(-400, 0), 1500);
      await tester.pumpAndSettle();
      expect(pages, isNotEmpty);
      expect(pages.last, 1);
    });

    testWidgets('PerspectiveCarousel renders flat under reduced motion',
        (tester) async {
      await tester.pumpWidget(_app(
        PerspectiveCarousel(
          height: 300,
          itemCount: 3,
          itemBuilder: (_, i) => Container(key: ValueKey('card$i')),
        ),
        reducedMotion: true,
      ));
      // No 3D page transform (perspective entry) — Flutter's own overscroll
      // stretch Transform is allowed.
      final perspective = tester
          .widgetList<Transform>(find.descendant(
              of: find.byType(PageView), matching: find.byType(Transform)))
          .where((t) => t.transform.entry(3, 2) != 0);
      expect(perspective, isEmpty);
    });

    testWidgets('CinematicImage falls back to a lit placeholder',
        (tester) async {
      await tester.pumpWidget(_app(const SizedBox(
          width: 200,
          height: 120,
          child: CinematicImage(url: '', scrim: Scrim.card))));
      expect(find.byIcon(Icons.landscape_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CategoryGlow follows the active category', (tester) async {
      await tester.pumpWidget(_app(
        const CategoryGlow(child: SizedBox(width: 100, height: 100)),
        category: PlaceCategory.beach,
      ));
      await tester.pumpAndSettle();
      final box = tester.widget<DecoratedBox>(find
          .descendant(
              of: find.byType(CategoryGlow),
              matching: find.byType(DecoratedBox))
          .first);
      final g = (box.decoration as BoxDecoration).gradient as RadialGradient;
      expect(g.colors.first.toARGB32() & 0x00FFFFFF,
          AppColors.categoryColor(PlaceCategory.beach).toARGB32() & 0x00FFFFFF);
    });

    testWidgets('FloatingNavBar selects items and marks the selection',
        (tester) async {
      final selected = <int>[];
      await tester.pumpWidget(_app(
        Align(
          alignment: Alignment.bottomCenter,
          child: FloatingNavBar(
            centerIndex: 2,
            selectedIndex: 0,
            onSelected: selected.add,
            items: const [
              NavItem(icon: Icons.explore_outlined, selectedIcon: Icons.explore, label: 'Home'),
              NavItem(icon: Icons.map_outlined, selectedIcon: Icons.map, label: 'Map'),
              NavItem(icon: Icons.add, selectedIcon: Icons.edit, label: 'Review'),
              NavItem(icon: Icons.bookmark_outline, selectedIcon: Icons.bookmark, label: 'Saved'),
              NavItem(icon: Icons.person_outline, selectedIcon: Icons.person, label: 'You'),
            ],
          ),
        ),
      ));
      await tester.tap(find.text('Map'));
      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.text('You'));
      expect(selected, [1, 2, 4]);
      expect(find.byIcon(Icons.explore), findsOneWidget); // selected icon
      expect(
        tester.getSemantics(find.bySemanticsLabel('Home')),
        matchesSemantics(
            label: 'Home',
            isButton: true,
            isSelected: true,
            hasSelectedState: true),
      );
    });

    testWidgets('UserAvatar shows initials', (tester) async {
      await tester.pumpWidget(_app(const UserAvatar(name: 'Nadeesha Perera')));
      expect(find.text('NP'), findsOneWidget);
      expect(UserAvatar.initialsOf(''), '?');
    });

    testWidgets('DepthTransition keeps the receding page mounted',
        (tester) async {
      final navKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          navigatorKey: navKey,
          theme: AppTheme.of(PlaceCategory.home)
              .copyWith(platform: TargetPlatform.android),
          home: const _Counter(),
        ),
      ));
      await tester.tap(find.text('0'));
      await tester.pump();
      navKey.currentState!.push(MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('next'))));
      await tester.pumpAndSettle();
      expect(find.text('next'), findsOneWidget);
      navKey.currentState!.pop();
      await tester.pumpAndSettle();
      // State survived the recede/return.
      expect(find.text('1'), findsOneWidget);
    });
  });

  group('Overflow matrix (en/si/ta × widths × text scale)', () {
    const locales = [Locale('en'), Locale('si'), Locale('ta')];
    const widths = [320.0, 390.0, 430.0];
    const scales = [1.0, 1.3];

    Future<void> check(
      WidgetTester tester,
      String name,
      Widget Function() build,
    ) async {
      for (final locale in locales) {
        for (final w in widths) {
          for (final s in scales) {
            await tester.binding.setSurfaceSize(Size(w, 900));
            await tester.pumpWidget(_app(build(),
                locale: locale, textScale: s, size: Size(w, 900)));
            await tester.pumpAndSettle();
            final e = tester.takeException();
            expect(e, isNull,
                reason: '$name overflowed at ${locale.languageCode} '
                    'w=$w scale=$s: $e');
          }
        }
      }
      await tester.binding.setSurfaceSize(null);
    }

    testWidgets('PlaceCard (list and compact carousel)', (tester) async {
      await check(tester, 'PlaceCard list', () => ListView(children: [
            PlaceCard(place: _place, onTap: () {}, distanceKm: 12.4),
          ]));
      await check(
          tester,
          'PlaceCard compact',
          () => SizedBox(
                height: 254,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    PlaceCard(place: _place, width: 220, onTap: () {}),
                  ],
                ),
              ));
    });

    testWidgets('CinematicPlaceCard inside PerspectiveCarousel',
        (tester) async {
      await check(
          tester,
          'CinematicPlaceCard',
          () => PerspectiveCarousel(
                height: 440,
                itemCount: 2,
                itemBuilder: (_, i) => CinematicPlaceCard(
                    place: _place, distanceKm: 12.4, onTap: () {}),
              ));
    });

    testWidgets('CategoryPillRow', (tester) async {
      await check(tester, 'CategoryPillRow', () => const CategoryPillRow());
    });

    testWidgets('FloatingNavBar with localized labels', (tester) async {
      await check(
        tester,
        'FloatingNavBar',
        () => Builder(builder: (context) {
          final l10n = context.l10n;
          return Align(
            alignment: Alignment.bottomCenter,
            child: FloatingNavBar(
              centerIndex: 2,
              selectedIndex: 3,
              onSelected: (_) {},
              items: [
                NavItem(icon: Icons.explore_outlined, selectedIcon: Icons.explore, label: l10n.navHome),
                NavItem(icon: Icons.map_outlined, selectedIcon: Icons.map, label: l10n.navMap),
                NavItem(icon: Icons.add, selectedIcon: Icons.edit, label: l10n.navPost),
                NavItem(icon: Icons.bookmark_outline, selectedIcon: Icons.bookmark, label: l10n.navSaved),
                NavItem(icon: Icons.person_outline, selectedIcon: Icons.person, label: l10n.navProfile),
              ],
            ),
          );
        }),
      );
    });

    testWidgets('SectionHeader + RatingBlock', (tester) async {
      await check(
        tester,
        'SectionHeader/RatingBlock',
        () => Builder(builder: (context) {
          return ListView(children: [
            SectionHeader(
              kicker: context.l10n.trendingThisWeek,
              title: context.l10n.placesYoullLove,
              action: TextButton(onPressed: () {}, child: const Text('See all')),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              child: RatingBlock(
                ratingLabel: '4.7',
                rating: 4.7,
                reviewCountLabel: '1.2k',
                summary: RatingSummary.fromReviews(
                    [_review(5, 'a'), _review(4), _review(2)]),
              ),
            ),
          ]);
        }),
      );
    });

    testWidgets('category theme switch re-skins without overflow',
        (tester) async {
      await tester.pumpWidget(_app(const CategoryPillRow()));
      final container = ProviderScope.containerOf(
          tester.element(find.byType(CategoryPillRow)));
      for (final c in PlaceCategory.selectable) {
        container.read(activeCategoryProvider.notifier).select(c);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(AppTypography.text, 'Inter');
    });
  });
}

class _Counter extends StatefulWidget {
  const _Counter();
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int n = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: GestureDetector(
            onTap: () => setState(() => n++),
            child: Text('$n'),
          ),
        ),
      );
}
