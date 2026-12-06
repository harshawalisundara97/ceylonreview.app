import 'package:flutter/painting.dart' show Alignment;

/// A curated, licensed photo of a place (the `place_images` table), with the
/// credit its licence requires and the WebP display sizes stored for it.
class PlaceImage {
  const PlaceImage({
    required this.placeId,
    required this.variantUrls,
    required this.width,
    required this.height,
    required this.focalX,
    required this.focalY,
    required this.altText,
    required this.author,
    required this.licence,
    required this.sourceUrl,
    required this.attributionText,
    this.licenceUrl,
  }) : assert(variantUrls.length > 0);

  final String placeId;

  /// Display variant URL by pixel width, e.g. `{720: …, 1280: …}`.
  final Map<int, String> variantUrls;

  /// Size of the original, in pixels.
  final int width;
  final int height;

  /// Point of interest, 0–1 from the left/top; crops keep it in view.
  final double focalX;
  final double focalY;

  final String altText;
  final String author;
  final String licence;
  final String? licenceUrl;
  final String sourceUrl;

  /// Full credit line, e.g. `“Title” by Author, CC BY-SA 4.0, via Wikimedia Commons`.
  final String attributionText;

  /// Alignment that keeps the focal point in view under `BoxFit.cover`.
  Alignment get alignment => Alignment(focalX * 2 - 1, focalY * 2 - 1);

  /// The smallest variant at least [pixelWidth] wide, else the largest.
  String urlForWidth(double pixelWidth) {
    final widths = variantUrls.keys.toList()..sort();
    for (final w in widths) {
      if (w >= pixelWidth) return variantUrls[w]!;
    }
    return variantUrls[widths.last]!;
  }

  /// The largest variant, for full-screen viewing.
  String get largestUrl {
    final widths = variantUrls.keys.toList()..sort();
    return variantUrls[widths.last]!;
  }
}
