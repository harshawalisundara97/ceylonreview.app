import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Editorial section head: optional uppercase [kicker] over a serif
/// [title], with an optional trailing [action] (e.g. "See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.kicker,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(AppSpacing.gutter,
        AppSpacing.section, AppSpacing.gutter, AppSpacing.lg),
  });

  final String title;
  final String? kicker;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kicker != null) ...[
                    Kicker(kicker!),
                    const SizedBox(height: AppSpacing.xs + 2),
                  ],
                  Text(title, style: theme.textTheme.headlineSmall),
                ],
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Uppercase, widely tracked label — category names, eyebrows, meta.
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color, this.dot = false});

  final String text;

  /// Defaults to the active category colour.
  final Color? color;

  /// Leading 6px dot in [color] — used for category kickers on photos.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.tokens.categoryColor;
    final label = Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.overline(c),
    );
    if (!dot) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(child: label),
      ],
    );
  }
}
