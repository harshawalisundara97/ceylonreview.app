import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n_ext.dart';

import '../../application/category_theme_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models/category.dart';
import '../l10n/category_labels.dart';

/// Horizontal category selector. Tapping a pill re-themes the entire app
/// (the signature 360ms cross-fade); tapping again clears back to brand.
class CategoryPillRow extends ConsumerWidget {
  const CategoryPillRow({super.key, this.onCategorySelected});

  /// Called after a tap with the resulting active category (which is
  /// [PlaceCategory.home] when tapping the already-selected pill clears
  /// it back to brand). Home uses this to also push Category browse;
  /// Map and Category browse leave it null to just filter in place.
  final ValueChanged<PlaceCategory>? onCategorySelected;

  static IconData iconOf(PlaceCategory c) => switch (c) {
        PlaceCategory.home => Icons.explore_rounded,
        PlaceCategory.food => Icons.restaurant_rounded,
        PlaceCategory.nature => Icons.forest_rounded,
        PlaceCategory.beach => Icons.beach_access_rounded,
        PlaceCategory.hotels => Icons.hotel_rounded,
        PlaceCategory.temples => Icons.temple_buddhist_rounded,
        PlaceCategory.shopping => Icons.shopping_bag_rounded,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeCategoryProvider);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final duration = Motion.of(context, AppMotion.micro);

    // All six pills are built (no lazy list), so the active one can always
    // be scrolled into view, e.g. when Category opens on Temples.
    return SizedBox(
      height: 44,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, category) in PlaceCategory.selectable.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            _RevealWhenSelected(
              selected: category == active,
              child:
                  _pill(context, ref, category, active, tokens, l10n, duration),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _pill(
    BuildContext context,
    WidgetRef ref,
    PlaceCategory category,
    PlaceCategory active,
    CeylonTokens tokens,
    AppLocalizations l10n,
    Duration duration,
  ) {
    final selected = category == active;
    final color = AppColors.categoryColor(category);

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.emphasized,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.16)
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? color : tokens.hairline),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.28),
                    blurRadius: 18,
                    spreadRadius: -4,
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: () {
              ref.read(activeCategoryProvider.notifier).toggle(category);
              onCategorySelected
                  ?.call(selected ? PlaceCategory.home : category);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Icon(iconOf(category), size: 18, color: color),
                  const SizedBox(width: 8),
                  Text(
                    category.localizedLabel(l10n),
                    style: AppTypography.overline(
                        selected ? color : tokens.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolls its pill to the middle of the row when it becomes selected (at
/// once on first build, animated after a change).
class _RevealWhenSelected extends StatefulWidget {
  const _RevealWhenSelected({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  State<_RevealWhenSelected> createState() => _RevealWhenSelectedState();
}

class _RevealWhenSelectedState extends State<_RevealWhenSelected> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(_RevealWhenSelected old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) _reveal(animate: true);
  }

  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Only this row's own scroll position: Scrollable.ensureVisible would
      // also scroll any page the row sits in (Category's app bar, the Map).
      final object = context.findRenderObject();
      if (object == null) return;
      Scrollable.of(context, axis: Axis.horizontal).position.ensureVisible(
            object,
            alignment: 0.5,
            duration:
                animate ? Motion.of(context, AppMotion.medium) : Duration.zero,
            curve: AppMotion.emphasized,
          );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
