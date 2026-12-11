import '../models/place_image.dart';

/// Curated, licensed place photos.
abstract interface class PlaceImagesRepository {
  /// Hero photo per place id. Places without a curated photo are absent.
  Future<Map<String, PlaceImage>> fetchHeroes();
}
