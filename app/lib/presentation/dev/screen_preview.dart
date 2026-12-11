import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/places_provider.dart';
import '../../domain/models/category.dart';
import '../screens/add_place/add_place_screen.dart';
import '../screens/category/category_screen.dart';
import '../screens/leaderboard/leaderboard_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/login/reset_password_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/moderation/moderation_screen.dart';
import '../screens/place_detail/place_detail_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/write_review/write_review_screen.dart';
import '../shell/app_shell.dart';

/// Developer-only: renders a real app screen for visual review, reached
/// from the gallery entry point (`lib/main_gallery.dart?screen=…`). Not
/// reachable from the shipped app.
///
/// Screens read live data through the app's real repositories. Signed out
/// by default; `&user=1` signs in a preview user whose own actions stay in
/// memory (see `preview_session.dart`).
///
/// Shell tabs: `home`, `map`, `write`, `saved`, `profile`.
/// Pushed routes: `category`, `search`, `place` (`&place=<id>`), `streets`
/// (map in street mode), `leaderboard`, `addplace`, `moderation`, `review`
/// (Write Review pushed from a place, `&place=<id>`).
/// Auth: `login`, `reset`, `splash`.
class ScreenPreview extends ConsumerWidget {
  const ScreenPreview({super.key, required this.screen, this.placeId});

  final String screen;
  final String? placeId;

  static const _tabs = ['home', 'map', 'write', 'saved', 'profile'];

  static const screens = {
    ..._tabs,
    'category', 'search', 'place', 'streets', 'leaderboard', 'addplace',
    'moderation', 'review', 'login', 'reset', 'splash',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = _tabs.indexOf(screen);
    if (tab >= 0) return AppShell(initialIndex: tab);
    return switch (screen) {
      'category' => const CategoryScreen(),
      'search' => const SearchScreen(),
      'streets' => const MapScreen(initialMode: MapMode.streets),
      'leaderboard' => const LeaderboardScreen(),
      'addplace' => const AddPlaceScreen(),
      'moderation' => const ModerationScreen(),
      'login' => const LoginScreen(),
      'reset' => ResetPasswordScreen(onDone: () {}),
      'splash' => SplashScreen(onFinished: () {}),
      'place' || 'review' => _WithPlace(
          placeId: placeId,
          builder: (id) => screen == 'place'
              ? PlaceDetailScreen(placeId: id)
              : WriteReviewScreen(initialPlaceId: id),
        ),
      _ => const AppShell(),
    };
  }
}

/// Resolves [placeId], or defaults to the best-rated reviewed place outside
/// Food (whose photos include an identifiable person; see the README).
class _WithPlace extends ConsumerWidget {
  const _WithPlace({required this.placeId, required this.builder});

  final String? placeId;
  final Widget Function(String id) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (placeId != null) return builder(placeId!);
    final places = ref.watch(allPlacesProvider).value;
    if (places == null) return const Scaffold();
    final candidates = places
        .where((p) => p.category != PlaceCategory.food && p.reviewCount > 0)
        .toList()
      ..sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    if (candidates.isEmpty) return const Scaffold();
    return builder(candidates.first.id);
  }
}
