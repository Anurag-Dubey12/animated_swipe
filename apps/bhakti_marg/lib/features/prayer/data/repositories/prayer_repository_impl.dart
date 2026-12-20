import 'package:fpdart/fpdart.dart';

import '../../../../core/data/offline_first.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/date_x.dart';
import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/prayer.dart';
import '../../domain/repositories/prayer_repository.dart';
import '../datasources/prayer_local_data_source.dart';
import '../datasources/prayer_remote_data_source.dart';
import '../models/prayer_model.dart';

class PrayerRepositoryImpl implements PrayerRepository {
  PrayerRepositoryImpl({required this.remote, required this.local, required this.offlineFirst});
  final PrayerRemoteDataSource remote;
  final PrayerLocalDataSource local;
  final OfflineFirst offlineFirst;
  List<Prayer>? _memo;

  Future<List<Prayer>> _all() async =>
      _memo ??= List<Prayer>.of(await offlineFirst.load<PrayerModel>(remote: remote.fetchPrayers, cached: local.getCached, saveCache: local.cache, seed: local.getSeed));

  @override
  ResultFuture<List<Prayer>> getPrayers({PrayerType? type, String? deityId}) => guard(() async {
    return (await _all()).where((p) => type == null || p.type == type).where((p) => deityId == null || p.deityIds.contains(deityId)).toList();
  });

  @override
  ResultFuture<Prayer> getPrayer(String id) async {
    final all = await guard(_all);
    return all.flatMap((list) {
      final match = list.where((p) => p.id == id).firstOrNull;
      return match == null ? const Left(NotFoundFailure('Prayer not found')) : Right(match);
    });
  }

  @override
  ResultFuture<List<Prayer>> search(String query) => guard(() async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const <Prayer>[];
    return (await _all())
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              p.titleHi.contains(query.trim()) ||
              p.transliteration.toLowerCase().contains(q) ||
              p.lyrics.contains(query.trim()),
        )
        .toList();
  });

  @override
  ResultFuture<int> paathCount(String prayerId, DateTime day) => guard(() async => local.paathCount(prayerId, dayKey(day)));

  @override
  ResultFuture<int> recordPaath(String prayerId, DateTime day) => guard(() => local.addPaath(prayerId, dayKey(day)));
}
