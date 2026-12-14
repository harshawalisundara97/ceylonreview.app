import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/models/place_image.dart';
import '../../domain/repositories/place_images_repository.dart';

/// Curated photos from the `place_images` table, served from the public
/// `place-images` Storage bucket.
class SupabasePlaceImagesRepository implements PlaceImagesRepository {
  SupabasePlaceImagesRepository(this._client);

  static const bucket = 'place-images';

  final SupabaseClient _client;

  @override
  Future<Map<String, PlaceImage>> fetchHeroes() async {
    final rows = await _client
        .from('place_images')
        .select('place_id, storage_prefix, width, height, variant_widths, '
            'focal_x, focal_y, alt_text, author, licence, licence_url, '
            'source_url, attribution_text')
        .eq('role', 'hero');
    final storage = _client.storage.from(bucket);
    return {
      for (final row in rows)
        row['place_id'] as String: placeImageFromRow(
          row,
          (path) => storage.getPublicUrl(path),
        ),
    };
  }
}

/// Builds a [PlaceImage] from a `place_images` row; [publicUrl] turns an
/// object path into its public URL.
PlaceImage placeImageFromRow(
  Map<String, dynamic> row,
  String Function(String path) publicUrl,
) {
  final prefix = row['storage_prefix'] as String;
  final widths = (row['variant_widths'] as List).cast<int>();
  return PlaceImage(
    placeId: row['place_id'] as String,
    variantUrls: {for (final w in widths) w: publicUrl('$prefix/w$w.webp')},
    width: row['width'] as int,
    height: row['height'] as int,
    focalX: (row['focal_x'] as num).toDouble(),
    focalY: (row['focal_y'] as num).toDouble(),
    altText: row['alt_text'] as String,
    author: row['author'] as String,
    licence: row['licence'] as String,
    licenceUrl: row['licence_url'] as String?,
    sourceUrl: row['source_url'] as String,
    attributionText: row['attribution_text'] as String,
  );
}
