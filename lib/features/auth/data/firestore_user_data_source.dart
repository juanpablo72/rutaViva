import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/auth_validators.dart';

/// Reads and writes everything stored under `users/{uid}`.
class FirestoreUserDataSource {
  FirestoreUserDataSource(this._firestore);

  static const _timeout = Duration(seconds: 20);

  /// Firestore allows 500 writes per batch.
  static const _batchSize = 400;

  /// Subcollections of `users/{uid}/trips/{tripId}`. Firestore does not
  /// delete them with their parent, so a new one must be added here.
  static const tripSubcollections = ['places', 'activities', 'expenses'];

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  Future<void> createProfileIfMissing({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    final ref = _user(uid);
    if ((await ref.get().timeout(_timeout)).exists) return;
    final name = displayName.trim();
    await ref
        .set({
          'displayName': name.substring(
            0,
            math.min(name.length, AuthValidators.maxNameLength),
          ),
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(_timeout);
  }

  /// Deletes all the user's documents, children first, so an interrupted
  /// deletion can be retried without leaving unreachable data behind.
  Future<void> deleteAll(String uid) async {
    final trips = await _serverDocs(_user(uid).collection('trips'));
    for (final trip in trips) {
      for (final name in tripSubcollections) {
        await _delete(await _serverDocs(trip.collection(name)));
      }
    }
    await _delete(trips);
    await _delete([_user(uid)]);
  }

  /// Reads from the server: the offline cache may not hold every document.
  Future<List<DocumentReference<Map<String, dynamic>>>> _serverDocs(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    final snapshot = await collection
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    return [for (final doc in snapshot.docs) doc.reference];
  }

  Future<void> _delete(
    List<DocumentReference<Map<String, dynamic>>> refs,
  ) async {
    for (var start = 0; start < refs.length; start += _batchSize) {
      final batch = _firestore.batch();
      refs.skip(start).take(_batchSize).forEach(batch.delete);
      await batch.commit().timeout(_timeout);
    }
  }
}
