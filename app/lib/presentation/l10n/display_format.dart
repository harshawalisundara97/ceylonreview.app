import '../../core/l10n_ext.dart';
import '../../domain/models/place_filters.dart';

/// `2.3 km` under 10 km, `128 km` beyond: a decimal only where it helps.
/// Rounds before choosing, so 9.97 km reads `10 km`, not `10.0 km`.
String formatDistanceKm(double km) {
  final tenths = (km * 10).round();
  return tenths < 100
      ? '${(tenths / 10).toStringAsFixed(1)} km'
      : '${km.round()} km';
}

/// `1.2k` instead of `1,200` (same rule as `Place.reviewCountLabel`):
/// 9,960 reads `10k`, not `10.0k`.
String compactCount(int n) {
  if (n < 1000) return '$n';
  final hundreds = (n / 100).round();
  return hundreds < 100
      ? '${(hundreds / 10).toStringAsFixed(1)}k'
      : '${(n / 1000).round()}k';
}

/// "1 review" / "1.2k reviews": the review count with the right noun.
String reviewsLabel(AppLocalizations l10n, int count) =>
    count == 1 ? l10n.oneReview : l10n.nReviews(compactCount(count));

/// Localized labels for [PlaceSort] (the enum's own `label` is English-only).
extension PlaceSortLabels on PlaceSort {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        PlaceSort.rating => l10n.sortRating,
        PlaceSort.distance => l10n.sortNearest,
        PlaceSort.price => l10n.price,
      };
}
