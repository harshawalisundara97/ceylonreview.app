import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../screens/home/home_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/saved/saved_screen.dart';
import '../screens/write_review/write_review_screen.dart';
import '../widgets/ui/floating_nav_bar.dart';

/// Signed-in shell: 5 destinations — Home, Map, Review (raised centre
/// action), Saved, You — in a floating glass nav bar. Category browse is
/// reached from Home; Leaderboard from the You tab.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  /// The tab shown first (0 Home … 4 You).
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialIndex;

  static const _reviewIndex = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      const HomeScreen(),
      const MapScreen(),
      const WriteReviewScreen(inTab: true),
      SavedScreen(onExplore: () => setState(() => _index = 0)),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: FloatingNavBar(
        selectedIndex: _index,
        centerIndex: _reviewIndex,
        onSelected: (i) => setState(() => _index = i),
        items: [
          NavItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            label: l10n.navHome,
          ),
          NavItem(
            icon: Icons.map_outlined,
            selectedIcon: Icons.map_rounded,
            label: l10n.navMap,
          ),
          NavItem(
            icon: Icons.add_rounded,
            selectedIcon: Icons.edit_rounded,
            label: l10n.navPost,
          ),
          NavItem(
            icon: Icons.bookmark_outline_rounded,
            selectedIcon: Icons.bookmark_rounded,
            label: l10n.navSaved,
          ),
          NavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
