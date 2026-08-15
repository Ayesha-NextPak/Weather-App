import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/favorites_repository.dart';
import '../models/favorite_location.dart';
import 'auth_view_model.dart';

// ── Repository provider ───────────────────────────────────────────────────────

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (_) => FavoritesRepository(),
);

// ── Favorites ViewModel ───────────────────────────────────────────────────────

/// Streams the current user's favourites from Firestore in real time.
///
/// Using [StreamNotifier] means every Firestore document change is pushed
/// straight into the UI without any manual setState calls.
/// When the signed-in user changes, [build] is re-run and the subscription
/// switches to the new uid automatically.
class FavoritesViewModel
    extends StreamNotifier<List<FavoriteLocation>> {
  @override
  Stream<List<FavoriteLocation>> build() {
    final uid = ref.watch(currentUidProvider);
    // Guests have no Firestore uid — return an empty list immediately.
    if (uid == null) return Stream.value([]);
    return ref.read(favoritesRepositoryProvider).watchAll(uid);
  }

  FavoritesRepository get _repo => ref.read(favoritesRepositoryProvider);
  String? get _uid => ref.read(currentUidProvider);

  /// Adds or removes [location] depending on whether it is already saved.
  /// The Firestore stream update triggers an automatic UI rebuild.
  Future<void> toggle(FavoriteLocation location) async {
    await _repo.toggle(_uid, location);
  }

  /// Removes the favourite with the given [id].
  Future<void> remove(String id) async {
    await _repo.remove(_uid, id);
  }
}

final favoritesViewModelProvider =
    StreamNotifierProvider<FavoritesViewModel, List<FavoriteLocation>>(
  FavoritesViewModel.new,
);

// ── Convenience: reactive favourite check for a single query ─────────────────

final isFavoriteProvider = Provider.family<bool, String>((ref, query) {
  final favorites = ref.watch(favoritesViewModelProvider).valueOrNull ?? [];
  return favorites.any((f) => f.query.toLowerCase() == query.toLowerCase());
});
