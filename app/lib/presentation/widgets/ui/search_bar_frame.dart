import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// Hero tag shared by Home's search bar and the Search screen's field, so
/// the bar flies into place when Search opens.
const searchBarHeroTag = 'search-bar';

/// The search bar's frame: a solid glass pill (no blur, so it is safe
/// inside scrolling content) with a leading search glyph, a [child]
/// (hint text on Home, the text field on Search) and an optional [trailing]
/// slot. [focused] lights the edge in the accent colour.
///
/// Wrapped in a transparent [Material] so it can be the child of a [Hero]
/// (a text field in flight needs a Material ancestor).
class SearchBarFrame extends StatelessWidget {
  const SearchBarFrame({
    super.key,
    required this.child,
    this.trailing,
    this.focused = false,
  });

  final Widget child;
  final Widget? trailing;
  final bool focused;

  static const height = 52.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      type: MaterialType.transparency,
      child: AnimatedContainer(
        duration: Motion.of(context, AppMotion.micro),
        height: height,
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: focused ? tokens.accent : tokens.hairline,
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: AppSpacing.md),
            Icon(Icons.search_rounded, size: 22, color: tokens.textSecondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: child),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
