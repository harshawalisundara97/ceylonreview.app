import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/auth_provider.dart';
import '../../application/favorites_provider.dart';
import '../../core/l10n_ext.dart';

/// Saves or unsaves [placeId] for the signed-in user. Guests are asked to
/// sign in instead of hitting a call that can only fail, and a failed call
/// (already rolled back by the notifier) is reported rather than thrown.
Future<void> toggleSavedPlace(
    BuildContext context, WidgetRef ref, String placeId) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = context.l10n;
  if (ref.read(authProvider) == null) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.signInToSave)));
    return;
  }
  try {
    await ref.read(myFavoriteIdsProvider.notifier).toggle(placeId);
  } catch (_) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.couldNotUpdateSaved)));
  }
}
