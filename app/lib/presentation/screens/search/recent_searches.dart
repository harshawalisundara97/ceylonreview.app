import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Searches made this session, most recent first. Kept in memory only (no
/// persistence, by design): it clears when the app restarts.
class RecentSearchesNotifier extends Notifier<List<String>> {
  static const max = 6;

  @override
  List<String> build() => const [];

  void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    state = [
      q,
      ...state.where((s) => s.toLowerCase() != q.toLowerCase()),
    ].take(max).toList();
  }

  void clear() => state = const [];
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
        RecentSearchesNotifier.new);
