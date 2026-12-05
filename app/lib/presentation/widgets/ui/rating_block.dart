import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/models/rating_summary.dart';
import '../rating_stars.dart';

/// Editorial rating summary: a big serif numeral (`4.7`), stars and the
/// review count — optionally beside 5→1 distribution bars computed from
/// real reviews ([summary]). Bars grow in once; static under reduced motion.
class RatingBlock extends StatelessWidget {
  const RatingBlock({
    super.key,
    required this.ratingLabel,
    required this.rating,
    required this.reviewCountLabel,
    this.summary,
  });

  /// Pre-formatted (`Place.ratingLabel`) so formatting rules live in one place.
  final String ratingLabel;
  final double rating;
  final String reviewCountLabel;
  final RatingSummary? summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final headline = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(ratingLabel,
            style: AppTypography.numeral(52, theme.colorScheme.onSurface)),
        const SizedBox(height: AppSpacing.sm),
        RatingStars(rating: rating, size: 16),
        const SizedBox(height: AppSpacing.xs),
        Text(context.l10n.nReviews(reviewCountLabel),
            style: theme.textTheme.bodySmall
                ?.copyWith(color: tokens.textSecondary)),
      ],
    );

    final s = summary;
    if (s == null || s.total == 0) return headline;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        headline,
        const SizedBox(width: AppSpacing.xl),
        Container(width: 1, height: 96, color: tokens.hairline),
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: RatingBars(summary: s)),
      ],
    );
  }
}

/// Five horizontal bars, 5★ at the top.
class RatingBars extends StatelessWidget {
  const RatingBars({super.key, required this.summary});

  final RatingSummary summary;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final duration = Motion.of(context, const Duration(milliseconds: 700));

    return Semantics(
      label: [
        for (var star = 5; star >= 1; star--)
          '$star: ${summary.countOf(star)}',
      ].join(', '),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var star = 5; star >= 1; star--)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 12,
                      child: Text('$star',
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: tokens.textMuted)),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: SizedBox(
                          height: 4,
                          child: Stack(children: [
                            Positioned.fill(
                                child: ColoredBox(color: tokens.starEmpty)),
                            TweenAnimationBuilder<double>(
                              tween: Tween(
                                  begin: 0, end: summary.shareOf(star)),
                              duration: duration,
                              curve: AppMotion.decelerate,
                              builder: (context, v, _) =>
                                  FractionallySizedBox(
                                widthFactor: v,
                                heightFactor: 1,
                                child: ColoredBox(color: tokens.star),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 24,
                      child: Text('${summary.countOf(star)}',
                          textAlign: TextAlign.end,
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: tokens.textMuted)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
