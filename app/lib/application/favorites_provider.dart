import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';
import 'repository_providers.dart';

class FavoriteIdsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final user = ref.watch(authProvider);
    if (user == null) return const <String>{};
    return ref.watch(favoritesRepositoryProvider).fetchMyFavoriteIds();
  }

  /// Adds or removes [placeId], updating local state immediately and
  /// reverting that one place if the backing repository call fails. Waits for
  /// the first load, so a quick tap can't replace the saved set.
  Future<void> toggle(String placeId) async {
    final current = state.value ?? await future;
    final wasFavorite = current.contains(placeId);
    _setSaved(placeId, saved: !wasFavorite);

    final repo = ref.read(favoritesRepositoryProvider);
    try {
      if (wasFavorite) {
        await repo.remove(placeId);
      } else {
        await repo.add(placeId);
      }
    } catch (_) {
      _setSaved(placeId, saved: wasFavorite);
      rethrow;
    }
  }

  void _setSaved(String placeId, {required bool saved}) {
    final ids = {...?state.value};
    saved ? ids.add(placeId) : ids.remove(placeId);
    state = AsyncData(ids);
  }
}

final myFavoriteIdsProvider =
    AsyncNotifierProvider<FavoriteIdsNotifier, Set<String>>(
        FavoriteIdsNotifier.new);
