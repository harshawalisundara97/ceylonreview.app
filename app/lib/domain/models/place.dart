import 'category.dart';

/// An immutable place that can be reviewed.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.imageUrl,
    this.trending = false,
    this.priceLevel,
    this.opensAt,
    this.closesAt,
    this.addedBy,
  });

  final String id;
  final String name;
  final PlaceCategory category;
  final String district;
  final double latitude;
  final double longitude;

  /// Average rating, displayed with one decimal (e.g. 4.7).
  final double rating;
  final int reviewCount;
  final String description;
  final String imageUrl;
  final bool trending;

  /// 1–3 (₨/₨₨/₨₨₨). Null where price doesn't apply (temples, nature, beach).
  final int? priceLevel;

  /// Daily opening/closing time as `"HH:mm"`. Null where hours don't apply.
  final String? opensAt;
  final String? closesAt;

  /// Id of the user who added this place; null for seeded places.
  final String? addedBy;

  /// Sri Lanka is UTC+05:30 all year (no daylight saving).
  static const _sriLankaOffset = Duration(hours: 5, minutes: 30);

  /// Whether the place is open right now, given [opensAt]/[closesAt].
  /// Returns null if hours aren't set for this place.
  bool? get isOpenNow => isOpenAt(DateTime.now());

  /// Whether the place is open at [instant]. Hours are Sri Lanka local time,
  /// so the answer doesn't depend on the device's time zone.
  bool? isOpenAt(DateTime instant) {
    if (opensAt == null || closesAt == null) return null;
    final local = instant.toUtc().add(_sriLankaOffset);
    final nowMinutes = local.hour * 60 + local.minute;
    final openMinutes = _minutesSinceMidnight(opensAt!);
    final closeMinutes = _minutesSinceMidnight(closesAt!);
    if (closeMinutes <= openMinutes) {
      // Overnight hours (e.g. 18:00–02:00).
      return nowMinutes >= openMinutes || nowMinutes < closeMinutes;
    }
    return nowMinutes >= openMinutes && nowMinutes < closeMinutes;
  }

  static int _minutesSinceMidnight(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// Whether anyone has reviewed the place. An unrated place has no
  /// rating to show (its `rating` is 0), only a "not yet rated" state.
  bool get isRated => reviewCount > 0;

  /// `4.7` — one decimal, never `4.70`.
  String get ratingLabel => rating.toStringAsFixed(1);

  /// `1.2k` instead of `1,200`, per the design system.
  String get reviewCountLabel {
    if (reviewCount < 1000) return '$reviewCount';
    // Round first, so 9,960 reads `10k`, not `10.0k`.
    final hundreds = (reviewCount / 100).round();
    return hundreds < 100
        ? '${(hundreds / 10).toStringAsFixed(1)}k'
        : '${(reviewCount / 1000).round()}k';
  }
}
