import 'package:flutter/material.dart';

import '../../core/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';

/// Tappable 1–5 star rating input for Write Review. The chosen stars pop
/// in turn (instant under reduced motion).
class StarPicker extends StatelessWidget {
  const StarPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 40,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final duration = Motion.of(context, AppMotion.medium);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = i + 1;
        final filled = star <= value;
        return Semantics(
          selected: star == value,
          child: IconButton(
            onPressed: () => onChanged(star),
            iconSize: size,
            tooltip: l10n.nStars(star),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
                minWidth: AppSpacing.minTap.clamp(size, 64),
                minHeight: AppSpacing.minTap.clamp(size, 64)),
            icon: AnimatedScale(
              scale: filled ? 1.0 : 0.86,
              duration: duration + AppMotion.stagger * i,
              curve: Curves.easeOutBack,
              child: Icon(
                filled ? Icons.star_rounded : Icons.star_outline_rounded,
                color: filled ? tokens.star : tokens.starEmpty,
                shadows: filled
                    ? [Shadow(color: tokens.star.withValues(alpha: 0.45), blurRadius: 16)]
                    : null,
              ),
            ),
          ),
        );
      }),
    );
  }
}
