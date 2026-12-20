import 'package:fpdart/fpdart.dart';

import '../../../../core/data/offline_first.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/deity.dart';
import '../../domain/repositories/deity_repository.dart';
import '../datasources/deity_local_data_source.dart';
import '../datasources/deity_remote_data_source.dart';
import '../models/deity_model.dart';

class DeityRepositoryImpl implements DeityRepository {
  DeityRepositoryImpl({required this.remote, required this.local, required this.offlineFirst});
  final DeityRemoteDataSource remote;
  final DeityLocalDataSource local;
  final OfflineFirst offlineFirst;
  List<Deity>? _memo;

  @override
  ResultFuture<List<Deity>> getDeities() => guard(() async {
        return _memo ??= List<Deity>.of(await offlineFirst.load<DeityModel>(
          remote: remote.fetchDeities,
          cached: local.getCached,
          saveCache: local.cache,
          seed: local.getSeed,
        ));
      });

  @override
  ResultFuture<Deity> getDeity(String id) async {
    final all = await getDeities();
    return all.flatMap((list) {
      final match = list.where((d) => d.id == id).firstOrNull;
      return match == null ? const Left(NotFoundFailure('Deity not found')) : Right(match);
    });
  }
}
