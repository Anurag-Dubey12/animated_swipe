import 'package:flutter/foundation.dart';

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
          return List<T>.of(items);
        }
      } catch (e) {
        // Any remote problem (network, permissions, a malformed document)
        // must never block devotion: fall back to cache, then bundled seed.
        debugPrint('Remote fetch failed, falling back: $e');
      }
    }
    try {
      final items = await cached();
      if (items.isNotEmpty) return List<T>.of(items);
    } catch (e) {
      debugPrint('Cache read failed: $e');
    }
    // List<T>.of gives the list the requested element type even when a data
    // source returned a list of models, so callers can safely add or use
    // firstWhere(orElse:) with entity values.
    return List<T>.of(await seed());
  }
}
