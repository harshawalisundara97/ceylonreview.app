import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/place_image.dart';
import 'repository_providers.dart';

/// Curated hero photo per place id. Fails soft to an empty map (for example
/// before the `place_images` migration is applied, or offline), so places
/// keep showing `Place.imageUrl` or the designed placeholder.
final placeHeroImagesProvider =
    FutureProvider<Map<String, PlaceImage>>((ref) async {
  try {
    return await ref.watch(placeImagesRepositoryProvider).fetchHeroes();
  } catch (_) {
    return const {};
  }
});
