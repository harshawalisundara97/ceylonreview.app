import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/place.dart';

/// `★ 4.7` for a rated place; a quiet "New" for a place nobody has
/// reviewed yet, so an unrated place never reads as `★ 0.0`.
class RatingInline extends StatelessWidget {
  const RatingInline({
    super.key,
    required this.place,
    this.style,
    this.starSize = 15,
  });

  final Place place;
  final TextStyle? style;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (!place.isRated) {
      return Text(context.l10n.newPlace,
          style: (style ?? Theme.of(context).textTheme.labelMedium)
              ?.copyWith(color: tokens.accentBright));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.star_rounded, size: starSize, color: tokens.star),
      const SizedBox(width: 3),
      Text(place.ratingLabel, style: style),
    ]);
  }
}
