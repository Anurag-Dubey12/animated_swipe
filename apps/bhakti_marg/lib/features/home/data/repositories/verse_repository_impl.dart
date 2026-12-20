import '../../../../core/data/offline_first.dart';
import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/repositories/verse_repository.dart';
import '../datasources/verse_data_sources.dart';

class VerseRepositoryImpl implements VerseRepository {
  VerseRepositoryImpl({required this.remote, required this.local, required this.offlineFirst});
  final VerseRemoteDataSource remote;
  final VerseLocalDataSource local;
  final OfflineFirst offlineFirst;

  @override
  ResultFuture<List<DailyVerse>> getVerses() => guard(() => offlineFirst.load<DailyVerse>(
        remote: remote.fetchVerses,
        cached: local.getCached,
        saveCache: (items) => local.cache(items.cast()),
        seed: local.getSeed,
      ));
}
