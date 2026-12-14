import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import 'glass.dart';

/// One destination in [FloatingNavBar].
class NavItem {
  const NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Floating glass pill navigation with a raised centre action.
///
/// Items are laid out as `[...left, centre, ...right]`; the centre is the
/// primary create action (Review), drawn as an accent-ringed disc that sits
/// slightly above the bar. The bar floats over content (use
/// `Scaffold.extendBody`) — screens add [AppSpacing.navClearance] padding.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.centerIndex,
    required this.selectedIndex,
    required this.onSelected,
  }) : assert(centerIndex >= 0 && centerIndex < items.length);

  final List<NavItem> items;
  final int centerIndex;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const barHeight = 66.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          bottomInset > 0 ? bottomInset : AppSpacing.md),
      child: SizedBox(
        height: barHeight + 14,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // The glass pill.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: barHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 30,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: GlassPanel(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  tint: AppColors.surfaceRaised.withValues(alpha: 0.72),
                  blur: 24,
                  child: Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: i == centerIndex
                              ? const SizedBox.shrink()
                              : _NavButton(
                                  item: items[i],
                                  selected: i == selectedIndex,
                                  onTap: () => onSelected(i),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // The raised centre action.
            Positioned(
              bottom: 12,
              child: _CenterAction(
                item: items[centerIndex],
                selected: centerIndex == selectedIndex,
                onTap: () => onSelected(centerIndex),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = selected ? tokens.accentBright : tokens.textMuted;
    final duration = Motion.of(context, AppMotion.micro);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: ExcludeSemantics(
        child: InkResponse(
          onTap: onTap,
          radius: 32,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: AppMotion.emphasized,
                width: selected ? 48 : 36,
                height: 30,
                decoration: BoxDecoration(
                  color: selected
                      ? tokens.accentBright.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Icon(selected ? item.selectedIcon : item.icon,
                    size: 22, color: color),
              ),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                          fontSize: 11,
                          color: color,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                    child: Text(item.label, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterAction extends StatelessWidget {
  const _CenterAction({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tokens.accentBright,
                  Color.lerp(tokens.accent, tokens.categoryColor, 0.35)!,
                ],
              ),
              border: Border.all(color: AppColors.bg, width: 4),
              boxShadow: [
                BoxShadow(
                  color: tokens.accent.withValues(alpha: 0.45),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              selected ? item.selectedIcon : item.icon,
              color: tokens.onAccent,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}
