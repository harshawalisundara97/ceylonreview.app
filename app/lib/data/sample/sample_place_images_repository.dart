import '../../domain/models/place_image.dart';
import '../../domain/repositories/place_images_repository.dart';

/// Offline stand-in: holds whatever curated photos it is given (none by
/// default, so places fall back to `Place.imageUrl` or the placeholder).
class SamplePlaceImagesRepository implements PlaceImagesRepository {
  SamplePlaceImagesRepository([Map<String, PlaceImage> heroes = const {}])
      : _heroes = Map.unmodifiable(heroes);

  final Map<String, PlaceImage> _heroes;

  @override
  Future<Map<String, PlaceImage>> fetchHeroes() async => _heroes;
}
