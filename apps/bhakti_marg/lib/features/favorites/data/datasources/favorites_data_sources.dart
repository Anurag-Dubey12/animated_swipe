import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/user_scope.dart';
import '../../../../core/storage/key_value_store.dart';

abstract interface class FavoritesLocalDataSource {
  Set<String> read();
  Future<void> write(Set<String> keys);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._store);
  final KeyValueStore _store;
  static const _key = 'favorites.v1';

  @override
  Set<String> read() => _store.getStringList(_key).toSet();

  @override
  Future<void> write(Set<String> keys) => _store.setStringList(_key, keys.toList());
}

abstract interface class FavoritesRemoteDataSource {
  Future<Set<String>?> read();
  Future<void> write(Set<String> keys);
}

/// Stores favourites as an array on `users/{uid}`.
class FavoritesRemoteDataSourceImpl implements FavoritesRemoteDataSource {
  FavoritesRemoteDataSourceImpl(this._scope);
  final UserScope _scope;

  @override
  Future<Set<String>?> read() async {
    final doc = _scope.userDoc;
    if (doc == null) return null;
    final snap = await doc.get().timeout(const Duration(seconds: 6));
    return (snap.data()?['favorites'] as List?)?.cast<String>().toSet();
  }

  @override
  Future<void> write(Set<String> keys) async {
    await _scope.userDoc?.set({'favorites': keys.toList(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }
}
