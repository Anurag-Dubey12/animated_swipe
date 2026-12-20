import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/puja_record.dart';
import '../../domain/repositories/puja_repository.dart';
import '../datasources/puja_data_sources.dart';

class PujaRepositoryImpl implements PujaRepository {
  PujaRepositoryImpl({required this.local, required this.remote});
  final PujaLocalDataSource local;
  final PujaRemoteDataSource remote;

  @override
  ResultFuture<List<PujaRecord>> getRecords() => guard(() async => local.read());

  @override
  ResultVoid saveRecord(PujaRecord record) => guard(() async {
        await local.write([...local.read(), record]);
        remote.upsert(record).catchError((Object e) => debugPrint('Puja upload failed: $e'));
        return unit;
      });
}
