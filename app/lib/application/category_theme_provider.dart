import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/category.dart';

/// The active category driving the app-wide re-theming.
/// [PlaceCategory.home] = "All" (interface accent).
///
/// Ceylon Review is dark-only, so the category is the only theme input:
/// `AppTheme.of(category)` in `main.dart`.
class ActiveCategoryNotifier extends Notifier<PlaceCategory> {
  @override
  PlaceCategory build() => PlaceCategory.home;

  void select(PlaceCategory category) => state = category;

  /// Tapping the already-active category clears back to "All".
  void toggle(PlaceCategory category) =>
      state = (state == category) ? PlaceCategory.home : category;
}

final activeCategoryProvider =
    NotifierProvider<ActiveCategoryNotifier, PlaceCategory>(
        ActiveCategoryNotifier.new);
