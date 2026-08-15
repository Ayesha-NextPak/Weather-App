import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/favorite_location.dart';

/// Data-layer repository for favourite locations.
///
/// Persists to Firestore under `users/{uid}/favorites/{docId}`.
/// Guests (uid == null) are kept in a local in-memory list only —
/// they are prompted to sign in when they try to save a favourite.
class FavoritesRepository {
  final FirebaseFirestore _db;

  FavoritesRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  // ── Collection reference ──────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('favorites');

  // ── Stream ────────────────────────────────────────────────────────────────

  /// Live stream of all favourites for [uid].
  /// Emits a new list every time Firestore data changes.
  /// Returns an empty stream when [uid] is null (guest).
  Stream<List<FavoriteLocation>> watchAll(String? uid) {
    if (uid == null) return const Stream.empty();
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => FavoriteLocation.fromJson(doc.data()))
              .toList(),
        );
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Adds [location] for [uid]. Silently ignores exact-query duplicates.
  /// No-op for guests (uid == null).
  Future<void> add(String? uid, FavoriteLocation location) async {
    if (uid == null) return;

    // Check for duplicate query before writing.
    final existing = await _col(
      uid,
    ).where('query', isEqualTo: location.query).limit(1).get();
    if (existing.docs.isNotEmpty) return;

    await _col(uid).doc(location.id).set({
      ...location.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Removes the favourite identified by [id]. No-op for guests.
  Future<void> remove(String? uid, String id) async {
    if (uid == null) return;
    await _col(uid).doc(id).delete();
  }

  /// Adds [location] if not saved yet, removes it if it is.
  /// Returns true if the location was added, false if it was removed.
  /// No-op for guests — returns false.
  Future<bool> toggle(String? uid, FavoriteLocation location) async {
    if (uid == null) return false;

    final existing = await _col(
      uid,
    ).where('query', isEqualTo: location.query).limit(1).get();

    if (existing.docs.isNotEmpty) {
      await remove(uid, existing.docs.first.id);
      return false;
    } else {
      await add(uid, location);
      return true;
    }
  }

  /// Deletes every favourite for [uid]. No-op for guests.
  Future<void> clear(String? uid) async {
    if (uid == null) return;
    final snap = await _col(uid).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
