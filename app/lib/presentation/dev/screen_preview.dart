import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../screens/category/category_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../widgets/ui/floating_nav_bar.dart';

/// Developer-only: renders a real app screen for visual review, reached
/// from the gallery entry point (`lib/main_gallery.dart?screen=…`). Not
/// reachable from the shipped app.
///
/// The screens read live data through the app's real repositories. Without
/// a demo account the session is signed out, so screens render their guest
/// state (for example Home's guest greeting).
///
/// [screen]: `home`, `category` or `search`.
class ScreenPreview extends StatelessWidget {
  const ScreenPreview({super.key, required this.screen});

  final String screen;

  static const screens = {'home', 'category', 'search'};

  @override
  Widget build(BuildContext context) {
    final body = switch (screen) {
      'category' => const CategoryScreen(),
      'search' => const SearchScreen(),
      _ => const HomeScreen(),
    };
    // Home is a shell tab: mirror AppShell's floating nav. Category and
    // Search are pushed routes in the app, so they render on their own.
    if (screen != 'home') return body;
    final l10n = context.l10n;
    return Scaffold(
      extendBody: true,
      body: body,
      bottomNavigationBar: FloatingNavBar(
        centerIndex: 2,
        selectedIndex: 0,
        onSelected: (_) {},
        items: [
          NavItem(
              icon: Icons.explore_outlined,
              selectedIcon: Icons.explore_rounded,
              label: l10n.navHome),
          NavItem(
              icon: Icons.map_outlined,
              selectedIcon: Icons.map_rounded,
              label: l10n.navMap),
          NavItem(
              icon: Icons.add_rounded,
              selectedIcon: Icons.edit_rounded,
              label: l10n.navPost),
          NavItem(
              icon: Icons.bookmark_outline_rounded,
              selectedIcon: Icons.bookmark_rounded,
              label: l10n.navSaved),
          NavItem(
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
              label: l10n.navProfile),
        ],
      ),
    );
  }
}
