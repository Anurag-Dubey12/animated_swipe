import 'package:flutter/foundation.dart';

import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_data_sources.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl({required this.local, required this.remote});
  final FavoritesLocalDataSource local;
  final FavoritesRemoteDataSource remote;

  @override
  ResultFuture<Set<String>> getFavorites() => guard(() async {
        final mine = local.read();
        try {
          final cloud = await remote.read();
          if (cloud != null && !setEquals(cloud, mine)) {
            final merged = {...mine, ...cloud};
            await local.write(merged);
            return merged;
          }
        } catch (e) {
          debugPrint('Favorites sync skipped: $e');
        }
        return mine;
      });

  @override
  ResultFuture<Set<String>> toggle(String key) => guard(() async {
        final set = local.read();
        set.contains(key) ? set.remove(key) : set.add(key);
        await local.write(set);
        remote.write(set).catchError((Object e) => debugPrint('Favorites upload failed: $e'));
        return set;
      });
}
