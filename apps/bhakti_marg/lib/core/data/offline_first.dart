import 'package:flutter/foundation.dart';

import '../error/exceptions.dart';
import '../network/backend_status.dart';
import '../network/network_info.dart';

/// Offline-first read strategy shared by the content repositories:
/// 1. Firestore (when configured & online) -> refresh the local cache
/// 2. last cached copy
/// 3. bundled seed asset (always available, so the app works on first launch offline)
class OfflineFirst {
  OfflineFirst(this._network, this._status);
  final NetworkInfo _network;
  final BackendStatus _status;

  Future<List<T>> load<T>({
    required Future<List<T>> Function() remote,
    required Future<List<T>> Function() cached,
    required Future<void> Function(List<T>) saveCache,
    required Future<List<T>> Function() seed,
  }) async {
    if (_status.firebaseReady && await _network.isConnected) {
      try {
        final items = await remote();
        if (items.isNotEmpty) {
          await saveCache(items);
          return items;
        }
      } on ServerException catch (e) {
        debugPrint('Remote fetch failed, falling back: ${e.message}');
      }
    }
    try {
      final items = await cached();
      if (items.isNotEmpty) return items;
    } on CacheException catch (e) {
      debugPrint('Cache read failed: ${e.message}');
    }
    return seed();
  }
}
