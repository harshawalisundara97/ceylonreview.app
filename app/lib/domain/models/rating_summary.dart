import 'review.dart';

/// Star distribution computed from a place's *real* reviews — never
/// estimated. Index 0 holds 1-star counts … index 4 holds 5-star counts.
class RatingSummary {
  const RatingSummary._(this.counts);

  factory RatingSummary.fromReviews(Iterable<Review> reviews) {
    final counts = List<int>.filled(5, 0);
    for (final r in reviews) {
      if (r.rating >= 1 && r.rating <= 5) counts[r.rating - 1]++;
    }
    return RatingSummary._(List.unmodifiable(counts));
  }

  /// Counts per star value, 1★ … 5★.
  final List<int> counts;

  int get total => counts.fold(0, (a, b) => a + b);

  /// Number of reviews with exactly [stars] (1–5).
  int countOf(int stars) => counts[stars - 1];

  /// Share (0–1) of reviews with exactly [stars]; 0 when there are none.
  double shareOf(int stars) => total == 0 ? 0 : countOf(stars) / total;

  /// Mean of the loaded reviews, or null when there are none.
  double? get average {
    if (total == 0) return null;
    var sum = 0;
    for (var s = 1; s <= 5; s++) {
      sum += s * countOf(s);
    }
    return sum / total;
  }
}
