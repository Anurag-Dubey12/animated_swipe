import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../core/utils/date_x.dart';
import '../../domain/entities/likhit_naam.dart';
import '../../domain/repositories/likhit_repository.dart';
import '../datasources/likhit_local_data_source.dart';

class LikhitRepositoryImpl implements LikhitRepository {
  LikhitRepositoryImpl(this._local);
  final LikhitLocalDataSource _local;

  @override
  ResultFuture<LikhitStats> getStats() => guard(() async => _local.read());

  @override
  ResultFuture<LikhitStats> write({required String naamId, required DateTime day, int amount = 1}) => guard(() async {
        final s = _local.read();
        final key = dayKey(day);
        final next = LikhitStats(
          totals: {...s.totals, naamId: s.totalFor(naamId) + amount},
          daily: {...s.daily, key: s.on(key) + amount},
        );
        await _local.write(next);
        return next;
      });
}
