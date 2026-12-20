import '../../../../core/data/offline_first.dart';
import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/festival.dart';
import '../../domain/repositories/festival_repository.dart';
import '../datasources/festival_local_data_source.dart';
import '../datasources/festival_remote_data_source.dart';

class FestivalRepositoryImpl implements FestivalRepository {
  FestivalRepositoryImpl({required this.remote, required this.local, required this.offlineFirst});
  final FestivalRemoteDataSource remote;
  final FestivalLocalDataSource local;
  final OfflineFirst offlineFirst;

  @override
  ResultFuture<List<Festival>> getFestivals() => guard(() => offlineFirst.load<Festival>(
        remote: remote.fetchFestivals,
        cached: local.getCached,
        saveCache: (items) => local.cache(items.cast()),
        seed: local.getSeed,
      ));
}
